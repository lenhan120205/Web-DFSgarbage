import 'package:flutter/material.dart';
import '../data/mock_data.dart';
import '../models/bin_data.dart';
import '../theme/app_theme.dart';

class StatusOverview extends StatelessWidget {
  final List<BinData> bins;

  const StatusOverview({super.key, this.bins = MockData.bins});

  Color _getStatusColor(String color) {
    switch (color) {
      case 'warning':
        return AppColors.statusWarning;
      case 'critical':
        return AppColors.statusCritical;
      default:
        return AppColors.statusNormal;
    }
  }

  IconData _getStatusIcon(String color) {
    switch (color) {
      case 'warning':
        return Icons.warning_amber_rounded;
      case 'critical':
        return Icons.error_outline;
      default:
        return Icons.check_circle_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final total = bins.length;
    final active = bins.where((b) => b.status != 'inactive').length;
    final warning = bins.where((b) => b.status == 'warning').length;
    final critical = bins.where((b) => b.status == 'critical').length;
    final normal = bins.where((b) => b.status == 'normal').length;
    final health =
        total == 0 ? 0 : ((normal / total) * 100).clamp(0, 100).toDouble();

    final stats = <StatItem>[
      StatItem(
        label: 'Thung Hoat Dong',
        value: '$active',
        subtext:
            total == 0
                ? 'Khong co du lieu'
                : '$active/$total thung dang hoat dong',
        color: 'normal',
      ),
      StatItem(
        label: 'Thung Canh Bao',
        value: '$warning',
        subtext: warning == 0 ? 'Khong co canh bao' : 'Can thu gom som',
        color: warning > 0 ? 'warning' : 'normal',
      ),
      StatItem(
        label: 'Thung Day Rac',
        value: '$critical',
        subtext: critical == 0 ? 'An toan' : 'Can xu ly ngay',
        color: critical > 0 ? 'critical' : 'normal',
      ),
      StatItem(
        label: 'Hieu Suat He Thong',
        value: '${health.toStringAsFixed(1)}%',
        subtext: 'Ty le trang thai binh thuong',
        color:
            health >= 85 ? 'normal' : (health >= 60 ? 'warning' : 'critical'),
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount =
            constraints.maxWidth > 900
                ? 4
                : constraints.maxWidth > 600
                ? 2
                : 1;
        final cardHeight =
            crossAxisCount >= 4
                ? 132.0
                : crossAxisCount == 2
                ? 124.0
                : 116.0;

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            mainAxisExtent: cardHeight,
          ),
          itemCount: stats.length,
          itemBuilder: (context, index) {
            final stat = stats[index];
            final statusColor = _getStatusColor(stat.color);
            final icon =
                index == 3 ? Icons.recycling : _getStatusIcon(stat.color);

            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cs.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: cs.outline.withOpacity(0.5)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              stat.label.toUpperCase(),
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: cs.onSurface.withOpacity(0.5),
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              stat.value,
                              style: TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.w600,
                                color: cs.onSurface,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(icon, size: 24, color: statusColor),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    stat.subtext,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: cs.onSurface.withOpacity(0.5),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
