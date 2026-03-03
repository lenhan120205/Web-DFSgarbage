# Smart BSFL Bin Management — Hệ thống quản lý thùng BSFL (Da Nang)

Một dự án mẫu bằng Flutter (Web & Desktop/Mobile) cho hệ thống quản lý thùng rác thông minh xử lý BSFL (Black Soldier Fly Larvae). Giao diện thiết kế theo triết lý "The Quiet Tech" — tối giản, tập trung dữ liệu và dễ vận hành.

---

## Mục lục
- Giới thiệu
- Tính năng chính
- Kiến trúc & công nghệ sử dụng
- Cấu trúc thư mục chính
- Thiết kế & thiết kế token
- Thành phần chính (Components)
- Dữ liệu mẫu
- Hướng dẫn cài đặt & chạy (Windows / PowerShell)
- Build & phát hành
- Khắc phục sự cố thường gặp
- Mở rộng & tích hợp
- Góp ý / Đóng góp

---

## Giới thiệu
Dự án này là giao diện quản lý trung tâm cho mạng lưới thùng BSFL tại Thành phố Đà Nẵng. Mục tiêu:
- Giám sát trạng thái thùng (mức đầy, nhiệt độ, CO₂, Metan, độ ẩm)
- Quản lý đội thu gom
- Trạm điều khiển (camera, điều khiển hệ thống thông gió/lọc)
- Thông báo và lịch bảo trì

Giao diện hướng tới: rõ ràng, ít nhiễu, prioritise data precision.

---

## Tính năng chính
- Dashboard tổng quan (KPI cards)
- Smart Map: marker vòng tròn, ripple animation, panel chi tiết
- Fleet List: bảng thùng (desktop) / card list (mobile), progress bar mức đầy
- Control Station: camera placeholder, glassmorphism control, nút chụp hình
- Bin Details: biểu đồ lịch sử (fl_chart), dữ liệu thời gian thực mẫu
- Hệ thống thông báo dạng overlay (Push-like) ở góc màn hình
- Giao diện hoàn toàn tiếng Việt
- **Responsive hoàn toàn**: tự động chuyển đổi layout cho Desktop (≥768px) và Mobile (<768px)
  - Mobile: Sidebar → Drawer (vuốt hoặc nhấn ☰), header thu gọn, tab icons, card list, controls xếp dọc
  - Desktop: Sidebar cố định bên trái, bảng dữ liệu dạng Row, controls ngang

---

## Kiến trúc & công nghệ
- Flutter (Dart)
- UI: Material3 + Google Fonts (Inter)
- Biểu đồ: fl_chart
- Dự kiến tích hợp (không kèm sẵn): google_maps_flutter (để hiển thị bản đồ thực), mqtt_client (kết nối ESP32)
- Quản lý trạng thái hiện tại: setState. Đề xuất: Provider hoặc Bloc để mở rộng.

---

## Cấu trúc thư mục chính (tóm tắt)
- `lib/`
  - `main.dart` — Entrypoint, layout chính, overlay thông báo
  - `theme/app_theme.dart` — Color tokens và ThemeData
  - `data/mock_data.dart` — Dữ liệu mẫu cho UI (Bins, Stats, Chart)
  - `models/bin_data.dart` — Mô hình dữ liệu
  - `screens/dashboard_screen.dart` — Trang dashboard chính
  - `widgets/` — Các component: `smart_map.dart`, `fleet_list.dart`, `control_station.dart`, `bin_details.dart`, `status_overview.dart`, `app_sidebar.dart`, `app_header.dart`
- `pubspec.yaml` — dependencies (fl_chart, google_fonts…)

---

## Thiết kế & design tokens
- Light background: `#F8F9FA`
- Dark background: `#121212`
- Text & strokes: Charcoal `#333333`
- Status colors: Mint Green (normal), Amber (warning), Red-pink (critical)
- Bố cục: grid responsive, glassmorphism cho controls, soft shadows, high-contrast typography

---

## Thành phần chính (chi tiết)
- AppHeader: thanh tìm kiếm, thông báo, cài đặt, avatar
- AppSidebar: chuyển giữa Map / Fleet / Control / Alerts (đã đồng bộ với Dashboard)
- StatusOverview: 4 KPI cards
- SmartMap: bản đồ giả lập (placeholder UI) với marker có ripple animation; chọn marker mở panel chi tiết
- FleetList: bảng quản lý đội, progress bars, trạng thái greyscale nếu thùng "inactive"
- ControlStation: camera placeholder, nút chụp hình (glassmorphism), các control switch, lịch bảo trì
- BinDetails: chart lịch sử 24h (LineChart fl_chart), quick stats, nút tạo báo cáo

---

## Dữ liệu mẫu
Dữ liệu mẫu nằm trong `lib/data/mock_data.dart`. Mỗi `BinData` đã có vị trí tương đối (`posLeft`, `posTop`) để tránh sự không nhất quán khi render.

---

## Hướng dẫn cài đặt & chạy (Windows - PowerShell)
Yêu cầu trước khi chạy:
- Flutter SDK (>= 3.x). Cài đặt theo https://docs.flutter.dev
- (Tùy chọn) Android SDK / Visual Studio để chạy mobile/desktop tương ứng

Bước chạy nhanh:
1. Mở PowerShell và chuyển tới thư mục dự án:

   cd "C:\Users\Admin\Downloads\bsl_flutter"

2. Cài thư viện:

   flutter pub get

3. Chạy ứng dụng (web):

   flutter run -d chrome

   hoặc chạy trên Windows (nếu đã cài toolchain):

   flutter run -d windows

4. Build bản production:

   - Web: `flutter build web`
   - Windows: `flutter build windows`

Ghi chú: trên PowerShell mới, sử dụng `;` để nối lệnh nếu cần chạy nhiều lệnh trong một dòng.

---

## Thiết lập môi trường & tuỳ chỉnh
- Nếu muốn tích hợp Google Maps:
  - Cài `google_maps_flutter` và cấu hình API key cho web/mobile theo tài liệu Google Maps.
  - Thay placeholder trong `smart_map.dart` bằng widget Map.
- Nếu muốn dữ liệu thời gian thực:
  - Tích hợp MQTT (ví dụ `mqtt_client`) để lắng nghe sensor từ ESP32.
  - Đổi state management sang Provider/Bloc và phát hành stream dữ liệu vào UI.

---

## Khắc phục sự cố thường gặp
- Hydration mismatch (dành cho render SSR/web): nguyên nhân phổ biến là dùng `Math.random()` hoặc Date.now()-like trong render gây khác biệt server/client. Ở dự án này, marker vị trí đã sửa bằng `posLeft/posTop` tĩnh để tránh lỗi đó.
- Nếu gặp lỗi package missing: chạy `flutter pub get` rồi `flutter clean` và thử lại.
- Nếu thấy component không cập nhật: kiểm tra nơi dùng `setState` hoặc chuyển sang Provider/Stream để xử lý realtime.

---

## Lộ trình & mở rộng
Các hạng mục nên triển khai tiếp:
- Tích hợp bản đồ thực và style JSON cho Đà Nẵng
- Kết nối MQTT để nhận dữ liệu cảm biến thời gian thực
- Thêm Authentication + role-based access
- Push notification thực (Firebase / hệ thống server)
- Viết test unit & widget

---

## Góp ý / Đóng góp
Mọi thay đổi xin tạo Pull Request. Ghi chú khi commit rõ file liên quan (UI, data, integration).

---

## License
Dự án mẫu — tuỳ theo nhu cầu, thêm file LICENSE nếu cần.
