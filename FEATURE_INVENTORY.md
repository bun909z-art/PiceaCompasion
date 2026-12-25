# Feature inventory — PiceaCompanion

## Đã xác nhận từ APK

- Android package `com.piceapower.x5monitor`, launcher `MainActivity`.
- Hybrid UI: WebView nội bộ với các bridge `AndroidBLE`, `AndroidAuth`, `AndroidCrypto`, `AndroidApp`.
- BLE: scan, connect/disconnect, profile handling, read/write base64, notify/queue; nhiều profile UUID được khai báo trong `o/A.java`.
- Cloud/account: API theo vùng, token/session lưu cục bộ, đăng nhập/đổi mật khẩu/đồng bộ thiết bị/cloud actions.
- Crypto: AES-CBC, AES-GCM, ECDH P-256; JNI vault `libpiceavault.so` với derive/proof/verify.
- Device telemetry: Wi-Fi enabled, SSID, RSSI, frequency/band, IP/gateway/subnet và quyền vị trí.
- Asset/update: `assets/vault.bin`, kiểm tra cập nhật app, cache APK update provider.
- UI/system: fullscreen, camera permission, wake lock, vibration, intro video.

## Mapping sang iOS/iPadOS

- BLE scan/connect/read/write/notify → CoreBluetooth.
- AES-GCM/ECDH → CryptoKit; AES-CBC cần CommonCrypto hoặc wrapper được audit.
- Account/API → URLSession + backend do chủ sở hữu kiểm soát.
- Wi-Fi telemetry → giới hạn theo API iOS; không giả định có SSID/IP/gateway như Android.
- Firmware update → tải file, checksum/signature, rồi gửi qua BLE theo protocol được cấp phép.
- APK update/install → không có tương đương; thay bằng App Store/TestFlight hoặc cập nhật firmware/device data.
- WebView bridge → SwiftUI native views, hoặc WKWebView với bridge có allowlist rõ ràng.
- Android `REQUEST_INSTALL_PACKAGES` → không port trực tiếp sang iOS.

## Trạng thái prototype

- Swift Package/SwiftUI source đã tạo tại `PiceaCompanion/`.
- Có tab Thiết bị, Tổng quan, Tài khoản, Cài đặt.
- Có BLE manager cơ bản, API client, AES-GCM service.
- Chưa có protocol BLE hoàn chỉnh, server contract, màn hình điều khiển cụ thể, firmware parser hoặc test device.

## Cần bổ sung để đạt feature parity

1. BLE service/characteristic contract và mẫu thiết bị.
2. API OpenAPI hoặc tài liệu endpoint/auth/token.
3. Danh sách màn hình/ảnh chụp và luồng thao tác hợp pháp.
4. Firmware/update format, checksum và public-key verification.
5. Quyết định SwiftUI native hay WKWebView cho phần giao diện.
6. MacOS/Xcode để build, ký và test thật.
