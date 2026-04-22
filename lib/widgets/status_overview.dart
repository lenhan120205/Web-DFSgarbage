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
      case 'near_full':
        return AppColors.statusWarning;
      case 'critical':
      case 'full':
        return AppColors.statusCritical;
      case 'overload':
        return  Colors.purple;
      default:
        return AppColors.statusNormal;
    }
  }

  IconData _getStatusIcon(String color) {
    switch (color) {
      case 'warning':
      case 'near_full':
        return Icons.warning_amber_rounded;
      case 'critical':
      case 'full':
        return Icons.error_outline;
      case 'overload':
        return Icons.dangerous_outlined;
      default:
        return Icons.check_circle_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final normalCount = bins.where((b) => b.status == 'normal').length;
    final nearFullCount = bins.where((b) => b.status == 'near_full').length;
    final fullCount = bins.where((b) => b.status == 'full').length;
    final overloadCount = bins.where((b) => b.status == 'overload').length;

    final stats = <StatItem>[
      StatItem(
        label: 'BÌNH THƯỜNG',
        value: '$normalCount',
        subtext: 'Hoạt động tốt',
        color: 'normal',
      ),
      StatItem(
        label: 'GẦN ĐẦY',
        value: '$nearFullCount',
        subtext: 'Cần chú ý',
        color: 'warning',
      ),
      StatItem(
        label: 'ĐÃ ĐẦY',
        value: '$fullCount',
        subtext: 'Cần thu gom',
        color: 'critical',
      ),
      StatItem(
        label: 'QUÁ TẢI',
        value: '$overloadCount',
        subtext: 'Xử lý ngay lập tức',
        color: 'overload',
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
            final icon = _getStatusIcon(stat.color);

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
