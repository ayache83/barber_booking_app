import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_cancellable_tile_provider/flutter_map_cancellable_tile_provider.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:async';

class LocationPickerScreen extends StatefulWidget {
  final LatLng? initialLocation;
  final Function(LatLng)? onLocationSelected;

  const LocationPickerScreen({
    super.key,
    this.initialLocation,
    this.onLocationSelected,
  });

  @override
  State<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends State<LocationPickerScreen> {
  LatLng? _selectedLocation;
  final MapController _mapController = MapController();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    debugPrint(
      'DEBUG: LocationPicker initialized with: ${widget.initialLocation}',
    );
    _selectedLocation = widget.initialLocation;
    if (_selectedLocation != null) {
      _isLoading = false;
    } else {
      _getCurrentLocation();
    }
  }

  Future<void> _getCurrentLocation() async {
    try {
      // Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        // Location services are not enabled, show a message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('خدمات تحديد الموقع غير مفعلة')),
          );
        }
        setState(() {
          _isLoading = false;
          _selectedLocation = LatLng(24.7136, 46.6753); // Default to Riyadh
        });
        return;
      }

      // Check location permissions
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          // Permissions are denied
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('تم رفض أذونات تحديد الموقع')),
            );
          }
          setState(() {
            _isLoading = false;
            _selectedLocation = LatLng(24.7136, 46.6753); // Default to Riyadh
          });
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        // Permissions are denied forever
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('تم رفض أذونات تحديد الموقع بشكل دائم'),
            ),
          );
        }
        setState(() {
          _isLoading = false;
          _selectedLocation = LatLng(24.7136, 46.6753); // Default to Riyadh
        });
        return;
      }

      // Get current position
      final Position position =
          await Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy.bestForNavigation,
            timeLimit: const Duration(seconds: 20),
          ).timeout(
            const Duration(seconds: 20),
            onTimeout: () {
              throw TimeoutException(
                'Location request timed out',
                const Duration(seconds: 20),
              );
            },
          );

      setState(() {
        _isLoading = false;
        _selectedLocation = LatLng(position.latitude, position.longitude);
        _mapController.move(_selectedLocation!, 15);
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _selectedLocation = LatLng(24.7136, 46.6753); // Default to Riyadh
      });
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('حدث خطأ في تحديد الموقع: \$e')));
      }
    }
  }

  void _onMapTap(TapPosition tapPosition, LatLng point) {
    setState(() {
      _selectedLocation = point;
      if (widget.onLocationSelected != null) {
        widget.onLocationSelected!(point);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF181611),
        elevation: 0,
        leading: GestureDetector(
          onTap: () {
            Navigator.pop(context);
          },
          child: Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF28728A),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.arrow_back_ios,
              color: Colors.white,
              size: 24,
            ),
          ),
        ),
        title: Text(
          'تحديد موقع المحل',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
            fontFamily: 'Cairo',
          ),
        ),
        centerTitle: true,
        actions: [
          if (_selectedLocation != null)
            IconButton(
              onPressed: () {
                Navigator.pop(context, _selectedLocation);
              },
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFECB613),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.check, color: Color(0xFF181611)),
              ),
            ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            color: const Color(0xFF544D3B).withValues(alpha: 0.2),
            height: 1,
          ),
        ),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFFECB613)),
            )
          : Stack(
              children: [
                FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter:
                        _selectedLocation ?? LatLng(24.7136, 46.6753),
                    initialZoom: 15,
                    minZoom: 3,
                    maxZoom: 18,
                    onTap: _onMapTap,
                    interactionOptions: InteractionOptions(
                      flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                    ),
                    backgroundColor: const Color(0xFFF5F5F5),
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.example.barber_booking',
                      tileProvider: CancellableNetworkTileProvider(),
                      maxZoom: 18,
                      minZoom: 3,
                      errorTileCallback: (tile, error, stackTrace) {
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'فشل تحميل الخريطة، يرجى المحاولة مرة أخرى',
                              ),
                              duration: Duration(seconds: 2),
                            ),
                          );
                        }
                      },
                      fallbackUrl:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    ),
                    if (_selectedLocation != null)
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: _selectedLocation!,
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(
                                  0xFFECB613,
                                ).withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: const Color(
                                    0xFFECB613,
                                  ).withValues(alpha: 0.4),
                                ),
                              ),
                              child: const Icon(
                                Icons.location_on,
                                color: Color(0xFFECB613),
                                size: 32,
                              ),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
                Positioned(
                  bottom: 16,
                  left: 16,
                  right: 16,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF181611).withValues(alpha: 0.8),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'اضغط على الخريطة لتحديد موقع المحل',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontFamily: 'Cairo',
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 80,
                  right: 16,
                  child: FloatingActionButton(
                    onPressed: _getCurrentLocation,
                    backgroundColor: const Color(0xFF28728A),
                    child: const Icon(Icons.my_location, color: Colors.white),
                  ),
                ),
              ],
            ),
    );
  }
}
