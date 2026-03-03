import 'package:flutter/material.dart';
import '../data/mock_data.dart';
import '../models/bin_data.dart';
import '../theme/app_theme.dart';

class SmartMap extends StatefulWidget {
  const SmartMap({super.key});

  @override
  State<SmartMap> createState() => _SmartMapState();
}

class _SmartMapState extends State<SmartMap> with TickerProviderStateMixin {
  String? selectedBinId;
  late AnimationController _rippleController;
  late Animation<double> _rippleAnimation;

  @override
  void initState() {
    super.initState();
    _rippleController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat();
    _rippleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _rippleController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _rippleController.dispose();
    super.dispose();
  }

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

  String _getStatusLabel(String status) {
    switch (status) {
      case 'normal':
        return 'Bình Thường';
      case 'warning':
        return 'Cảnh Báo';
      case 'inactive':
        return 'Ngừng Hoạt Động';
      default:
        return 'Nguy Hiểm';
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final bins = MockData.bins;
    final selectedBin = selectedBinId != null
        ? bins.where((b) => b.id == selectedBinId).firstOrNull
        : null;

    return Container(
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: cs.outline.withValues(alpha: 0.5)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Map area
          AspectRatio(
            aspectRatio: 16 / 9,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final mapWidth = constraints.maxWidth;
                final mapHeight = constraints.maxHeight;

                return Container(
                  color: cs.surfaceContainerHighest,
                  child: Stack(
                    children: [
                      // Background placeholder
                      Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.map_outlined, size: 64,
                                color: cs.onSurface.withValues(alpha: 0.15)),
                            const SizedBox(height: 16),
                            Text(
                              'Bản Đồ Thông Minh Thành Phố Đà Nẵng',
                              style: TextStyle(
                                fontSize: 14,
                                color: cs.onSurface.withValues(alpha: 0.5),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Trực quan hóa vị trí tương tác',
                              style: TextStyle(
                                fontSize: 12,
                                color: cs.onSurface.withValues(alpha: 0.4),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Bin markers with ripple effect
                      ...bins.map((bin) {
                        final isInactive = bin.status == 'inactive';
                        final statusColor = _getStatusColor(bin.status);

                        return Positioned(
                          left: bin.posLeft * mapWidth - 24,
                          top: bin.posTop * mapHeight - 24,
                          child: GestureDetector(
                            onTap: () => setState(() => selectedBinId = bin.id),
                            child: SizedBox(
                              width: 48,
                              height: 48,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  // Ripple animation (chỉ cho bin đang hoạt động)
                                  if (!isInactive)
                                    AnimatedBuilder(
                                      animation: _rippleAnimation,
                                      builder: (context, child) {
                                        return Container(
                                          width: 48 * (0.6 + _rippleAnimation.value * 0.4),
                                          height: 48 * (0.6 + _rippleAnimation.value * 0.4),
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: statusColor.withValues(
                                                  alpha: 0.4 * (1 - _rippleAnimation.value)),
                                              width: 2,
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  // Outer circle
                                  ColorFiltered(
                                    colorFilter: isInactive
                                        ? const ColorFilter.mode(
                                            Colors.grey, BlendMode.saturation)
                                        : const ColorFilter.mode(
                                            Colors.transparent, BlendMode.dst),
                                    child: Container(
                                      width: 36,
                                      height: 36,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: statusColor.withValues(alpha: 0.15),
                                        border: Border.all(
                                          color: statusColor,
                                          width: 2,
                                        ),
                                      ),
                                      child: Center(
                                        child: Container(
                                          width: 8,
                                          height: 8,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: statusColor,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  // Selected indicator
                                  if (selectedBinId == bin.id)
                                    Container(
                                      width: 48,
                                      height: 48,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: cs.primary,
                                          width: 2,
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
              },
            ),
          ),

          // Selected bin details with animation
          AnimatedSize(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            child: selectedBin != null
                ? _buildBinDetails(selectedBin, cs)
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  Widget _buildBinDetails(BinData bin, ColorScheme cs) {
    final isInactive = bin.status == 'inactive';

    return ColorFiltered(
      colorFilter: isInactive
          ? const ColorFilter.mode(Colors.grey, BlendMode.saturation)
          : const ColorFilter.mode(Colors.transparent, BlendMode.dst),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cs.surfaceContainerHighest.withValues(alpha: 0.5),
          border: Border(top: BorderSide(color: cs.outline.withValues(alpha: 0.5))),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'THÙNG ĐÃ CHỌN',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: cs.onSurface.withValues(alpha: 0.5),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          bin.id,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: cs.onSurface,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: _getStatusColor(bin.status).withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            _getStatusLabel(bin.status),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: _getStatusColor(bin.status),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                IconButton(
                  onPressed: () => setState(() => selectedBinId = null),
                  icon: Icon(Icons.close, size: 20, color: cs.onSurface),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
            const SizedBox(height: 12),

            Text(
              bin.name,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: cs.onSurface,
              ),
            ),
            const SizedBox(height: 12),

            // Fill level
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Mức Độ Đầy',
                    style: TextStyle(fontSize: 12, color: cs.onSurface.withValues(alpha: 0.5))),
                Text('${bin.fill}%',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: cs.onSurface)),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: bin.fill / 100.0,
                minHeight: 6,
                backgroundColor: cs.outline.withValues(alpha: 0.3),
                valueColor: AlwaysStoppedAnimation(_getStatusColor(bin.status)),
              ),
            ),
            const SizedBox(height: 16),

            // Data grid
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: 2.5,
              children: [
                _DataTile(
                  icon: Icons.thermostat_outlined,
                  label: 'Nhiệt Độ',
                  value: '${bin.temp}°C',
                  cs: cs,
                ),
                _DataTile(
                  label: 'CO₂',
                  value: '${bin.co2} ppm',
                  cs: cs,
                ),
                _DataTile(
                  label: 'Khí Metan',
                  value: '${bin.metan} ppm',
                  cs: cs,
                ),
                _DataTile(
                  icon: Icons.info_outline,
                  label: 'Trạng Thái',
                  value: _getStatusLabel(bin.status),
                  cs: cs,
                ),
              ],
            ),
            const SizedBox(height: 12),

            // View details button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: cs.primary,
                  foregroundColor: cs.onPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  elevation: 0,
                ),
                child: const Text('Xem Chi Tiết',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DataTile extends StatelessWidget {
  final IconData? icon;
  final String label;
  final String value;
  final ColorScheme cs;

  const _DataTile({
    this.icon,
    required this.label,
    required this.value,
    required this.cs,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cs.surface.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: cs.outline.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 12, color: cs.onSurface.withValues(alpha: 0.5)),
                const SizedBox(width: 4),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  color: cs.onSurface.withValues(alpha: 0.5),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: cs.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
