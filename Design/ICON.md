# Song lịch app icon

Icon kết hợp mặt trời và trăng trong một tờ lịch, theo bảng màu đỏ, vàng, kem và xanh teal của ứng dụng. Không dùng ngày cố định hoặc chữ để giữ hình rõ ở kích thước nhỏ.

Hình gốc được tạo bằng công cụ **imagegen tích hợp**, sau đó xuất PNG 1024 px và các kích thước AppIcon bằng `sips`. Không sử dụng API key hay CLI tạo ảnh.

- `SongLich-Icon.png`: bản PNG 1024 × 1024 có alpha.
- `../Assets.xcassets/AppIcon.appiconset`: bộ macOS 16, 32, 128, 256, 512 pt ở 1x và 2x.
- App target dùng `ASSETCATALOG_COMPILER_APPICON_NAME = AppIcon` ở Debug và Release.
- Bản iPhone dùng `AppIconiOS.appiconset`, cùng hình gốc được xuất trên nền kem thành RGB 1024 × 1024 không có alpha để phù hợp AppIcon iOS.

## Prompt tạo hình

Use case: logo-brand. Asset type: production macOS app icon for Song lịch, a Vietnamese solar and lunar calendar. Generate a single centered icon, 1024 by 1024 square composition, straight-on, isolated with genuine transparent alpha outside the icon. A refined softly rounded-square warm ivory calendar tile occupies about 86 percent of the canvas, with subtle ceramic depth, restrained soft shadow, crisp polished edges and just two small binding tabs on the top. Within the tile, one very simple large calendar emblem splits into two balanced vertical halves: a warm coral-red/ochre sun symbol on the left and a deep petrol-teal crescent moon on the right. The left half feels warm daylight, the right half deep teal night with an ivory crescent. The two halves visibly belong to the same calendar page and meet along a subtle center seam. Use big confident geometric silhouettes, excellent contrast and generous spacing so the sun and moon remain recognizable in a 32 pixel Dock icon. Warm ivory #FAF9F6, muted calendar red #B33D3D, petrol teal #336B7A, restrained golden sun #EAB450. Elegant native macOS icon craft, minimal smooth vector-like geometry with subtle tactile shading; contemporary and calm. No text, no letters, no numbers, no tiny calendar grids, no date, no extra symbols, no mockup, no device, no background scene, no checkerboard, no watermark. Return only the finished app icon asset.

## Prompt tinh chỉnh

Refine this exact Song lịch app icon into a clean production macOS icon asset. Preserve the calendar, two binding tabs, coral red top, ivory left half with gold sun, teal right half with ivory crescent, proportions and overall composition. Correct only the silhouette, transparent margins and finish: perfectly smooth antialiased outer contour, absolutely no floating flecks, no red/white/yellow fringe, no stray pixels or torn edges anywhere outside the icon. Keep all shadow controlled and very subtle, no grain or noise. Center the whole icon with at least 8 percent truly transparent margin on all four sides of a square 1024x1024 canvas. Crisp restrained vector-like finish, less heavy bevel. The crescent and sun must stay bold and readable. No text, no numbers, no background, no checkerboard, no mockup. Genuine transparent alpha outside the icon.
