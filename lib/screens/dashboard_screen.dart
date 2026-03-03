import 'package:flutter/material.dart';
import '../widgets/status_overview.dart';
import '../widgets/smart_map.dart';
import '../widgets/fleet_list.dart';
import '../widgets/control_station.dart';
import '../widgets/bin_details.dart';

class DashboardScreen extends StatefulWidget {
  final int activeViewIndex;
  final ValueChanged<int> onViewChanged;

  const DashboardScreen({
    super.key,
    required this.activeViewIndex,
    required this.onViewChanged,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int get activeView => widget.activeViewIndex.clamp(0, 2);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 768;

    return Stack(
      children: [
        SingleChildScrollView(
          padding: EdgeInsets.all(isMobile ? 12 : 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Status overview cards
              const StatusOverview(),
              SizedBox(height: isMobile ? 16 : 24),

              // Main content area
              LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth > 900;

                  if (isWide) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 8,
                          child: _buildActiveView(),
                        ),
                        const SizedBox(width: 24),
                        const Expanded(
                          flex: 4,
                          child: BinDetails(),
                        ),
                      ],
                    );
                  } else {
                    return Column(
                      children: [
                        _buildActiveView(),
                        const SizedBox(height: 16),
                        const BinDetails(),
                      ],
                    );
                  }
                },
              ),

              // Extra space for bottom bar
              const SizedBox(height: 80),
            ],
          ),
        ),

        // Floating bottom view selector — responsive
        Positioned(
          bottom: isMobile ? 12 : 24,
          left: isMobile ? 8 : 0,
          right: isMobile ? 8 : 0,
          child: Center(
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: cs.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: cs.outline.withValues(alpha: 0.5)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: isMobile
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _tabButtonIcon(cs, Icons.map_outlined, 'Bản Đồ', 0),
                        const SizedBox(width: 4),
                        _tabButtonIcon(cs, Icons.list_alt, 'Danh Sách', 1),
                        const SizedBox(width: 4),
                        _tabButtonIcon(cs, Icons.bar_chart, 'Điều Khiển', 2),
                      ],
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _tabButton(cs, 'Xem Bản Đồ', 0),
                        const SizedBox(width: 4),
                        _tabButton(cs, 'Danh Sách Đội', 1),
                        const SizedBox(width: 4),
                        _tabButton(cs, 'Trạm Điều Khiển', 2),
                      ],
                    ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActiveView() {
    switch (activeView) {
      case 0:
        return const SmartMap();
      case 1:
        return const FleetList();
      case 2:
        return const ControlStation();
      default:
        return const SmartMap();
    }
  }

  /// Tab button dạng icon + text ngắn cho mobile
  Widget _tabButtonIcon(ColorScheme cs, IconData icon, String label, int index) {
    final isActive = activeView == index;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => widget.onViewChanged(index),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: isActive ? cs.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18,
                  color: isActive ? cs.onPrimary : cs.onSurface),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: isActive ? cs.onPrimary : cs.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Tab button dạng text cho desktop
  Widget _tabButton(ColorScheme cs, String label, int index) {
    final isActive = activeView == index;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => widget.onViewChanged(index),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
          decoration: BoxDecoration(
            color: isActive ? cs.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: isActive ? cs.onPrimary : cs.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}
