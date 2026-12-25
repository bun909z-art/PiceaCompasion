# PiceaCompanion iOS/iPadOS clean-room prototype

Đây là bộ khung SwiftUI mới dựa trên feature inventory tĩnh của APK, không chứa mã Java/asset độc quyền được trích xuất.

## Tính năng đã tạo khung

- Tab Thiết bị: chọn profile BLE (Picea/Anker/AOHi/UGREEN/EcoFlow/DAO), scan, RSSI, connect/disconnect state.
- Điều khiển BLE: gửi lệnh hex tới characteristic đã phát hiện, notify và hiển thị dữ liệu hex nhận được.
- Tổng quan: trạng thái Bluetooth, thiết bị hiện tại, điều khiển, firmware update và activity log placeholders.
- Tài khoản: đăng nhập/đăng xuất qua endpoint `/auth/login` của backend do bạn kiểm soát.
- Cài đặt: base URL server riêng.
- CryptoService: AES-GCM dùng CryptoKit.
- APIClient: URLSession client với base URL cấu hình được, Bearer session token và endpoint firmware.

## Build

Mở thư mục này bằng Xcode trên macOS, thêm các file Swift vào iOS App target, rồi khai báo trong Info.plist:

- `NSBluetoothAlwaysUsageDescription`
- `NSBluetoothPeripheralUsageDescription` (nếu hỗ trợ iOS cũ)

BLE UUID/protocol, endpoint server, màn hình điều khiển chi tiết và firmware format cần được cung cấp/kiểm thử bằng thiết bị và backend hợp pháp của bạn.

Môi trường hiện tại là Windows nên không thể chạy Xcode, ký hoặc cài lên iPhone/iPad tại đây.
