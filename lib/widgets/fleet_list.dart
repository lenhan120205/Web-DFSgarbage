import 'package:flutter/material.dart';
import '../data/mock_data.dart';
import '../theme/app_theme.dart';

typedef NavigateCallback = void Function(String id);

class FleetList extends StatelessWidget {
  final NavigateCallback? onNavigateToControl;

  const FleetList({super.key, this.onNavigateToControl});

  Color _getStatusColor(String status) {
    switch (status) {
      case 'warning':
        return AppColors.statusWarning;
      case 'critical':
        return AppColors.statusCritical;
      case 'inactive':
        return const Color(0xFF9E9E9E);
      default:
        return AppColors.statusNormal;
    }
  }

  Color _getTempColor(double temp, ColorScheme cs) {
    if (temp >= 45) return AppColors.statusCritical;
    if (temp >= 35) return AppColors.statusWarning;
    return cs.onSurface;
  }

  Color _getMethaneColor(double methane, ColorScheme cs) {
    if (methane >= 50) return AppColors.statusCritical;
    if (methane >= 20) return AppColors.statusWarning;
    return cs.onSurface;
  }

  Color _getCo2Color(int co2, ColorScheme cs) {
    if (co2 >= 500) return AppColors.statusCritical;
    if (co2 >= 350) return AppColors.statusWarning;
    return cs.onSurface;
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'normal':
        return Icons.check_circle_outline;
      case 'inactive':
        return Icons.wifi_off;
      default:
        return Icons.warning_amber_rounded;
    }
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'normal':
        return 'Bình thường';
      case 'warning':
        return 'Gần đầy';
      case 'critical':
        return 'Đã đầy rác';
      case 'inactive':
        return 'Ngừng hoạt động';
      default:
        return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final fleetData = MockData.bins;
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 768;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Title
        isMobile
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Danh Sách Thùng',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: cs.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Giám sát thực tế tất cả các thùng',
                    style: TextStyle(
                      fontSize: 13,
                      color: cs.onSurface.withOpacity(0.5),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: cs.primary,
                        foregroundColor: cs.onPrimary,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                        elevation: 0,
                      ),
                      child: const Text('Xuất Báo Cáo',
                          style: TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w500)),
                    ),
                  ),
                ],
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Danh Sách Thùng',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: cs.onSurface,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Giám sát thực tế tất cả các thùng',
                        style: TextStyle(
                          fontSize: 14,
                          color: cs.onSurface.withOpacity(0.5),
                        ),
                      ),
                    ],
                  ),
                  ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: cs.primary,
                      foregroundColor: cs.onPrimary,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                      elevation: 0,
                    ),
                    child: const Text('Xuất Báo Cáo',
                        style: TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w500)),
                  ),
                ],
              ),
        const SizedBox(height: 16),

        // Mobile: card list / Desktop: table
        if (isMobile)
          _buildMobileCardList(cs, fleetData)
        else
          _buildDesktopTable(cs, fleetData),
      ],
    );
  }

  /// Mobile: danh sách dạng Card
  Widget _buildMobileCardList(ColorScheme cs, List fleetData) {
    return Column(
      children: fleetData.asMap().entries.map((entry) {
        final bin = entry.value;
        final statusColor = _getStatusColor(bin.status);

        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                if (onNavigateToControl != null) {
                  onNavigateToControl!(bin.id);
                }
              },
              borderRadius: BorderRadius.circular(10),
<<<<<<< Updated upstream
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: cs.surface,
                  borderRadius: BorderRadius.circular(10),
                  border:
                      Border.all(color: cs.outline.withValues(alpha: 0.5)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
=======
              border:
                  Border.all(color: cs.outline.withOpacity(0.5)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
>>>>>>> Stashed changes
                // Top row: ID + status
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(_getStatusIcon(bin.status),
                            size: 16, color: statusColor),
                        const SizedBox(width: 8),
                        Text(
                          bin.id,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'monospace',
                            color: cs.onSurface,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        _getStatusLabel(bin.status),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: statusColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Location + zone
                Text(
                  bin.location.isNotEmpty ? bin.location : bin.name,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: cs.onSurface,
                  ),
                ),
                const SizedBox(height: 10),

                // Fill level progress
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Mức đầy',
                        style: TextStyle(
                            fontSize: 12,
                            color:
                                cs.onSurface.withOpacity(0.5))),
                    Text('${bin.fill}%',
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: cs.onSurface)),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: bin.fill / 100.0,
                    minHeight: 6,
                    backgroundColor: cs.outline.withOpacity(0.3),
                    valueColor: AlwaysStoppedAnimation(statusColor),
                  ),
                ),
                const SizedBox(height: 10),

                // Bottom row: temp, methane + last update
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.thermostat_outlined,
                            size: 14,
                            color:
                                cs.onSurface.withOpacity(0.5)),
                        const SizedBox(width: 4),
                        Text('${bin.temp}°C',
                            style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: _getTempColor(bin.temp, cs))),
                        const SizedBox(width: 12),
                        Icon(Icons.co2_outlined,
                            size: 14,
                            color:
                                cs.onSurface.withValues(alpha: 0.5)),
                        const SizedBox(width: 4),
                        Text('${bin.co2} ppm',
                            style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: _getCo2Color(bin.co2, cs))),
                        const SizedBox(width: 12),
                        Icon(Icons.cloud_outlined,
                            size: 14,
                            color:
                                cs.onSurface.withValues(alpha: 0.5)),
                        const SizedBox(width: 4),
                        Text('${bin.metan} ppm',
                            style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: _getMethaneColor(bin.metan, cs))),
                      ],
                    ),
                    Text(bin.lastUpdate,
                        style: TextStyle(
                            fontSize: 11,
                            color: cs.onSurface
                                .withOpacity(0.5))),
                  ],
                ),
              ],
            ),
          ),
        ),
        ),
      );
      }).toList(),
    );
  }

  /// Desktop: bảng dạng Row
  Widget _buildDesktopTable(ColorScheme cs, List fleetData) {
    return Container(
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: cs.outline.withOpacity(0.5)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          // Table header
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            color: cs.surfaceContainerHighest,
            child: Row(
              children: [
                _headerCell('ID THÙNG', flex: 2),
                _headerCell('ĐỊA ĐIỂM', flex: 3),
                _headerCell('MỨC ĐẦY', flex: 2),
                _headerCell('NHIỆT ĐỘ', flex: 1),
                _headerCell('CO₂', flex: 1),
                _headerCell('KHÍ METAN', flex: 1),
                _headerCell('CẬP NHẬT', flex: 2),
              ],
            ),
          ),

          // Table rows
          ...fleetData.asMap().entries.map((entry) {
            final bin = entry.value;
            final isLast = entry.key == fleetData.length - 1;

<<<<<<< Updated upstream
            return Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  if (onNavigateToControl != null) {
                    onNavigateToControl!(bin.id);
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 14),
                  decoration: BoxDecoration(
                    border: isLast
                        ? null
                        : Border(
                            bottom: BorderSide(
                                color:
                                    cs.outline.withValues(alpha: 0.3)),
=======
            return Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 20, vertical: 14),
              decoration: BoxDecoration(
                border: isLast
                    ? null
                    : Border(
                        bottom: BorderSide(
                            color:
                                cs.outline.withOpacity(0.3)),
                      ),
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: Row(
                      children: [
                        Icon(
                          _getStatusIcon(bin.status),
                          size: 16,
                          color: _getStatusColor(bin.status),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          bin.id,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'monospace',
                            color: cs.onSurface,
>>>>>>> Stashed changes
                          ),
                  ),
<<<<<<< Updated upstream
                  child: Row(
                    children: [
                      Expanded(
                        flex: 2,
=======
                  Expanded(
                    flex: 2,
                    child: Text(
                      bin.location,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: cs.onSurface,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        bin.zone,
                        style: TextStyle(
                            fontSize: 12, color: cs.onSurface),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Padding(
                      padding: const EdgeInsets.only(
                          left: 12, right: 12),
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${bin.fill}',
                            style: TextStyle(
                              fontSize: 12,
                              color: cs.onSurface
                                  .withOpacity(0.5),
                            ),
                          ),
                          const SizedBox(height: 4),
                          ClipRRect(
                            borderRadius:
                                BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: bin.fill / 100.0,
                              minHeight: 6,
                              backgroundColor: cs.outline
                                  .withOpacity(0.3),
                              valueColor:
                                  AlwaysStoppedAnimation(
                                      _getStatusColor(
                                          bin.status)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: Text(
                      '${bin.temp}°C',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: cs.onSurface,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      bin.lastUpdate,
                      style: TextStyle(
                        fontSize: 12,
                        color: cs.onSurface
                            .withOpacity(0.5),
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: InkWell(
                      onTap: () {},
                      borderRadius: BorderRadius.circular(6),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 6),
>>>>>>> Stashed changes
                        child: Row(
                          children: [
                            Icon(
                              _getStatusIcon(bin.status),
                              size: 16,
                              color: _getStatusColor(bin.status),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              bin.id,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                fontFamily: 'monospace',
                                color: cs.onSurface,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        flex: 3,
                        child: Text(
                          bin.location,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: cs.onSurface,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Padding(
                          padding: const EdgeInsets.only(
                              left: 12, right: 12),
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${bin.fill}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: cs.onSurface
                                      .withValues(alpha: 0.5),
                                ),
                              ),
                              const SizedBox(height: 4),
                              ClipRRect(
                                borderRadius:
                                    BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: bin.fill / 100.0,
                                  minHeight: 6,
                                  backgroundColor: cs.outline
                                      .withValues(alpha: 0.3),
                                  valueColor:
                                      AlwaysStoppedAnimation(
                                          _getStatusColor(
                                              bin.status)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 1,
                        child: Text(
                          '${bin.temp}°C',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: _getTempColor(bin.temp, cs),
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 1,
                        child: Text(
                          '${bin.co2} ppm',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: _getCo2Color(bin.co2, cs),
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 1,
                        child: Text(
                          '${bin.metan} ppm',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: _getMethaneColor(bin.metan, cs),
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          bin.lastUpdate,
                          style: TextStyle(
                            fontSize: 12,
                            color: cs.onSurface
                                .withValues(alpha: 0.5),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _headerCell(String text, {int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Builder(
        builder: (context) {
          final cs = Theme.of(context).colorScheme;
          return Text(
            text,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: cs.onSurface.withOpacity(0.5),
              letterSpacing: 0.5,
            ),
          );
        },
      ),
    );
  }
}

