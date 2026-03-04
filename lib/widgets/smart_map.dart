import 'package:flutter/material.dart';
import '../data/mock_data.dart';
import '../models/bin_data.dart';
import '../theme/app_theme.dart';

class SmartMap extends StatefulWidget {
  final void Function(String binId)? onNavigateToControl;

  const SmartMap({super.key, this.onNavigateToControl});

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
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 768;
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
      child: LayoutBuilder(
        builder: (context, constraints) {
          final mapWidth = constraints.maxWidth;
          // Map chiếm hết chiều cao available, tối thiểu 300
          final mapHeight = constraints.maxHeight > 0
              ? constraints.maxHeight
              : (isMobile ? 400.0 : 500.0);

          return SizedBox(
            width: mapWidth,
            height: mapHeight,
            child: Stack(
              children: [
                // ── Map background ──
                Positioned.fill(
                  child: Container(
                    color: cs.surfaceContainerHighest,
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.map_outlined,
                              size: isMobile ? 48 : 64,
                              color: cs.onSurface.withValues(alpha: 0.15)),
                          const SizedBox(height: 16),
                          Text(
                            'Bản Đồ Thông Minh Thành Phố Đà Nẵng',
                            style: TextStyle(
                              fontSize: isMobile ? 12 : 14,
                              color: cs.onSurface.withValues(alpha: 0.5),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Trực quan hóa vị trí tương tác',
                            style: TextStyle(
                              fontSize: isMobile ? 10 : 12,
                              color: cs.onSurface.withValues(alpha: 0.4),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // ── Bin markers with ripple ──
                ...bins.map((bin) {
                  final isInactive = bin.status == 'inactive';
                  final statusColor = _getStatusColor(bin.status);
                  final markerSize = isMobile ? 36.0 : 48.0;
                  final dotSize = isMobile ? 28.0 : 36.0;
                  final innerDot = isMobile ? 6.0 : 8.0;

                  return Positioned(
                    left: bin.posLeft * mapWidth - markerSize / 2,
                    top: bin.posTop * mapHeight - markerSize / 2,
                    child: GestureDetector(
                      onTap: () => setState(() => selectedBinId = bin.id),
                      child: SizedBox(
                        width: markerSize,
                        height: markerSize,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // Ripple animation
                            if (!isInactive)
                              AnimatedBuilder(
                                animation: _rippleAnimation,
                                builder: (context, child) {
                                  return Container(
                                    width: markerSize *
                                        (0.6 + _rippleAnimation.value * 0.4),
                                    height: markerSize *
                                        (0.6 + _rippleAnimation.value * 0.4),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: statusColor.withValues(
                                            alpha: 0.4 *
                                                (1 -
                                                    _rippleAnimation.value)),
                                        width: 2,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            // Outer circle
                            Container(
                              width: dotSize,
                              height: dotSize,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: statusColor.withValues(alpha: 0.15),
                                border: Border.all(
                                  color: statusColor,
                                  width: 2,
                                ),
                              ),
                              child: Center(
                                child: isInactive
                                    ? Icon(
                                        Icons.wifi_off,
                                        size: isMobile ? 14 : 18,
                                        color: statusColor,
                                      )
                                    : Container(
                                        width: innerDot,
                                        height: innerDot,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: statusColor,
                                        ),
                                      ),
                              ),
                            ),
                            // Selected ring
                            if (selectedBinId == bin.id)
                              Container(
                                width: markerSize,
                                height: markerSize,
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

                // ── Popup overlay ──
                if (selectedBin != null)
                  _buildPopupOverlay(selectedBin, cs, isMobile, mapWidth, mapHeight),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Popup overlay hiển thị trên map
  Widget _buildPopupOverlay(
      BinData bin, ColorScheme cs, bool isMobile, double mapWidth, double mapHeight) {
    final isInactive = bin.status == 'inactive';
    final popupWidth = isMobile
        ? mapWidth - 24 // full width trừ padding 2 bên
        : 320.0;

    final popup = ColorFiltered(
      colorFilter: isInactive
          ? const ColorFilter.mode(Colors.grey, BlendMode.saturation)
          : const ColorFilter.mode(Colors.transparent, BlendMode.dst),
      child: Container(
        width: popupWidth,
        constraints: BoxConstraints(
          maxHeight: isMobile ? mapHeight * 0.6 : mapHeight * 0.85,
        ),
        decoration: BoxDecoration(
          color: cs.surface.withValues(alpha: 0.97),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: cs.outline.withValues(alpha: 0.4)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(isMobile ? 14 : 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'THÙNG ĐÃ CHỌN',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: cs.onSurface.withValues(alpha: 0.5),
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                bin.id,
                                style: TextStyle(
                                  fontSize: isMobile ? 15 : 18,
                                  fontWeight: FontWeight.w600,
                                  color: cs.onSurface,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                color: _getStatusColor(bin.status)
                                    .withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                _getStatusLabel(bin.status),
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: _getStatusColor(bin.status),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => setState(() => selectedBinId = null),
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: Icon(Icons.close, size: 18, color: cs.onSurface),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Tên thùng
              Text(
                bin.name,
                style: TextStyle(
                  fontSize: isMobile ? 12 : 14,
                  fontWeight: FontWeight.w500,
                  color: cs.onSurface,
                ),
              ),
              const SizedBox(height: 10),

              // Fill level
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Mức Độ Đầy',
                      style: TextStyle(
                          fontSize: 11,
                          color: cs.onSurface.withValues(alpha: 0.5))),
                  Text('${bin.fill}%',
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: cs.onSurface)),
                ],
              ),
              const SizedBox(height: 5),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: bin.fill / 100.0,
                  minHeight: 5,
                  backgroundColor: cs.outline.withValues(alpha: 0.3),
                  valueColor:
                      AlwaysStoppedAnimation(_getStatusColor(bin.status)),
                ),
              ),
              const SizedBox(height: 12),

              // Data grid — 2 cột
              // Data grid — 2 cột (using Flex instead of GridView to avoid height overflow)
              Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _DataTile(
                          icon: Icons.thermostat_outlined,
                          label: 'Nhiệt Độ',
                          value: '${bin.temp}°C',
                          cs: cs,
                          isMobile: isMobile,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: _DataTile(
                          label: 'CO₂',
                          value: '${bin.co2} ppm',
                          cs: cs,
                          isMobile: isMobile,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: _DataTile(
                          label: 'Khí Metan',
                          value: '${bin.metan} ppm',
                          cs: cs,
                          isMobile: isMobile,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: _DataTile(
                          icon: Icons.info_outline,
                          label: 'Trạng Thái',
                          value: _getStatusLabel(bin.status),
                          cs: cs,
                          isMobile: isMobile,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // View details
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    final binId = bin.id;
                    setState(() => selectedBinId = null);
                    widget.onNavigateToControl?.call(binId);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: cs.primary,
                    foregroundColor: cs.onPrimary,
                    padding: EdgeInsets.symmetric(
                        vertical: isMobile ? 10 : 12),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                    elevation: 0,
                  ),
                  child: Text('Xem Chi Tiết',
                      style: TextStyle(
                          fontSize: isMobile ? 12 : 14,
                          fontWeight: FontWeight.w500)),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    // Vị trí popup
    if (isMobile) {
      // Mobile: bottom center
      return Positioned(
        left: 12,
        right: 12,
        bottom: 12,
        child: popup,
      );
    } else {
      // Desktop: right side
      return Positioned(
        right: 16,
        top: 16,
        child: popup,
      );
    }
  }
}

class _DataTile extends StatelessWidget {
  final IconData? icon;
  final String label;
  final String value;
  final ColorScheme cs;
  final bool isMobile;

  const _DataTile({
    this.icon,
    required this.label,
    required this.value,
    required this.cs,
    this.isMobile = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 8 : 10),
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
                Icon(icon, size: 11, color: cs.onSurface.withValues(alpha: 0.5)),
                const SizedBox(width: 3),
              ],
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: isMobile ? 9 : 11,
                    color: cs.onSurface.withValues(alpha: 0.5),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: TextStyle(
              fontSize: isMobile ? 12 : 14,
              fontWeight: FontWeight.w600,
              color: cs.onSurface,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
