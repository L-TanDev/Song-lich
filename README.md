# Song lịch cho macOS và iPhone

<img src="Design/SongLich-Icon.png" width="128" alt="Icon Song lịch: mặt trời và trăng trên một tờ lịch">

Ứng dụng SwiftUI và WidgetKit extension cho lịch âm Việt Nam, với ba chế độ **Dương / Âm / Song lịch**, chạy trên **macOS 14+** và **iPhone iOS 17+**. Mã nguồn chạy ngoại tuyến, không cần API hay thư viện ngoài.

**Bản iPhone:** chọn scheme **SongLich iPhone**, chọn một iPhone Simulator hoặc iPhone đã kết nối, rồi nhấn **⌘R**. Xem [IOS.md](IOS.md) để thiết lập, thêm widget và chạy trên điện thoại thật.

Ảnh render từ giao diện SwiftUI: [chế độ sáng](Preview-SongLich.png), [chế độ tối](Preview-SongLich-Dark.png).

Để xuất ứng dụng dùng hằng ngày: xem [RELEASE.md](RELEASE.md), chọn scheme **SongLich Release** hoặc chạy `zsh Scripts/release.sh` sau khi thiết lập Xcode và Signing Team.

## Lấy mã nguồn trên máy Mac khác

```sh
git clone https://github.com/L-TanDev/Song-lich.git
cd Song-lich
open SongLich.xcodeproj
```

Chọn Signing Team của bạn theo hướng dẫn bên dưới. Chứng chỉ, cấu hình ký cục bộ, file build và dữ liệu sử dụng không được lưu trong repo. Có thể chép `Config/Local.xcconfig.example` thành `Config/Local.xcconfig` để đặt Team riêng trên mỗi máy.

Repo chứa app và widget riêng cho **macOS** và **iPhone**. Chưa có tính năng đồng bộ iCloud. Dữ liệu chế độ, ngày chọn và tùy chọn hiển thị dùng chung giữa app/widget trên từng thiết bị; clone source hoặc đăng nhập cùng Apple Account không tự chuyển dữ liệu này sang máy khác.

## Chạy lần đầu trong Xcode

1. Cài **Xcode 15 trở lên** từ [Apple](https://developer.apple.com/xcode/). Mở Xcode một lần và hoàn tất cài các thành phần được yêu cầu. Máy chạy ứng dụng cần **macOS 14 trở lên**.
2. Mở **`SongLich.xcodeproj`** trong thư mục này.
3. Chọn biểu tượng project màu xanh trong Project Navigator. Với hai target **SongLich** và **SongLichWidget**, mở **Signing & Capabilities**, bật **Automatically manage signing**, và chọn **cùng một Team**. Thêm Apple ID tại **Xcode → Settings → Accounts** nếu chưa có Team. Nếu chạy kiểm thử, chọn cùng Team cho **SongLichTests**.
4. Chọn scheme **SongLich**, destination **My Mac**, rồi nhấn **⌘R**. Xcode sẽ build cả app và extension, và nhúng extension trong `SongLich.app`.
5. App mở cửa sổ có bản xem trước và bộ đổi ngày. Thử ba nút chế độ, chọn ngày, chuyển tháng hoặc bấm **Hôm nay**.
6. Bấm chuột phải trên màn hình nền macOS → **Edit Widgets / Sửa tiện ích** → tìm **Song lịch** → thêm widget. Chọn **cỡ lớn** để xem hai bảng tháng và chọn ngày trực tiếp.

Project đã có file cấu hình và scheme dùng chung; không cần XcodeGen, CocoaPods hoặc tạo lại các target bằng tay.

### Bundle ID và App Group

Mở `Config/Shared.xcconfig` nếu muốn đổi Bundle ID:

```xcconfig
SONGLICH_BUNDLE_ID = com.tenban.SongLich
SONGLICH_APP_GROUP = $(DEVELOPMENT_TEAM).$(SONGLICH_BUNDLE_ID).shared
```

`DEVELOPMENT_TEAM` lấy từ Team bạn chọn trong Xcode. Hai target cần cùng Team và cùng giá trị App Group. Cả Info.plist lẫn entitlements đều sử dụng `SONGLICH_APP_GROUP`.

Project dùng dạng App Group dành cho macOS **`TEAMID.tên-nhóm`**, có thể dùng mà không đăng ký nhóm trên Developer Portal; `REGISTER_APP_GROUPS = NO` đã được đặt sẵn. Apple mô tả dạng này trong [App Groups Entitlement](https://developer.apple.com/documentation/bundleresources/entitlements/com.apple.security.application-groups). Khi đổi Team hoặc Bundle ID, macOS sẽ dùng một vùng dữ liệu mới cho app.

## Tính năng đã triển khai

- **Dương:** tháng dương và ngày âm tương ứng nếu bật tùy chọn hiển thị ngày phụ.
- **Âm:** bảng tháng âm thực tế, 29/30 ngày, hiển thị rõ tháng nhuận.
- **Song lịch:** hai bảng tháng chia đôi; bấm một bên sẽ chọn đúng ngày tương ứng ở bên kia.
- **Cỡ nhỏ:** thông tin ngày; **cỡ vừa:** thông tin ngày và tuần; **cỡ lớn:** chọn ngày và duyệt tháng.
- Ba chế độ đều đổi trực tiếp trên widget bằng `Button(intent:)`.
- **Hôm nay:** trở về hiện tại và tự theo ngày mới theo UTC+7.
- Chọn một ngày hoặc chuyển tháng sẽ giữ ngày đó để tra cứu, đến khi bấm Hôm nay.
- Bộ chọn ngày dương và bộ đổi âm → dương trong app, có lựa chọn tháng nhuận riêng.
- Giao diện sáng/tối, nhãn VoiceOver cho ngày âm/dương và trạng thái chọn.
- Icon ứng dụng riêng, gồm đủ kích thước 16–1024 px cho Finder và Dock.
- Lưu lựa chọn qua lần khởi động lại; app và các widget dùng chung chế độ, ngày và tùy chọn ngày phụ.

Nút mũi tên trên mỗi bảng đi theo lịch của bảng đó. Ví dụ, chuyển sang tháng âm kế tiếp sẽ đi qua tháng nhuận nếu có. Ngày 30 sẽ được giảm xuống 29 nếu tháng đích chỉ có 29 ngày.

macOS có thể chuyển widget sang màu đơn sắc hoặc màu nhấn tùy thiết lập hệ thống; đường viền và nhãn vẫn đánh dấu ngày được chọn.

## Kiểm tra trong Xcode

Chọn scheme **SongLich**, nhấn **⌘U** để chạy `SongLichTests`. Bộ kiểm thử bao gồm các mốc Tết độc lập, Tết Việt Nam khác ngày với Trung Quốc, tháng nhuận 2025 và 2033, biên tháng, chuyển qua nửa đêm, lưu đồng thời và khôi phục dữ liệu lỗi.

Kiểm thử đổi qua lại chạy trên **toàn bộ 73.049 ngày dương trong 1900–2099**. Điều này kiểm tra tính nhất quán của bộ đổi; độ chính xác lịch được kiểm tra thêm bằng các mốc đối chiếu độc lập trong `SOURCES.md`.

Để chạy riêng kiểm thử lõi bằng Terminal khi đã có đầy đủ Xcode và Command Line Tools trỏ đến Xcode:

```sh
cd /duong/dan/den/SongLich
swift test
```

Nếu máy mới có Command Line Tools, có thể kiểm tra lõi bằng runner Swift độc lập:

```sh
zsh Scripts/check-core.sh
```

Runner này biên dịch mã lõi, kiểm tra toàn bộ ngày hỗ trợ cùng các mốc đối chiếu và lưu dữ liệu. Nó không cần XCTest; XCTest đầy đủ vẫn chạy bằng ⌘U sau khi cài Xcode.

Để xem Canvas, mở `Sources/Widget/SongLichWidget.swift`, chọn **Editor → Canvas**, rồi **Resume**. Các `PreviewProvider` đã có ví dụ lớn/vừa/nhỏ. Dùng widget thật trên desktop để kiểm tra việc thực thi App Intent giữa các tiến trình.

Xem `VALIDATION.md` để biết những kiểm tra đã thực hiện trong môi trường tạo dự án và phần còn cần xác nhận trên Xcode.

## Cấu trúc mã

```text
SongLich.xcodeproj          App, widget extension, unit tests và shared scheme
Config/                    Info.plist, entitlements, cấu hình dùng chung
Sources/CalendarCore/      Ngày dân sự, thiên văn, lịch âm, trạng thái và lưu trữ
Sources/SharedUI/          Giao diện dùng chung và App Intent
Sources/App/               Cửa sổ cấu hình, xem trước và đổi ngày
Sources/iOS/               Giao diện iPhone, đổi ngày và hướng dẫn widget
Sources/Widget/            Timeline provider, widget và previews
Tests/                     XCTest, cũng chạy bằng Swift Package Manager
Scripts/                   Runner kiểm tra lõi cho Command Line Tools
```

`selectedDay == nil` nghĩa là theo hôm nay. Ngày cố định được lưu bằng số ngày nguyên, tránh đổi ngày do múi giờ của máy hoặc DST. Timeline chứa hiện tại và bảy mốc nửa đêm UTC+7 tiếp theo. Mỗi thao tác hoàn tất ghi dữ liệu trước khi yêu cầu WidgetKit tải lại.

`StateRepository` dùng file JSON trong App Group, ghi thay thế nguyên tử và khóa `flock` để app và extension không ghi đè mất thay đổi của nhau. Dữ liệu lỗi được hiển thị thành trạng thái cần thiết lập; app có nút đặt lại. Dữ liệu chỉ gồm chế độ xem, ngày chọn và tùy chọn hiển thị.

`CalendarAppModel` được dùng chung bởi app Mac và app iPhone. Giao diện widget và bảng tháng cũng dùng chung; bản iPhone tăng kích thước ô ngày và nút điều hướng để thao tác bằng cảm ứng. Target iPhone dùng cấu hình `Config/iOS.xcconfig` và App Group bắt đầu bằng `group.`, tách khỏi vùng dữ liệu macOS.

## Phạm vi lịch

Khoảng ngày dương hỗ trợ là **01/01/1900–31/12/2099**. Bộ tính áp dụng quy tắc lịch Việt Nam hiện đại tại **UTC+7** cho toàn bộ khoảng này, bao gồm năm nhuận và tháng nhuận. Các thay đổi múi giờ và quy ước lịch sử từng miền trước đây không thuộc mô hình này.

Công thức thiên văn là xấp xỉ số; dữ liệu tương lai rất xa còn phụ thuộc ước lượng ΔT. Các mốc đối chiếu hiện có và phạm vi kiểm tra được ghi trong `SOURCES.md` và `VALIDATION.md`.

## Khi gặp lỗi

**`xcodebuild requires Xcode … CommandLineTools` / thiếu `XCTest`:** mở **Xcode → Settings → Locations → Command Line Tools**, chọn Xcode vừa cài. Command Line Tools độc lập không có đầy đủ công cụ để build và chạy WidgetKit extension hoặc XCTest.

**App báo chưa truy cập dữ liệu chung:** kiểm tra cùng Team ở app/widget, `SONGLICH_APP_GROUP` ở Build Settings và entitlements của cả hai. Team rỗng sẽ tạo ID không hợp lệ. Build lại, mở app lại rồi gỡ/thêm lại widget.

**Chưa thấy Song lịch trong Edit Widgets:** chạy app bằng ⌘R trước. Kiểm tra target SongLich có phase **Embed App Extensions** chứa SongLichWidget.appex. Nếu macOS vẫn chưa nhận, tìm `SongLich.app` trong nhóm Products → Show in Finder, chép app vào Applications, mở bản app đó và thử thêm widget lại.

**Chưa thấy ngày mới:** bấm Hôm nay để thoát trạng thái tra cứu ngày cố định. WidgetKit do macOS điều phối và app không chạy nền liên tục. Các mốc ngày đã được chuẩn bị trong timeline theo [hướng dẫn Apple](https://developer.apple.com/documentation/widgetkit/keeping-a-widget-up-to-date).

**Widget không phản hồi nhưng xem trước trong app vẫn hoạt động:** thao tác App Intent và sandbox cần bản app/extension được ký đúng. Chạy lại app từ Xcode, kiểm tra Signing Team rồi thêm lại widget. Bản xem trước trong app gọi hành động trực tiếp, còn widget gọi App Intent theo [cơ chế WidgetKit](https://developer.apple.com/documentation/widgetkit/adding-interactivity-to-widgets-and-live-activities).
