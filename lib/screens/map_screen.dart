import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:loveling/theme/colors.dart';
import 'package:loveling/models/loveling_models.dart';
import 'package:loveling/screens/special_days_screen.dart';
import 'package:loveling/screens/widget_gallery_screen.dart';
import 'package:loveling/screens/pet_screen.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final LovelingState _state = LovelingState();
  final MapController _mapController = MapController();

  @override
  void initState() {
    super.initState();
    // Schedule a small delay to center the map between the two coordinates
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _centerBetweenCouples();
    });
  }

  void _centerBetweenCouples() {
    final double centerLat = (_state.ryoLat + _state.nailaLat) / 2;
    final double centerLng = (_state.ryoLng + _state.nailaLng) / 2;
    _mapController.move(LatLng(centerLat, centerLng), 7.5);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _state,
      builder: (context, _) {
        final role = _state.currentRole;
        final primaryColor = LovelingColors.getPrimary(role);
        final cardBg = LovelingColors.getCardBg(role);
        final border = LovelingColors.getBorder(role);
        final textPrimary = LovelingColors.getTextPrimary(role);
        final textMuted = LovelingColors.getTextMuted(role);

        final ryoCoords = LatLng(_state.ryoLat, _state.ryoLng);
        final nailaCoords = LatLng(_state.nailaLat, _state.nailaLng);

        // Calculate actual distance
        final double distanceKm = _state.ryoLat != 0 
            ? LatLng(0,0) == LatLng(0,0) // simple line distance
                ? const Distance().as(LengthUnit.Kilometer, ryoCoords, nailaCoords).toDouble()
                : 120.0
            : 120.0;

        return Scaffold(
          body: Stack(
            children: [
              // 1. Interactive Peta Real-time (using OpenStreetMap)
              FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: LatLng((_state.ryoLat + _state.nailaLat) / 2, (_state.ryoLng + _state.nailaLng) / 2),
                  initialZoom: 7.5,
                  minZoom: 4,
                  maxZoom: 18,
                ),
                children: [
                  TileLayer(
                    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.personal.loveling.loveling',
                  ),
                  PolylineLayer(
                    polylines: [
                      Polyline(
                        points: [ryoCoords, nailaCoords],
                        strokeWidth: 4.0,
                        color: primaryColor.withOpacity(0.7),
                        isDotted: true,
                      ),
                    ],
                  ),
                  MarkerLayer(
                    markers: [
                      // Ryo's Marker (Blue-ish)
                      Marker(
                        point: ryoCoords,
                        width: 80,
                        height: 80,
                        child: _buildAvatarMarker(
                          name: 'Ryo',
                          emoji: '👨‍💻',
                          color: LovelingColors.bluePrimary,
                          battery: _state.ryoBattery,
                          isCharging: _state.ryoCharging,
                        ),
                      ),
                      // Naila's Marker (Pink-ish)
                      Marker(
                        point: nailaCoords,
                        width: 80,
                        height: 80,
                        child: _buildAvatarMarker(
                          name: 'Naila',
                          emoji: '👩‍🎨',
                          color: LovelingColors.pinkPrimary,
                          battery: _state.nailaBattery,
                          isCharging: _state.nailaCharging,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              // 2. Clocks & Header Overlay (Bandung & Cirebon Clocks)
              Positioned(
                top: 16,
                left: 16,
                right: 16,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  decoration: BoxDecoration(
                    color: cardBg.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: border, width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      )
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildHeaderClock(
                        city: 'Bandung',
                        locationName: _state.ryoLocation,
                        battery: _state.ryoBattery,
                        isCharging: _state.ryoCharging,
                        emoji: '💙',
                        textPrimary: textPrimary,
                        textMuted: textMuted,
                      ),
                      Container(
                        height: 30,
                        width: 1,
                        color: border,
                      ),
                      _buildHeaderClock(
                        city: 'Cirebon',
                        locationName: _state.nailaLocation,
                        battery: _state.nailaBattery,
                        isCharging: _state.nailaCharging,
                        emoji: '💖',
                        textPrimary: textPrimary,
                        textMuted: textMuted,
                      ),
                    ],
                  ),
                ),
              ),

              // 3. Float Distance Button
              Positioned(
                top: 100,
                left: MediaQuery.of(context).size.width / 2 - 80,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: primaryColor,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: primaryColor.withOpacity(0.4),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      )
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.favorite, color: Colors.white, size: 14),
                      const SizedBox(width: 6),
                      Text(
                        'Jarak: ${distanceKm.toStringAsFixed(1)} KM',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // 4. Quick Action Menu and Location History (Bottom Sheet View Style)
              Positioned(
                bottom: 16,
                left: 16,
                right: 16,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Recenter Floating Action Button
                    Align(
                      alignment: Alignment.centerRight,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 8.0),
                        child: FloatingActionButton.small(
                          onPressed: _centerBetweenCouples,
                          backgroundColor: cardBg,
                          foregroundColor: primaryColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(color: border, width: 1.5),
                          ),
                          child: const Icon(Icons.my_location),
                        ),
                      ),
                    ),

                    // Quick Actions Panel
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(color: border, width: 1.5),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.06),
                            blurRadius: 15,
                            offset: const Offset(0, 5),
                          )
                        ],
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _buildQuickMenuButton(
                                label: 'GPS Tracker',
                                icon: _state.useRealGPS ? Icons.gps_fixed : Icons.gps_off,
                                color: const Color(0xFF10B981),
                                active: _state.useRealGPS,
                                onTap: () {
                                  _state.updateNotificationSettings(
                                    useGPS: !_state.useRealGPS,
                                  );
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        _state.useRealGPS
                                            ? 'Real-Time GPS Aktif!'
                                            : 'Mode Simulasi Aktif (Bandung-Cirebon)',
                                      ),
                                      duration: const Duration(seconds: 2),
                                    ),
                                  );
                                },
                              ),
                              _buildQuickMenuButton(
                                label: 'Hari Spesial',
                                icon: Icons.calendar_month,
                                color: const Color(0xFFF59E0B),
                                active: false,
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (context) => const SpecialDaysScreen()),
                                  );
                                },
                              ),
                              _buildQuickMenuButton(
                                label: 'Milo Pet',
                                icon: Icons.pets,
                                color: const Color(0xFFEC4899),
                                active: false,
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (context) => const PetScreen()),
                                  );
                                },
                              ),
                              _buildQuickMenuButton(
                                label: 'Widget',
                                icon: Icons.widgets_outlined,
                                color: const Color(0xFF3B82F6),
                                active: false,
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (context) => const WidgetGalleryScreen()),
                                  );
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAvatarMarker({
    required String name,
    required String emoji,
    required Color color,
    required int battery,
    required bool isCharging,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Battery status bubble
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: color, width: 1.5),
            boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 2)],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$battery%',
                style: const TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
              const SizedBox(width: 2),
              Icon(
                isCharging ? Icons.flash_on : Icons.battery_std,
                size: 8,
                color: isCharging ? Colors.amber : (battery < 20 ? Colors.red : Colors.green),
              ),
            ],
          ),
        ),
        const SizedBox(height: 2),
        // Circle Avatar with Ring
        Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: color, width: 3),
            boxShadow: const [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 6,
                offset: Offset(0, 3),
              )
            ],
          ),
          child: CircleAvatar(
            radius: 18,
            backgroundColor: color.withOpacity(0.1),
            child: Text(emoji, style: const TextStyle(fontSize: 18)),
          ),
        ),
      ],
    );
  }

  Widget _buildHeaderClock({
    required String city,
    required String locationName,
    required int battery,
    required bool isCharging,
    required String emoji,
    required Color textPrimary,
    required Color textMuted,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 14)),
            const SizedBox(width: 4),
            Text(
              city,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        SizedBox(
          width: 120,
          child: Text(
            locationName,
            style: TextStyle(
              fontSize: 11,
              color: textMuted,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickMenuButton({
    required String label,
    required IconData icon,
    required Color color,
    required bool active,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: active ? color : color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: active ? Colors.white : color,
              size: 20,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }
}
