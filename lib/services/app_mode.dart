import 'package:flutter/foundation.dart';

/// Quản lý chế độ hiển thị của ứng dụng:
/// - Admin: truy cập qua URL có fragment `#administration_thungracBSF`
/// - User: chỉ xem, không điều khiển được
///
/// isAdmin được tính ĐỘNG mỗi lần gọi — đọc trực tiếp từ Uri.base.fragment
/// để phản ánh đúng URL hiện tại mà không cần reload trang.
class AppMode {
  AppMode._();

  static final AppMode _instance = AppMode._();
  static AppMode get instance => _instance;

  /// Gọi trong main() — hiện không cần làm gì, giữ lại để tương thích
  void initialize() {}

  /// true nếu URL hiện tại có fragment `#administration_thungracBSF`
  /// Đọc động từ Uri.base mỗi lần — hoạt động ngay khi user thay đổi URL
  bool get isAdmin {
    if (!kIsWeb) return true;
    
    final uri = Uri.base;
    final fragment = uri.fragment.trim().toLowerCase();
    final modeParam = uri.queryParameters['mode']?.trim().toLowerCase() ?? '';

    // Luôn in log ra console trình duyệt để debug (F12 -> Console)
    print('--- APP MODE DEBUG ---');
    print('URL: $uri');
    print('Fragment: "$fragment"');
    print('Query Mode Param: "$modeParam"');

    final isAdminMode = fragment.contains('administration_thungracbsf') || 
                        modeParam == 'administration_thungracbsf';
    
    print('Is Admin: $isAdminMode');
    print('----------------------');

    return isAdminMode;
  }

  /// Nhãn hiển thị chế độ hiện tại
  String get modeLabel => isAdmin ? 'Quản Trị Viên' : 'Người Dùng';
}
