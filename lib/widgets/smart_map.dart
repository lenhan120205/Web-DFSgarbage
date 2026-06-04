import 'dart:math' as math;

import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import '../data/mock_data.dart';
import '../models/bin_data.dart';
import '../theme/app_theme.dart';
import '../utils/external_url_launcher.dart';
import 'google_maps_embed.dart';

class SmartMap extends StatefulWidget {
  final void Function(String binId)? onNavigateToControl;
  final String? initialBinId;
  final List<BinData> bins;
  final bool isAdmin;

  const SmartMap({
    super.key,
    this.onNavigateToControl,
    this.initialBinId,
    this.bins = MockData.bins,
    this.isAdmin = true,
  });

  @override
  State<SmartMap> createState() => _SmartMapState();
}

class _SmartMapState extends State<SmartMap> with TickerProviderStateMixin {
  static const LatLng _defaultCenter = LatLng(16.0544, 108.2022);
  static const LatLng _southWestBound = LatLng(8.0, 102.1);
  static const LatLng _northEastBound = LatLng(23.5, 109.5);
  static const double _initialZoom = 13.0;
  static const double _minZoom = 10.0;
  static const double _maxZoom = 18.0;

  String? selectedBinId;
  late AnimationController _rippleController;
  late Animation<double> _rippleAnimation;

  late List<BinData> _allBins;
  LatLng _mapCenter = _defaultCenter;
  double _mapZoom = _initialZoom;
  LatLng _embedCenter = _defaultCenter;
  double _embedZoom = _initialZoom;
  bool _isAddingMode = false;
  LatLng? _pendingMarkerPosition;

  @override
  void initState() {
    super.initState();
    selectedBinId = widget.initialBinId;
    _allBins = List<BinData>.from(widget.bins);
    _rippleController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat();
    _rippleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _rippleController, curve: Curves.easeOut),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final bin = _findSelectedBin();
      if (bin != null && mounted) {
        _centerOnBin(bin, zoom: 15.0, updateSelection: false);
      }
    });
  }

  @override
  void didUpdateWidget(covariant SmartMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.bins != widget.bins) {
      _allBins = List<BinData>.from(widget.bins);
      if (selectedBinId != null &&
          !_allBins.any((bin) => bin.id == selectedBinId)) {
        selectedBinId = null;
      }
    }

    if (widget.initialBinId != null &&
        widget.initialBinId != oldWidget.initialBinId) {
      final bin = _allBins.where((b) => b.id == widget.initialBinId).firstOrNull;
      if (bin != null) {
        _centerOnBin(bin, zoom: 15.0);
      }
    }
  }

  @override
  void dispose() {
    _rippleController.dispose();
    super.dispose();
  }

  BinData? _findSelectedBin() {
    if (selectedBinId == null) return null;
    return _allBins.where((b) => b.id == selectedBinId).firstOrNull;
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'warning':
      case 'near_full':
        return AppColors.statusWarning;
      case 'critical':
      case 'full':
        return AppColors.statusCritical;
      case 'overload':
        return Colors.purple;
      case 'inactive':
        return const Color(0xFF616161);
      case 'normal':
      default:
        return AppColors.statusNormal;
    }
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'warning':
      case 'near_full':
        return 'Gần Đầy';
      case 'critical':
      case 'full':
        return 'Đã Đầy Rác';
      case 'overload':
        return 'Quá Tải';
      case 'inactive':
        return 'Ngừng Hoạt Động';
      case 'normal':
        return 'Bình Thường';
      default:
        return 'Không Rõ';
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final bins = _allBins;
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 768;
    final selectedBin = _findSelectedBin();

    final popupWidth = isMobile ? 270.0 : 320.0;
    final popupEstimatedHeight = isMobile ? 335.0 : 385.0;

    return Container(
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: cs.outline.withValues(alpha: 0.5)),
      ),
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final mapWidth =
              constraints.maxWidth.isFinite
                  ? constraints.maxWidth
                  : MediaQuery.of(context).size.width;
          final mapHeight =
              constraints.maxHeight.isFinite && constraints.maxHeight > 0
                  ? constraints.maxHeight
                  : (isMobile ? 400.0 : 500.0);
          final mapSize = Size(mapWidth, mapHeight);

          return SizedBox(
            width: mapWidth,
            height: mapHeight,
            child: Stack(
              children: [
                Positioned.fill(
                  child: _buildGoogleMapBase(cs),
                ),
                Positioned.fill(child: _buildInteractionLayer(mapSize)),
                ..._buildMarkerOverlays(
                  bins: bins,
                  selectedBin: selectedBin,
                  cs: cs,
                  isMobile: isMobile,
                  mapSize: mapSize,
                  popupWidth: popupWidth,
                  popupEstimatedHeight: popupEstimatedHeight,
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: _buildMapLegend(cs, isMobile),
                ),
                Positioned(
                  right: 12,
                  bottom: 12,
                  child: _buildZoomControls(cs),
                ),
                if (widget.isAdmin)
                  Positioned(
                    left: 12,
                    bottom: 12,
                    child: _buildAddMarkerButton(cs),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildGoogleMapBase(ColorScheme cs) {
    final embedUrl = _googleMapsEmbedUrl(_embedCenter, _embedZoom);
    final viewType = 'google-maps-embed-${embedUrl.hashCode.abs()}';

    return ColoredBox(
      color: cs.surfaceContainerHighest,
      child: GoogleMapsEmbed(
        viewType: viewType,
        embedUrl: embedUrl,
      ),
    );
  }

  Widget _buildInteractionLayer(Size mapSize) {
    return Listener(
      onPointerSignal: (signal) {
        if (signal is PointerScrollEvent) {
          _changeZoom(signal.scrollDelta.dy < 0 ? 1 : -1);
        }
      },
      child: MouseRegion(
        cursor:
            _isAddingMode
                ? SystemMouseCursors.precise
                : SystemMouseCursors.grab,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapUp: (details) {
            final point = _screenToLatLng(details.localPosition, mapSize);
            if (_isAddingMode) {
              setState(() {
                _pendingMarkerPosition = point;
                selectedBinId = null;
              });
              _showAddMarkerDialog(context, point);
              return;
            }

            if (selectedBinId != null) {
              setState(() => selectedBinId = null);
            }
          },
          onDoubleTap: () => _changeZoom(1),
          onPanUpdate: (details) {
            if (_isAddingMode) return;
            final centerWorld = _latLngToWorld(_mapCenter, _mapZoom);
            final nextWorld = centerWorld - details.delta;
            setState(() {
              _mapCenter = _clampLatLng(_worldToLatLng(nextWorld, _mapZoom));
            });
          },
          onPanEnd: (_) {
            setState(() {
              _embedCenter = _mapCenter;
            });
          },
          child: const SizedBox.expand(),
        ),
      ),
    );
  }

  List<Widget> _buildMarkerOverlays({
    required List<BinData> bins,
    required BinData? selectedBin,
    required ColorScheme cs,
    required bool isMobile,
    required Size mapSize,
    required double popupWidth,
    required double popupEstimatedHeight,
  }) {
    final children = <Widget>[];

    for (final bin in bins) {
      final markerSize = isMobile ? 36.0 : 48.0;
      final offset = _latLngToScreen(LatLng(bin.lat, bin.lng), mapSize);
      if (!_isVisibleOnMap(offset, mapSize, markerSize)) continue;

      children.add(
        Positioned(
          left: offset.dx - markerSize / 2,
          top: offset.dy - markerSize / 2,
          width: markerSize,
          height: markerSize,
          child: _buildBinMarker(bin, cs, isMobile),
        ),
      );
    }

    if (_pendingMarkerPosition != null && _isAddingMode) {
      final markerSize = isMobile ? 38.0 : 42.0;
      final offset = _latLngToScreen(_pendingMarkerPosition!, mapSize);
      if (_isVisibleOnMap(offset, mapSize, markerSize)) {
        children.add(
          Positioned(
            left: offset.dx - markerSize / 2,
            top: offset.dy - markerSize / 2,
            width: markerSize,
            height: markerSize,
            child: _buildPendingMarker(cs),
          ),
        );
      }
    }

    if (selectedBin != null) {
      final offset = _latLngToScreen(
        LatLng(selectedBin.lat, selectedBin.lng),
        mapSize,
      );
      if (_isVisibleOnMap(offset, mapSize, popupWidth / 2)) {
        final effectivePopupWidth = math.min(
          popupWidth,
          math.max(220.0, mapSize.width - 24),
        );
        final popupLeft = _clampDouble(
          offset.dx - effectivePopupWidth / 2,
          8,
          mapSize.width - effectivePopupWidth - 8,
        );
        final popupTop = _clampDouble(
          offset.dy - popupEstimatedHeight - 20,
          8,
          mapSize.height - popupEstimatedHeight - 8,
        );

        children.add(
          Positioned(
            left: popupLeft,
            top: popupTop,
            width: effectivePopupWidth,
            height: popupEstimatedHeight,
            child: _buildPopupCard(selectedBin, cs, isMobile),
          ),
        );
      }
    }

    return children;
  }

  Widget _buildBinMarker(BinData bin, ColorScheme cs, bool isMobile) {
    final isInactive = bin.status == 'inactive';
    final statusColor = _getStatusColor(bin.status);
    final markerSize = isMobile ? 36.0 : 48.0;
    final dotSize = isMobile ? 28.0 : 36.0;
    final innerDot = isMobile ? 6.0 : 8.0;

    return GestureDetector(
      onTap: () => _centerOnBin(bin),
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (!isInactive)
            AnimatedBuilder(
              animation: _rippleAnimation,
              builder: (context, child) {
                return Container(
                  width: markerSize * (0.6 + _rippleAnimation.value * 0.4),
                  height: markerSize * (0.6 + _rippleAnimation.value * 0.4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: statusColor.withValues(
                        alpha: 0.4 * (1 - _rippleAnimation.value),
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
              color:
                  isInactive
                      ? statusColor.withValues(alpha: 0.8)
                      : statusColor.withValues(alpha: 0.15),
              border: Border.all(
                color: isInactive ? Colors.white : statusColor,
                width: isInactive ? 1.5 : 2,
              ),
              boxShadow:
                  isInactive
                      ? [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.3),
                          blurRadius: 4,
                        ),
                      ]
                      : null,
            ),
            child: Center(
              child:
                  isInactive
                      ? Icon(
                        Icons.wifi_off,
                        size: isMobile ? 14 : 18,
                        color: Colors.white,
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
          if (selectedBinId == bin.id)
            Container(
              width: markerSize,
              height: markerSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: cs.primary, width: 2),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPendingMarker(ColorScheme cs) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: cs.primary.withValues(alpha: 0.2),
        border: Border.all(color: cs.primary, width: 2),
      ),
      child: Icon(
        Icons.add_location,
        size: 20,
        color: cs.primary,
      ),
    );
  }

  Widget _buildZoomControls(ColorScheme cs) {
    return Column(
      children: [
        FloatingActionButton.small(
          heroTag: 'zoomIn',
          backgroundColor: cs.surface,
          onPressed: () => _changeZoom(1),
          child: Icon(Icons.add, color: cs.onSurface),
        ),
        const SizedBox(height: 8),
        FloatingActionButton.small(
          heroTag: 'zoomOut',
          backgroundColor: cs.surface,
          onPressed: () => _changeZoom(-1),
          child: Icon(Icons.remove, color: cs.onSurface),
        ),
      ],
    );
  }

  Widget _buildAddMarkerButton(ColorScheme cs) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_isAddingMode)
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: cs.primary,
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.touch_app, size: 16, color: cs.onPrimary),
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
                    color: Colors.black.withValues(alpha: 0.2),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _isAddingMode ? Icons.close : Icons.add_location_alt,
                    color: _isAddingMode ? cs.onError : cs.onPrimary,
                    size: 20,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _isAddingMode ? 'Hủy' : 'Thêm Thùng',
                    style: TextStyle(
                      color: _isAddingMode ? cs.onError : cs.onPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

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
          _legendItem(cs, AppColors.statusWarning, 'Gần đầy rác', Icons.circle),
          const SizedBox(height: 4),
          _legendItem(cs, AppColors.statusCritical, 'Đã đầy rác', Icons.circle),
          const SizedBox(height: 4),
          _legendItem(
            cs,
            const Color(0xFF616161),
            'Ngừng hoạt động',
            Icons.wifi_off,
          ),
        ],
      ),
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
          color: cs.surface.withValues(alpha: 0.97),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: cs.outline.withValues(alpha: 0.4)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.18),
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
                                horizontal: 7,
                                vertical: 2,
                              ),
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
                  Text(
                    'Mức Độ Đầy',
                    style: TextStyle(
                      fontSize: 11,
                      color: cs.onSurface.withValues(alpha: 0.5),
                    ),
                  ),
                  Text(
                    '${bin.fill}%',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: cs.onSurface,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: (bin.fill.clamp(0, 100)) / 100.0,
                  minHeight: 5,
                  backgroundColor: cs.outline.withValues(alpha: 0.3),
                  valueColor: AlwaysStoppedAnimation(
                    _getStatusColor(bin.status),
                  ),
                ),
              ),
              const SizedBox(height: 12),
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
                          vertical: isMobile ? 10 : 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        'Xem Chi Tiết',
                        style: TextStyle(
                          fontSize: isMobile ? 12 : 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _openDirections(bin),
                      icon: const Icon(Icons.directions, size: 16),
                      label: Text(
                        isMobile ? 'Maps' : 'Chỉ Đường',
                        overflow: TextOverflow.ellipsis,
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: cs.primary,
                        padding: EdgeInsets.symmetric(
                          vertical: isMobile ? 10 : 12,
                          horizontal: 8,
                        ),
                        side: BorderSide(
                          color: cs.primary.withValues(alpha: 0.35),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                  if (bin.id.startsWith('BIN-C')) ...[
                    const SizedBox(width: 6),
                    SizedBox(
                      height: isMobile ? 38 : 42,
                      child: IconButton(
                        onPressed: () => _confirmDeleteBin(bin),
                        style: IconButton.styleFrom(
                          backgroundColor: cs.error.withValues(alpha: 0.1),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        icon: Icon(
                          Icons.delete_outline,
                          size: 18,
                          color: cs.error,
                        ),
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
    String? selectedBinToAssign;
    if (_allBins.isNotEmpty) {
      selectedBinToAssign = _allBins.first.id;
    }

    final latController =
        TextEditingController(text: point.latitude.toStringAsFixed(6));
    final lngController =
        TextEditingController(text: point.longitude.toStringAsFixed(6));

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              backgroundColor: cs.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: Row(
                children: [
                  Icon(Icons.add_location_alt, color: cs.primary),
                  const SizedBox(width: 8),
                  const Text(
                    'Gán Vị Trí Thùng Rác',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              content: SizedBox(
                width: 360,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_allBins.isEmpty)
                      const Text('Không có thùng rác nào để gán.')
                    else ...[
                      DropdownButtonFormField<String>(
                        value: selectedBinToAssign,
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: 'Chọn Thùng Rác',
                          prefixIcon: const Icon(Icons.delete_outline),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        items:
                            _allBins.map((bin) {
                              return DropdownMenuItem(
                                value: bin.id,
                                child: Text(
                                  '${bin.id} - ${bin.name}',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              );
                            }).toList(),
                        onChanged: (v) {
                          setDialogState(() => selectedBinToAssign = v);
                        },
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: latController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: 'Vĩ độ (Latitude)',
                          prefixIcon: const Icon(Icons.explore_outlined),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: lngController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: 'Kinh độ (Longitude)',
                          prefixIcon: const Icon(Icons.explore_outlined),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ],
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
                  onPressed: () async {
                    if (selectedBinToAssign == null) return;
                    final navigator = Navigator.of(ctx);

                    final lat =
                        double.tryParse(latController.text) ?? point.latitude;
                    final lng =
                        double.tryParse(lngController.text) ?? point.longitude;

                    try {
                      await FirebaseDatabase.instance
                          .ref('devices/$selectedBinToAssign/location/lat')
                          .set(lat);
                      await FirebaseDatabase.instance
                          .ref('devices/$selectedBinToAssign/location/lng')
                          .set(lng);
                      await FirebaseDatabase.instance
                          .ref(
                            'devices/$selectedBinToAssign/current_bin_status/lat',
                          )
                          .set(lat);
                      await FirebaseDatabase.instance
                          .ref(
                            'devices/$selectedBinToAssign/current_bin_status/lng',
                          )
                          .set(lng);
                    } catch (e) {
                      debugPrint('Error updating location to Firebase: $e');
                    }

                    if (!mounted) return;
                    setState(() {
                      final index = _allBins.indexWhere(
                        (b) => b.id == selectedBinToAssign,
                      );
                      if (index != -1) {
                        _allBins[index] = _allBins[index].copyWith(
                          lat: lat,
                          lng: lng,
                        );
                      }

                      _pendingMarkerPosition = null;
                      _isAddingMode = false;
                      selectedBinId = selectedBinToAssign;
                      _mapCenter = _clampLatLng(LatLng(lat, lng));
                      _embedCenter = _mapCenter;
                    });
                    navigator.pop();
                  },
                  icon: const Icon(Icons.check, size: 18),
                  label: const Text('Lưu Tọa Độ'),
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
      builder:
          (ctx) => AlertDialog(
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

  void _centerOnBin(
    BinData bin, {
    double? zoom,
    bool updateSelection = true,
  }) {
    setState(() {
      if (updateSelection) selectedBinId = bin.id;
      _pendingMarkerPosition = null;
      final nextCenter = _clampLatLng(LatLng(bin.lat, bin.lng));
      _mapCenter = nextCenter;
      _embedCenter = nextCenter;
      if (zoom != null) {
        final nextZoom = _clampZoom(zoom);
        _mapZoom = nextZoom;
        _embedZoom = nextZoom;
      }
    });
  }

  void _changeZoom(int delta) {
    setState(() {
      final nextZoom = _clampZoom(_mapZoom + delta);
      _mapZoom = nextZoom;
      _embedZoom = nextZoom;
      _embedCenter = _mapCenter;
    });
  }

  void _openDirections(BinData bin) {
    openExternalUrl(_googleMapsDirectionsUrl(bin));
  }

  String _googleMapsEmbedUrl(LatLng point, double zoomValue) {
    final lat = point.latitude.toStringAsFixed(6);
    final lng = point.longitude.toStringAsFixed(6);
    final zoom = zoomValue.round().clamp(_minZoom.round(), _maxZoom.round());
    return 'https://www.google.com/maps?q=$lat,$lng&z=$zoom&output=embed';
  }

  String _googleMapsDirectionsUrl(BinData bin) {
    final lat = bin.lat.toStringAsFixed(6);
    final lng = bin.lng.toStringAsFixed(6);
    return 'https://www.google.com/maps/dir/?api=1&destination=$lat,$lng&travelmode=driving';
  }

  LatLng _clampLatLng(LatLng point) {
    final lat = point.latitude.clamp(
      _southWestBound.latitude,
      _northEastBound.latitude,
    );
    final lng = point.longitude.clamp(
      _southWestBound.longitude,
      _northEastBound.longitude,
    );
    return LatLng(lat.toDouble(), lng.toDouble());
  }

  double _clampZoom(double zoom) {
    return zoom.clamp(_minZoom, _maxZoom).toDouble();
  }

  bool _isVisibleOnMap(Offset offset, Size size, double margin) {
    return offset.dx >= -margin &&
        offset.dx <= size.width + margin &&
        offset.dy >= -margin &&
        offset.dy <= size.height + margin;
  }

  Offset _latLngToScreen(LatLng point, Size size) {
    final world = _latLngToWorld(point, _mapZoom);
    final centerWorld = _latLngToWorld(_mapCenter, _mapZoom);
    return Offset(
      world.dx - centerWorld.dx + size.width / 2,
      world.dy - centerWorld.dy + size.height / 2,
    );
  }

  LatLng _screenToLatLng(Offset screenPoint, Size size) {
    final centerWorld = _latLngToWorld(_mapCenter, _mapZoom);
    final world = Offset(
      centerWorld.dx + screenPoint.dx - size.width / 2,
      centerWorld.dy + screenPoint.dy - size.height / 2,
    );
    return _clampLatLng(_worldToLatLng(world, _mapZoom));
  }

  Offset _latLngToWorld(LatLng point, double zoom) {
    final scale = 256.0 * math.pow(2.0, zoom).toDouble();
    final sinLat = math
        .sin(point.latitude * math.pi / 180.0)
        .clamp(-0.9999, 0.9999)
        .toDouble();
    final x = (point.longitude + 180.0) / 360.0 * scale;
    final y =
        (0.5 - math.log((1 + sinLat) / (1 - sinLat)) / (4 * math.pi)) *
        scale;
    return Offset(x, y);
  }

  LatLng _worldToLatLng(Offset world, double zoom) {
    final scale = 256.0 * math.pow(2.0, zoom).toDouble();
    final lng = world.dx / scale * 360.0 - 180.0;
    final n = math.pi - 2.0 * math.pi * world.dy / scale;
    final lat = 180.0 / math.pi * math.atan(_sinh(n));
    return LatLng(lat, lng);
  }

  double _sinh(double value) {
    return (math.exp(value) - math.exp(-value)) / 2.0;
  }

  double _clampDouble(double value, double min, double max) {
    if (max < min) return min;
    return value.clamp(min, max).toDouble();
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
        color: cs.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 12,
                  color: cs.onSurface.withValues(alpha: 0.5),
                ),
                const SizedBox(width: 4),
              ] else ...[
                Text(
                  'CHỈ SỐ',
                  style: TextStyle(
                    fontSize: 9,
                    color: cs.onSurface.withValues(alpha: 0.5),
                  ),
                ),
                const SizedBox(width: 4),
              ],
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: cs.onSurface.withValues(alpha: 0.6),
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
