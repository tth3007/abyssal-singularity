# Architecture — Core V3 (PENDING)
Godot project asset-only; không có entry scene hoặc autoload. Thiết kế domain riêng, UI đọc view model và gửi intent; không nhúng gameplay vào Control node. Các module, interface, composition root, engine/time source và serialization sẽ đặc tả sau khi có GDD. Không phụ thuộc save V2 hoặc copy module cũ theo mặc định. Xem MODULAR_ARCHITECTURE.md.
