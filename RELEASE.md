# Tạo bản Release để dùng trên máy của bạn

Scheme **SongLich Release** đã được thêm vào project. Run và Archive của scheme này đều dùng cấu hình Release; scheme SongLich ban đầu vẫn dùng Debug để phát triển.

## Điều kiện trước khi build

1. Cài Xcode đầy đủ, phiên bản 15 trở lên. Mở Xcode và hoàn tất thiết lập lần đầu.
2. Trong **Xcode → Settings → Accounts**, đăng nhập Apple ID của bạn và thiết lập chứng chỉ **Apple Development** qua **Manage Certificates** nếu chưa có.
3. Mở `SongLich.xcodeproj`, chọn cùng **Team** cho hai target SongLich và SongLichWidget tại Signing & Capabilities. Bật Automatically manage signing.

Để dùng cục bộ, quy trình dưới đây dùng chứng chỉ ký đã được thiết lập trong Xcode. Lệnh release không tự đăng nhập tài khoản, tạo chứng chỉ hoặc chấp nhận điều khoản.

## Cách dùng Xcode

Chọn scheme **SongLich Release**, destination **My Mac**, rồi nhấn **⌘B**. Sau khi build thành công, mở nhóm Products → chuột phải SongLich.app → Show in Finder. Chép nguyên app vào Applications, mở app một lần, rồi thêm Song lịch từ Edit Widgets trên desktop.

Cũng có thể dùng **Product → Archive**. Khi Organizer mở, bản archive xuất hiện trong danh sách Archives cùng Team của bạn. App đã ký nằm trong gói archive tại `Products/Applications/SongLich.app`.

Nếu cửa sổ đang hiện SongLichCore, hãy mở `SongLich.xcodeproj` để thấy các target ứng dụng. Mục Team nằm tại **biểu tượng project → TARGETS → SongLich / SongLichWidget → Signing & Capabilities → Team**.

Nếu Xcode đã hiển thị chứng chỉ nhưng lệnh `security find-identity` không thấy chứng chỉ, dùng Archive trực tiếp trong Xcode. Việc không tìm thấy chứng chỉ qua công cụ dòng lệnh chưa đủ để kết luận phải tạo lại chứng chỉ.

## Tạo gói ứng dụng bằng một lệnh

Tại thư mục SongLich:

```sh
zsh Scripts/release.sh --check
zsh Scripts/release.sh
```

Script đọc Team của target SongLich và áp dụng Team đó cho cả app lẫn widget trong bản build. Có thể truyền Team rõ ràng:

```sh
zsh Scripts/release.sh --team ABCDE12345
```

Thay `ABCDE12345` bằng Team ID thật từ Xcode. Nếu Xcode nằm ngoài Applications:

```sh
zsh Scripts/release.sh --xcode /duong/dan/Xcode.app --team ABCDE12345
```

Lệnh này chọn Xcode riêng cho tiến trình build, không đổi xcode-select của máy. Bạn cũng có thể chép `Config/Local.xcconfig.example` thành `Config/Local.xcconfig` và đặt DEVELOPMENT_TEAM tại đó. File Local.xcconfig được bỏ qua khi quản lý bằng Git.

Nếu chạy qua công cụ đã có sandbox và Swift báo lỗi macro kèm `sandbox_apply: Operation not permitted`, thêm `--nested-sandbox`. Tùy chọn này điều chỉnh cách compiler chạy plugin trong lần build đó; cấu hình sandbox của ứng dụng được giữ nguyên.

Script sẽ kiểm tra điều kiện, chạy kiểm tra lõi, archive bản Release, xác nhận chữ ký và App Group của cả app/extension, rồi tạo một thư mục mới cạnh thư mục mã nguồn:

```text
SongLich-Release-YYYYMMDD-HHMMSS/
  SongLich.app
  SongLich.app.zip
  INSTALL.txt
```

Có thể chọn thư mục đích bằng `--output /duong/dan/thu-muc-moi`. Script từ chối ghi đè thư mục đã có. Log của lần archive nằm ở `SongLich-Release-build.log`, cạnh thư mục mã nguồn.

## Cài và sử dụng

Thoát bản SongLich đang chạy, chép nguyên SongLich.app vào Applications, mở app từ đó. Chuột phải desktop → Edit Widgets → Song lịch. Widget nằm sẵn trong app, và có thể hoạt động sau khi đóng Xcode.

Quy trình này tạo bản dùng cục bộ trên máy đã build. Nếu muốn phân phối sang máy người khác, cần quy trình Developer ID và notarization riêng theo [hướng dẫn Apple](https://developer.apple.com/documentation/security/notarizing-macos-software-before-distribution).
