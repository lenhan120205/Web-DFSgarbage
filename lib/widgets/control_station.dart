import 'dart:async';
import 'dart:convert';
import 'dart:ui';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import '../data/mock_data.dart';
import '../models/bin_data.dart';
import '../theme/app_theme.dart';
import '../screens/camera_history_screen.dart';

class ControlStation extends StatefulWidget {
  final String? initialBinId;
  final List<BinData> bins;
  final bool isAdmin;

  const ControlStation({
    super.key,
    this.initialBinId,
    this.bins = MockData.bins,
    this.isAdmin = true,
  });

  @override
  State<ControlStation> createState() => _ControlStationState();
}

class _ControlStationState extends State<ControlStation> {
  bool ventilation = true;
  bool wasteFilter = true;
  late String selectedBin;

  String _chartTimeRange = 'Day'; // 'Day', 'Week', 'Month'

  // Relay states (ch1=sàn phân, ch2=quạt thông gió, ch3=phun nước vi sinh)
  bool _ch1 = false;
  bool _ch2 = false;
  bool _ch3 = false;

  // Camera states
  bool _captureRequest = false;
  String? _latestJpegBase64;
  StreamSubscription<DatabaseEvent>? _commandSub;
  StreamSubscription<DatabaseEvent>? _cameraDataSub;

  // Bin Status states
  String? _fillLevel;
  String? _lastUpdate;
  double? _liveMethane;
  StreamSubscription<DatabaseEvent>? _statusSub;
  StreamSubscription<DatabaseEvent>? _methaneSub;

  @override
  void dispose() {
    _commandSub?.cancel();
    _cameraDataSub?.cancel();
    _statusSub?.cancel();
    _methaneSub?.cancel();
    super.dispose();
  }

  /// Ghi trạng thái relay lên Firebase
  Future<void> _setRelay(String channel, bool value) async {
    try {
      await FirebaseDatabase.instance
          .ref('devices/$selectedBin/commands/$channel')
          .set(value);
    } catch (e) {
      debugPrint('Relay write error: $e');
    }
  }

  /// Ghi yêu cầu chụp hình lên Firebase
  Future<void> _requestCapture(String binId) async {
    try {
      await FirebaseDatabase.instance
          .ref('devices/$binId/commands/capture_now')
          .set(true);
    } catch (e) {
      debugPrint('Capture request error: $e');
    }
  }

  /// Lắng nghe trạng thái commands (relays + camera) từ Firebase
  void _listenCommands(String binId) {
    _commandSub?.cancel();
    _commandSub = FirebaseDatabase.instance
        .ref('devices/$binId/commands')
        .onValue
        .listen((event) {
      final data = event.snapshot.value;
      if (data is Map && mounted) {
        setState(() {
          // Relays (relay_1, relay_2, relay_3, relay_4 directly under commands)
          _ch1 = (data['relay_1'] as bool?) ?? false;
          _ch2 = (data['relay_2'] as bool?) ?? false;
          _ch3 = (data['relay_3'] as bool?) ?? false;

          // Camera (capture_now directly under commands)
          _captureRequest = (data['capture_now'] as bool?) ?? false;
        });
      }
    });

    _listenCameraData(binId);
    _listenBinStatus(binId);
    _listenMethane(binId);
  }

  /// Lắng nghe trạng thái thùng rác (fill_level, last_update)
  void _listenBinStatus(String binId) {
    _statusSub?.cancel();
    
    // Reset state early when switching bins
    setState(() {
      _fillLevel = null;
      _lastUpdate = null;
    });

    _statusSub = FirebaseDatabase.instance
        .ref('devices/$binId/current_bin_status/status')
        .onValue
        .listen((event) {
      final data = event.snapshot.value;
      if (data is Map && mounted) {
        final newFillLevel = data['fill_level'] as String?;
        final currentLastUpdate = data['last_update'] as String?;

        if (newFillLevel != null && _fillLevel != null && newFillLevel != _fillLevel) {
          // Changed fill level! Update Firebase with current mobile time.
          final now = DateTime.now();
          final formattedTime = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')} ${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}';
          
          FirebaseDatabase.instance
              .ref('devices/$binId/current_bin_status/status/last_update')
              .set(formattedTime);
          
          setState(() {
            _fillLevel = newFillLevel;
            _lastUpdate = formattedTime;
          });
        } else {
          setState(() {
            if (newFillLevel != null) _fillLevel = newFillLevel;
            if (currentLastUpdate != null) _lastUpdate = currentLastUpdate;
          });
        }
      }
    });
  }

  /// Lắng nghe khí Metan (ch4_ppm) từ Firebase
  void _listenMethane(String binId) {
    _methaneSub?.cancel();
    
    setState(() {
      _liveMethane = null;
    });

    _methaneSub = FirebaseDatabase.instance
        .ref('devices/$binId/current_bin_status/gas_sensor/methane/ch4_ppm')
        .onValue
        .listen((event) {
      final data = event.snapshot.value;
      if (mounted) {
        setState(() {
          if (data is num) {
            _liveMethane = data.toDouble();
          } else if (data is String) {
            _liveMethane = double.tryParse(data);
          }
        });
      }
    });
  }

  /// Lắng nghe ảnh camera từ Firebase
  void _listenCameraData(String binId) {
    _cameraDataSub?.cancel();
    
    // Clear the previous bin's image
    setState(() {
      _latestJpegBase64 = null;
    });

    _cameraDataSub = FirebaseDatabase.instance
        .ref('devices/$binId/current_bin_status/camera/latest_jpeg')
        .onValue
        .listen((event) async {
      final data = event.snapshot.value;
      if (mounted) {
        setState(() {
          if (data is String && data.isNotEmpty) {
            _latestJpegBase64 = data;
          } else {
            _latestJpegBase64 = null;
          }
        });
      }

      // Logic ánh xạ sang camera_history
      if (data is String && data.isNotEmpty) {
        try {
          final snap = await FirebaseDatabase.instance
              .ref('camera_history/$binId')
              .orderByChild('timestamp')
              .limitToLast(1)
              .get();

          bool isNew = true;
          if (snap.exists && snap.value is Map) {
            final items = snap.value as Map;
            final lastItem = items.values.first;
            if (lastItem['image'] == data) {
              isNew = false;
            }
          }

          if (isNew) {
            await FirebaseDatabase.instance
                .ref('camera_history/$binId')
                .push()
                .set({
              'image': data,
              'timestamp': DateTime.now().millisecondsSinceEpoch,
            });
          }
        } catch (e) {
          debugPrint('Lỗi khi lưu lịch sử camera: $e');
        }
      }
    });
  }

  List<BinData> get _bins =>
      widget.bins.isNotEmpty ? widget.bins : MockData.bins;

  BinData get currentBin {
    return _bins.firstWhere(
      (b) => b.id == selectedBin,
      orElse: () => _bins.first,
    );
  }

  String get _displayLocation {
    final location = currentBin.location.trim();
    if (location.isNotEmpty) return location;
    return currentBin.name;
  }

  String get _lastMaintenance {
    final value = currentBin.lastUpdate.trim();
    return value.isEmpty ? 'Chua co du lieu' : value;
  }

  String get _nextMaintenance {
    final fill = currentBin.fill;
    if (fill >= 90) return 'Can xu ly ngay';
    if (fill >= 70) return 'Trong 24 gio';
    return 'Theo lich dinh ky';
  }

  @override
  void initState() {
    super.initState();
    if (widget.initialBinId != null &&
        _bins.any((bin) => bin.id == widget.initialBinId)) {
      selectedBin = widget.initialBinId!;
    } else {
      selectedBin = _bins.first.id;
    }
    _listenCommands(selectedBin);
  }

  @override
  void didUpdateWidget(covariant ControlStation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialBinId != null &&
        widget.initialBinId != oldWidget.initialBinId &&
        _bins.any((bin) => bin.id == widget.initialBinId)) {
      setState(() => selectedBin = widget.initialBinId!);
      _listenCommands(widget.initialBinId!);
    }

    if (!_bins.any((bin) => bin.id == selectedBin)) {
      setState(() => selectedBin = _bins.first.id);
    }
  }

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
          style: TextStyle(fontSize: 14, color: cs.onSurface.withOpacity(0.5)),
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
                  items:
                      _bins
                          .map(
                            (item) => DropdownMenuItem(
                              value: item.id,
                              child: Text(item.id),
                            ),
                          )
                          .toList(),
                  onChanged: (v) {
                    setState(() => selectedBin = v!);
                    _listenCommands(v!);
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        _buildStatusRow(cs),

        // Camera feed with capture button
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: _buildCard(
              cs,
              padding: EdgeInsets.zero,
              child: AspectRatio(
                aspectRatio: 4 / 3,
                child: Stack(
                  children: [
                    _buildCameraFeed(cs),
                    // Các nút thao tác Camera - Glassmorphism
                    Positioned(
                      bottom: 12,
                      right: 12,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Nút Lịch sử Camera
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                              child: Material(
                                color: Colors.white.withOpacity(0.2),
                                child: InkWell(
                                  onTap: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => CameraHistoryScreen(binId: selectedBin),
                                      ),
                                    );
                                  },
                                  borderRadius: BorderRadius.circular(10),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 10,
                                    ),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: Colors.white.withOpacity(0.3),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.history,
                                          size: 18,
                                          color: cs.onSurface,
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          'Lịch sử',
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
                          const SizedBox(width: 8),
                          // Nút Chụp Hình (Chỉ Admin)
                          if (widget.isAdmin)
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: BackdropFilter(
                                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                                child: Material(
                                  color: Colors.white.withOpacity(0.2),
                                  child: InkWell(
                                    onTap: _captureRequest
                                        ? null
                                        : () {
                                            _requestCapture(selectedBin);
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              SnackBar(
                                                content: Text('Đang gửi yêu cầu chụp hình $selectedBin...'),
                                                behavior: SnackBarBehavior.floating,
                                                duration: const Duration(seconds: 2),
                                              ),
                                            );
                                          },
                                    borderRadius: BorderRadius.circular(10),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 10,
                                      ),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: Colors.white.withOpacity(_captureRequest ? 0.1 : 0.3),
                                        ),
                                        color: _captureRequest ? Colors.black.withOpacity(0.3) : null,
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          if (_captureRequest)
                                            SizedBox(
                                              width: 16,
                                              height: 16,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                valueColor: AlwaysStoppedAnimation<Color>(
                                                  cs.onSurface.withOpacity(0.6),
                                                ),
                                              ),
                                            )
                                          else
                                            Icon(
                                              Icons.camera_alt_outlined,
                                              size: 18,
                                              color: cs.onSurface,
                                            ),
                                          const SizedBox(width: 8),
                                          Text(
                                            _captureRequest ? 'Đang Chụp...' : 'Chụp Hình',
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w500,
                                              color: cs.onSurface.withOpacity(_captureRequest ? 0.6 : 1.0),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    // Live indicator
                    // Positioned(
                    //   top: 12,
                    //   left: 12,
                    //   child: Container(
                    //     padding: const EdgeInsets.symmetric(
                    //       horizontal: 10,
                    //       vertical: 4,
                    //     ),
                    //     decoration: BoxDecoration(
                    //       color: AppColors.statusCritical.withOpacity(0.9),
                    //       borderRadius: BorderRadius.circular(4),
                    //     ),
                    //     child: const Row(
                    //       mainAxisSize: MainAxisSize.min,
                    //       children: [
                    //         Icon(Icons.circle, size: 6, color: Colors.white),
                    //         SizedBox(width: 4),
                    //         Text(
                    //           'TRỰC TIẾP',
                    //           style: TextStyle(
                    //             fontSize: 10,
                    //             fontWeight: FontWeight.w600,
                    //             color: Colors.white,
                    //             letterSpacing: 0.5,
                    //           ),
                    //         ),
                    //       ],
                    //     ),
                    //   ),
                    // ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Environmental data grid — responsive
        LayoutBuilder(
          builder: (context, constraints) {
            final isMobileEnv = constraints.maxWidth < 500;
            final isTabletEnv = constraints.maxWidth >= 500 && constraints.maxWidth < 900;
            final spacing = isMobileEnv ? 10.0 : 16.0;

            Widget buildRow(List<Widget> rowCards) {
              return Row(
                children:
                    rowCards
                        .map((c) => Expanded(child: c))
                        .expand((e) => [e, SizedBox(width: spacing)])
                        .toList()
                      ..removeLast(),
              );
            }

            final cards = [
              // _envCard(
              //   cs,
              //   Icons.thermostat_outlined,
              //   'Nhiệt Độ',
              //   '${bin.temp.toStringAsFixed(1)}°C',
              //   'Nhiệt độ hiện tại',
              //   AppColors.statusNormal,
              //   isMobileEnv,
              // ),
              // _envCard(
              //   cs,
              //   Icons.water_drop_outlined,
              //   'Độ Ẩm',
              //   '${bin.humidity.toStringAsFixed(1)}%',
              //   'Độ ẩm không khí',
              //   AppColors.statusNormal,
              //   isMobileEnv,
              // ),
              // _envCard(
              //   cs,
              //   Icons.cloud_outlined,
              //   'CO₂',
              //   bin.co2.toString(),
              //   'PPM',
              //   AppColors.statusNormal,
              //   isMobileEnv,
              // ),
              _envCard(
                cs,
                Icons.science_outlined,
                'Khí Metan',
                (_liveMethane ?? bin.metan).toStringAsFixed(4),
                'PPM',
                AppColors.statusWarning,
                isMobileEnv,
              ),
              // _envCard(
              //   cs,
              //   Icons.water,
              //   'Độ Ẩm Rác',
              //   '${bin.soilMoisture.toStringAsFixed(1)}%',
              //   'Độ ẩm ủ phân',
              //   AppColors.statusNormal,
              //   isMobileEnv,
              // ),
              _envCard(
                cs,
                Icons.bug_report_outlined,
                'Sâu Canxi',
                bin.wormCount.toString(),
                'Cá thể',
                AppColors.statusNormal,
                isMobileEnv,
              ),
            ];

            // Build rows based on screen width
            List<Widget> rows = [];
            int itemsPerRow = isMobileEnv ? 2 : (isTabletEnv ? 3 : cards.length);
            
            for (int i = 0; i < cards.length; i += itemsPerRow) {
              int end = i + itemsPerRow;
              if (end > cards.length) end = cards.length;
              
              List<Widget> rowCards = cards.sublist(i, end);
              rows.add(buildRow(rowCards));
              if (end < cards.length) {
                rows.add(SizedBox(height: spacing));
              }
            }

            return Column(children: rows);
          },
        ),
        const SizedBox(height: 16),

        // Statistical Chart
        _buildStatChart(cs, bin: bin, isMobile: screenWidth < 768),
        const SizedBox(height: 16),

        // ── ĐIỀU KHIỂN RELAY ────────────────────────────────── (Chỉ Admin)
        if (widget.isAdmin) ...[
          Text(
            'ĐIỀU KHIỂN RELAY',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: cs.onSurface.withOpacity(0.5),
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, constraints) {
              final isMobileCtrl = constraints.maxWidth < 500;

              final ch1Widget = _glassControlSwitch(
                cs,
                icon: Icons.layers_outlined,
                iconColor: const Color(0xFF8B5CF6),
                title: 'Quạt thông gió',
                subtitle: 'Relay CH1 — Bật/tắt quạt',
                isOn: _ch1,
                onLabel: 'Quạt BẬT',
                offLabel: 'Quạt TẮT',
                onToggle: () {
                  final next = !_ch1;
                  setState(() => _ch1 = next);
                  _setRelay('relay_1', next);
                },
              );
              final ch2Widget = _glassControlSwitch(
                cs,
                icon: Icons.air,
                iconColor: cs.primary,
                title: 'Phun vi sinh',
                subtitle: 'Relay CH2 — Bật/tắt phun vi sinh',
                isOn: _ch2,
                onLabel: 'Phun BẬT',
                offLabel: 'Phun TẮT',
                onToggle: () {
                  final next = !_ch2;
                  setState(() => _ch2 = next);
                  _setRelay('relay_2', next);
                },
              );

              if (isMobileCtrl) {
                return Column(
                  children: [
                    ch1Widget,
                    const SizedBox(height: 12),
                    ch2Widget,
                    const SizedBox(height: 12),
                  ],
                );
              }
              return Column(
                children: [
                  Row(
                    children: [
                      Expanded(child: ch1Widget),
                      const SizedBox(width: 16),
                      Expanded(child: ch2Widget),
                      const SizedBox(width: 16),
                    ],
                  ),
                  const SizedBox(height: 12),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
        ],

        // ── HỆ THỐNG PHỤ TRỢ ─────────────────────────────────────────────
        // Text(
        //   'HỆ THỐNG PHỤ TRỢ',
        //   style: TextStyle(
        //     fontSize: 11,
        //     fontWeight: FontWeight.w600,
        //     color: cs.onSurface.withOpacity(0.5),
        //     letterSpacing: 0.5,
        //   ),
        // ),
        // const SizedBox(height: 10),
        // LayoutBuilder(
        //   builder: (context, constraints) {
        //     final isMobileCtrl = constraints.maxWidth < 500;
        //     final ventWidget = _glassControlSwitch(
        //       cs,
        //       icon: Icons.filter_alt_outlined,
        //       iconColor: AppColors.statusWarning,
        //       title: 'Hệ Thống Thông Gió',
        //       subtitle: 'Kiểm soát dòng khí hoạt động',
        //       isOn: ventilation,
        //       onLabel: 'Hệ Thống BẬT',
        //       offLabel: 'Hệ Thống TẮT',
        //       onToggle: () => setState(() => ventilation = !ventilation),
        //     );
        //     final filterWidget = _glassControlSwitch(
        //       cs,
        //       icon: Icons.filter_alt_outlined,
        //       iconColor: AppColors.statusNormal,
        //       title: 'Bộ Lọc Rác',
        //       subtitle: 'Hệ thống kiểm soát mùi',
        //       isOn: wasteFilter,
        //       onLabel: 'Bộ Lọc BẬT',
        //       offLabel: 'Bộ Lọc TẮT',
        //       onToggle: () => setState(() => wasteFilter = !wasteFilter),
        //     );

        //     if (isMobileCtrl) {
        //       return Column(
        //         children: [
        //           ventWidget,
        //           const SizedBox(height: 12),
        //           filterWidget,
        //         ],
        //       );
        //     }
        //     return Row(
        //       children: [
        //         Expanded(child: ventWidget),
        //         const SizedBox(width: 16),
        //         Expanded(child: filterWidget),
        //       ],
        //     );
        //   },
        // ),
        // const SizedBox(height: 16),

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
              _maintenanceRow(
                cs,
                'Bao tri lan cuoi',
                _lastMaintenance,
                cs.onSurface.withOpacity(0.5),
              ),
              Divider(color: cs.outline.withOpacity(0.3), height: 24),
              _maintenanceRow(
                cs,
                'Lich tiep theo',
                _nextMaintenance,
                AppColors.statusWarning,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCard(
    ColorScheme cs, {
    required Widget child,
    EdgeInsets? padding,
  }) {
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

  Widget _envCard(
    ColorScheme cs,
    IconData icon,
    String label,
    String value,
    String subtext,
    Color iconColor,
    bool isMobile,
  ) {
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
            color:
                isOn
                    ? cs.primary.withOpacity(0.06)
                    : cs.surface.withOpacity(0.8),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color:
                  isOn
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
                      backgroundColor:
                          isOn
                              ? cs
                                  .primary // Đen sâu khi BẬT
                              : cs.surfaceContainerHighest, // Xám nhạt khi TẮT
                      foregroundColor: isOn ? cs.onPrimary : cs.onSurface,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      isOn ? onLabel : offLabel,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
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

  Widget _buildStatusRow(ColorScheme cs) {
    String text = 'Đang tải...';
    Color color = cs.onSurface.withOpacity(0.5);

    switch (_fillLevel) {
      case 'normal':
        text = 'Bình thường';
        color = AppColors.statusNormal;
        break;
      case 'near_full':
        text = 'Sắp đầy';
        color = AppColors.statusWarning;
        break;
      case 'full':
        text = 'Đã đầy';
        color = AppColors.statusCritical;
        break;
      case 'overload':
        text = 'Quá tải';
        color = Colors.purple;
        break;
      default:
        if (_fillLevel != null) {
          text = _fillLevel!;
          color = cs.onSurface;
        }
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(Icons.delete_outline, size: 20, color: color),
              const SizedBox(width: 8),
              Text(
                'Mức rác: $text',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
          if (_lastUpdate != null)
            Row(
              children: [
                Icon(Icons.access_time, size: 16, color: cs.onSurface.withOpacity(0.5)),
                const SizedBox(width: 4),
                Text(
                  _lastUpdate!,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: cs.onSurface.withOpacity(0.5),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _maintenanceRow(
    ColorScheme cs,
    String label,
    String value,
    Color valueColor,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: 14, color: cs.onSurface)),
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
  List<ChartPoint> _buildChartDataFromBin(BinData bin, String timeRange) {
    if (bin.status == 'inactive') return [];

    final baseTemp = bin.temp;
    final baseCo2 = bin.co2.toDouble();
    final baseMetan = _liveMethane ?? bin.metan;

    List<String> timeSlots;
    List<double> tempOffsets;
    List<double> co2Factors;
    List<double> methaneFactors;

    if (timeRange == 'Day') {
      timeSlots = ['00:00', '04:00', '08:00', '12:00', '16:00', '20:00', '24:00'];
      tempOffsets = [-1.5, -1.0, -0.4, 0.6, 0.8, 0.2, -0.5];
      co2Factors = [0.75, 0.82, 0.9, 1.0, 1.08, 0.95, 0.85];
      methaneFactors = [0.8, 0.85, 0.92, 1.0, 1.08, 0.95, 0.88];
    } else if (timeRange == 'Week') {
      timeSlots = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];
      tempOffsets = [1.2, -0.5, 0.8, -1.1, 0.0, 0.5, -0.2];
      co2Factors = [0.9, 1.0, 0.85, 1.1, 0.95, 1.05, 0.98];
      methaneFactors = [0.95, 1.02, 0.88, 1.05, 0.92, 1.1, 0.96];
    } else {
      timeSlots = ['Tuần 1', 'Tuần 2', 'Tuần 3', 'Tuần 4'];
      tempOffsets = [-2.0, 1.5, 3.0, 4.5];
      co2Factors = [0.8, 0.85, 0.9, 1.0];
      methaneFactors = [0.82, 0.88, 0.95, 1.02];
    }

    final points = <ChartPoint>[];
    for (var i = 0; i < timeSlots.length; i++) {
      points.add(
        ChartPoint(
          time: timeSlots[i],
          temp: (baseTemp + tempOffsets[i]).clamp(0, 100).toDouble(),
          co2: (baseCo2 * co2Factors[i]).round(),
          metan: (baseMetan * methaneFactors[i]).clamp(0, 5000).toDouble(),
        ),
      );
    }
    return points;
  }

  Widget _buildStatChart(
    ColorScheme cs, {
    required BinData bin,
    required bool isMobile,
  }) {
    final chartData = _buildChartDataFromBin(bin, _chartTimeRange);
    if (chartData.isEmpty) return const SizedBox.shrink();

    final tempSpots =
        chartData.asMap().entries.map((e) {
          return FlSpot(e.key.toDouble(), e.value.temp);
        }).toList();

    final co2Spots =
        chartData.asMap().entries.map((e) {
          return FlSpot(e.key.toDouble(), e.value.co2.toDouble());
        }).toList();

    final metanSpots =
        chartData.asMap().entries.map((e) {
          return FlSpot(e.key.toDouble(), e.value.metan);
        }).toList();

    final charts = [
      // _singleChart(
      //   cs: cs,
      //   title: 'NHIỆT ĐỘ',
      //   unit: '°C',
      //   color: AppColors.statusWarning,
      //   spots: tempSpots,
      //   chartData: chartData,
      //   minY: 0,
      //   maxY: 80,
      //   interval: 20,
      //   isMobile: isMobile,
      // ),
      // _singleChart(
      //   cs: cs,
      //   title: 'CO₂',
      //   unit: 'ppm',
      //   color: AppColors.statusNormal,
      //   spots: co2Spots,
      //   chartData: chartData,
      //   minY: 0,
      //   maxY: 2000,
      //   interval: 500,
      //   isMobile: isMobile,
      // ),
      _singleChart(
        cs: cs,
        title: 'KHÍ METAN',
        unit: 'ppm',
        color: const Color(0xFF9C27B0),
        spots: metanSpots,
        chartData: chartData,
        minY: 0,
        maxY: 5000,
        interval: 1000,
        isMobile: isMobile,
      ),
    ];

    Widget buildTimeToggle() {
      return Container(
        margin: const EdgeInsets.only(bottom: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              'Biểu đồ theo: ',
              style: TextStyle(fontSize: 13, color: cs.onSurface.withOpacity(0.7)),
            ),
            const SizedBox(width: 8),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'Day', label: Text('Ngày')),
                ButtonSegment(value: 'Week', label: Text('Tuần')),
                ButtonSegment(value: 'Month', label: Text('Tháng')),
              ],
              selected: {_chartTimeRange},
              onSelectionChanged: (Set<String> newSelection) {
                setState(() {
                  _chartTimeRange = newSelection.first;
                });
              },
              style: ButtonStyle(
                visualDensity: VisualDensity.compact,
                textStyle: WidgetStateProperty.all(
                  const TextStyle(fontSize: 12),
                ),
              ),
            ),
          ],
        ),
      );
    }

    // Desktop: 3 charts cùng 1 hàng, Mobile: xếp chồng
    if (isMobile) {
      return Column(
        children: [
          buildTimeToggle(),
          ...charts.map(
            (c) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: c,
            ),
          ),
        ],
      );
    }

    return Column(
      children: [
        buildTimeToggle(),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children:
              charts
                  .map(
                    (c) => Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: c,
                      ),
                    ),
                  )
                  .toList(),
        ),
      ],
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
                decoration: BoxDecoration(shape: BoxShape.circle, color: color),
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
            height: isMobile ? 240 : 280,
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
                      reservedSize: 45,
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

  Widget _buildCameraFeed(ColorScheme cs) {
    if (_latestJpegBase64 == null || _latestJpegBase64!.isEmpty) {
      return _buildPlaceholder(cs);
    }
    try {
      String b64 = _latestJpegBase64!;
      if (b64.contains(',')) {
        b64 = b64.split(',').last;
      }
      final bytes = base64Decode(b64);
      return Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: Colors.black,
        ),
        clipBehavior: Clip.hardEdge,
        child: SizedBox.expand(
          child: Image.memory(
            bytes,
            fit: BoxFit.cover,
            gaplessPlayback: true,
          ),
        ),
      );
    } catch (e) {
      debugPrint('Error decoding base64 image: $e');
      return _buildPlaceholder(cs);
    }
  }

  Widget _buildPlaceholder(ColorScheme cs) {
    return Container(
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.videocam_off_outlined,
              size: 48,
              color: cs.onSurface.withOpacity(0.3),
            ),
            const SizedBox(height: 12),
            Text(
              'Không tìm thấy Camera',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: cs.onSurface.withOpacity(0.7),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Chưa có dữ liệu ảnh',
              style: TextStyle(
                fontSize: 13,
                color: cs.onSurface.withOpacity(0.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
