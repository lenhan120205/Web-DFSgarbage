import 'package:flutter/material.dart';
import '../services/app_mode.dart';

class AppSidebar extends StatefulWidget {
  final int selectedIndex;
  final ValueChanged<int> onItemSelected;

  const AppSidebar({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
  });

  @override
  State<AppSidebar> createState() => _AppSidebarState();
}

class _AppSidebarState extends State<AppSidebar> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    final menuItems = [
      _MenuItem(Icons.dashboard_outlined, 'Tổng Quan'),
      _MenuItem(Icons.map_outlined, 'Bản Đồ Thông Minh'),
      _MenuItem(Icons.list_alt, 'Danh Sách Thùng'),
      _MenuItem(Icons.bar_chart, 'Trạm Điều Khiển'),
    ];

    // Nếu nằm trong Drawer thì không cần fix width
    final isInDrawer = context.findAncestorWidgetOfExactType<Drawer>() != null;

    return Container(
      width: isInDrawer ? null : 260,
      decoration: BoxDecoration(
        color: cs.surface,
        border: Border(right: BorderSide(color: cs.outline.withOpacity(0.5))),
      ),
      child: Column(
        children: [
          // Logo
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: cs.outline.withOpacity(0.5))),
            ),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: cs.primary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                    child: Image.asset('assets/images/app_logo.png', fit: BoxFit.cover),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Smart BSFL',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: cs.onSurface,
                        ),
                      ),
                      Text(
                        'Thành Phố Đà Nẵng',
                        style: TextStyle(
                          fontSize: 12,
                          color: cs.onSurface.withOpacity(0.5),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Navigation
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 20),
              child: Column(
                children: menuItems.asMap().entries.map((entry) {
                  final index = entry.key;
                  final item = entry.value;
                  final isSelected = index == widget.selectedIndex;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Material(
                      color: const Color.fromARGB(0, 215, 192, 192),
                      child: InkWell(
                        onTap: () => widget.onItemSelected(index),
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? cs.surfaceContainerHighest
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                item.icon,
                                size: 22,
                                color: isSelected
                                    ? cs.primary
                                    : cs.onSurface.withOpacity(0.7),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                item.label,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: isSelected
                                      ? cs.onSurface
                                      : cs.onSurface.withOpacity(0.7),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          // Mode badge
          Builder(
            builder: (context) {
              final cs = Theme.of(context).colorScheme;
              final isAdmin = AppMode.instance.isAdmin;
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 12),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: isAdmin
                      ? cs.primary.withOpacity(0.1)
                      : cs.outline.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isAdmin
                        ? cs.primary.withOpacity(0.3)
                        : cs.outline.withOpacity(0.3),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      isAdmin ? Icons.admin_panel_settings_outlined : Icons.visibility_outlined,
                      size: 16,
                      color: isAdmin ? cs.primary : cs.onSurface.withOpacity(0.5),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isAdmin ? 'Quản Trị Viên' : 'Người dùng',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: isAdmin ? cs.primary : cs.onSurface.withOpacity(0.6),
                            ),
                          ),
                          // Text(
                          //   isAdmin ? 'Đầy đủ quyền điều khiển' : 'Không có quyền chỉnh sửa',
                          //   style: TextStyle(
                          //     fontSize: 10,
                          //     color: cs.onSurface.withOpacity(0.4),
                          //   ),
                          // ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 8),

          // Settings
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: cs.outline.withOpacity(0.5))),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {},
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      Icon(Icons.settings_outlined, size: 22,
                          color: cs.onSurface.withOpacity(0.7)),
                      const SizedBox(width: 12),
                      Text(
                        'Cấu Hình',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: cs.onSurface.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuItem {
  final IconData icon;
  final String label;
  const _MenuItem(this.icon, this.label);
}

