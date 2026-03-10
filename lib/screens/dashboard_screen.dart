import 'package:flutter/material.dart';
import '../data/mock_data.dart';
import '../theme/app_theme.dart';
import '../widgets/status_overview.dart';
import '../widgets/smart_map.dart';
import '../widgets/fleet_list.dart';
import '../widgets/control_station.dart';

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
  // 0=Tổng Quan, 1=Map, 2=Fleet, 3=Control
  int get activeView => widget.activeViewIndex.clamp(0, 3);
  String? _controlBinId;
  String? _mapBinId;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 768;

    // Map tab: full-height layout (không scroll)
    if (activeView == 1) {
      return Padding(
        padding: EdgeInsets.all(isMobile ? 12 : 24),
        child: SmartMap(
          initialBinId: _mapBinId,
          onNavigateToControl: (binId) {
            setState(() => _controlBinId = binId);
            widget.onViewChanged(3);
          },
        ),
      );
    }

    // Các tab khác: scrollable
    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 12 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (activeView == 0) ...[
            const StatusOverview(),
            SizedBox(height: isMobile ? 16 : 24),
          ],
          _buildPageContent(isMobile),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildPageContent(bool isMobile) {
    switch (activeView) {
      case 0:
        return _buildDashboardHome(isMobile);
      case 2:
      return FleetList(
        onNavigateToControl: (binId) {
          setState(() => _controlBinId = binId);
          widget.onViewChanged(3);
        },
      );
      case 3:
        return ControlStation(initialBinId: _controlBinId);
      default:
        return _buildDashboardHome(isMobile);
    }
  }

  /// ★ Trang Tổng Quan — Dashboard chính: chỉ Quick Summary
  Widget _buildDashboardHome(bool isMobile) {
    return _buildQuickSummary();
  }

  /// Widget tổng hợp nhanh cho trang Tổng Quan
  Widget _buildQuickSummary() {
    final cs = Theme.of(context).colorScheme;
    final bins = MockData.bins;
    final recentAlerts = bins.where((b) => b.status == 'warning' || b.status == 'critical').toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Tiêu đề
        Text(
          'Tổng Quan Hệ Thống',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: cs.onSurface,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Trạng thái hoạt động và cảnh báo mới nhất',
          style: TextStyle(
            fontSize: 14,
            color: cs.onSurface.withOpacity(0.5),
          ),
        ),
        const SizedBox(height: 20),

        // Danh sách thùng cần chú ý
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: cs.outline.withOpacity(0.5)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.notifications_active_outlined, size: 18, color: AppColors.statusWarning),
                  const SizedBox(width: 8),
                  Text(
                    'Thùng Cần Chú Ý',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: cs.onSurface,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.statusWarning.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      '${recentAlerts.length} thùng',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.statusWarning,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ...recentAlerts.map((bin) => _alertBinRow(cs, bin)),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Lịch thu gom sắp tới
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: cs.outline.withOpacity(0.5)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.calendar_month_outlined, size: 18, color: cs.primary),
                  const SizedBox(width: 8),
                  Text(
                    'Lịch Thu Gom Sắp Tới',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: cs.onSurface,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _scheduleRow(cs, 'BIN-004', 'Khu D — Công Nghiệp', 'Hôm nay, 14:00', AppColors.statusCritical),
              Divider(color: cs.outline.withOpacity(0.3), height: 16),
              _scheduleRow(cs, 'BIN-002', 'Khu B — Chợ Trung Tâm', 'Hôm nay, 18:00', AppColors.statusWarning),
              Divider(color: cs.outline.withOpacity(0.3), height: 16),
              _scheduleRow(cs, 'BIN-006', 'Khu F — Quận Kinh Doanh', 'Ngày mai, 08:00', AppColors.statusWarning),
            ],
          ),
        ),
<<<<<<< Updated upstream
=======
        const SizedBox(height: 16),

        // Tình trạng hệ thống
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: cs.outline.withOpacity(0.5)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.monitor_heart_outlined, size: 18, color: AppColors.statusNormal),
                  const SizedBox(width: 8),
                  Text(
                    'Tình Trạng Hệ Thống',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: cs.onSurface,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _systemStatusRow(cs, 'Kết nối sensor', 'Hoạt động', AppColors.statusNormal),
              Divider(color: cs.outline.withOpacity(0.3), height: 16),
              _systemStatusRow(cs, 'Hệ thống thông gió', 'Đang chạy', AppColors.statusNormal),
              Divider(color: cs.outline.withOpacity(0.3), height: 16),
              _systemStatusRow(cs, 'Camera giám sát', '6/7 online', AppColors.statusWarning),
              Divider(color: cs.outline.withOpacity(0.3), height: 16),
              _systemStatusRow(cs, 'Uptime hệ thống', '99.2% (30 ngày)', AppColors.statusNormal),
            ],
          ),
        ),
>>>>>>> Stashed changes
      ],
    );
  }

  /// Dòng hiển thị thùng cảnh báo
  Widget _alertBinRow(ColorScheme cs, dynamic bin) {
    final statusColor = bin.status == 'critical'
        ? AppColors.statusCritical
        : AppColors.statusWarning;
    final statusLabel = bin.status == 'critical' ? 'Đã đầy rác' : 'Gần đầy';

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            setState(() => _controlBinId = bin.id);
            widget.onViewChanged(3);
          },
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
<<<<<<< Updated upstream
                Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.only(top: 6),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: statusColor,
=======
                Row(
                  children: [
                    Text(
                      bin.id,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'monospace',
                        color: cs.onSurface,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        statusLabel,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: statusColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${bin.name} — Mức đầy ${bin.fill}% · ${bin.temp}°C',
                  style: TextStyle(
                    fontSize: 12,
                    color: cs.onSurface.withOpacity(0.5),
>>>>>>> Stashed changes
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            bin.id,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              fontFamily: 'monospace',
                              color: cs.onSurface,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                            decoration: BoxDecoration(
                              color: statusColor.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              statusLabel,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: statusColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        bin.location,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: cs.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Wrap(
                        spacing: 8,
                        runSpacing: 2,
                        children: [
                          Text(
                            'Mức đầy ${bin.fill}%',
                            style: TextStyle(
                              fontSize: 11,
                              color: cs.onSurface.withValues(alpha: 0.6),
                            ),
                          ),
                          Text(
                            '·',
                            style: TextStyle(
                              fontSize: 11,
                              color: cs.onSurface.withValues(alpha: 0.4),
                            ),
                          ),
                          Text(
                            'Nhiệt độ ${bin.temp}°C',
                            style: TextStyle(
                              fontSize: 11,
                              color: cs.onSurface.withValues(alpha: 0.6),
                            ),
                          ),
                          Text(
                            '·',
                            style: TextStyle(
                              fontSize: 11,
                              color: cs.onSurface.withValues(alpha: 0.4),
                            ),
                          ),
                          Text(
                            'Metan ${bin.metan} ppm',
                            style: TextStyle(
                              fontSize: 11,
                              color: cs.onSurface.withValues(alpha: 0.6),
                            ),
                          ),
                          Text(
                            '·',
                            style: TextStyle(
                              fontSize: 11,
                              color: cs.onSurface.withValues(alpha: 0.4),
                            ),
                          ),
                          Text(
                            'Cập nhật: ${bin.lastUpdate}',
                            style: TextStyle(
                              fontSize: 11,
                              color: cs.onSurface.withValues(alpha: 0.6),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(Icons.chevron_right, size: 18, color: cs.onSurface.withValues(alpha: 0.3)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Dòng lịch thu gom
  Widget _scheduleRow(ColorScheme cs, String binId, String location, String time, Color statusColor) {
<<<<<<< Updated upstream
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            setState(() => _mapBinId = binId);
            widget.onViewChanged(1);
          },
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.delete_outline, size: 18, color: statusColor),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$binId — $location',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: cs.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        time,
                        style: TextStyle(
                          fontSize: 12,
                          color: cs.onSurface.withValues(alpha: 0.5),
                        ),
                      ),
                    ],
                  ),
=======
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: statusColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(Icons.delete_outline, size: 18, color: statusColor),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$binId — $location',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: cs.onSurface,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                time,
                style: TextStyle(
                  fontSize: 12,
                  color: cs.onSurface.withOpacity(0.5),
>>>>>>> Stashed changes
                ),
                Icon(Icons.chevron_right, size: 18, color: cs.onSurface.withValues(alpha: 0.3)),
              ],
            ),
          ),
        ),
<<<<<<< Updated upstream
      ),
=======
        Icon(Icons.chevron_right, size: 18, color: cs.onSurface.withOpacity(0.3)),
      ],
    );
  }

  /// Dòng tình trạng hệ thống
  Widget _systemStatusRow(ColorScheme cs, String label, String value, Color statusColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: cs.onSurface.withOpacity(0.7),
          ),
        ),
        Row(
          children: [
            Container(
              width: 6,
              height: 6,
              margin: const EdgeInsets.only(right: 6),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: statusColor,
              ),
            ),
            Text(
              value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: cs.onSurface,
              ),
            ),
          ],
        ),
      ],
>>>>>>> Stashed changes
    );
  }

}

