import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:zyromate/core/constants/app_constants.dart';

import 'dart:math' as math;

import 'package:zyromate/data/models/attendance_model.dart';
import 'package:zyromate/presentation/widgets/common_widgets.dart';

class RouteMapScreen extends StatefulWidget {
  final AttendanceRecord record;
  const RouteMapScreen({super.key, required this.record});

  @override
  State<RouteMapScreen> createState() => _RouteMapScreenState();
}

class _RouteMapScreenState extends State<RouteMapScreen> {
  late final MapController _mapController;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
  }

  LatLng get _markInPos => LatLng(
        widget.record.markInLat!,
        widget.record.markInLng!,
      );

  LatLng? get _markOutPos => widget.record.markOutLat != null
      ? LatLng(widget.record.markOutLat!, widget.record.markOutLng!)
      : null;

  LatLng get _midPoint {
    if (_markOutPos != null) {
      return LatLng(
        (_markInPos.latitude + _markOutPos!.latitude) / 2,
        (_markInPos.longitude + _markOutPos!.longitude) / 2,
      );
    }
    return _markInPos;
  }

  double get _zoomLevel {
    if (_markOutPos == null) return 15.0;
    final dist = _haversineDistance(
      _markInPos.latitude, _markInPos.longitude,
      _markOutPos!.latitude, _markOutPos!.longitude,
    );
    if (dist < 1) return 15.0;
    if (dist < 10) return 12.0;
    if (dist < 50) return 9.0;
    return 7.0;
  }

  double _haversineDistance(
      double lat1, double lon1, double lat2, double lon2) {
    const R = 6371.0;
    final dLat = _toRad(lat2 - lat1);
    final dLon = _toRad(lon2 - lon1);
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_toRad(lat1)) *
            math.cos(_toRad(lat2)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    return R * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  }

  double _toRad(double deg) => deg * math.pi / 180;

  double _totalKm() {
    if (_markOutPos == null) return 0;
    return _haversineDistance(
      _markInPos.latitude, _markInPos.longitude,
      _markOutPos!.latitude, _markOutPos!.longitude,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [

          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _midPoint,
              initialZoom: _zoomLevel,
            ),
            children: [
              
              TileLayer(
                urlTemplate:
                    'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.zyromate',
              ),
              // Route line
              if (_markOutPos != null)
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: [_markInPos, _markOutPos!],
                      color: AppColors.primary,
                      strokeWidth: 4,
                    ),
                  ],
                ),
              // Markers
              MarkerLayer(
                markers: [
                  
                  Marker(
                    point: _markInPos,
                    width: 40,
                    height: 40,
                    child: const Icon(
                      Icons.location_on,
                      color: Colors.green,
                      size: 40,
                    ),
                  ),
              
                  if (_markOutPos != null)
                    Marker(
                      point: _markOutPos!,
                      width: 40,
                      height: 40,
                      child: const Icon(
                        Icons.location_on,
                        color: Colors.red,
                        size: 40,
                      ),
                    ),
                ],
              ),
            ],
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppDimensions.paddingS),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        shape: BoxShape.circle,
                        boxShadow: const [
                          BoxShadow(color: Colors.black26, blurRadius: 4),
                        ],
                      ),
                      child: const Icon(
                        Icons.arrow_back_ios,
                        size: 18,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text('My Route', style: AppTextStyles.heading3),
                  const Spacer(),
                  const ProfileAvatar(size: 38),
                ],
              ),
            ),
          ),

          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.all(AppDimensions.paddingM),
              decoration: const BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(AppDimensions.radiusXL),
                  topRight: Radius.circular(AppDimensions.radiusXL),
                ),
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    const ProfileAvatar(size: 44),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          widget.record.date,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          '${widget.record.markInTime ?? '--'} → ${widget.record.markOutTime ?? '--'}',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Text(
                      '${_totalKm().toStringAsFixed(1)} Km',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(width: 12),
                    GestureDetector(
                      onTap: () {
                        _mapController.move(_midPoint, _zoomLevel);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                          color: Colors.white24,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.refresh,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}