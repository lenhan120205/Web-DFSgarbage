import 'dart:ui';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../data/mock_data.dart';
import '../models/bin_data.dart';
import '../theme/app_theme.dart';

class ControlStation extends StatefulWidget {
  final String? initialBinId;

  const ControlStation({super.key, this.initialBinId});

  @override
  State<ControlStation> createState() => _ControlStationState();
}

class _ControlStationState extends State<ControlStation> {
  bool ventilation = true;
  bool wasteFilter = true;
  late String selectedBin;

  @override
  void initState() {
    super.initState();
    selectedBin = (widget.initialBinId != null && binData.containsKey(widget.initialBinId))
        ? widget.initialBinId!
        : 'BIN-002';
  }

  @override
  void didUpdateWidget(covariant ControlStation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialBinId != null &&
        widget.initialBinId != oldWidget.initialBinId &&
        binData.containsKey(widget.initialBinId)) {
      setState(() => selectedBin = widget.initialBinId!);
    }
  }

  final Map<String, Map<String, dynamic>> binData = {
    'BIN-001': {
      'name': 'Khu Vực Đường Chính',
      'temp': 28.5,
      'humidity': 55,
      'co2': 245,
      'metan': 0.3,
      'lastMaintenance': '2024-01-20',
      'nextMaintenance': '2024-02-20',
    },
    'BIN-002': {
      'name': 'Khu Vực Chợ Trung Tâm',
      'temp': 31.2,
      'humidity': 65,
      'co2': 412,
      'metan': 0.8,
      'lastMaintenance': '2024-02-15',
      'nextMaintenance': '2024-03-15',
    },
    'BIN-003': {
      'name': 'Khu Vực Cảng',
      'temp': 26.8,
      'humidity': 70,
      'co2': 198,
      'metan': 0.2,
      'lastMaintenance': '2024-02-10',
      'nextMaintenance': '2024-03-10',
    },
    'BIN-004': {
      'name': 'Khu Vực Công Nghiệp',
      'temp': 34.1,
      'humidity': 80,
      'co2': 612,
      'metan': 2.1,
      'lastMaintenance': '2024-01-30',
      'nextMaintenance': '2024-02-28',
    },
  };

  Map<String, dynamic> get currentBin => binData[selectedBin] ?? binData['BIN-002']!;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final bin = currentBin;
    final screenWidth = MediaQuery.of(context).size.width;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Title
        Text(
          'Trạm Điều Khiển',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: cs.onSurface,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Giám sát và quản lý hoạt động thùng',
          style: TextStyle(
            fontSize: 14,
            color: cs.onSurface.withOpacity(0.5),
          ),
        ),
        const SizedBox(height: 20),

        // Bin selection
        _buildCard(
          cs,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'CHỌN THÙNG',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: cs.onSurface.withOpacity(0.5),
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: cs.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: cs.outline.withOpacity(0.5)),
                ),
                child: DropdownButton<String>(
                  value: selectedBin,
                  isExpanded: true,
                  underline: const SizedBox(),
                  dropdownColor: cs.surface,
                  style: TextStyle(fontSize: 14, color: cs.onSurface),
                  items: ['BIN-001', 'BIN-002', 'BIN-003', 'BIN-004']
                      .map((id) => DropdownMenuItem(value: id, child: Text(id)))
                      .toList(),
                  onChanged: (v) => setState(() => selectedBin = v!),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Camera feed with capture button
        _buildCard(
          cs,
          padding: EdgeInsets.zero,
          child: LayoutBuilder(
            builder: (context, camConstraints) {
              final camHeight = camConstraints.maxWidth < 500 ? 160.0 : 200.0;
              return SizedBox(
                height: camHeight,
                child: Stack(
                  children: [
                    Container(
                      height: camHeight,
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.videocam_outlined, size: 48,
                                color: cs.onSurface.withOpacity(0.2)),
                            const SizedBox(height: 8),
                            Text(
                              'Luồng Camera',
                              style: TextStyle(
                                fontSize: 14,
                                color: cs.onSurface.withOpacity(0.5),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              bin['name'] as String,
                              style: TextStyle(
                                fontSize: 12,
                                color: cs.onSurface.withOpacity(0.4),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
              // Nút chụp hình - Glassmorphism
              Positioned(
                bottom: 12,
                right: 12,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: Material(
                      color: Colors.white.withOpacity(0.2),
                      child: InkWell(
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Đã chụp hình $selectedBin'),
                              behavior: SnackBarBehavior.floating,
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        },
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.3),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.camera_alt_outlined, size: 18,
                                  color: cs.onSurface),
                              const SizedBox(width: 8),
                              Text(
                                'Chụp Hình',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: cs.onSurface,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              // Live indicator
              Positioned(
                top: 12,
                left: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.statusCritical.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.circle, size: 6, color: Colors.white),
                      SizedBox(width: 4),
                      Text(
                        'TRỰC TIẾP',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),

        // Environmental data grid — responsive
        LayoutBuilder(
          builder: (context, constraints) {
            final isMobileEnv = constraints.maxWidth < 500;
            final spacing = isMobileEnv ? 10.0 : 16.0;

            Widget buildRow(List<Widget> cards) {
              return Row(
                children: cards
                    .map((c) => Expanded(child: c))
                    .expand((e) => [e, SizedBox(width: spacing)])
                    .toList()
                  ..removeLast(),
              );
            }

            final cards = [
              _envCard(cs, Icons.thermostat_outlined, 'Nhiệt Độ',
                  '${bin['temp']}°C', 'Số đo hiện tại',
                  AppColors.statusNormal, isMobileEnv),
              _envCard(cs, Icons.water_drop_outlined, 'Độ Ẩm',
                  '${bin['humidity']}%', 'Độ ẩm không khí',
                  AppColors.statusNormal, isMobileEnv),
              _envCard(cs, Icons.cloud_outlined, 'CO₂',
                  '${bin['co2']}', 'PPM',
                  AppColors.statusNormal, isMobileEnv),
              _envCard(cs, Icons.science_outlined, 'Khí Metan',
                  '${bin['metan']}', 'PPM',
                  AppColors.statusWarning, isMobileEnv),
            ];

            if (isMobileEnv) {
              return Column(
                children: [
                  buildRow([cards[0], cards[1]]),
                  SizedBox(height: spacing),
                  buildRow([cards[2], cards[3]]),
                ],
              );
            }
            return buildRow(cards);
          },
        ),
        const SizedBox(height: 16),

        // Statistical Chart
        _buildStatChart(cs, isMobile: screenWidth < 768),
        const SizedBox(height: 16),

        // Control switches - Glassmorphism style — responsive
        LayoutBuilder(
          builder: (context, constraints) {
            final isMobileCtrl = constraints.maxWidth < 500;
            final ventWidget = _glassControlSwitch(
              cs,
              icon: Icons.air,
              iconColor: cs.primary,
              title: 'Hệ Thống Thông Gió',
              subtitle: 'Kiểm soát dòng khí hoạt động',
              isOn: ventilation,
              onLabel: 'Hệ Thống BẬT',
              offLabel: 'Hệ Thống TẮT',
              onToggle: () => setState(() => ventilation = !ventilation),
            );
            final filterWidget = _glassControlSwitch(
              cs,
              icon: Icons.filter_alt_outlined,
              iconColor: AppColors.statusNormal,
              title: 'Bộ Lọc Rác',
              subtitle: 'Hệ thống kiểm soát mùi',
              isOn: wasteFilter,
              onLabel: 'Bộ Lọc BẬT',
              offLabel: 'Bộ Lọc TẮT',
              onToggle: () => setState(() => wasteFilter = !wasteFilter),
            );

            if (isMobileCtrl) {
              return Column(
                children: [
                  ventWidget,
                  const SizedBox(height: 12),
                  filterWidget,
                ],
              );
            }
            return Row(
              children: [
                Expanded(child: ventWidget),
                const SizedBox(width: 16),
                Expanded(child: filterWidget),
              ],
            );
          },
        ),
        const SizedBox(height: 16),

        // Maintenance schedule
        _buildCard(
          cs,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Lịch Bảo Trì',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: cs.onSurface,
                ),
              ),
              const SizedBox(height: 16),
              _maintenanceRow(cs, 'Bảo Trì Lần Cuối',
                  bin['lastMaintenance'] as String, cs.onSurface.withOpacity(0.5)),
              Divider(color: cs.outline.withOpacity(0.3), height: 24),
              _maintenanceRow(cs, 'Lịch Tiếp Theo',
                  bin['nextMaintenance'] as String, AppColors.statusWarning),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCard(ColorScheme cs, {required Widget child, EdgeInsets? padding}) {
    return Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: cs.outline.withOpacity(0.5)),
      ),
      child: child,
    );
  }

  Widget _envCard(ColorScheme cs, IconData icon, String label, String value,
      String subtext, Color iconColor, bool isMobile) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 12 : 16),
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
              Icon(icon, size: isMobile ? 14 : 16, color: iconColor),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label.toUpperCase(),
                  style: TextStyle(
                    fontSize: isMobile ? 10 : 11,
                    fontWeight: FontWeight.w600,
                    color: cs.onSurface.withOpacity(0.5),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: isMobile ? 20 : 26,
              fontWeight: FontWeight.w600,
              color: cs.onSurface,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtext,
            style: TextStyle(
              fontSize: isMobile ? 10 : 12,
              color: cs.onSurface.withOpacity(0.5),
            ),
          ),
        ],
      ),
    );
  }

  /// Glassmorphism Control Switch - hiệu ứng kính mờ
  Widget _glassControlSwitch(
    ColorScheme cs, {
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required bool isOn,
    required String onLabel,
    required String offLabel,
    required VoidCallback onToggle,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            // Glassmorphism background
            color: isOn
                ? cs.primary.withOpacity(0.06)
                : cs.surface.withOpacity(0.8),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isOn
                  ? cs.primary.withOpacity(0.3)
                  : cs.outline.withOpacity(0.5),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: iconColor.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, size: 22, color: iconColor),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: cs.onSurface,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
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
              const SizedBox(height: 16),
              // Glassmorphism toggle button
              SizedBox(
                width: double.infinity,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  child: ElevatedButton(
                    onPressed: onToggle,
                    style: ElevatedButton.styleFrom(
                      // Trạng thái: xám nhạt → đen sâu khi kích hoạt
                      backgroundColor: isOn
                          ? cs.primary  // Đen sâu khi BẬT
                          : cs.surfaceContainerHighest, // Xám nhạt khi TẮT
                      foregroundColor: isOn ? cs.onPrimary : cs.onSurface,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                      elevation: 0,
                    ),
                    child: Text(
                      isOn ? onLabel : offLabel,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _maintenanceRow(ColorScheme cs, String label, String value, Color valueColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 14, color: cs.onSurface),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontFamily: 'monospace',
            color: valueColor,
          ),
        ),
      ],
    );
  }

  /// Biểu đồ thống kê — 3 biểu đồ riêng biệt
  Widget _buildStatChart(ColorScheme cs, {required bool isMobile}) {
    final chartData = MockData.chartData;
    if (chartData.isEmpty) return const SizedBox.shrink();

    final tempSpots = chartData.asMap().entries.map((e) {
      return FlSpot(e.key.toDouble(), e.value.temp);
    }).toList();

    final co2Spots = chartData.asMap().entries.map((e) {
      return FlSpot(e.key.toDouble(), e.value.co2.toDouble());
    }).toList();

    final metanSpots = chartData.asMap().entries.map((e) {
      return FlSpot(e.key.toDouble(), e.value.metan);
    }).toList();

    final charts = [
      _singleChart(
        cs: cs,
        title: 'NHIỆT ĐỘ',
        unit: '°C',
        color: AppColors.statusWarning,
        spots: tempSpots,
        chartData: chartData,
        minY: 20,
        maxY: 40,
        interval: 5,
        isMobile: isMobile,
      ),
      _singleChart(
        cs: cs,
        title: 'CO₂',
        unit: 'ppm',
        color: AppColors.statusNormal,
        spots: co2Spots,
        chartData: chartData,
        minY: 0,
        maxY: 700,
        interval: 100,
        isMobile: isMobile,
      ),
      _singleChart(
        cs: cs,
        title: 'KHÍ METAN',
        unit: 'ppm',
        color: const Color(0xFF9C27B0),
        spots: metanSpots,
        chartData: chartData,
        minY: 0,
        maxY: 3,
        interval: 0.5,
        isMobile: isMobile,
      ),
    ];

    // Desktop: 3 charts cùng 1 hàng, Mobile: xếp chồng
    if (isMobile) {
      return Column(
        children: charts
            .map((c) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: c,
                ))
            .toList(),
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: charts
          .map((c) => Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: c,
                ),
              ))
          .toList(),
    );
  }

  Widget _singleChart({
    required ColorScheme cs,
    required String title,
    required String unit,
    required Color color,
    required List<FlSpot> spots,
    required List<ChartPoint> chartData,
    required double minY,
    required double maxY,
    required double interval,
    required bool isMobile,
  }) {
    return _buildCard(
      cs,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration:
                    BoxDecoration(shape: BoxShape.circle, color: color),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '$title ($unit)',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: cs.onSurface.withValues(alpha: 0.6),
                    letterSpacing: 0.5,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: isMobile ? 180 : 200,
            width: double.infinity,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: interval,
                  getDrawingHorizontalLine: (value) {
                    return FlLine(
                      color: cs.outline.withValues(alpha: 0.15),
                      strokeWidth: 1,
                    );
                  },
                ),
                titlesData: FlTitlesData(
                  show: true,
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: interval,
                      reservedSize: 36,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          value % 1 == 0
                              ? value.toInt().toString()
                              : value.toStringAsFixed(1),
                          style: TextStyle(
                            color: cs.onSurface.withValues(alpha: 0.5),
                            fontSize: 9,
                          ),
                        );
                      },
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 22,
                      interval: 1,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index < 0 || index >= chartData.length) {
                          return const SizedBox();
                        }
                        // Chỉ hiển thị label chẵn để tránh chồng chéo
                        if (index % 2 != 0 && index != chartData.length - 1) {
                          return const SizedBox();
                        }
                        return Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            chartData[index].time,
                            style: TextStyle(
                              color: cs.onSurface.withValues(alpha: 0.5),
                              fontSize: 9,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                minX: 0,
                maxX: (chartData.length - 1).toDouble(),
                minY: minY,
                maxY: maxY,
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    color: color,
                    barWidth: 2.5,
                    isStrokeCapRound: true,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) {
                        return FlDotCirclePainter(
                          radius: 3,
                          color: color,
                          strokeWidth: 1.5,
                          strokeColor: Colors.white,
                        );
                      },
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      color: color.withValues(alpha: 0.08),
                    ),
                  ),
                ],
                lineTouchData: LineTouchData(
                  touchTooltipData: LineTouchTooltipData(
                    getTooltipItems: (touchedSpots) {
                      return touchedSpots.map((spot) {
                        final idx = spot.x.toInt();
                        final time =
                            idx >= 0 && idx < chartData.length
                                ? chartData[idx].time
                                : '';
                        return LineTooltipItem(
                          '$time\n${spot.y % 1 == 0 ? spot.y.toInt().toString() : spot.y.toStringAsFixed(1)} $unit',
                          TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        );
                      }).toList();
                    },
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

