import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:loveling/theme/colors.dart';
import 'package:loveling/models/loveling_models.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> with TickerProviderStateMixin {
  late Timer _timer;
  late DateTime _currentTime;
  final LovelingState _state = LovelingState();

  // For Love8 Full Screen Overlays
  String? _activeOverlayType;

  // For floating particles animation
  final List<_InteractionParticle> _particles = [];
  late AnimationController _particleController;

  @override
  void initState() {
    super.initState();
    _currentTime = DateTime.now();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _currentTime = DateTime.now();
        });
      }
    });

    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..addListener(() {
        if (mounted) {
          setState(() {
            _particles.removeWhere((p) => p.isDead);
            for (var p in _particles) {
              p.update();
            }
          });
        }
      });
  }

  @override
  void dispose() {
    _timer.cancel();
    _particleController.dispose();
    super.dispose();
  }

  void _triggerInteraction(String type) {
    // Determine emojis based on type
    List<String> emojis = [];
    if (type == 'hug') emojis = ['🫂', '💖', '💝', '❤'];
    if (type == 'kiss') emojis = ['💋', '😘', '💕', '💘'];
    if (type == 'poke') emojis = ['👉', '👋', '😜', '✨'];
    if (type == 'pinch') emojis = ['🤏', '✨', '⭐', '😆'];

    final random = math.Random();
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    // Spawn 18 particles shooting up from the bottom center
    for (int i = 0; i < 18; i++) {
      final emoji = emojis[random.nextInt(emojis.length)];
      final angle = -math.pi / 2 + (random.nextDouble() - 0.5) * 0.6; // upward arc
      final speed = 8.0 + random.nextDouble() * 7.0;

      _particles.add(_InteractionParticle(
        x: screenWidth / 2 + (random.nextDouble() - 0.5) * 40,
        y: screenHeight - 120,
        speedX: math.cos(angle) * speed,
        speedY: math.sin(angle) * speed,
        scale: 0.7 + random.nextDouble() * 0.8,
        emoji: emoji,
        rotationSpeed: (random.nextDouble() - 0.5) * 0.15,
      ));
    }

    _particleController.forward(from: 0.0);

    // Activating the full screen romantic overlay animatic (Love8 Style)
    setState(() {
      _activeOverlayType = type;
    });

    // Auto dismiss full screen overlay after 2.5 seconds
    Future.delayed(const Duration(milliseconds: 2500), () {
      if (mounted && _activeOverlayType == type) {
        setState(() {
          _activeOverlayType = null;
        });
      }
    });

    // Call state action to send interaction and show notification
    _state.sendInteraction(type);
  }

  DateTime _getMyTime() {
    return DateTime.now(); // Both Bandung & Cirebon are WIB (UTC+7)
  }

  DateTime _getPartnerTime() {
    return DateTime.now();
  }

  String _formatTime(DateTime time) {
    String hour = time.hour.toString().padLeft(2, '0');
    String minute = time.minute.toString().padLeft(2, '0');
    String second = time.second.toString().padLeft(2, '0');
    return '$hour:$minute:$second';
  }

  String _formatDate(DateTime date) {
    const months = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  void _showSettingsBottomSheet(BuildContext context) {
    DateTime tempMeetupDate = _state.nextMeetupDate;
    String selectedRole = _state.currentRole;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: LovelingColors.getCardBg(_state.currentRole),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final activeRoleColor = LovelingColors.getPrimary(selectedRole);
            final roleText = LovelingColors.getTextPrimary(selectedRole);

            return Padding(
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                top: 24,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: LovelingColors.getTextMuted(selectedRole).withOpacity(0.3),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Konfigurasi Loveling',
                      style: TextStyle(
                        fontFamily: 'Georgia',
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: roleText,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Dev Mode Role Toggle
                    const Text(
                      'Beralih Peran Aktif (Development)',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        // Ryo Segment
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              setModalState(() => selectedRole = 'ryo');
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                color: selectedRole == 'ryo'
                                    ? LovelingColors.blueLightBg
                                    : Colors.grey.shade100,
                                borderRadius: const BorderRadius.horizontal(left: Radius.circular(16)),
                                border: Border.all(
                                  color: selectedRole == 'ryo'
                                      ? LovelingColors.bluePrimary
                                      : Colors.grey.shade300,
                                  width: selectedRole == 'ryo' ? 2 : 1,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Text('👦 Ryo', style: TextStyle(fontWeight: FontWeight.bold)),
                                  if (selectedRole == 'ryo') ...[
                                    const SizedBox(width: 6),
                                    const Icon(Icons.check_circle, color: LovelingColors.bluePrimary, size: 16),
                                  ]
                                ],
                              ),
                            ),
                          ),
                        ),
                        // Naila Segment
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              setModalState(() => selectedRole = 'naila');
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                color: selectedRole == 'naila'
                                    ? LovelingColors.pinkLightBg
                                    : Colors.grey.shade100,
                                borderRadius: const BorderRadius.horizontal(right: Radius.circular(16)),
                                border: Border.all(
                                  color: selectedRole == 'naila'
                                      ? LovelingColors.pinkPrimary
                                      : Colors.grey.shade300,
                                  width: selectedRole == 'naila' ? 2 : 1,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Text('👧 Naila', style: TextStyle(fontWeight: FontWeight.bold)),
                                  if (selectedRole == 'naila') ...[
                                    const SizedBox(width: 6),
                                    const Icon(Icons.check_circle, color: LovelingColors.pinkPrimary, size: 16),
                                  ]
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Countdown Date Setting
                    const Text(
                      'Tanggal Pertemuan Berikutnya',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    const SizedBox(height: 10),
                    InkWell(
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: tempMeetupDate,
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(const Duration(days: 365)),
                          builder: (context, child) {
                            return Theme(
                              data: Theme.of(context).copyWith(
                                colorScheme: ColorScheme.light(
                                  primary: activeRoleColor,
                                  onPrimary: Colors.white,
                                  onSurface: roleText,
                                ),
                              ),
                              child: child!,
                            );
                          },
                        );
                        if (picked != null) {
                          setModalState(() {
                            tempMeetupDate = DateTime(
                              picked.year,
                              picked.month,
                              picked.day,
                              12,
                            );
                          });
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${tempMeetupDate.day}/${tempMeetupDate.month}/${tempMeetupDate.year}',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            Icon(Icons.calendar_month, color: activeRoleColor),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Save Button
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: activeRoleColor,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                          elevation: 0,
                        ),
                        onPressed: () {
                          setState(() {
                            if (_state.currentRole != selectedRole) {
                              _state.devToggleRole();
                            }
                            _state.updateNextMeetupDate(tempMeetupDate);
                          });
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text('Pengaturan berhasil disimpan! ❤'),
                              backgroundColor: LovelingColors.getPrimary(_state.currentRole),
                            ),
                          );
                        },
                        child: const Text('Simpan Pengaturan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _state,
      builder: (context, _) {
        final currentRole = _state.currentRole;
        final isRyo = currentRole == 'ryo';

        // Dynamic theme styling
        final myPrimary = LovelingColors.getPrimary(currentRole);
        final partnerPrimary = LovelingColors.getPrimary(isRyo ? 'naila' : 'ryo');
        final myBg = LovelingColors.getBackground(currentRole);
        final partnerBg = LovelingColors.getBackground(isRyo ? 'naila' : 'ryo');
        final myCardBg = LovelingColors.getCardBg(currentRole);
        final myBorder = LovelingColors.getBorder(currentRole);
        final myTextPrimary = LovelingColors.getTextPrimary(currentRole);
        final myTextMuted = LovelingColors.getTextMuted(currentRole);

        // Clocks configurations
        final myCity = _state.myLocation;
        final partnerCity = _state.partnerLocation;
        final myWeather = isRyo ? 'Hujan, 22°C' : 'Cerah Berangin, 29°C';
        final partnerWeather = isRyo ? 'Cerah Berangin, 29°C' : 'Hujan, 22°C';

        // Meetup date countdown calculations
        final difference = _state.nextMeetupDate.difference(_currentTime);
        final days = difference.inDays;
        final hours = difference.inHours % 24;
        final minutes = difference.inMinutes % 60;

        return Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // App Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Halo ${isRyo ? 'Ryo' : 'Naila'},',
                            style: TextStyle(
                              fontSize: 16,
                              color: myTextMuted,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Our Space',
                            style: TextStyle(
                              fontFamily: 'Georgia',
                              fontSize: 32,
                              color: myTextPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        icon: Icon(Icons.settings_outlined, color: myTextPrimary),
                        onPressed: () => _showSettingsBottomSheet(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Clocks & Battery Row (Love8 Style Map Widget)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: myCardBg,
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(color: myBorder, width: 1.5),
                      boxShadow: [
                        BoxShadow(
                          color: myPrimary.withOpacity(0.04),
                          blurRadius: 16,
                          offset: const Offset(0, 8),
                        )
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Clocks & Battery Row
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Ryo Status (Left)
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '👦 Ryo (${_state.ryoLocation})',
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 10, color: LovelingColors.bluePrimary),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    _formatTime(_getMyTime()),
                                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: myTextPrimary),
                                  ),
                                  const SizedBox(height: 2),
                                  Row(
                                    children: [
                                      Icon(
                                        _state.ryoCharging ? Icons.battery_charging_full : Icons.battery_std,
                                        color: _state.ryoBattery <= 20 ? Colors.red : Colors.green,
                                        size: 13,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${_state.ryoBattery}% ${_state.ryoCharging ? "(Cas)" : ""}',
                                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: myTextMuted),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            // Connector Icon
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: myPrimary.withOpacity(0.06),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(Icons.favorite, color: myPrimary, size: 16),
                            ),
                            // Naila Status (Right)
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '👧 Naila (${_state.nailaLocation})',
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 10, color: LovelingColors.pinkPrimary),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    _formatTime(_getPartnerTime()),
                                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: myTextPrimary),
                                  ),
                                  const SizedBox(height: 2),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      Icon(
                                        _state.nailaCharging ? Icons.battery_charging_full : Icons.battery_std,
                                        color: _state.nailaBattery <= 20 ? Colors.red : Colors.green,
                                        size: 13,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${_state.nailaBattery}% ${_state.nailaCharging ? "(Cas)" : ""}',
                                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: myTextMuted),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        // Mini Map Visualizer
                        Container(
                          height: 110,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.02),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: myBorder.withOpacity(0.5), width: 1),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: Stack(
                              children: [
                                // Stylized grid background representing maps
                                Positioned.fill(
                                  child: CustomPaint(
                                    painter: _MapGridPainter(myPrimary.withOpacity(0.1)),
                                  ),
                                ),
                                // Route line from Ryo to Naila
                                Positioned.fill(
                                  child: CustomPaint(
                                    painter: _RouteLinePainter(
                                      lat1: _state.ryoLat, lng1: _state.ryoLng,
                                      lat2: _state.nailaLat, lng2: _state.nailaLng,
                                      color: myPrimary,
                                    ),
                                  ),
                                ),
                                // Center Distance Marker
                                Center(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: myPrimary,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Text(
                                      'Jarak: 234 KM',
                                      style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ),
                                // Ryo Pin (Bandung side, leftish)
                                Positioned(
                                  left: 30 + (math.sin(_state.ryoLat * 1000) * 10).abs(),
                                  top: 30 + (math.cos(_state.ryoLng * 1000) * 10).abs(),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(4),
                                        decoration: BoxDecoration(
                                          color: LovelingColors.bluePrimary,
                                          shape: BoxShape.circle,
                                          border: Border.all(color: Colors.white, width: 1.5),
                                        ),
                                        child: const Text('👦', style: TextStyle(fontSize: 14)),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(0.9),
                                          borderRadius: BorderRadius.circular(4),
                                          border: Border.all(color: Colors.grey.withOpacity(0.3), width: 0.5),
                                        ),
                                        child: const Text(
                                          'Ryo',
                                          style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                // Naila Pin (Cirebon side, rightish)
                                Positioned(
                                  right: 30 + (math.sin(_state.nailaLat * 1000) * 10).abs(),
                                  bottom: 20 + (math.cos(_state.nailaLng * 1000) * 10).abs(),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(4),
                                        decoration: BoxDecoration(
                                          color: LovelingColors.pinkPrimary,
                                          shape: BoxShape.circle,
                                          border: Border.all(color: Colors.white, width: 1.5),
                                        ),
                                        child: const Text('👧', style: TextStyle(fontSize: 14)),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(0.9),
                                          borderRadius: BorderRadius.circular(4),
                                          border: Border.all(color: Colors.grey.withOpacity(0.3), width: 0.5),
                                        ),
                                        child: const Text(
                                          'Naila',
                                          style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Countdown Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    decoration: BoxDecoration(
                      color: myPrimary.withOpacity(0.06),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: myPrimary.withOpacity(0.12), width: 1.5),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: myPrimary,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.favorite, color: Colors.white, size: 18),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Menuju Temu Berikutnya',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: myPrimary,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                difference.isNegative
                                    ? 'Saatnya bertemu! ❤'
                                    : '$days Hari $hours Jam $minutes Menit',
                                style: TextStyle(
                                  fontFamily: 'Georgia',
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: myTextPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  _buildLoverPetPanel(context, myCardBg, myBorder, myPrimary, myTextPrimary, myTextMuted),
                  const SizedBox(height: 24),

                  // Partner Mood & Info Card (Styled pink if partner is Naila)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: myCardBg,
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(color: LovelingColors.getBorder(isRyo ? 'naila' : 'ryo'), width: 1.5),
                      boxShadow: [
                        BoxShadow(
                          color: partnerPrimary.withOpacity(0.04),
                          blurRadius: 16,
                          offset: const Offset(0, 8),
                        )
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Kondisi ${_state.partnerName}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: LovelingColors.getTextMuted(isRyo ? 'naila' : 'ryo'),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: partnerPrimary.withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                _getMoodEmoji(_state.partnerMood),
                                style: const TextStyle(fontSize: 32),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${_state.partnerLocation} • ${_state.partnerMood}',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      color: LovelingColors.getTextPrimary(isRyo ? 'naila' : 'ryo'),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Kirim interaksi cepat untuk menemani harinya!',
                                    style: TextStyle(fontSize: 12, color: myTextMuted),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // 4 Quick Interactions Buttons Grid/Row
                        const Text(
                          'Kirim Interaksi Cepat',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.grey),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(child: _buildInteractionBtn('hug', '🫂 Peluk', partnerPrimary)),
                            const SizedBox(width: 8),
                            Expanded(child: _buildInteractionBtn('kiss', '💋 Cium', partnerPrimary)),
                            const SizedBox(width: 8),
                            Expanded(child: _buildInteractionBtn('poke', '👉 Colek', partnerPrimary)),
                            const SizedBox(width: 8),
                            Expanded(child: _buildInteractionBtn('pinch', '🤏 Cubit', partnerPrimary)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // My Mood Tracker Card (Blue-styled for Ryo, Pink-styled for Naila)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: myCardBg,
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(color: myBorder, width: 1.5),
                      boxShadow: [
                        BoxShadow(
                          color: myPrimary.withOpacity(0.04),
                          blurRadius: 16,
                          offset: const Offset(0, 8),
                        )
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Mood Kamu Hari Ini',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: myTextMuted,
                          ),
                        ),
                        const SizedBox(height: 16),
                        
                        // Full Moods Grid Picker
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 5,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 8,
                            childAspectRatio: 0.72,
                          ),
                          itemCount: LovelingState.availableMoods.length,
                          itemBuilder: (context, index) {
                            final mood = LovelingState.availableMoods[index];
                            return _buildMoodGridBtn(mood['name']!, mood['emoji']!, myPrimary, myTextPrimary);
                          },
                        ),
                        
                        const SizedBox(height: 20),
                        Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: myPrimary.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Text(
                              'Mood Terpasang: ${_state.myMood} ${_getMoodEmoji(_state.myMood)}',
                              style: TextStyle(
                                fontSize: 13,
                                color: myPrimary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Animated Emoji Particles Overlay
            IgnorePointer(
              child: CustomPaint(
                size: Size.infinite,
                painter: _InteractionParticlePainter(_particles),
              ),
            ),

            // Love8 Romantic Full-Screen Overlay Effects
            if (_activeOverlayType != null)
              Positioned.fill(
                child: Container(
                  color: Colors.black.withOpacity(0.55),
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _activeOverlayType = null;
                      });
                    },
                    child: _buildRomanticOverlay(_activeOverlayType!),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildInteractionBtn(String actionType, String label, Color accentColor) {
    return InkWell(
      onTap: () => _triggerInteraction(actionType),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: accentColor.withOpacity(0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: accentColor.withOpacity(0.2), width: 1),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: accentColor,
          ),
        ),
      ),
    );
  }

  Widget _buildMoodGridBtn(String moodName, String emoji, Color primaryColor, Color textColor) {
    final isSelected = _state.myMood == moodName;

    return GestureDetector(
      onTap: () {
        _state.updateMyMood(moodName);
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isSelected ? primaryColor.withOpacity(0.15) : Colors.transparent,
              border: Border.all(
                color: isSelected ? primaryColor : Colors.transparent,
                width: 1.5,
              ),
              shape: BoxShape.circle,
            ),
            child: Text(
              emoji,
              style: const TextStyle(fontSize: 24),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            moodName,
            style: TextStyle(
              fontSize: 10,
              color: isSelected ? primaryColor : textColor.withOpacity(0.7),
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  String _getMoodEmoji(String moodName) {
    final mood = LovelingState.availableMoods.firstWhere(
      (m) => m['name'] == moodName,
      orElse: () => {'name': '', 'emoji': '😊'},
    );
    return mood['emoji']!;
  }

  Widget _buildLoverPetPanel(
    BuildContext context,
    Color myCardBg,
    Color myBorder,
    Color myPrimary,
    Color myTextPrimary,
    Color myTextMuted,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: myCardBg,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: myBorder, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: myPrimary.withOpacity(0.04),
            blurRadius: 16,
            offset: const Offset(0, 8),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Peliharaan Kita 🐱',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: myTextMuted),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${_state.pet.name} (Level ${_state.pet.loveLevel ~/ 10 + 1})',
                    style: TextStyle(fontFamily: 'Georgia', fontSize: 18, fontWeight: FontWeight.bold, color: myTextPrimary),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: myPrimary.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(Icons.favorite, color: myPrimary, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      'Cinta: ${_state.pet.loveLevel}%',
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: myPrimary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Bouncing Animated Pet Display
          Center(
            child: SizedBox(
              height: 90,
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: 1),
                duration: const Duration(seconds: 1),
                curve: Curves.easeInOut,
                builder: (context, val, child) {
                  return Transform.translate(
                    offset: Offset(0, math.sin(_currentTime.second * 2) * 5),
                    child: child,
                  );
                },
                child: Column(
                  children: [
                    const Text('🐱', style: TextStyle(fontSize: 48)),
                    const SizedBox(height: 4),
                    Text(
                      _state.pet.energy <= 20 ? 'Milo sedang lelah... 💤' : 'Milo senang bermanja! ✨',
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: myTextMuted),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Progress Bars for stats
          _buildStatBar('Kebahagiaan 💖', _state.pet.happiness, Colors.pinkAccent),
          const SizedBox(height: 8),
          _buildStatBar('Energi ⚡', _state.pet.energy, Colors.amber),
          const SizedBox(height: 20),
          // Pet Actions
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: myPrimary.withOpacity(0.06),
                    foregroundColor: myPrimary,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: () {
                    _state.feedPet();
                    _triggerPetParticle('🍲');
                  },
                  child: const Text('🍲 Makan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: myPrimary.withOpacity(0.06),
                    foregroundColor: myPrimary,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: () {
                    _state.bathPet();
                    _triggerPetParticle('🧼');
                  },
                  child: const Text('🚿 Mandi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: myPrimary.withOpacity(0.06),
                    foregroundColor: myPrimary,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: () {
                    _state.playWithPet();
                    _triggerPetParticle('🎾');
                  },
                  child: const Text('🎾 Main', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatBar(String label, int value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey)),
            Text('$value%', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: value / 100,
            backgroundColor: color.withOpacity(0.1),
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 6,
          ),
        ),
      ],
    );
  }

  void _triggerPetParticle(String emoji) {
    final random = math.Random();
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    // Spawn 10 floating pet interaction elements
    for (int i = 0; i < 10; i++) {
      final angle = -math.pi / 2 + (random.nextDouble() - 0.5) * 0.4;
      final speed = 6.0 + random.nextDouble() * 5.0;

      _particles.add(_InteractionParticle(
        x: screenWidth / 2 + (random.nextDouble() - 0.5) * 80,
        y: screenHeight / 2 + 50,
        speedX: math.cos(angle) * speed,
        speedY: math.sin(angle) * speed,
        scale: 0.8 + random.nextDouble() * 0.6,
        emoji: emoji,
        rotationSpeed: (random.nextDouble() - 0.5) * 0.1,
      ));
    }
    _particleController.forward(from: 0.0);
  }

  Widget _buildRomanticOverlay(String type) {
    String message = '';
    String visualEmoji = '';
    if (type == 'hug') {
      message = 'Pelukan hangat melingkarimu! 🫂❤';
      visualEmoji = '🫂';
    } else if (type == 'kiss') {
      message = 'Mwah! Ciuman manis dikirim! 💋😘';
      visualEmoji = '💋';
    } else if (type == 'poke') {
      message = 'Colekan gemas! 👉😜';
      visualEmoji = '👉';
    } else if (type == 'pinch') {
      message = 'Cubitan manja! 🤏✨';
      visualEmoji = '🤏';
    }

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0.0, end: 1.0),
            duration: const Duration(milliseconds: 700),
            curve: Curves.elasticOut,
            builder: (context, scale, child) {
              return Transform.scale(
                scale: scale * 2.5,
                child: child,
              );
            },
            child: Text(visualEmoji, style: const TextStyle(fontSize: 48)),
          ),
          const SizedBox(height: 48),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.9),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 10,
                )
              ],
            ),
            child: Text(
              message,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: LovelingColors.getPrimary(_state.currentRole),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Particle Engine Classes
class _InteractionParticle {
  double x;
  double y;
  final double speedX;
  final double speedY;
  final double scale;
  final String emoji;
  double opacity = 1.0;
  double rotation = 0.0;
  final double rotationSpeed;

  _InteractionParticle({
    required this.x,
    required this.y,
    required this.speedX,
    required this.speedY,
    required this.scale,
    required this.emoji,
    required this.rotationSpeed,
  });

  bool get isDead => opacity <= 0;

  void update() {
    x += speedX;
    y += speedY;
    rotation += rotationSpeed;
    opacity -= 0.015; // smooth slow fade
    if (opacity < 0) opacity = 0;
  }
}

class _InteractionParticlePainter extends CustomPainter {
  final List<_InteractionParticle> particles;
  _InteractionParticlePainter(this.particles);

  @override
  void paint(Canvas canvas, Size size) {
    for (var p in particles) {
      if (p.isDead) continue;
      
      final textPainter = TextPainter(
        text: TextSpan(
          text: p.emoji,
          style: TextStyle(
            fontSize: 26 * p.scale,
            color: Colors.white.withOpacity(p.opacity.clamp(0.0, 1.0)),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      canvas.save();
      canvas.translate(p.x, p.y);
      canvas.rotate(p.rotation);
      
      // Center the text painter
      textPainter.paint(
        canvas,
        Offset(-textPainter.width / 2, -textPainter.height / 2),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class _MapGridPainter extends CustomPainter {
  final Color color;
  _MapGridPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 0.5;

    double step = 20.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }

    final dotPaint = Paint()..color = color.withOpacity(0.5);
    final points = [
      const Offset(50, 30),
      const Offset(120, 80),
      const Offset(220, 20),
      const Offset(180, 90),
      const Offset(90, 60),
    ];
    for (var pt in points) {
      canvas.drawCircle(pt, 2, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _RouteLinePainter extends CustomPainter {
  final double lat1, lng1, lat2, lng2;
  final Color color;
  _RouteLinePainter({
    required this.lat1, required this.lng1,
    required this.lat2, required this.lng2,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withOpacity(0.4)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    final path = Path();
    path.moveTo(60, 60);
    path.quadraticBezierTo(size.width / 2, 10, size.width - 60, size.height - 50);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

