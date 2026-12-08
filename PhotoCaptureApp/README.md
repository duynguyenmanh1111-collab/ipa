# PhotoCaptureApp

Ứng dụng iOS SwiftUI tối giản để chụp ảnh, chọn ảnh từ thư viện và lưu ảnh vào thư viện.

## Yêu cầu

- macOS có Xcode 15 trở lên
- iPhone thật để kiểm tra máy ảnh
- Apple Developer account nếu xuất IPA hoặc cài máy thật

## Mở và chạy

1. Sao chép thư mục này sang máy macOS.
2. Mở `PhotoCaptureApp.xcodeproj` bằng Xcode.
3. Chọn team trong **Signing & Capabilities**.
4. Chọn iPhone thật và nhấn Run.

## Xuất IPA

Trong Xcode:

1. Chọn `Product > Archive`.
2. Trong Organizer, chọn `Distribute App`.
3. Chọn phương thức phân phối phù hợp:
   - Development để cài qua thiết bị được đăng ký.
   - Ad Hoc để chia sẻ số lượng thiết bị giới hạn.
   - App Store để đăng lên App Store.

Không thể build hoặc ký IPA trên môi trường Windows.

## Build IPA bằng GitHub Actions

Thư mục `.github/workflows/build-ipa.yml` chạy máy macOS trong GitHub Actions:

1. Tạo repository GitHub rồi tải toàn bộ nội dung thư mục `PhotoCaptureApp` (bao gồm `.github`) lên thư mục gốc repository.
2. Mở repository trên GitHub, chọn **Actions**.
3. Chạy workflow **Build unsigned IPA**.
4. Tải artifact `PhotoCaptureApp-unsigned` sau khi workflow hoàn tất.
5. Giải nén artifact để nhận `PhotoCaptureApp-unsigned.ipa`.

IPA này chưa ký. Với Apple ID miễn phí, dùng AltStore trên máy tính để ký lại IPA bằng Apple ID:

1. Cài AltServer trên máy macOS hoặc Windows.
2. Kết nối iPhone và mở **AltStore**.
3. Dùng **+** trong AltStore để chọn IPA rồi cài.

Chiến lược này không lưu Apple ID của bạn trong GitHub và không yêu cầu Apple Developer Account trả phí. Các app ký bằng Apple ID miễn phí có thể cần cài lại khoảng mỗi 7 ngày.
