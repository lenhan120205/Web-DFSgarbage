import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'theme/app_theme.dart';
import 'widgets/app_sidebar.dart';
import 'widgets/app_header.dart';
import 'screens/dashboard_screen.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const BSLApp());
}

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
  final List<_NotificationItem> _notifications = [
    _NotificationItem(
      id: '1',
      title: 'BIN-004: Nồng độ Metan cao',
      message: 'Phát hiện mức Metan 2.1 ppm vượt ngưỡng an toàn.',
      type: 'critical',
    ),
    _NotificationItem(
      id: '2',
      title: 'BIN-002: Mức đầy cao',
      message: 'Thùng đã đạt 78% sức chứa, cần lên lịch thu gom.',
      type: 'warning',
    ),
  ];

  void _dismiss(String id) {
    setState(() {
      _notifications.removeWhere((n) => n.id == id);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_notifications.isEmpty) return const SizedBox.shrink();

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
            _notifications.map((notif) {
              final isC = notif.type == 'critical';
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
                              onTap: () => _dismiss(notif.id),
                              child: Text(
                                'Xử Lý Ngay →',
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
                        onTap: () => _dismiss(notif.id),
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
  }
}

class _NotificationItem {
  final String id;
  final String title;
  final String message;
  final String type;

  const _NotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
  });
}
