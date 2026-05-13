import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:firebase_database/firebase_database.dart';
import '../data/mock_data.dart';
import '../models/bin_data.dart';
import '../theme/app_theme.dart';
import '../widgets/status_overview.dart';
import '../widgets/smart_map.dart';
import '../widgets/fleet_list.dart';
import '../widgets/control_station.dart';
import '../main.dart';
import '../services/app_mode.dart';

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
  int get activeView => widget.activeViewIndex.clamp(0, 3).toInt();
  String? _controlBinId;
  String? _mapBinId;
  
  // Track previous bin states to detect changes for real-time notifications
  final Map<String, String> _previousBinStates = {};

  // Các thùng không còn sử dụng, cần ẩn đi khỏi web
  static const List<String> _hiddenBinIds = [
    'BSFL_BIN_01',
    'BSFL_BIN_02',
    'BSFL_BIN_03',
    'BSFL_BIN_05',
  ];

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 768;

    if (!_supportsRealtimeDatabase()) {
      return _buildDashboardView(isMobile: isMobile, bins: MockData.bins);
    }

    return StreamBuilder<DatabaseEvent>(
      stream: FirebaseDatabase.instance.ref('devices').onValue,
      builder: (context, snapshot) {
        final firebaseBins =
            snapshot.hasData
                ? _parseFirebaseBins(snapshot.data?.snapshot.value)
                : const <BinData>[];
        final bins = firebaseBins.isNotEmpty ? firebaseBins : MockData.bins;
        return _buildDashboardView(isMobile: isMobile, bins: bins);
      },
    );
  }

  Widget _buildDashboardView({
    required bool isMobile,
    required List<BinData> bins,
  }) {
    if (activeView == 1) {
      final isAdmin = AppMode.instance.isAdmin;
      return Padding(
        padding: EdgeInsets.all(isMobile ? 12 : 24),
        child: SmartMap(
          bins: bins,
          isAdmin: isAdmin,
          initialBinId: _mapBinId,
          onNavigateToControl: (binId) {
            setState(() => _controlBinId = binId);
            widget.onViewChanged(3);
          },
        ),
      );
    }

    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 12 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (activeView == 0) ...[
            StatusOverview(bins: bins),
            SizedBox(height: isMobile ? 16 : 24),
          ],
          _buildPageContent(isMobile, bins),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildPageContent(bool isMobile, List<BinData> bins) {
    switch (activeView) {
      case 0:
        return _buildDashboardHome(isMobile, bins);
      case 2:
        return FleetList(
          bins: bins,
          onNavigateToControl: (binId) {
            setState(() => _controlBinId = binId);
            widget.onViewChanged(3);
          },
        );
      case 3:
        return ControlStation(
          bins: bins,
          initialBinId: _controlBinId,
          isAdmin: AppMode.instance.isAdmin,
        );
      default:
        return _buildDashboardHome(isMobile, bins);
    }
  }

  Widget _buildDashboardHome(bool isMobile, List<BinData> bins) {
    return _buildQuickSummary(bins);
  }

  bool _supportsRealtimeDatabase() {
    if (kIsWeb) return true;
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS;
  }

  Map<String, dynamic> _toStringDynamicMap(dynamic value) {
    if (value is! Map) return const <String, dynamic>{};
    return value.map((key, val) => MapEntry(key.toString(), val));
  }

  String _asString(dynamic value, {String fallback = ''}) {
    if (value == null) return fallback;
    final str = value.toString().trim();
    return str.isEmpty ? fallback : str;
  }

  int _asInt(dynamic value, {int fallback = 0}) {
    if (value == null) return fallback;
    if (value is int) return value;
    if (value is double) return value.round();
    return int.tryParse(value.toString()) ?? fallback;
  }

  double _asDouble(dynamic value, {double fallback = 0}) {
    if (value == null) return fallback;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    return double.tryParse(value.toString()) ?? fallback;
  }

  bool _asBool(dynamic value, {bool fallback = false}) {
    if (value == null) return fallback;
    if (value is bool) return value;
    final normalized = value.toString().toLowerCase();
    if (normalized == 'true') return true;
    if (normalized == 'false') return false;
    return fallback;
  }

  double _fallbackLat(String seed) {
    final hash = seed.codeUnits.fold<int>(0, (acc, x) => acc + x);
    return 16.0544 + ((hash % 20) - 10) / 1000.0;
  }

  double _fallbackLng(String seed) {
    final hash = seed.codeUnits.fold<int>(0, (acc, x) => acc + x * 3);
    return 108.2022 + ((hash % 20) - 10) / 1000.0;
  }

  BinData _binFromDeviceNode(
    String deviceKey,
    Map<String, dynamic> deviceData,
  ) {
    final current = _toStringDynamicMap(deviceData['current_bin_status']);
    final deviceInfo = _toStringDynamicMap(current['device']);
    final measurements = _toStringDynamicMap(current['measurements']);
    final status = _toStringDynamicMap(current['status']);
    final locationNode = _toStringDynamicMap(current['location']);

    final id = _asString(deviceInfo['id'], fallback: deviceKey);
    final temp = _asDouble(measurements['temperature']);
    final co2 = _asInt(measurements['co2']);
    final gasSensor = _toStringDynamicMap(current['gas_sensor']);
    final methaneNode = _toStringDynamicMap(gasSensor['methane']);

    final methane = _asDouble(
      methaneNode['ch4_ppm'] ??
          measurements['methane_ppm'] ??
          measurements['methane'] ??
          measurements['metan'],
    );
    final humidity = _asDouble(measurements['humidity']);
    final soilMoisture =
        _asInt(measurements['soil_moisture']).clamp(0, 100).toInt();

    final fillLevelStr = _asString(status['fill_level'], fallback: 'normal');
    int fill = 0;
    switch (fillLevelStr) {
      case 'normal':
        fill = 25;
        break;
      case 'near_full':
        fill = 75;
        break;
      case 'full':
        fill = 100;
        break;
      case 'overload':
        fill = 110;
        break;
      default:
        fill = 0;
    }
    final computedStatus = fillLevelStr;

    final rootLocationNode = _toStringDynamicMap(deviceData['location']);

    final lastRaw = _asString(
      status['last_update'],
      fallback: _asString(current['updated_at']),
    );
    final lastUpdate =
        lastRaw.isEmpty || lastRaw == '/.sv' ? 'Realtime' : lastRaw;
    final lat = _asDouble(
      rootLocationNode['lat'] ??
          rootLocationNode['latitude'] ??
          current['lat'] ??
          current['latitude'] ??
          deviceData['lat'] ??
          deviceData['latitude'],
      fallback: _fallbackLat(id),
    );
    final lng = _asDouble(
      rootLocationNode['lng'] ??
          rootLocationNode['longitude'] ??
          current['lng'] ??
          current['longitude'] ??
          deviceData['lng'] ??
          deviceData['longitude'],
      fallback: _fallbackLng(id),
    );
    final locationName = _asString(
      locationNode['name'],
      fallback: _asString(locationNode['label'], fallback: 'Device $id'),
    );
    final zone = _asString(locationNode['zone'], fallback: 'ESP32');

    return BinData(
      id: id,
      name: id,
      location: locationName,
      zone: zone,
      lat: lat,
      lng: lng,
      status: computedStatus,
      fill: fill,
      temp: temp,
      co2: co2,
      metan: methane,
      humidity: humidity,
      lastUpdate: lastUpdate,
    );
  }

  List<BinData> _parseFirebaseBins(dynamic rawValue) {
    if (rawValue is Map) {
      final root = _toStringDynamicMap(rawValue);
      final bins = <BinData>[];

      root.forEach((key, value) {
        // Ẩn các thùng không còn sử dụng
        if (_hiddenBinIds.contains(key)) return;

        final node = _toStringDynamicMap(value);
        if (node.isEmpty) return;

        if (node.containsKey('current_bin_status')) {
          bins.add(_binFromDeviceNode(key, node));
          return;
        }

        final bin = BinData.fromMap(node, fallbackId: key);
        // Kiểm tra ID một lần nữa nếu nó nằm trong field của node
        if (_hiddenBinIds.contains(bin.id)) return;

        bins.add(bin);
      });

      bins.sort((a, b) => a.id.compareTo(b.id));
      _checkForStateChanges(bins);
      return bins;
    }

    if (rawValue is List) {
      final bins = <BinData>[];
      for (var i = 0; i < rawValue.length; i++) {
        final node = _toStringDynamicMap(rawValue[i]);
        if (node.isEmpty) continue;
        final bin = BinData.fromMap(node, fallbackId: 'BIN-${i + 1}');
        if (_hiddenBinIds.contains(bin.id)) continue;
        bins.add(bin);
      }
      bins.sort((a, b) => a.id.compareTo(b.id));
      _checkForStateChanges(bins);
      return bins;
    }

    return const <BinData>[];
  }

  void _checkForStateChanges(List<BinData> newBins) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      
      for (final bin in newBins) {
        final oldStatus = _previousBinStates[bin.id];
        
        if (oldStatus != null && oldStatus != bin.status) {
          if (bin.status == 'near_full') {
            globalNotificationService.showNotification(
              NotificationItem(
                id: '${bin.id}_near_${DateTime.now().millisecondsSinceEpoch}',
                title: '${bin.id}: Sắp đầy rác',
                message: 'Thùng đã đạt ${bin.fill}% sức chứa, cần chuẩn bị nhân sự.',
                type: 'warning',
              ),
            );
          } else if (bin.status == 'full') {
            globalNotificationService.showNotification(
              NotificationItem(
                id: '${bin.id}_full_${DateTime.now().millisecondsSinceEpoch}',
                title: '${bin.id}: Đã đầy rác',
                message: 'Yêu cầu thu gom ngay lập tức.',
                type: 'critical',
              ),
            );
          } else if (bin.status == 'overload') {
            globalNotificationService.showNotification(
              NotificationItem(
                id: '${bin.id}_overload_${DateTime.now().millisecondsSinceEpoch}',
                title: '${bin.id}: Quá tải!',
                message: 'Mức rác tràn ra ngoài, xử lý khẩn cấp.',
                type: 'overload',
              ),
            );
          }
        }
        
        _previousBinStates[bin.id] = bin.status;
      }
    });
  }

  /// Widget tổng hợp nhanh cho trang Tổng Quan
  Widget _buildQuickSummary(List<BinData> bins) {
    final cs = Theme.of(context).colorScheme;
    final recentAlerts =
        bins
            .where((b) => b.status == 'warning' || b.status == 'critical')
            .toList();
    final scheduleBins = List<BinData>.from(bins)
      ..sort((a, b) => b.fill.compareTo(a.fill));
    final upcoming = scheduleBins.take(3).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
          style: TextStyle(fontSize: 14, color: cs.onSurface.withOpacity(0.5)),
        ),
        const SizedBox(height: 20),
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
                  Icon(
                    Icons.notifications_active_outlined,
                    size: 18,
                    color: AppColors.statusWarning,
                  ),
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
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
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
              if (recentAlerts.isEmpty)
                Text(
                  'Không có thùng cảnh báo',
                  style: TextStyle(
                    fontSize: 12,
                    color: cs.onSurface.withValues(alpha: 0.5),
                  ),
                )
              else
                ...recentAlerts.map((bin) => _alertBinRow(cs, bin)),
            ],
          ),
        ),
        const SizedBox(height: 16),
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
                  Icon(
                    Icons.calendar_month_outlined,
                    size: 18,
                    color: cs.primary,
                  ),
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
              if (upcoming.isEmpty)
                Text(
                  'Chưa có dữ liệu lịch thu gom',
                  style: TextStyle(
                    fontSize: 12,
                    color: cs.onSurface.withValues(alpha: 0.5),
                  ),
                )
              else
                ...upcoming.asMap().entries.map((entry) {
                  final index = entry.key;
                  final bin = entry.value;
                  final location =
                      bin.location.trim().isNotEmpty ? bin.location : bin.name;
                  return Column(
                    children: [
                      if (index > 0)
                        Divider(color: cs.outline.withOpacity(0.3), height: 16),
                      _scheduleRow(
                        cs,
                        bin.id,
                        location,
                        _scheduleLabel(index),
                        _statusColor(bin.status),
                      ),
                    ],
                  );
                }),
            ],
          ),
        ),
      ],
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'critical':
        return AppColors.statusCritical;
      case 'warning':
        return AppColors.statusWarning;
      case 'inactive':
        return const Color(0xFF9E9E9E);
      default:
        return AppColors.statusNormal;
    }
  }

  String _scheduleLabel(int index) {
    switch (index) {
      case 0:
        return 'Uu tien 1 - Hom nay';
      case 1:
        return 'Uu tien 2 - Hom nay';
      default:
        return 'Uu tien tiep theo';
    }
  }

  Widget _alertBinRow(ColorScheme cs, BinData bin) {
    final statusColor = _statusColor(bin.status);
    final statusLabel =
        bin.status == 'critical'
            ? 'Da day rac'
            : (bin.status == 'warning'
                ? 'Gan day'
                : (bin.status == 'inactive'
                    ? 'Ngung hoat dong'
                    : 'Binh thuong'));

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
                Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.only(top: 6),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: statusColor,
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
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 1,
                            ),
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
                Icon(
                  Icons.chevron_right,
                  size: 18,
                  color: cs.onSurface.withValues(alpha: 0.3),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Dòng lịch thu gom
  Widget _scheduleRow(
    ColorScheme cs,
    String binId,
    String location,
    String time,
    Color statusColor,
  ) {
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
                  child: Icon(
                    Icons.delete_outline,
                    size: 18,
                    color: statusColor,
                  ),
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
                ),
                Icon(
                  Icons.chevron_right,
                  size: 18,
                  color: cs.onSurface.withValues(alpha: 0.3),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
