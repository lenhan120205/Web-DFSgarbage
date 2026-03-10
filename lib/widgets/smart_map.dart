import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../data/mock_data.dart';
import '../models/bin_data.dart';
import '../theme/app_theme.dart';

class SmartMap extends StatefulWidget {
  final void Function(String binId)? onNavigateToControl;
  final String? initialBinId;

  const SmartMap({super.key, this.onNavigateToControl, this.initialBinId});

  @override
  State<SmartMap> createState() => _SmartMapState();
}

class _SmartMapState extends State<SmartMap> with TickerProviderStateMixin {
  final MapController _mapController = MapController();
  String? selectedBinId;
  late AnimationController _rippleController;
  late Animation<double> _rippleAnimation;

  late List<BinData> _allBins;
  bool _isAddingMode = false;
  LatLng? _pendingMarkerPosition;
  int _customBinCounter = 0;

  @override
  void initState() {
    super.initState();
    selectedBinId = widget.initialBinId;
    _allBins = List<BinData>.from(MockData.bins);
    _rippleController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat();
    _rippleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _rippleController, curve: Curves.easeOut),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (selectedBinId != null) {
        final bin = _allBins.where((b) => b.id == selectedBinId).firstOrNull;
        if (bin != null) {
          _mapController.move(LatLng(bin.lat, bin.lng), 15.0);
        }
      }
    });
  }

  @override
  void didUpdateWidget(covariant SmartMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialBinId != null &&
        widget.initialBinId != oldWidget.initialBinId) {
      final bin = _allBins.where((b) => b.id == widget.initialBinId).firstOrNull;
      if (bin != null) {
        setState(() => selectedBinId = bin.id);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _mapController.move(LatLng(bin.lat, bin.lng), 15.0);
        });
      }
    }
  }

  @override
  void dispose() {
    _rippleController.dispose();
    _mapController.dispose();
    super.dispose();
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'warning':
        return AppColors.statusWarning;
      case 'critical':
        return AppColors.statusCritical;
      case 'inactive':
        return const Color(0xFF616161); // Đậm hơn (Grey 700) để dễ nhìn
      default:
        return AppColors.statusNormal;
    }
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'normal':
        return 'Bình Thường';
      case 'warning':
        return 'Gần Đầy';
      case 'inactive':
        return 'Ngừng Hoạt Động';
      default:
        return 'Đã Đầy Rác';
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final bins = _allBins;
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 768;
    final selectedBin = selectedBinId != null
        ? bins.where((b) => b.id == selectedBinId).firstOrNull
        : null;

    final popupWidth = isMobile ? 260.0 : 300.0;
    // Tăng kích thước height để popup đủ chỗ không bị tràn nội dung
    final popupEstimatedHeight = isMobile ? 310.0 : 360.0; 

    return Container(
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: cs.outline.withOpacity(0.5)),
      ),
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final mapWidth = constraints.maxWidth;
          final mapHeight = constraints.maxHeight > 0
              ? constraints.maxHeight
              : (isMobile ? 400.0 : 500.0);

          return SizedBox(
            width: mapWidth,
            height: mapHeight,
            child: Stack(
              children: [
                FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: const LatLng(16.0544, 108.2022), // Da Nang
                    initialZoom: 13.0,
                    onTap: (tapPosition, point) {
                      if (_isAddingMode) {
                        setState(() {
                          _pendingMarkerPosition = point;
                          selectedBinId = null;
                        });
                        _showAddMarkerDialog(context, point);
                      } else {
                        if (selectedBinId != null) {
                          setState(() => selectedBinId = null);
                        }
                      }
                    },
<<<<<<< Updated upstream
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.example.dfsgarbage',
=======
                    child: Container(
                      color: cs.surfaceContainerHighest,
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.map_outlined,
                                size: isMobile ? 48 : 64,
                                color: cs.onSurface.withOpacity(0.15)),
                            const SizedBox(height: 16),
                            Text(
                              'Bản Đồ Thông Minh Thành Phố Đà Nẵng',
                              style: TextStyle(
                                fontSize: isMobile ? 12 : 14,
                                color: cs.onSurface.withOpacity(0.5),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Trực quan hóa vị trí tương tác',
                              style: TextStyle(
                                fontSize: isMobile ? 10 : 12,
                                color: cs.onSurface.withOpacity(0.4),
                              ),
                            ),
                          ],
                        ),
                      ),
>>>>>>> Stashed changes
                    ),
                    MarkerLayer(
                      markers: [
                        ...bins.map((bin) {
                          final isInactive = bin.status == 'inactive';
                          final statusColor = _getStatusColor(bin.status);
                          final markerSize = isMobile ? 36.0 : 48.0;
                          final dotSize = isMobile ? 28.0 : 36.0;
                          final innerDot = isMobile ? 6.0 : 8.0;

                          return Marker(
                            point: LatLng(bin.lat, bin.lng),
                            width: markerSize,
                            height: markerSize,
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  selectedBinId = bin.id;
                                  _pendingMarkerPosition = null;
                                });
                                // Tự động center map về bin được chọn
                                _mapController.move(
                                  LatLng(bin.lat, bin.lng),
                                  _mapController.camera.zoom,
                                );
                              },
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  if (!isInactive)
                                    AnimatedBuilder(
                                      animation: _rippleAnimation,
                                      builder: (context, child) {
                                        return Container(
                                          width: markerSize *
                                              (0.6 +
                                                  _rippleAnimation.value * 0.4),
                                          height: markerSize *
                                              (0.6 +
                                                  _rippleAnimation.value * 0.4),
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: statusColor.withValues(
                                                alpha: 0.4 *
                                                    (1 - _rippleAnimation.value),
                                              ),
                                              width: 2,
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  Container(
                                    width: dotSize,
                                    height: dotSize,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: isInactive
                                          ? statusColor.withValues(alpha: 0.8) // Nền xanh/đỏ nhạt, nhưng inactive đậm hẳn
                                          : statusColor.withValues(alpha: 0.15),
                                      border: Border.all(
                                        color: isInactive ? Colors.white : statusColor,
                                        width: isInactive ? 1.5 : 2,
                                      ),
                                      boxShadow: isInactive
                                          ? [
                                              BoxShadow(
                                                color: Colors.black.withValues(alpha: 0.3),
                                                blurRadius: 4,
                                              )
                                            ]
                                          : null,
                                    ),
                                    child: Center(
                                      child: isInactive
                                          ? Icon(Icons.wifi_off,
                                              size: isMobile ? 14 : 18,
                                              color: Colors.white) // Chuyển icon sang trắng nổi bật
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
                          );
                        }),
                        if (_pendingMarkerPosition != null && _isAddingMode)
                          Marker(
                            point: _pendingMarkerPosition!,
                            width: 40,
                            height: 40,
                            child: Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: cs.primary.withValues(alpha: 0.2),
                                border: Border.all(color: cs.primary, width: 2),
                              ),
                              child: Icon(Icons.add_location,
                                  size: 20, color: cs.primary),
                            ),
                          ),
                      ],
                    ),
                    // Marker Layer riêng cho Popup để bám chặt vào vị trí Map
                    if (selectedBin != null)
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: LatLng(selectedBin.lat, selectedBin.lng),
                            width: popupWidth,
                            height: popupEstimatedHeight,
                            alignment: Alignment.bottomCenter,
                            child: FractionalTranslation(
                              translation: const Offset(0, -0.1),
                              child: _buildPopupCard(selectedBin, cs, isMobile),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),

                // Top Legend
                Positioned(
                  top: 12,
                  right: 12,
                  child: _buildMapLegend(cs, isMobile),
                ),

                // Map control buttons (Zoom)
                Positioned(
                  right: 12,
                  bottom: 12,
                  child: Column(
                    children: [
                      FloatingActionButton.small(
                        heroTag: 'zoomIn',
                        backgroundColor: cs.surface,
                        onPressed: () {
                          _mapController.move(
                              _mapController.camera.center,
                              _mapController.camera.zoom + 1);
                        },
                        child: Icon(Icons.add, color: cs.onSurface),
                      ),
                      const SizedBox(height: 8),
                      FloatingActionButton.small(
                        heroTag: 'zoomOut',
                        backgroundColor: cs.surface,
                        onPressed: () {
                          _mapController.move(
                              _mapController.camera.center,
                              _mapController.camera.zoom - 1);
                        },
                        child: Icon(Icons.remove, color: cs.onSurface),
                      ),
                    ],
                  ),
                ),

<<<<<<< Updated upstream
                // Add marker button (FAB)
=======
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
                      onTap: () => setState(() {
                        selectedBinId = bin.id;
                        _pendingMarkerPosition = null;
                      }),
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
                                        color: statusColor.withOpacity(0.4 *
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
                                color: statusColor.withOpacity(0.15),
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

                // ── Pending marker (preview khi đang thêm) ──
                if (_pendingMarkerPosition != null && _isAddingMode)
                  Positioned(
                    left: _pendingMarkerPosition!.dx * mapWidth - 20,
                    top: _pendingMarkerPosition!.dy * mapHeight - 20,
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: cs.primary.withOpacity(0.2),
                        border: Border.all(color: cs.primary, width: 2),
                      ),
                      child: Icon(Icons.add_location,
                          size: 20, color: cs.primary),
                    ),
                  ),

                // ── Popup overlay — positioned near the marker ──
                if (selectedBin != null)
                  _buildPopupNearMarker(
                      selectedBin, cs, isMobile, mapWidth, mapHeight),

                // ── Add marker button (FAB) ──
>>>>>>> Stashed changes
                Positioned(
                  left: 12,
                  bottom: 12,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_isAddingMode)
                        Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: cs.primary,
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.2),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.touch_app,
                                  size: 16, color: cs.onPrimary),
                              const SizedBox(width: 6),
                              Text(
                                'Nhấn vào bản đồ để đặt thùng',
                                style: TextStyle(
                                  color: cs.onPrimary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(28),
                          onTap: () {
                            setState(() {
                              _isAddingMode = !_isAddingMode;
                              _pendingMarkerPosition = null;
                              if (_isAddingMode) selectedBinId = null;
                            });
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: EdgeInsets.symmetric(
                              horizontal: _isAddingMode ? 16 : 12,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: _isAddingMode ? cs.error : cs.primary,
                              borderRadius: BorderRadius.circular(28),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.2),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  _isAddingMode
                                      ? Icons.close
                                      : Icons.add_location_alt,
                                  color: _isAddingMode
                                      ? cs.onError
                                      : cs.onPrimary,
                                  size: 20,
                                ),
                                if (_isAddingMode) ...[
                                  const SizedBox(width: 6),
                                  Text(
                                    'Hủy',
                                    style: TextStyle(
                                      color: cs.onError,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ] else ...[
                                  const SizedBox(width: 6),
                                  Text(
                                    'Thêm Thùng',
                                    style: TextStyle(
                                      color: cs.onPrimary,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

<<<<<<< Updated upstream
  Widget _buildMapLegend(ColorScheme cs, bool isMobile) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: cs.surface.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: cs.outline.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'CHÚ THÍCH',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
              color: cs.onSurface.withValues(alpha: 0.5),
            ),
          ),
          const SizedBox(height: 6),
          _legendItem(cs, AppColors.statusNormal, 'Bình thường', Icons.circle),
          const SizedBox(height: 4),
          _legendItem(cs, AppColors.statusWarning, 'Gần đầy', Icons.circle),
          const SizedBox(height: 4),
          _legendItem(cs, AppColors.statusCritical, 'Đã đầy rác', Icons.circle),
          const SizedBox(height: 4),
          _legendItem(
              cs, const Color(0xFF616161), 'Ngừng hoạt động', Icons.wifi_off),
        ],
      ),
=======
  /// Dialog thêm marker mới
  void _showAddMarkerDialog(
      BuildContext context, double posLeft, double posTop) {
    final cs = Theme.of(context).colorScheme;
    final nameController = TextEditingController();
    final locationController = TextEditingController();
    String selectedStatus = 'normal';

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              backgroundColor: cs.surface,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              title: Row(
                children: [
                  Icon(Icons.add_location_alt, color: cs.primary),
                  const SizedBox(width: 8),
                  const Text('Thêm Thùng Rác Mới',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                ],
              ),
              content: SizedBox(
                width: 360,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: InputDecoration(
                        labelText: 'Tên khu vực',
                        hintText: 'VD: Khu vực H - Công viên',
                        prefixIcon: const Icon(Icons.label_outline),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: locationController,
                      decoration: InputDecoration(
                        labelText: 'Địa điểm',
                        hintText: 'VD: Công Viên 29/3',
                        prefixIcon: const Icon(Icons.place_outlined),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: selectedStatus,
                      decoration: InputDecoration(
                        labelText: 'Trạng thái',
                        prefixIcon: const Icon(Icons.info_outline),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                      items: const [
                        DropdownMenuItem(
                            value: 'normal', child: Text('Bình Thường')),
                        DropdownMenuItem(
                            value: 'warning', child: Text('Cảnh Báo')),
                        DropdownMenuItem(
                            value: 'critical', child: Text('Nguy Hiểm')),
                        DropdownMenuItem(
                            value: 'inactive',
                            child: Text('Ngừng Hoạt Động')),
                      ],
                      onChanged: (v) {
                        setDialogState(() => selectedStatus = v!);
                      },
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.gps_fixed,
                              size: 16,
                              color: cs.onSurface.withOpacity(0.6)),
                          const SizedBox(width: 8),
                          Text(
                            'Vị trí: ${(posLeft * 100).toStringAsFixed(1)}%, ${(posTop * 100).toStringAsFixed(1)}%',
                            style: TextStyle(
                              fontSize: 12,
                              color: cs.onSurface.withOpacity(0.6),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    setState(() {
                      _pendingMarkerPosition = null;
                    });
                  },
                  child: const Text('Hủy'),
                ),
                FilledButton.icon(
                  onPressed: () {
                    _customBinCounter++;
                    final newId =
                        'BIN-C${_customBinCounter.toString().padLeft(3, '0')}';
                    final newBin = BinData(
                      id: newId,
                      name: nameController.text.isEmpty
                          ? 'Khu Vực Mới $newId'
                          : nameController.text,
                      location: locationController.text.isEmpty
                          ? 'Vị trí tùy chỉnh'
                          : locationController.text,
                      zone: 'Custom',
                      status: selectedStatus,
                      fill: 0,
                      temp: 0,
                      co2: 0,
                      metan: 0,
                      humidity: 0,
                      lastUpdate: 'Vừa thêm',
                      posLeft: posLeft,
                      posTop: posTop,
                    );
                    setState(() {
                      _allBins.add(newBin);
                      _pendingMarkerPosition = null;
                      _isAddingMode = false;
                      selectedBinId = newId;
                    });
                    Navigator.of(ctx).pop();
                  },
                  icon: const Icon(Icons.check, size: 18),
                  label: const Text('Thêm Thùng'),
                ),
              ],
            );
          },
        );
      },
>>>>>>> Stashed changes
    );
  }

  Widget _legendItem(ColorScheme cs, Color color, String label, IconData icon) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: color),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: cs.onSurface.withValues(alpha: 0.8),
          ),
        ),
      ],
    );
  }

  Widget _buildPopupCard(BinData bin, ColorScheme cs, bool isMobile) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        decoration: BoxDecoration(
          color: cs.surface.withOpacity(0.97),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: cs.outline.withOpacity(0.4)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.18),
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
                            color: cs.onSurface.withOpacity(0.5),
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
                                    .withOpacity(0.15),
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
              Text(
                bin.name,
                style: TextStyle(
                  fontSize: isMobile ? 12 : 14,
                  fontWeight: FontWeight.w500,
                  color: cs.onSurface,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Mức Độ Đầy',
                      style: TextStyle(
                          fontSize: 11,
                          color: cs.onSurface.withOpacity(0.5))),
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
<<<<<<< Updated upstream
                  backgroundColor: cs.outline.withValues(alpha: 0.3),
                  valueColor: AlwaysStoppedAnimation(_getStatusColor(bin.status)),
=======
                  backgroundColor: cs.outline.withOpacity(0.3),
                  valueColor:
                      AlwaysStoppedAnimation(_getStatusColor(bin.status)),
>>>>>>> Stashed changes
                ),
              ),
              const SizedBox(height: 12),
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
              Row(
                children: [
                  Expanded(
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
                              fontSize: isMobile ? 12 : 13,
                              fontWeight: FontWeight.w500)),
                    ),
                  ),
                  if (bin.id.startsWith('BIN-C')) ...[
                    const SizedBox(width: 6),
                    SizedBox(
                      height: isMobile ? 38 : 42,
                      child: IconButton(
                        onPressed: () => _confirmDeleteBin(bin),
                        style: IconButton.styleFrom(
                          backgroundColor: cs.error.withOpacity(0.1),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                        ),
                        icon: Icon(Icons.delete_outline,
                            size: 18, color: cs.error),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddMarkerDialog(BuildContext context, LatLng point) {
    final cs = Theme.of(context).colorScheme;
    final nameController = TextEditingController();
    final locationController = TextEditingController();
    String selectedStatus = 'normal';

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              backgroundColor: cs.surface,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              title: Row(
                children: [
                  Icon(Icons.add_location_alt, color: cs.primary),
                  const SizedBox(width: 8),
                  const Text('Thêm Thùng Rác Mới',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                ],
              ),
              content: SizedBox(
                width: 360,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: InputDecoration(
                        labelText: 'Tên khu vực',
                        hintText: 'VD: Khu vực H - Công viên',
                        prefixIcon: const Icon(Icons.label_outline),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: locationController,
                      decoration: InputDecoration(
                        labelText: 'Địa điểm',
                        hintText: 'VD: Công Viên 29/3',
                        prefixIcon: const Icon(Icons.place_outlined),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: selectedStatus,
                      decoration: InputDecoration(
                        labelText: 'Trạng thái',
                        prefixIcon: const Icon(Icons.info_outline),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                      items: const [
                        DropdownMenuItem(
                            value: 'normal', child: Text('Bình Thường')),
                        DropdownMenuItem(
                            value: 'warning', child: Text('Gần Đầy')),
                        DropdownMenuItem(
                            value: 'critical', child: Text('Đã Đầy Rác')),
                        DropdownMenuItem(
                            value: 'inactive', child: Text('Ngừng Hoạt Động')),
                      ],
                      onChanged: (v) {
                        setDialogState(() => selectedStatus = v!);
                      },
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.gps_fixed,
                              size: 16,
                              color: cs.onSurface.withValues(alpha: 0.6)),
                          const SizedBox(width: 8),
                          Flexible(
			    child: Text(
                              'Tọa độ: ${point.latitude.toStringAsFixed(4)}, ${point.longitude.toStringAsFixed(4)}',
                              style: TextStyle(
                                fontSize: 12,
                                color: cs.onSurface.withValues(alpha: 0.6),
                              ),
			    ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    setState(() {
                      _pendingMarkerPosition = null;
                    });
                  },
                  child: const Text('Hủy'),
                ),
                FilledButton.icon(
                  onPressed: () {
                    _customBinCounter++;
                    final newId =
                        'BIN-C${_customBinCounter.toString().padLeft(3, '0')}';
                    final newBin = BinData(
                      id: newId,
                      name: nameController.text.isEmpty
                          ? 'Khu Vực Mới $newId'
                          : nameController.text,
                      location: locationController.text.isEmpty
                          ? 'Vị trí tùy chỉnh'
                          : locationController.text,
                      zone: 'Custom',
                      status: selectedStatus,
                      fill: 0,
                      temp: 0,
                      co2: 0,
                      metan: 0,
                      humidity: 0,
                      lastUpdate: 'Vừa thêm',
                      lat: point.latitude,
                      lng: point.longitude,
                    );
                    setState(() {
                      _allBins.add(newBin);
                      _pendingMarkerPosition = null;
                      _isAddingMode = false;
                      selectedBinId = newId;
                    });
                    // Tự động center map về vị trí mới thêm
                    _mapController.move(
                        LatLng(newBin.lat, newBin.lng), _mapController.camera.zoom);
                    Navigator.of(ctx).pop();
                  },
                  icon: const Icon(Icons.check, size: 18),
                  label: const Text('Thêm Thùng'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _confirmDeleteBin(BinData bin) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: Text('Xóa ${bin.name} khỏi bản đồ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () {
              setState(() {
                _allBins.removeWhere((b) => b.id == bin.id);
                selectedBinId = null;
              });
              Navigator.of(ctx).pop();
            },
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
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
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 8 : 10, vertical: 8),
      decoration: BoxDecoration(
<<<<<<< Updated upstream
        color: cs.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(6),
=======
        color: cs.surface.withOpacity(0.8),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: cs.outline.withOpacity(0.5)),
>>>>>>> Stashed changes
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (icon != null) ...[
<<<<<<< Updated upstream
                Icon(icon, size: 12, color: cs.onSurface.withValues(alpha: 0.5)),
                const SizedBox(width: 4),
              ] else ...[
                Text('CHỈ SỐ',
                    style: TextStyle(
                        fontSize: 9,
                        color: cs.onSurface.withValues(alpha: 0.5))),
                const SizedBox(width: 4),
=======
                Icon(icon, size: 11, color: cs.onSurface.withOpacity(0.5)),
                const SizedBox(width: 3),
>>>>>>> Stashed changes
              ],
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
<<<<<<< Updated upstream
                    fontSize: 10,
                    fontWeight: 
                    FontWeight.w500,
                    color: cs.onSurface.withValues(alpha: 0.6),
=======
                    fontSize: isMobile ? 9 : 11,
                    color: cs.onSurface.withOpacity(0.5),
>>>>>>> Stashed changes
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: isMobile ? 12 : 13,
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

