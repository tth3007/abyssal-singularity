#!/usr/bin/env bash
set -euo pipefail

build_tools="$1"
input_apk="$2"
signer="$(dirname "$0")/sign_android_qa.sh"
umask 077
fixture_dir="$(mktemp -d "${RUNNER_TEMP:-${TMPDIR:-/tmp}}/qa-fixture.XXXXXX")"
trap 'rm -rf -- "$fixture_dir"' EXIT

export ABYSSAL_QA_KEYSTORE_PASSWORD
ABYSSAL_QA_KEYSTORE_PASSWORD="$(openssl rand -hex 24)"
keytool -genkeypair -storetype PKCS12 -alias abyssal-qa -keyalg RSA -keysize 2048 -validity 1 \
  -keystore "$fixture_dir/fixture.p12" -storepass:env ABYSSAL_QA_KEYSTORE_PASSWORD \
  -dname "CN=Disposable QA fixture" >/dev/null 2>&1
export ABYSSAL_QA_KEYSTORE_BASE64
ABYSSAL_QA_KEYSTORE_BASE64="$(base64 -w 0 "$fixture_dir/fixture.p12")"
keytool -exportcert -storetype PKCS12 -alias abyssal-qa -keystore "$fixture_dir/fixture.p12" \
  -storepass:env ABYSSAL_QA_KEYSTORE_PASSWORD -file "$fixture_dir/cert.der" >/dev/null 2>&1
sha256sum "$fixture_dir/cert.der" | cut -d ' ' -f 1 > "$fixture_dir/pin"
printf '%064d\n' 0 > "$fixture_dir/wrong-pin"
printf 'UNCONFIGURED\n' > "$fixture_dir/unconfigured-pin"

expect_rejection() {
  local pin="$1" expected_error="$2"
  shift 2
  if "$@" bash "$signer" "$build_tools" "$pin" "$input_apk" "$fixture_dir/rejected.apk" \
      > "$fixture_dir/rejection.log" 2>&1; then
    echo "Expected the QA signer to reject this fixture."
    exit 1
  fi
  grep -Fx "::error::$expected_error" "$fixture_dir/rejection.log" >/dev/null
  test ! -e "$fixture_dir/rejected.apk"
  printf 'Rejected as expected: %s\n' "$expected_error"
}

expect_rejection "$fixture_dir/unconfigured-pin" \
  'Configure the public QA certificate fingerprint before signing.' env
expect_rejection "$fixture_dir/pin" \
  'Missing qa-signing environment secrets.' env -u ABYSSAL_QA_KEYSTORE_BASE64
expect_rejection "$fixture_dir/pin" \
  'Cannot read the QA certificate from the configured keystore.' env ABYSSAL_QA_KEYSTORE_PASSWORD=wrong
expect_rejection "$fixture_dir/wrong-pin" \
  'QA keystore certificate fingerprint differs from the committed pin.' env

bash "$signer" "$build_tools" "$fixture_dir/pin" "$input_apk" "$fixture_dir/signed.apk"
"$build_tools/aapt" dump badging "$input_apk" > "$fixture_dir/input-metadata"
"$build_tools/aapt" dump badging "$fixture_dir/signed.apk" > "$fixture_dir/signed-metadata"
cmp "$fixture_dir/input-metadata" "$fixture_dir/signed-metadata"
echo "QA signing fixture passed: one pinned signer, aligned APK and unchanged Android metadata."
