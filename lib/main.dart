import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'theme/app_theme.dart';
import 'widgets/app_sidebar.dart';
import 'widgets/app_header.dart';
import 'screens/dashboard_screen.dart';
import 'firebase_options.dart';
import 'services/app_mode.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  AppMode.instance.initialize(); // Đọc URL fragment trước khi build UI
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const BSLApp());
}

class NotificationItem {
  final String id;
  final String title;
  final String message;
  final String type;

  const NotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
  });
}

class NotificationService extends ChangeNotifier {
  final List<NotificationItem> notifications = [];

  void showNotification(NotificationItem item) {
    // Avoid exact duplicate ID
    if (notifications.any((n) => n.id == item.id)) return;
    
    // Add to top
    notifications.insert(0, item);
    notifyListeners();

    // Auto dismiss after 20 seconds
    Future.delayed(const Duration(seconds: 20), () {
      dismiss(item.id);
    });
  }

  void dismiss(String id) {
    final initialLength = notifications.length;
    notifications.removeWhere((n) => n.id == id);
    if (notifications.length != initialLength) {
      notifyListeners();
    }
  }
}

final globalNotificationService = NotificationService();

class BSLApp extends StatelessWidget {
  const BSLApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BSF Waste',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.light,
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _sidebarIndex = 0;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    // Lắng nghe khi user thay đổi hash URL (#administration) mà không reload trang
    if (kIsWeb) {
      _startHashChangeListener();
    }
  }

  void _startHashChangeListener() {
    // Poll mỗi 500ms — đơn giản, không cần dart:html
    Future.doWhile(() async {
      await Future.delayed(const Duration(milliseconds: 500));
      if (!mounted) return false;
      setState(() {}); // rebuild — AppMode.isAdmin sẽ đọc lại Uri.base.fragment
      return true; // tiếp tục lặp
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 768;

    return Scaffold(
      key: _scaffoldKey,
      // Drawer cho mobile
      drawer:
          isMobile
              ? Drawer(
                child: AppSidebar(
                  selectedIndex: _sidebarIndex,
                  onItemSelected: (index) {
                    setState(() => _sidebarIndex = index);
                    Navigator.of(context).pop(); // đóng drawer
                  },
                ),
              )
              : null,
      body: Stack(
        children: [
          Row(
            children: [
              // Sidebar cố định cho desktop
              if (!isMobile)
                AppSidebar(
                  selectedIndex: _sidebarIndex,
                  onItemSelected:
                      (index) => setState(() => _sidebarIndex = index),
                ),

              // Main area
              Expanded(
                child: Column(
                  children: [
                    // Header (truyền callback mở drawer)
                    AppHeader(
                      onMenuTap:
                          isMobile
                              ? () => _scaffoldKey.currentState?.openDrawer()
                              : null,
                    ),

                    // Content
                    Expanded(
                      child: DashboardScreen(
                        activeViewIndex: _sidebarIndex,
                        onViewChanged:
                            (index) => setState(() => _sidebarIndex = index),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Push Notification Overlay
          _NotificationOverlay(isMobile: isMobile),
        ],
      ),
    );
  }
}

/// Push Notification overlay - responsive
class _NotificationOverlay extends StatefulWidget {
  final bool isMobile;
  const _NotificationOverlay({required this.isMobile});

  @override
  State<_NotificationOverlay> createState() => _NotificationOverlayState();
}

class _NotificationOverlayState extends State<_NotificationOverlay> {
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: globalNotificationService,
      builder: (context, child) {
        final notifications = globalNotificationService.notifications;
        if (notifications.isEmpty) return const SizedBox.shrink();

        final cs = Theme.of(context).colorScheme;
        final notifWidth =
            widget.isMobile ? MediaQuery.of(context).size.width - 32 : 360.0;

        return Positioned(
          top: widget.isMobile ? 12 : 80,
          right: widget.isMobile ? 16 : 24,
          left: widget.isMobile ? 16 : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children:
                notifications.map((notif) {
                  final isC = notif.type == 'critical' || notif.type == 'overload';
                  final color =
                      isC ? const Color(0xFFEF4444) : const Color(0xFFF59E0B);

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: notifWidth,
                      padding: EdgeInsets.all(widget.isMobile ? 12 : 16),
                      decoration: BoxDecoration(
                        color: cs.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: color.withOpacity(0.4)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.08),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            margin: const EdgeInsets.only(top: 6),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: color,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  notif.title,
                                  style: TextStyle(
                                    fontSize: widget.isMobile ? 12 : 13,
                                    fontWeight: FontWeight.w600,
                                    color: cs.onSurface,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  notif.message,
                                  style: TextStyle(
                                    fontSize: widget.isMobile ? 11 : 12,
                                    color: cs.onSurface.withOpacity(0.6),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                GestureDetector(
                                  onTap: () => globalNotificationService.dismiss(notif.id),
                                  child: Text(
                                    'Xong',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: color,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          GestureDetector(
                            onTap: () => globalNotificationService.dismiss(notif.id),
                            child: Icon(
                              Icons.close,
                              size: 16,
                              color: cs.onSurface.withOpacity(0.4),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
          ),
        );
      },
    );
  }
}
