#!/usr/bin/env bash
set -euo pipefail

build_tools="$1"
pin_file="$2"
input_apk="$3"
output_apk="$4"

if ! expected="$(cat "$pin_file" 2>/dev/null)" || [[ ! "$expected" =~ ^[0-9a-f]{64}$ ]]; then
  echo "::error::Configure the public QA certificate fingerprint before signing."
  exit 1
fi
if [[ -z "${ABYSSAL_QA_KEYSTORE_BASE64:-}" || -z "${ABYSSAL_QA_KEYSTORE_PASSWORD:-}" ]]; then
  echo "::error::Missing qa-signing environment secrets."
  exit 1
fi

umask 077
work_dir="$(mktemp -d "${RUNNER_TEMP:-${TMPDIR:-/tmp}}/qa-signing.XXXXXX")"
trap 'rm -rf -- "$work_dir"' EXIT
keystore="$work_dir/key.p12"
if ! printf '%s' "$ABYSSAL_QA_KEYSTORE_BASE64" | base64 --decode > "$keystore" 2>/dev/null; then
  echo "::error::The QA keystore secret is not valid base64."
  exit 1
fi
unset ABYSSAL_QA_KEYSTORE_BASE64

if ! keytool -exportcert -storetype PKCS12 -keystore "$keystore" -alias abyssal-qa \
    -storepass:env ABYSSAL_QA_KEYSTORE_PASSWORD -file "$work_dir/cert.der" >/dev/null 2>&1; then
  echo "::error::Cannot read the QA certificate from the configured keystore."
  exit 1
fi
actual="$(sha256sum "$work_dir/cert.der" | cut -d ' ' -f 1)"
if [[ "$actual" != "$expected" ]]; then
  echo "::error::QA keystore certificate fingerprint differs from the committed pin."
  exit 1
fi

signed_apk="$work_dir/signed.apk"
if ! "$build_tools/apksigner" sign --ks "$keystore" --ks-type PKCS12 --ks-key-alias abyssal-qa \
    --ks-pass env:ABYSSAL_QA_KEYSTORE_PASSWORD --key-pass env:ABYSSAL_QA_KEYSTORE_PASSWORD \
    --out "$signed_apk" "$input_apk" >/dev/null 2>&1; then
  echo "::error::Could not sign APK with the pinned QA keystore."
  exit 1
fi
unset ABYSSAL_QA_KEYSTORE_PASSWORD
rm -f -- "$keystore"

"$build_tools/apksigner" verify --verbose --print-certs "$signed_apk" > "$work_dir/signature.txt"
grep -Fx 'Number of signers: 1' "$work_dir/signature.txt"
grep -Fx "Signer #1 certificate SHA-256 digest: $expected" "$work_dir/signature.txt"
"$build_tools/zipalign" -c -v 4 "$signed_apk" > "$work_dir/zipalign.txt"
mv -- "$signed_apk" "$output_apk"
