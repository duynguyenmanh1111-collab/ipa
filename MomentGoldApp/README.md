# Moment Gold

Ứng dụng SwiftUI mẫu độc lập, có nhận diện và giao diện riêng. Đây là prototype cục bộ, không phải ứng dụng Locket và không có dịch vụ đăng nhập/chia sẻ trực tuyến.

## Chức năng hiện có

- Quay video bằng camera iPhone, giới hạn 60 giây; video thu âm thanh nếu người dùng cấp quyền micro.
- Chụp ảnh và lưu ảnh/video vào thư viện Photos.
- Photobooth mẫu với các hiệu ứng Core Image trên thiết bị; chưa phải AI tạo sinh.
- Chọn ảnh bìa hồ sơ từ thư viện.
- Chọn ảnh nền trong hồ sơ; ảnh được lưu cục bộ để giữ qua lần mở app sau.
- Đổi icon trong app giữa các mẫu vàng, xanh và hồng.
- Nhập tên hiển thị dưới icon iPhone khi chạy GitHub Actions.
- Huy hiệu minh họa và dấu xác nhận demo; không xác minh danh tính thật.

## Mở trong Xcode

1. Mở `MomentGoldApp.xcodeproj` trên macOS với Xcode 15 trở lên.
2. Chọn iPhone thật (camera không hoạt động trong Simulator).
3. Chọn Signing Team và nhấn Run.
4. Chấp thuận quyền Camera, Microphone và Photos khi được hỏi.

## Tạo IPA bằng GitHub Actions

Đưa nội dung thư mục này lên repository GitHub, mở **Actions**, chạy workflow **Build MomentGold unsigned IPA**, nhập tên muốn hiện dưới icon, rồi tải artifact `MomentGoldApp-unsigned`. Tên này được đóng vào IPA lúc build và không thể đổi tên app đã cài chỉ bằng cài đặt bên trong app.

Icon chỉ đổi được giữa các mẫu đã đóng gói sẵn trong IPA; để thêm mẫu khác cần thêm asset rồi build IPA mới. Ảnh nền màn hình có thể chọn tùy ý trong app.

Tạo hiệu ứng AI tạo sinh thật cần tích hợp dịch vụ/model riêng; bản mẫu này không gửi ảnh ra ngoài thiết bị.
