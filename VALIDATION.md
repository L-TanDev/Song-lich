# Kiểm tra bản Release

## iPhone 0.2.0 (3)

- Build Debug cho iOS Simulator thành công, gồm app và extension được nhúng trong `SongLichiOS.app/PlugIns`.
- Build Release cho đích iPhone thật (`generic/platform=iOS`, arm64) thành công với signing tắt để kiểm tra biên dịch/liên kết; đây không phải bản đã ký để cài lên thiết bị.
- Xcode chạy app trên **iPhone 18 Pro / iOS 27.3** trong Device Hub. Đã xem giao diện và thực hiện thao tác trên máy mô phỏng.
- Chuyển Dương, Âm, Song lịch trong app; các ô ngày và bảng tháng thay đổi đúng chế độ, không báo lỗi App Group.
- Bộ đổi âm → dương nhận **1/11/2026 âm = 9/12/2026 dương**; áp dụng kết quả làm hai ô ngày và bảng tháng cùng chọn ngày đó.
- Chuyển tháng dương từ 9/12/2026 sang 9/1/2027 và nhận 2/12/2026 âm. Nút Hôm nay trở về ngày hiện tại theo UTC+7.
- Tìm thấy Song lịch trong thư viện widget iPhone; đã xem bản nhỏ/lớn và thêm widget lớn vào màn hình chính. Bộ khai báo hỗ trợ ba kích thước nhỏ/vừa/lớn.
- Widget đọc được ngày và chế độ đã chọn trong app. Đã chuyển Dương/Âm/Song lịch trực tiếp trên widget, chuyển tháng, bấm Hôm nay và quan sát giao diện tải lại.
- App đọc lại được lựa chọn từ widget khi mở lại. Tùy chọn ngày đối chiếu trong ô lịch được áp dụng trong app, xem trước và widget màn hình chính.
- Icon iPhone xuất RGB 1024 px không có alpha; app có `CFBundleIcons.CFBundlePrimaryIcon.CFBundleIconName = AppIconiOS`.
- Build lại app/widget macOS sau khi tách model và thêm nhánh UIKit thành công. Runner lõi vẫn qua **75.594 kiểm tra**, gồm toàn bộ 73.049 ngày trong 1900–2099 và 20 mốc Tết độc lập.

Chưa cài hoặc kiểm thử trên iPhone thật; chưa xác nhận provisioning App Group cho tài khoản trên thiết bị vật lý. Chưa tạo IPA phân phối hay gửi App Store/TestFlight. Dữ liệu iPhone và Mac chưa đồng bộ iCloud.

## 0.1.1 (2) — icon ứng dụng

- Kiểm tra đủ 10 slot AppIcon macOS và kích thước PNG tương ứng, từ 16 đến 1024 px.
- Archive universal không ký qua CLI thành công; app và widget được biên dịch cùng asset catalog mới.
- Archive Release có ký qua Xcode Organizer thành công, hiển thị phiên bản 0.1.1 (2), Personal Team và hai kiến trúc Intel/Apple silicon.
- App đã build có `CFBundleIconName = AppIcon`, `CFBundleIconFile = AppIcon` và tài nguyên `AppIcon.icns`.
- Bản cài trong Applications được đối chiếu toàn bộ 14 file với archive đã ký; tất cả nội dung trùng byte.
- Đã mở app mới và quan sát icon trong cửa sổ Giới thiệu cùng phiên bản 0.1.1 (2); Finder Get Info hiển thị icon mới và phiên bản 0.1.1.
- Giao diện sau cập nhật vẫn giữ chế độ Song lịch, ngày đang xem và tùy chọn hiển thị như trước khi thay app. Không chỉnh sửa vùng dữ liệu người dùng.
- Thay đổi chỉ gồm icon, cấu hình chọn AppIcon, số phiên bản và tài liệu. Kết quả kiểm tra lõi trước đó được ghi dưới đây; không chạy lại kiểm thử thuật toán cho thay đổi hình ảnh này.

Gói app cục bộ, ZIP, icon ICNS và hướng dẫn cài được xuất trong thư mục SongLich-Release-0.1.1 bên ngoài repo. Giới hạn kiểm tra chuỗi tin cậy bằng CLI ghi ở phần 0.1.0 vẫn áp dụng.

## 0.1.0 (1)

Cập nhật ngày 21/12/2026, Xcode 27.3 (27C47).

### Bản đã xuất

Đã tạo archive bằng giao diện Xcode và ký với **Apple Development**, sử dụng Personal Team trên máy build. Gói cài cục bộ được tạo trong thư mục SongLich-Release, cạnh thư mục mã nguồn; các file này không nằm trong repo GitHub:

- SongLich.app — chứa ứng dụng và SongLichWidget.appex.
- SongLich.app.zip — bản nén ứng dụng để cài trên máy đã build.
- INSTALL.md và ReleaseInfo.json — hướng dẫn và thông tin bản build.

Cả app và extension chứa hai kiến trúc **x86_64, arm64**, cùng Team và cùng App Group theo cấu hình `$(DEVELOPMENT_TEAM).$(SONGLICH_BUNDLE_ID).shared`. Executable và CodeResources trong bản đã chép được đối chiếu byte với archive gốc; file ZIP đã kiểm tra CRC.

### Kiểm tra ứng dụng chạy thực tế

Đã mở bản Release đã ký trên máy này và kiểm tra:

- Chuyển Dương → Âm → Song lịch.
- Chọn 01/11/2026 âm và nhận 09/12/2026 dương.
- Chế độ Song lịch cùng đánh dấu đúng ngày tương ứng ở cả hai bảng.
- Bấm Hôm nay để trở về 21/12/2026 dương, 13/11/2026 âm và bật lại tự theo ngày mới.
- Đọc/ghi dữ liệu qua App Group hoạt động; các thao tác lưu trạng thái thành công và ứng dụng không báo lỗi thiết lập dữ liệu chung.

Sau khi cài app vào Applications và mở lại, người dùng đã xác nhận **Song lịch xuất hiện trong Edit Widgets**. Chưa ghi nhận kiểm tra đầy đủ các thao tác App Intent trên widget desktop. Bản hiện tại dành cho dùng cục bộ, chưa notarize để phân phối cho người khác.

### Kiểm thử và biên dịch

- **7 XCTest chạy bằng Swift Package Manager đều qua**, không có lỗi; gồm toàn bộ **73.049 ngày dương** và các mốc đối chiếu độc lập.
- **Build-for-testing của project Xcode thành công**, gồm app, widget và target SongLichTests. Chưa chạy lại test có host app được ký trong Xcode.
- Runner `Scripts/check-core.sh` qua **75.594 kiểm tra**, gồm 20 mốc Tết, tháng nhuận, điều hướng, qua nửa đêm và ghi đồng thời.
- Archive Release, asset catalog và trích xuất metadata App Intents đã hoàn tất bằng Xcode.
- Đã kiểm tra cú pháp script, XML scheme, Info.plist, entitlements và các đường dẫn project.
- Đã render/xem giao diện SwiftUI cỡ nhỏ/vừa/lớn và sáng/tối.

Đổi qua lại mọi ngày xác nhận tính nhất quán; chưa đối chiếu từng ngày của cả 200 năm với niên lịch chính thức. Quy ước dùng UTC+7 cố định, nguồn và các mốc đối chiếu được ghi ở SOURCES.md.

### Giới hạn của công cụ dòng lệnh trong phiên làm việc

Công cụ dòng lệnh không liệt kê được chứng chỉ dù chứng chỉ đã xuất hiện trong Xcode. Archive có ký qua dòng lệnh báo thiếu private key; Archive trực tiếp trong Xcode hoàn tất thành công với chứng chỉ Apple Development.

`codesign --verify --deep --strict` trong môi trường công cụ trả `CSSMERR_TP_NOT_TRUSTED` và không trích xuất được entitlements của bản ký bằng chứng chỉ. Vì vậy, việc kiểm tra chuỗi tin cậy bằng CLI chưa xác nhận được trong môi trường này. Bằng chứng kiểm tra bản hiện tại là archive có chữ ký được tạo bởi Xcode, Team ID trong cả hai bundle, bản chép không thay đổi và ứng dụng Release được macOS mở/chạy cùng App Group thực tế. Không ghi nhận CLI verification là đã qua.

Khi kiểm tra bản unsigned trước đó trong sandbox của công cụ, Swift macro cần `OTHER_SWIFT_FLAGS='$(inherited) -disable-sandbox'` riêng cho compiler. Release script có --nested-sandbox cho trường hợp này. Archive đã ký được tạo qua giao diện Xcode, dùng cấu hình dự án bình thường.
