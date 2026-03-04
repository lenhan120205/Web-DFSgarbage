# Smart BSFL Bin Management — Hệ thống quản lý thùng BSFL (Đà Nẵng)

Một dự án mẫu bằng Flutter (Web & Desktop/Mobile) cho hệ thống quản lý thùng rác thông minh xử lý BSFL (Black Soldier Fly Larvae). Giao diện thiết kế theo triết lý **"The Quiet Tech"** — tối giản, tập trung dữ liệu và dễ vận hành.

---

## Mục lục

1. [Giới thiệu](#giới-thiệu)
2. [Tính năng chính](#tính-năng-chính)
3. [Kiến trúc & công nghệ](#kiến-trúc--công-nghệ)
4. [Cấu trúc thư mục chi tiết](#cấu-trúc-thư-mục-chi-tiết)
5. [Giải thích chi tiết từng file](#giải-thích-chi-tiết-từng-file)
   - [main.dart — Điểm khởi chạy & Layout chính](#1-libmaindart--điểm-khởi-chạy--layout-chính)
   - [theme/app_theme.dart — Hệ thống giao diện](#2-libthemeapp_themedart--hệ-thống-giao-diện)
   - [models/bin_data.dart — Mô hình dữ liệu](#3-libmodelsbin_datadart--mô-hình-dữ-liệu)
   - [data/mock_data.dart — Dữ liệu mẫu](#4-libdatamock_datadart--dữ-liệu-mẫu)
   - [screens/dashboard_screen.dart — Trang Dashboard](#5-libscreensdashboard_screendart--trang-dashboard-chính)
   - [widgets/app_sidebar.dart — Thanh điều hướng](#6-libwidgetsapp_sidebardart--thanh-điều-hướng-bên-trái)
   - [widgets/app_header.dart — Thanh tiêu đề](#7-libwidgetsapp_headerdart--thanh-tiêu-đề-trên-cùng)
   - [widgets/status_overview.dart — Thẻ KPI](#8-libwidgetsstatus_overviewdart--thẻ-kpi-tổng-quan)
   - [widgets/smart_map.dart — Bản đồ thông minh](#9-libwidgetssmart_mapdart--bản-đồ-thông-minh)
   - [widgets/fleet_list.dart — Danh sách đội](#10-libwidgetsfleet_listdart--danh-sách-đội-thùng)
   - [widgets/control_station.dart — Trạm điều khiển](#11-libwidgetscontrol_stationdart--trạm-điều-khiển)
   - [widgets/bin_details.dart — Chi tiết thùng](#12-libwidgetsbin_detailsdart--chi-tiết-thùng--biểu-đồ)
6. [Luồng dữ liệu & tương tác](#luồng-dữ-liệu--tương-tác)
7. [Thiết kế & Design Tokens](#thiết-kế--design-tokens)
8. [Hướng dẫn cài đặt & chạy](#hướng-dẫn-cài-đặt--chạy-windows---powershell)
9. [Thiết lập môi trường & tùy chỉnh](#thiết-lập-môi-trường--tuỳ-chỉnh)
10. [Khắc phục sự cố](#khắc-phục-sự-cố-thường-gặp)
11. [Lộ trình & mở rộng](#lộ-trình--mở-rộng)
12. [Góp ý / Đóng góp](#góp-ý--đóng-góp)

---

## Giới thiệu

Dự án này là **giao diện quản lý trung tâm** cho mạng lưới thùng BSFL tại **Thành phố Đà Nẵng**. Mục tiêu:

- **Giám sát trạng thái thùng** — mức đầy, nhiệt độ, CO₂, Metan, độ ẩm
- **Quản lý đội thu gom** — bảng danh sách, trạng thái, xuất báo cáo
- **Trạm điều khiển** — camera, điều khiển hệ thống thông gió/lọc, lịch bảo trì
- **Thông báo** — push notification overlay dạng real-time

Giao diện hướng tới: **rõ ràng, ít nhiễu, ưu tiên độ chính xác dữ liệu**.

---

## Tính năng chính

| Tính năng | Mô tả |
|---|---|
| Dashboard tổng quan | 4 thẻ KPI (hoạt động, cảnh báo, nguy hiểm, sức khỏe hệ thống) |
| Smart Map | Bản đồ giả lập với marker vòng tròn có ripple animation, panel chi tiết khi chọn |
| Fleet List | Bảng 7 cột (desktop) / card list (mobile), progress bar mức đầy, greyscale cho "inactive" |
| Control Station | Camera placeholder, nút chụp hình glassmorphism, control switch BẬT/TẮT, lịch bảo trì |
| Bin Details | Biểu đồ lịch sử 24h (fl_chart LineChart), dữ liệu thời gian thực, nút tạo báo cáo |
| Notification Overlay | Thông báo dạng push-like ở góc màn hình, phân loại critical/warning |
| Giao diện tiếng Việt | Toàn bộ nhãn, thông báo, trạng thái đều bằng tiếng Việt |
| **Responsive hoàn toàn** | Tự động chuyển layout Desktop (≥768px) ↔ Mobile (<768px) |

**Chi tiết responsive:**
- **Mobile**: Sidebar → Drawer (vuốt hoặc nhấn ☰), header thu gọn + logo nhỏ, tab icon, card list, controls xếp dọc
- **Desktop**: Sidebar cố định bên trái 260px, bảng dữ liệu dạng Row, controls ngang, notification overlay bên phải

---

## Kiến trúc & công nghệ

| Thành phần | Công nghệ |
|---|---|
| Framework | Flutter 3.x (Dart ≥ 3.7) |
| UI System | Material Design 3 |
| Typography | Google Fonts — Inter |
| Biểu đồ | `fl_chart` 0.70.2 |
| State Management | `setState` (đề xuất nâng cấp: Provider / Bloc) |
| Dự kiến tích hợp | `google_maps_flutter`, `mqtt_client` (ESP32) |

---

## Cấu trúc thư mục chi tiết

```
bsl_flutter/
├── lib/                              # ★ Toàn bộ source code Dart
│   ├── main.dart                     # Điểm khởi chạy, layout chính, notification overlay
│   ├── theme/
│   │   └── app_theme.dart            # Color tokens, Light/Dark ThemeData
│   ├── models/
│   │   └── bin_data.dart             # Data classes: BinData, StatItem, ChartPoint
│   ├── data/
│   │   └── mock_data.dart            # Dữ liệu mẫu tĩnh (7 thùng, 4 stats, 7 chart points)
│   ├── screens/
│   │   └── dashboard_screen.dart     # Trang dashboard: status overview + active view + bin details
│   └── widgets/                      # ★ Các widget UI tái sử dụng
│       ├── app_sidebar.dart          # Sidebar điều hướng (4 mục + Cấu Hình)
│       ├── app_header.dart           # Header: search, notification, settings, avatar
│       ├── status_overview.dart      # 4 KPI cards (GridView responsive)
│       ├── smart_map.dart            # Bản đồ placeholder + marker ripple + panel chi tiết
│       ├── fleet_list.dart           # Bảng desktop / card list mobile
│       ├── control_station.dart      # Camera, env cards, control switches, lịch bảo trì
│       └── bin_details.dart          # Alert banner, quick stats, LineChart 24h, action buttons
├── pubspec.yaml                      # Dependencies & project metadata
├── analysis_options.yaml             # Lint rules
├── android/                          # Platform: Android
├── ios/                              # Platform: iOS
├── web/                              # Platform: Web (index.html, manifest, icons)
├── windows/                          # Platform: Windows desktop
├── linux/                            # Platform: Linux desktop
├── macos/                            # Platform: macOS desktop
├── test/
│   └── widget_test.dart              # Widget test mẫu
└── build/                            # Thư mục build output (tự sinh)
```

---

## Giải thích chi tiết từng file

### 1. `lib/main.dart` — Điểm khởi chạy & Layout chính

**Dòng code**: ~248 dòng | **Vai trò**: Entry point của toàn bộ ứng dụng

#### Các class trong file:

| Class | Loại | Vai trò |
|---|---|---|
| `BSLApp` | `StatelessWidget` | Root widget, cấu hình `MaterialApp` với theme Light/Dark |
| `HomeScreen` | `StatefulWidget` | Layout khung chính: Sidebar + Header + Content |
| `_NotificationOverlay` | `StatefulWidget` (private) | Overlay thông báo push dạng floating |
| `_NotificationItem` | Data class (private) | Model cho một thông báo (id, title, message, type) |

#### Luồng hoạt động:

```
main() → runApp(BSLApp)
  └── MaterialApp(home: HomeScreen)
        └── Scaffold
              ├── drawer: AppSidebar (chỉ trên Mobile < 768px)
              └── body: Stack
                    ├── Row
                    │   ├── AppSidebar (chỉ trên Desktop ≥ 768px)
                    │   └── Expanded(Column)
                    │         ├── AppHeader (truyền onMenuTap cho mobile)
                    │         └── DashboardScreen (truyền activeViewIndex)
                    └── _NotificationOverlay (floating, góc phải)
```

#### Chi tiết logic:

- **`_sidebarIndex`** (`int`): Biến trạng thái lưu mục sidebar đang chọn (0=Map, 1=Fleet, 2=Control, 3=Alerts). Khi thay đổi, `setState` rebuild để `DashboardScreen` hiển thị view tương ứng.
- **`_scaffoldKey`** (`GlobalKey<ScaffoldState>`): Key để mở Drawer trên mobile qua `_scaffoldKey.currentState?.openDrawer()`.
- **Responsive logic**: `MediaQuery.of(context).size.width < 768` → `isMobile`. Khi mobile: sidebar ẩn vào Drawer, header hiện nút hamburger ☰. Khi desktop: sidebar cố định bên trái.
- **`_NotificationOverlay`**: Hiện 2 thông báo mẫu (critical + warning) ở góc phải. Mỗi thông báo có nút "Xử Lý Ngay" và nút đóng (×). Khi đóng, `_dismiss(id)` xóa khỏi danh sách → `setState` rebuild → notification biến mất. Trên mobile, notification chiếm gần hết chiều ngang; trên desktop, cố định 360px.

---

### 2. `lib/theme/app_theme.dart` — Hệ thống giao diện

**Dòng code**: 102 dòng | **Vai trò**: Quản lý tập trung toàn bộ màu sắc, font chữ, style

#### Các class:

| Class | Vai trò |
|---|---|
| `AppColors` | Hằng số màu trạng thái: `statusNormal` (xanh mint `#10B981`), `statusWarning` (vàng amber `#F59E0B`), `statusCritical` (đỏ `#EF4444`) |
| `AppTheme` | Cung cấp `lightTheme` và `darkTheme` dạng static getter |

#### Light Theme (`AppTheme.lightTheme`):

| Token | Giá trị | Ý nghĩa |
|---|---|---|
| `scaffoldBackgroundColor` | `#F8F9FA` | Nền chính toàn app — xám rất nhạt |
| `colorScheme.primary` | `#1A1A1A` | Màu chủ đạo — đen sâu (dùng cho button, sidebar active) |
| `colorScheme.surface` | `#FFFFFF` | Nền card, panel |
| `colorScheme.onSurface` | `#333333` | Màu chữ trên card — charcoal |
| `colorScheme.outline` | `#E0E0E0` | Viền border |
| `colorScheme.surfaceContainerHighest` | `#F0F0F0` | Nền search bar, header cell bảng |
| `textTheme` | Google Fonts Inter | Font Inter cho toàn bộ text |
| `cardTheme` | Radius 10, elevation 0, border `#E0E0E0` | Card phẳng, viền mỏng |

#### Dark Theme (`AppTheme.darkTheme`):

Tương tự nhưng đảo ngược: nền `#121212`, surface `#1E1E1E`, chữ `#E8E8E8`. Đã được cấu hình sẵn nhưng app hiện mặc định dùng `ThemeMode.light`.

#### Cách sử dụng trong code:

Các widget truy cập theme qua `Theme.of(context).colorScheme` (viết tắt `cs`), ví dụ:
```dart
final cs = Theme.of(context).colorScheme;
// cs.primary, cs.surface, cs.onSurface, cs.outline, ...
```
Màu trạng thái truy cập trực tiếp: `AppColors.statusNormal`, `AppColors.statusWarning`, `AppColors.statusCritical`.

---

### 3. `lib/models/bin_data.dart` — Mô hình dữ liệu

**Dòng code**: 62 dòng | **Vai trò**: Định nghĩa cấu trúc dữ liệu cho toàn bộ app

#### Các class:

**`BinData`** — Đại diện cho một thùng BSFL:

| Trường | Kiểu | Ý nghĩa |
|---|---|---|
| `id` | `String` | Mã thùng duy nhất, ví dụ `'BIN-001'` |
| `name` | `String` | Tên đầy đủ, ví dụ `'Khu Vực A - Đường Chính'` |
| `location` | `String` | Vị trí ngắn gọn, ví dụ `'Đường Chính'` |
| `zone` | `String` | Khu vực, ví dụ `'Khu A'` |
| `lat`, `lng` | `double` | Tọa độ GPS (dự phòng cho Google Maps thực) |
| `status` | `String` | Trạng thái: `'normal'`, `'warning'`, `'critical'`, `'inactive'` |
| `fill` | `int` | Phần trăm mức đầy (0–100) |
| `temp` | `double` | Nhiệt độ (°C) |
| `co2` | `int` | Nồng độ CO₂ (ppm) |
| `metan` | `double` | Nồng độ khí Metan (ppm) |
| `humidity` | `double` | Độ ẩm (%) |
| `lastUpdate` | `String` | Thời gian cập nhật cuối, ví dụ `'2 phút trước'` |
| `posLeft`, `posTop` | `double` | Vị trí tương đối trên bản đồ placeholder (0.0–1.0), tránh dùng random |

**`StatItem`** — Một thẻ KPI trên dashboard:

| Trường | Kiểu | Ý nghĩa |
|---|---|---|
| `label` | `String` | Nhãn, ví dụ `'Thùng Hoạt Động'` |
| `value` | `String` | Giá trị hiển thị, ví dụ `'156'` |
| `subtext` | `String` | Mô tả phụ, ví dụ `'Hoạt động bình thường'` |
| `color` | `String` | Mã màu trạng thái: `'normal'`, `'warning'`, `'critical'` |

**`ChartPoint`** — Một điểm dữ liệu trên biểu đồ:

| Trường | Kiểu | Ý nghĩa |
|---|---|---|
| `time` | `String` | Mốc thời gian, ví dụ `'08:00'` |
| `temp` | `double` | Nhiệt độ tại mốc đó |
| `co2` | `int` | CO₂ tại mốc đó |

> **Lưu ý**: Tất cả class đều dùng `const` constructor, nghĩa là bất biến (immutable) — phù hợp cho dữ liệu tĩnh. Khi tích hợp API thực, có thể thêm `factory fromJson()` và bỏ `const`.

---

### 4. `lib/data/mock_data.dart` — Dữ liệu mẫu

**Dòng code**: 156 dòng | **Vai trò**: Cung cấp dữ liệu giả lập cho toàn bộ UI

#### Class `MockData`:

| Dữ liệu | Kiểu | Số lượng | Mô tả |
|---|---|---|---|
| `bins` | `List<BinData>` | 7 thùng | BIN-001 → BIN-007, đủ 4 trạng thái (normal, warning, critical, inactive) |
| `stats` | `List<StatItem>` | 4 mục | Thùng hoạt động (156), Cảnh báo (8), Nguy hiểm (2), Sức khỏe (98.5%) |
| `chartData` | `List<ChartPoint>` | 7 điểm | Dữ liệu 24h: 00:00 → 24:00, nhiệt độ 26–31°C, CO₂ 180–380 ppm |

#### Chi tiết 7 thùng mẫu:

| ID | Khu vực | Trạng thái | Mức đầy | Nhiệt độ | Đặc điểm |
|---|---|---|---|---|---|
| BIN-001 | Khu A — Đường Chính | `normal` | 45% | 28.5°C | Hoạt động bình thường |
| BIN-002 | Khu B — Chợ Trung Tâm | `warning` | 78% | 31.2°C | Mức đầy cao, cần thu gom |
| BIN-003 | Khu C — Cảng | `normal` | 32% | 26.8°C | Hoạt động bình thường |
| BIN-004 | Khu D — Công Nghiệp | `critical` | 95% | 34.1°C | **Metan 2.1 ppm — nguy hiểm!** |
| BIN-005 | Khu E — Bãi Biển | `normal` | 61% | 29.3°C | Hoạt động bình thường |
| BIN-006 | Khu F — Quận Kinh Doanh | `warning` | 88% | 32.1°C | Mức đầy cao |
| BIN-007 | Khu G — Bảo Tàng | `inactive` | 12% | 0°C | **Ngừng hoạt động** — hiển thị greyscale |

> **Tại sao dùng `posLeft`/`posTop`?** Ban đầu marker dùng `Math.random()` gây lỗi hydration mismatch trên web. Đã sửa bằng vị trí tĩnh (0.0–1.0) đảm bảo render nhất quán.

---

### 5. `lib/screens/dashboard_screen.dart` — Trang Dashboard chính

**Dòng code**: 203 dòng | **Vai trò**: Trang nội dung chính, chứa status overview + active view + bin details

#### Cấu trúc widget:

```
DashboardScreen (StatefulWidget)
└── Stack
    ├── SingleChildScrollView
    │   └── Column
    │       ├── StatusOverview (4 KPI cards)
    │       └── LayoutBuilder (responsive)
    │           ├── isWide (>900px): Row [ActiveView (flex:8) | BinDetails (flex:4)]
    │           └── !isWide: Column [ActiveView, BinDetails]
    └── Positioned (bottom)
        └── Tab Bar (floating) — 3 tab chuyển view
```

#### Props nhận từ parent (`HomeScreen`):

| Prop | Kiểu | Ý nghĩa |
|---|---|---|
| `activeViewIndex` | `int` | View đang hiển thị (0=Map, 1=Fleet, 2=Control) |
| `onViewChanged` | `ValueChanged<int>` | Callback khi user chọn tab khác |

#### Active View switching:

| Index | Widget | Tên tab (Desktop) | Tab icon (Mobile) |
|---|---|---|---|
| 0 | `SmartMap` | "Xem Bản Đồ" | 🗺️ Bản Đồ |
| 1 | `FleetList` | "Danh Sách Đội" | 📋 Danh Sách |
| 2 | `ControlStation` | "Trạm Điều Khiển" | 📊 Điều Khiển |

#### Responsive:
- **Tab bar**: Desktop hiện text đầy đủ (`_tabButton`), Mobile hiện icon + text ngắn (`_tabButtonIcon`)
- **Layout chính**: Nếu width > 900px → hiển thị `ActiveView` và `BinDetails` cạnh nhau (8:4). Nếu hẹp → xếp dọc.
- **Padding**: Mobile 12px, Desktop 24px

---

### 6. `lib/widgets/app_sidebar.dart` — Thanh điều hướng bên trái

**Dòng code**: 184 dòng | **Vai trò**: Navigation sidebar cho chuyển đổi giữa các chức năng

#### Cấu trúc:

```
AppSidebar (StatefulWidget)
└── Container (width 260px trên desktop, tự co trong Drawer)
    ├── Logo section (icon ⚡ + "Smart BSFL" + "Thành Phố Đà Nẵng")
    ├── Navigation items (4 mục)
    │   ├── 🗺️ Bản Đồ Thông Minh (index 0)
    │   ├── 📋 Danh Sách Đội (index 1)
    │   ├── 📊 Trạm Điều Khiển (index 2)
    │   └── ⚠️ Cảnh Báo (index 3)
    └── Settings section (⚙️ Cấu Hình)
```

#### Props:

| Prop | Kiểu | Ý nghĩa |
|---|---|---|
| `selectedIndex` | `int` | Mục đang được chọn (highlight) |
| `onItemSelected` | `ValueChanged<int>` | Callback khi user nhấn mục khác |

#### Đặc điểm:
- **Tự nhận biết Drawer**: Dùng `context.findAncestorWidgetOfExactType<Drawer>()` để kiểm tra. Nếu nằm trong Drawer → width = null (tự co). Nếu không → width = 260px cố định.
- **Highlight**: Mục đang chọn có nền `surfaceContainerHighest` và icon màu `primary`.
- **Mục "Cảnh Báo" (index 3)**: Khi chọn, sidebar highlight nhưng view vẫn ở dashboard (chưa có trang riêng — dự phòng mở rộng).

---

### 7. `lib/widgets/app_header.dart` — Thanh tiêu đề trên cùng

**Dòng code**: 153 dòng | **Vai trò**: Header cố định trên cùng, chứa search, notifications, avatar

#### Cấu trúc:

```
AppHeader (StatelessWidget)
└── Container (border-bottom)
    └── Row
        ├── [Mobile] Hamburger button ☰ (gọi onMenuTap → mở Drawer)
        ├── [Mobile] Logo nhỏ ⚡ (32x32, vì sidebar đã ẩn)
        ├── Search bar (TextField trong Container bo tròn)
        ├── 🔔 Notification button
        ├── [Desktop] ⚙️ Settings button
        └── Avatar "AD" (gradient background)
```

#### Props:

| Prop | Kiểu | Ý nghĩa |
|---|---|---|
| `onMenuTap` | `VoidCallback?` | Nếu != null → hiện nút hamburger (mobile). Nếu null → ẩn (desktop). |

#### Responsive:
- **Mobile**: Hiện hamburger ☰ + logo nhỏ, search bar placeholder rút gọn "Tìm kiếm...", ẩn nút Settings, avatar 34px
- **Desktop**: Không có hamburger (sidebar luôn hiện), search bar "Tìm kiếm thùng, địa điểm...", hiện Settings, avatar 40px

#### Widget phụ:
- `_HeaderIconButton`: Widget private tái sử dụng cho các nút icon (hamburger, notification, settings) — InkWell + Container với border radius 10.

---

### 8. `lib/widgets/status_overview.dart` — Thẻ KPI tổng quan

**Dòng code**: 123 dòng | **Vai trò**: Hiển thị 4 thẻ KPI ở đầu dashboard

#### Cấu trúc:

```
StatusOverview (StatelessWidget)
└── LayoutBuilder
    └── GridView.builder
        ├── Card "Thùng Hoạt Động" — 156 ✅
        ├── Card "Cảnh Báo" — 8 ⚠️
        ├── Card "Tình Trạng Nguy Hiểm" — 2 🔴
        └── Card "Sức Khỏe Hệ Thống" — 98.5% ⚡
```

#### Responsive grid:

| Chiều rộng | Số cột | Tỷ lệ card |
|---|---|---|
| > 900px | 4 cột | childAspectRatio 2.2 |
| > 600px | 2 cột | childAspectRatio 2.2 |
| ≤ 600px | 1 cột | childAspectRatio 2.2 |

#### Mỗi card hiển thị:
- Nhãn viết hoa (letterSpacing 0.5, font 11)
- Giá trị lớn (font 26, bold)
- Icon trạng thái (✅ normal, ⚠️ warning, 🔴 critical, ⚡ sức khỏe)
- Mô tả phụ (font 12, mờ)

#### Dữ liệu: Lấy từ `MockData.stats` — 4 `StatItem`.

---

### 9. `lib/widgets/smart_map.dart` — Bản đồ thông minh

**Dòng code**: 440 dòng | **Vai trò**: Widget bản đồ placeholder với marker tương tác

#### Cấu trúc:

```
SmartMap (StatefulWidget) — sử dụng TickerProviderStateMixin cho animation
└── Container (border, rounded)
    └── Column
        ├── AspectRatio (16:9) — Vùng bản đồ
        │   └── Stack
        │       ├── Placeholder (icon bản đồ + text "Thành Phố Đà Nẵng")
        │       └── ...7 Bin Markers (Positioned theo posLeft/posTop)
        │           └── GestureDetector → SizedBox(48x48)
        │               ├── Ripple animation (vòng tròn mở rộng, fade out)
        │               ├── Outer circle (màu theo status)
        │               └── Selected indicator (viền primary)
        └── AnimatedSize — Panel chi tiết thùng đã chọn
            └── _buildBinDetails(bin)
                ├── Header: ID + badge trạng thái + nút đóng
                ├── Tên thùng
                ├── Fill level (progress bar)
                ├── GridView 2x2: Nhiệt Độ, CO₂, Khí Metan, Trạng Thái
                └── Nút "Xem Chi Tiết"
```

#### Trạng thái:
- **`selectedBinId`** (`String?`): ID thùng đang chọn trên bản đồ. Khi null → panel chi tiết ẩn.
- **`_rippleController`** / **`_rippleAnimation`**: `AnimationController` lặp vô hạn (2 giây/vòng), tạo hiệu ứng sóng lan tỏa quanh marker.

#### Marker logic:
- Mỗi marker được đặt tại `Positioned(left: bin.posLeft * mapWidth - 24, top: bin.posTop * mapHeight - 24)`.
- Marker bao gồm 3 lớp: ripple animation (chỉ cho bin hoạt động), vòng tròn ngoài (màu theo status), và viền selected.
- Bin "inactive" bị desaturate qua `ColorFilter.mode(Colors.grey, BlendMode.saturation)`.
- Nhấn marker → `setState(() => selectedBinId = bin.id)` → panel chi tiết hiện ra với `AnimatedSize`.

#### Widget phụ:
- **`_DataTile`**: Ô dữ liệu nhỏ trong grid (icon tùy chọn + label + value).

---

### 10. `lib/widgets/fleet_list.dart` — Danh sách đội thùng

**Dòng code**: 514 dòng | **Vai trò**: Bảng quản lý danh sách tất cả thùng

#### Cấu trúc:

```
FleetList (StatelessWidget)
└── Column
    ├── Title section
    │   ├── [Mobile] Column: Tiêu đề + mô tả + nút "Xuất Báo Cáo" full-width
    │   └── [Desktop] Row: Tiêu đề bên trái, nút "Xuất Báo Cáo" bên phải
    └── Data section
        ├── [Mobile] _buildMobileCardList → Column of Cards
        └── [Desktop] _buildDesktopTable → Container with header + rows
```

#### Desktop — Bảng 7 cột:

| Cột | Flex | Nội dung |
|---|---|---|
| ID THÙNG | 2 | Icon trạng thái + mã (monospace) |
| ĐỊA ĐIỂM | 2 | Tên vị trí |
| KHU VỰC | 1 | Badge khu vực (nền xám) |
| MỨC ĐẦY | 2 | Số % + `LinearProgressIndicator` màu theo status |
| NHIỆT ĐỘ | 1 | Giá trị °C |
| CẬP NHẬT | 2 | Thời gian cập nhật cuối |
| HÀNH ĐỘNG | 1 | Nút "Xem" (icon + text) |

#### Mobile — Card List:
Mỗi card hiển thị:
- Row trên: Icon status + ID | Badge trạng thái
- Location
- Fill level: label "Mức đầy" + % + progress bar
- Row dưới: 🌡️ Nhiệt độ | Thời gian cập nhật

#### Xử lý "inactive":
- `ColorFilter.mode(Colors.grey, BlendMode.saturation)` → toàn bộ card/row chuyển greyscale
- `Opacity(opacity: 0.5)` → mờ đi 50%

---

### 11. `lib/widgets/control_station.dart` — Trạm điều khiển

**Dòng code**: 541 dòng | **Vai trò**: Giao diện điều khiển và giám sát chi tiết một thùng

#### Cấu trúc:

```
ControlStation (StatefulWidget)
└── Column
    ├── Title ("Trạm Điều Khiển" + mô tả)
    ├── Card: Dropdown chọn thùng (BIN-001 → BIN-004)
    ├── Card: Camera placeholder
    │   ├── Placeholder (icon camera + tên thùng)
    │   ├── Nút "Chụp Hình" (Glassmorphism — BackdropFilter blur)
    │   └── Badge "TRỰC TIẾP" (góc trái trên, đỏ)
    ├── Env Data Grid (LayoutBuilder responsive)
    │   ├── 🌡️ Nhiệt Độ    │ 💧 Độ Ẩm
    │   └── ☁️ CO₂          │ 🧪 Khí Metan
    ├── Control Switches (LayoutBuilder responsive)
    │   ├── 🌬️ Hệ Thống Thông Gió (BẬT/TẮT)
    │   └── 🗑️ Bộ Lọc Rác (BẬT/TẮT)
    └── Card: Lịch Bảo Trì
        ├── Bảo Trì Lần Cuối: 2024-02-15
        └── Lịch Tiếp Theo: 2024-03-15 (màu warning)
```

#### Trạng thái:

| Biến | Kiểu | Ý nghĩa |
|---|---|---|
| `ventilation` | `bool` | Trạng thái hệ thống thông gió (mặc định: BẬT) |
| `wasteFilter` | `bool` | Trạng thái bộ lọc rác (mặc định: BẬT) |
| `selectedBin` | `String` | ID thùng đang chọn (mặc định: `'BIN-002'`) |
| `binData` | `Map<String, Map>` | Dữ liệu 4 thùng (temp, humidity, co2, metan, lịch bảo trì) |

#### Hiệu ứng Glassmorphism:
- Nút "Chụp Hình" và Control Switches sử dụng `ClipRRect` + `BackdropFilter(ImageFilter.blur)` + nền bán trong suốt → tạo hiệu ứng kính mờ (glassmorphism).
- Control switch khi BẬT: nền `primary` (đen sâu), chữ trắng. Khi TẮT: nền `surfaceContainerHighest` (xám nhạt), chữ đen.

#### Responsive:
- **Env cards**: width < 500px → grid 2 cột, ≥ 500px → grid 4 cột (dùng `Wrap` + tính `cardWidth`)
- **Control switches**: width < 500px → xếp dọc (`Column`), ≥ 500px → xếp ngang (`Row`)

#### Widget phụ:
- `_buildCard`: Container tái sử dụng với border, rounded corners
- `_envCard`: Thẻ dữ liệu môi trường (icon + label + value + subtext)
- `_glassControlSwitch`: Control switch glassmorphism (icon + title + subtitle + button BẬT/TẮT)
- `_maintenanceRow`: Dòng hiển thị label + value cho lịch bảo trì

---

### 12. `lib/widgets/bin_details.dart` — Chi tiết thùng & Biểu đồ

**Dòng code**: 288 dòng | **Vai trò**: Panel sidebar phải hiển thị chi tiết cảnh báo, dữ liệu thời gian thực, và biểu đồ lịch sử

#### Cấu trúc:

```
BinDetails (StatelessWidget)
└── Column
    ├── Alert Banner (nền vàng nhạt)
    │   └── ⚠️ "Mức Đầy Cao" — "BIN-002 đã đạt 78%..."
    ├── Card: Dữ Liệu Thời Gian Thực
    │   ├── 🌡️ Nhiệt Độ: 31.2°C
    │   ├── 🌬️ Mức CO₂: 412 ppm
    │   └── 📈 Mức Metan: 0.8 ppm
    ├── Card: Biểu đồ Lịch Sử 24 Giờ
    │   └── LineChart (fl_chart)
    │       ├── Trục X: 7 mốc thời gian (00:00 → 24:00)
    │       ├── Trục Y: Nhiệt độ 24°C → 34°C
    │       ├── Đường cong: isCurved, barWidth 2
    │       ├── Area gradient: fade từ trên xuống
    │       └── Touch tooltip: hiện giá trị °C khi chạm
    ├── Nút "Lên Lịch Thu Gom" (ElevatedButton, primary)
    └── Nút "Tạo Báo Cáo" (OutlinedButton)
```

#### Dữ liệu: Lấy từ `MockData.chartData` (7 `ChartPoint`).

#### Biểu đồ fl_chart:
- **LineChart** với grid ngang dạng dashed (5,5), ẩn grid dọc
- **Tooltip**: Khi chạm vào đường, hiện tooltip với giá trị nhiệt độ, nền surface, viền outline
- **Area fill**: Gradient từ `onSurface` opacity 0.1 (trên) → 0.0 (dưới) — tạo hiệu ứng shadow nhẹ

#### Widget phụ:
- `_statRow`: Row hiển thị icon + label bên trái, value bên phải (dùng cho quick stats)

---

## Luồng dữ liệu & tương tác

### Sơ đồ tổng quan:

```
┌──────────────────────────────────────────────────────────┐
│                        main.dart                          │
│  BSLApp → HomeScreen                                      │
│  ┌─────────────┐  ┌──────────────────────────────────┐   │
│  │  AppSidebar  │  │          Main Area               │   │
│  │  (selectedIdx)│  │  ┌──────────────────────────┐   │   │
│  │  ─────────── │  │  │       AppHeader           │   │   │
│  │  onItemSelect├──┤  └──────────────────────────┘   │   │
│  │  ed(index)   │  │  ┌──────────────────────────┐   │   │
│  │              │  │  │    DashboardScreen        │   │   │
│  └─────────────┘  │  │  ┌────────┐ ┌──────────┐  │   │   │
│                    │  │  │ Active │ │ BinDetail │  │   │   │
│                    │  │  │ View   │ │   s       │  │   │   │
│                    │  │  │SmartMap│ │  (chart)  │  │   │   │
│                    │  │  │/Fleet/ │ │           │  │   │   │
│                    │  │  │Control │ │           │  │   │   │
│                    │  │  └────────┘ └──────────┘  │   │   │
│                    │  │  ┌────────────────────┐    │   │   │
│                    │  │  │ Tab Bar (floating) │    │   │   │
│                    │  │  └────────────────────┘    │   │   │
│                    │  └──────────────────────────┘   │   │
│                    └──────────────────────────────────┘   │
│  ┌─────────────────────────────┐                          │
│  │   Notification Overlay      │  (floating, góc phải)    │
│  └─────────────────────────────┘                          │
└──────────────────────────────────────────────────────────┘
```

### Luồng tương tác chính:

```
User nhấn sidebar item (index)
  → AppSidebar.onItemSelected(index)
    → HomeScreen.setState(() => _sidebarIndex = index)
      → DashboardScreen nhận activeViewIndex mới
        → _buildActiveView() trả về SmartMap / FleetList / ControlStation

User nhấn tab bar trong DashboardScreen
  → onViewChanged(index)
    → HomeScreen.setState(() => _sidebarIndex = index)
      → Cả sidebar và dashboard đồng bộ cùng index

User nhấn marker trên SmartMap
  → SmartMap.setState(() => selectedBinId = bin.id)
    → AnimatedSize hiện panel chi tiết thùng

User chọn thùng trong ControlStation dropdown
  → ControlStation.setState(() => selectedBin = id)
    → Các env cards + camera + lịch bảo trì cập nhật theo thùng mới

User nhấn control switch (thông gió/bộ lọc)
  → setState(() => ventilation = !ventilation)
    → Button đổi giao diện BẬT ↔ TẮT (glassmorphism animation)

User đóng notification
  → _NotificationOverlayState._dismiss(id)
    → Xóa khỏi list → setState → notification biến mất
```

### Luồng dữ liệu:

```
MockData (static const)
  ├── MockData.bins ──→ SmartMap (markers + panel)
  │                 ──→ FleetList (bảng/card list)
  ├── MockData.stats ──→ StatusOverview (4 KPI cards)
  └── MockData.chartData ──→ BinDetails (LineChart)

ControlStation.binData (local Map)
  └──→ Env cards, Camera label, Maintenance schedule

_NotificationOverlay._notifications (local List)
  └──→ Notification cards (có thể dismiss)
```

> **Ghi chú**: Hiện tại tất cả dữ liệu đều tĩnh (`const`/local). Khi tích hợp thực tế, thay bằng **Stream** (MQTT) hoặc **Future** (REST API) + state management (Provider/Bloc/Riverpod).

---

## Thiết kế & Design Tokens

### Bảng màu:

| Token | Light | Dark | Ý nghĩa |
|---|---|---|---|
| Scaffold BG | `#F8F9FA` | `#121212` | Nền toàn app |
| Surface | `#FFFFFF` | `#1E1E1E` | Nền card, panel |
| Primary | `#1A1A1A` | `#E8E8E8` | Button, sidebar active |
| On Surface | `#333333` | `#E8E8E8` | Text chính |
| Outline | `#E0E0E0` | `#383838` | Viền border |
| Status Normal | `#10B981` | `#10B981` | Xanh mint — hoạt động tốt |
| Status Warning | `#F59E0B` | `#F59E0B` | Vàng amber — cảnh báo |
| Status Critical | `#EF4444` | `#EF4444` | Đỏ — nguy hiểm |

### Typography:
- Font: **Inter** (Google Fonts)
- Tiêu đề: 18px, w600
- Nhãn viết hoa: 11px, w600, letterSpacing 0.5
- Giá trị lớn (KPI): 26px, w600
- Body text: 13–14px, w500
- Caption/subtext: 11–12px, opacity 0.5

### Component patterns:
- **Card**: radius 10, elevation 0, border 1px outline
- **Button**: radius 10, elevation 0, padding 12–14
- **Progress bar**: radius 4, height 6, màu theo status
- **Badge trạng thái**: radius 4, nền status 15% opacity, text status bold
- **Glassmorphism**: `BackdropFilter(blur 8–10)` + nền 6–20% opacity + border 30% opacity
- **Greyscale inactive**: `ColorFilter.mode(Colors.grey, BlendMode.saturation)` + opacity 0.5

---

## Hướng dẫn cài đặt & chạy (Windows - PowerShell)

### Yêu cầu:
- **Flutter SDK** (≥ 3.x) — cài theo https://docs.flutter.dev
- (Tùy chọn) **Android SDK** / **Visual Studio** để chạy mobile/desktop

### Bước chạy nhanh:

```powershell
# 1. Chuyển tới thư mục dự án
cd "C:\Users\Admin\Downloads\bsl_flutter"

# 2. Cài thư viện
flutter pub get

# 3. Chạy trên Chrome (web)
flutter run -d chrome

# 4. Hoặc chạy trên Windows desktop
flutter run -d windows
```

### Build production:

```powershell
# Web
flutter build web

# Windows
flutter build windows
```

> **Ghi chú**: Trên PowerShell mới, sử dụng `;` để nối lệnh nếu cần chạy nhiều lệnh trong một dòng.

---

## Thiết lập môi trường & tuỳ chỉnh

### Tích hợp Google Maps:
1. Thêm dependency vào `pubspec.yaml`:
   ```yaml
   dependencies:
     google_maps_flutter: ^2.5.0
   ```
2. Cấu hình API key:
   - **Android**: Thêm vào `android/app/src/main/AndroidManifest.xml`
   - **iOS**: Thêm vào `ios/Runner/AppDelegate.swift`
   - **Web**: Thêm script vào `web/index.html`
3. Thay placeholder trong `smart_map.dart` bằng `GoogleMap` widget.

### Tích hợp dữ liệu thời gian thực:
1. Thêm `mqtt_client` để kết nối ESP32.
2. Chuyển state management sang Provider/Bloc.
3. Phát hành stream dữ liệu vào UI thay cho `MockData`.

---

## Khắc phục sự cố thường gặp

| Lỗi | Nguyên nhân | Giải pháp |
|---|---|---|
| Hydration mismatch (web) | Dùng `Math.random()` trong render | Đã sửa: dùng `posLeft`/`posTop` tĩnh |
| Package missing | Chưa cài thư viện | `flutter pub get` rồi `flutter clean` |
| Component không cập nhật | `setState` không được gọi | Kiểm tra nơi gọi `setState`, hoặc chuyển sang Provider/Stream |
| Font không hiển thị | Google Fonts cần internet lần đầu | Đảm bảo có kết nối mạng, hoặc bundle font offline |
| Build web lỗi | Flutter web chưa enable | `flutter config --enable-web` |

---

## Lộ trình & mở rộng

| Ưu tiên | Hạng mục | Mô tả |
|---|---|---|
| 🔴 Cao | Bản đồ thực (Google Maps) | Thay placeholder bằng map thực + style JSON cho Đà Nẵng |
| 🔴 Cao | MQTT realtime | Kết nối ESP32, nhận dữ liệu sensor thời gian thực |
| 🟡 Trung bình | State management | Chuyển sang Provider/Bloc/Riverpod |
| 🟡 Trung bình | Authentication | Đăng nhập + phân quyền (admin, operator, viewer) |
| 🟢 Thấp | Push notification thực | Firebase Cloud Messaging hoặc server-side |
| 🟢 Thấp | Unit & Widget tests | Viết test cho models, widgets, và integration |
| 🟢 Thấp | Dark mode toggle | Thêm nút chuyển Light/Dark trong Settings |
| 🟢 Thấp | Đa ngôn ngữ (i18n) | Thêm hỗ trợ English bên cạnh tiếng Việt |

---

## Góp ý / Đóng góp

Mọi thay đổi xin tạo **Pull Request**. Ghi chú khi commit rõ file liên quan (UI, data, integration).

---

## License

Dự án mẫu — tuỳ theo nhu cầu, thêm file `LICENSE` nếu cần.
