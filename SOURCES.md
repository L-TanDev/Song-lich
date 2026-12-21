# Nguồn và quy ước tính lịch

## Triển khai

`Astronomy.swift` triển khai độc lập các công thức thiên văn trong Jean Meeus, *Astronomical Algorithms*, ấn bản 2, chương 25 (tọa độ Mặt Trời) và 49 (pha Mặt Trăng). Các hệ số số học là dữ liệu công thức. Bộ tính chuyển thời điểm TT sang UT trước khi xác định ngày chứa sóc ở UTC+7.

- Ước lượng ΔT: [Fred Espenak / Jean Meeus, NASA — Polynomial Expressions for Delta T](https://eclipse.gsfc.nasa.gov/SEcat5/deltatpoly.html).
- Quy tắc đặt tên tháng âm Việt Nam: [Hồ Ngọc Đức — Thuật toán tính âm lịch](https://www.xemamlich.uhm.vn/calrules.html). Tháng 11 chứa ngày đông chí; khi có 13 tháng giữa hai tháng 11, tháng đầu tiên sau tháng 11 không chứa trung khí là tháng nhuận.
- Quy ước giờ: UTC+7 cố định. Lịch trước năm 1968 được tính theo quy tắc hiện đại này, không mô phỏng lịch sử vùng miền.

`VietnameseCalendar` tạo và giữ một bảng tháng bất biến trong bộ nhớ. Đổi âm → dương kiểm tra cờ nhuận và số ngày thực tế của tháng; ngày ngoài khoảng hỗ trợ trả lỗi rõ ràng.

## Mốc đối chiếu độc lập

- [Báo Đà Nẵng — Lịch năm 1900](https://baodanang.vn/am-duong-lich-nam-1900.html): mùng 1 Tết Canh Tý là 31/01/1900.
- [Lịch Tết 1929–2100: Việt Nam và Trung Quốc](https://canchilab.com/lunar-new-year-dates/): 1985, 2007, 2030 và 2053 được dùng để kiểm tra khác biệt giữa lịch Việt Nam và lịch UTC+8.
- [Bảng Tết và tháng nhuận 2024–2035](https://thx.tools/tools/vietnamese-lunar-calendar/): gồm tháng 6 nhuận năm 2025 và tháng 11 nhuận năm 2033.
- [Lịch 2026 có ngày âm](https://cdn.thuvienphapluat.vn/phap-luat/2022-2/NVP/lich-2026.pdf): các mốc tháng 11–12/2026 và ngày trong thiết kế.
- [Lịch tháng 1/2027](https://thienluan.vn/lich-am/2027/thang-1): 07/01/2027 = 30/11 và 08/01/2027 = 01/12 âm.
- [Lịch tháng 7/2025](https://amlichvn.net/lich-van-nien/2025/7/): 25/07/2025 là mùng 1 tháng 6 nhuận.

Các nguồn trên được dùng làm dữ liệu đối chiếu, không phải thư viện được liên kết. Thử nghiệm đổi qua lại trên toàn khoảng hỗ trợ kiểm tra tính nhất quán; việc đó không thay thế đối chiếu thiên văn độc lập cho mọi ngày của 200 năm.

## API Apple

- [Tương tác bằng App Intents](https://developer.apple.com/documentation/widgetkit/adding-interactivity-to-widgets-and-live-activities)
- [Timeline và cập nhật widget](https://developer.apple.com/documentation/widgetkit/keeping-a-widget-up-to-date)
- [App Groups Entitlement](https://developer.apple.com/documentation/bundleresources/entitlements/com.apple.security.application-groups)
- [Truy cập App Group trên macOS](https://developer.apple.com/documentation/xcode/accessing-app-group-containers)
