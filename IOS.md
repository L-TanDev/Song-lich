# Song lịch trên iPhone

Bản thử nghiệm **0.2.0 (3)**, hỗ trợ **iOS 17 trở lên**. App hoạt động ngoại tuyến và dùng lại bộ lịch âm Việt Nam của bản Mac.

## Có gì trong bản này

- Ba chế độ Dương, Âm và Song lịch trong app và widget.
- Hai ô ngày đối chiếu ở đầu màn hình; bảng tháng có ô ngày và nút điều hướng phù hợp cảm ứng.
- Đổi dương sang âm bằng lịch chọn ngày; đổi âm sang dương có tháng nhuận riêng.
- Nút Hôm nay để tiếp tục theo ngày hiện tại theo UTC+7.
- Widget nhỏ, vừa và lớn; widget lớn chia đôi hai lịch và cho phép chọn ngày, chuyển tháng trực tiếp.
- Cài đặt hiển thị ngày phụ, xem trước widget và hướng dẫn thêm widget.
- Icon riêng cho iPhone, ảnh RGB 1024 px không có alpha.

App và các widget trên cùng iPhone dùng chung trạng thái. Không đồng bộ iCloud với Mac hoặc iPhone khác.

## Chạy trên Simulator

1. Mở `SongLich.xcodeproj` trong Xcode 15 trở lên. Không mở `Package.swift` để chạy app.
2. Chọn scheme **SongLich iPhone** ở thanh công cụ Xcode.
   Nếu vừa clone repo, chọn cùng Signing Team cho `SongLichiOS` và `SongLichiOSWidget`, hoặc đặt `DEVELOPMENT_TEAM` trong `Config/Local.xcconfig`, để hai target có App Group ID hợp lệ. Có thể dùng Personal Team trên Simulator.
3. Chọn một iPhone mô phỏng đã có runtime iOS 17+; trên máy phát triển này đã dùng **iPhone 18 Pro / iOS 27.3**.
4. Nhấn **⌘R**. Xcode build cả `SongLichiOS` và `SongLichiOSWidget`, rồi nhúng extension vào app.
5. Trong Xcode 27, màn hình máy mô phỏng được mở bằng **Xcode → Open Developer Tool → Device Hub**. Các bản Xcode cũ dùng Simulator.

Simulator không yêu cầu mua tài khoản Apple Developer trả phí. Nếu chưa có runtime, cài iOS trong phần Components/Platforms của Xcode Settings trước.

## Thêm widget

Mở app một lần. Trên màn hình chính iPhone, nhấn giữ vùng trống → **Sửa / Edit → Thêm tiện ích / Add Widget → Song lịch**. Chọn cỡ nhỏ, vừa hoặc lớn, rồi thêm vào màn hình chính.

Các nút Dương, Âm, Song lịch, mũi tên tháng và Hôm nay chạy App Intent. WidgetKit cập nhật giao diện sau khi lưu thao tác; có thể cần một chút thời gian để thấy thay đổi. Sau khi đổi trên widget, mở lại app sẽ đọc lựa chọn mới.

## Chạy trên iPhone thật

1. Kết nối và mở khóa iPhone, xác nhận tin cậy máy Mac; bật Developer Mode trên iPhone nếu Xcode yêu cầu.
2. Chọn cùng Team cho **SongLichiOS** và **SongLichiOSWidget** ở Signing & Capabilities; bật Automatically manage signing.
3. `Config/iOS.xcconfig` đặt Bundle ID riêng cho iPhone từ `SONGLICH_IOS_BUNDLE_ID`. Nếu mã mặc định đã được đăng ký bởi tài khoản khác, đặt giá trị riêng trong `Config/Local.xcconfig`, ví dụ `SONGLICH_IOS_BUNDLE_ID = com.tenban.songlich.ios`.
4. Hai target phải có cùng App Group đã được provisioning cho Team. Dự án dùng `group.$(DEVELOPMENT_TEAM).$(SONGLICH_IOS_BUNDLE_ID).shared`, và `REGISTER_APP_GROUPS = YES` cho iOS. Giữ cùng giá trị trong Info.plist và entitlements của cả hai target.
5. Chọn iPhone thật làm destination và nhấn **⌘R**. Mở app một lần rồi thêm widget.

Simulator không xác nhận khả năng cấp provisioning profile của tài khoản cho điện thoại thật. Nếu Xcode báo Team không hỗ trợ capability hoặc không đăng ký được App Group, cần xử lý đúng lỗi cấp quyền của Team trước khi chạy bản widget đầy đủ; không bỏ entitlements hay chuyển sang hai kho dữ liệu riêng.

Tài khoản miễn phí dùng profile cài thử có thời hạn 7 ngày. TestFlight và App Store cần Apple Developer Program. Đây là bản phát triển, chưa phải IPA phân phối hoặc bản App Store.

## Mở bản Mac

Scheme **SongLich** và **SongLich Release** vẫn dành cho Mac. Cấu hình App Group và dữ liệu bản Mac giữ riêng; không cần thay app đã cài trong Applications để thử bản iPhone.
