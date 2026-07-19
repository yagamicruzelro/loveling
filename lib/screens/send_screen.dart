import 'dart:async' as async_timer;
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:loveling/theme/colors.dart';
import 'package:loveling/models/loveling_models.dart';

class SendScreen extends StatefulWidget {
  const SendScreen({super.key});

  @override
  State<SendScreen> createState() => _SendScreenState();
}

class _SendScreenState extends State<SendScreen> {
  final TextEditingController _noteController = TextEditingController();
  final TextEditingController _promptController = TextEditingController();

  bool _isLocked = false;
  String _lockType = 'mood'; // 'mood', 'time', 'location'
  String _lockValue = 'Senang'; // Default lock condition value
  
  String? _attachedImagePath; // Path to card or real image
  bool _attachedIsVideo = false; // Is the media path a video?
  
  bool _hasAudio = false;
  bool _isRecording = false;
  int _recordingSeconds = 0;
  async_timer.Timer? _recordingTimer;

  final LovelingState _state = LovelingState();
  final ImagePicker _picker = ImagePicker();

  @override
  void dispose() {
    _noteController.dispose();
    _promptController.dispose();
    _recordingTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_state.triggerCameraShortcut) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _state.setTriggerCameraShortcut(false);
        _showCameraOptions();
      });
    }
  }

  // Pick image from native gallery
  Future<void> _pickImageFromGallery() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1080,
        maxHeight: 1080,
        imageQuality: 85,
      );
      if (image != null) {
        setState(() {
          _attachedImagePath = image.path;
          _attachedIsVideo = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Foto berhasil dilampirkan! 🖼'),
            backgroundColor: LovelingColors.getPrimary(_state.currentRole),
          ),
        );
      }
    } catch (_) {
      setState(() {
        _attachedImagePath = 'simulated_card_lovey';
        _attachedIsVideo = false;
      });
    }
  }

  void _showCameraOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: LovelingColors.getCardBg(_state.currentRole),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        final currentRole = _state.currentRole;
        final primaryColor = LovelingColors.getPrimary(currentRole);

        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 16),
              const Text(
                'Pilih Kamera',
                style: TextStyle(
                  fontFamily: 'Georgia',
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: Icon(Icons.camera_alt, color: primaryColor),
                title: const Text('Kamera HP (Native)', style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text('Gunakan kamera bawaan perangkat Anda'),
                onTap: () {
                  Navigator.pop(context);
                  _launchNativeCamera();
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: Icon(Icons.auto_awesome, color: primaryColor),
                title: const Text('Simulasi Kamera Loveling', style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text('Gemas & Romantis (Mendukung Foto & Video)'),
                onTap: () {
                  Navigator.pop(context);
                  _openCameraSimulator();
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  Future<void> _launchNativeCamera() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1080,
        maxHeight: 1080,
        imageQuality: 85,
      );
      if (image != null) {
        setState(() {
          _attachedImagePath = image.path;
          _attachedIsVideo = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Foto berhasil diambil! 📸'),
            backgroundColor: LovelingColors.getPrimary(_state.currentRole),
          ),
        );
      }
    } catch (_) {
      _openCameraSimulator();
    }
  }

  void _openCameraSimulator() {
    showGeneralDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.95),
      barrierDismissible: false,
      transitionDuration: const Duration(milliseconds: 250),
      pageBuilder: (context, anim1, anim2) {
        return _CameraSimulatorView(
          onMediaCaptured: (String path, bool isVideo) {
            setState(() {
              _attachedImagePath = path;
              _attachedIsVideo = isVideo;
            });
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(isVideo ? 'Video berhasil direkam! 🎥' : 'Foto berhasil diambil! 📸'),
                backgroundColor: LovelingColors.getPrimary(_state.currentRole),
              ),
            );
          },
        );
      },
    );
  }

  // Voice Note hold-to-record triggers
  void _startVoiceRecording() {
    setState(() {
      _isRecording = true;
      _recordingSeconds = 0;
    });

    _recordingTimer = async_timer.Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _recordingSeconds++;
      });
    });
  }

  void _stopVoiceRecording() {
    _recordingTimer?.cancel();
    setState(() {
      _isRecording = false;
      _hasAudio = true;
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Pesan suara berhasil direkam! 🎙❤'),
        duration: const Duration(seconds: 2),
        backgroundColor: LovelingColors.getPrimary(_state.currentRole),
      ),
    );
  }

  void _send() {
    final noteText = _noteController.text.trim();

    // Verification: allow sending if we have text OR media OR audio note
    if (noteText.isEmpty && _attachedImagePath == null && !_hasAudio) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pesan tidak boleh kosong! Tulis pesan, rekam suara, atau lampirkan media.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    // Determine custom prompt based on selected lock condition
    String finalPrompt = _promptController.text.trim();
    if (_isLocked && finalPrompt.isEmpty) {
      if (_lockType == 'mood') {
        finalPrompt = 'Buka saat mood kamu "$_lockValue"';
      } else if (_lockType == 'time') {
        finalPrompt = 'Buka setelah tanggal $_lockValue';
      } else if (_lockType == 'location') {
        finalPrompt = 'Buka saat kamu berada di $_lockValue';
      }
    }

    _state.addPost(
      noteText.isEmpty ? (_hasAudio ? '🎤 Mengirim Pesan Suara' : '🖼 Mengirim Media') : noteText,
      mediaPath: _attachedImagePath,
      audioPath: _hasAudio ? 'mock_audio.mp3' : null,
      isLocked: _isLocked,
      unlockPrompt: _isLocked ? finalPrompt : null,
      isVideo: _attachedIsVideo,
      unlockConditionType: _isLocked ? _lockType : null,
      unlockConditionValue: _isLocked ? _lockValue : null,
    );

    // Reset input fields
    _noteController.clear();
    _promptController.clear();
    setState(() {
      _isLocked = false;
      _attachedImagePath = null;
      _attachedIsVideo = false;
      _hasAudio = false;
    });

    // Show success dialog
    showDialog(
      context: context,
      builder: (context) {
        final primaryColor = LovelingColors.getPrimary(_state.currentRole);

        return AlertDialog(
          backgroundColor: LovelingColors.getCardBg(_state.currentRole),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text(
            'Terkirim! ❤',
            style: TextStyle(fontFamily: 'Georgia', color: primaryColor, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          content: const Text(
            'Kejutan manis Anda berhasil dikirim ke pasangan!',
            textAlign: TextAlign.center,
          ),
          actions: [
            Center(
              child: TextButton(
                style: TextButton.styleFrom(foregroundColor: primaryColor),
                onPressed: () => Navigator.pop(context),
                child: const Text('Tutup', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            )
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentRole = _state.currentRole;
    final primaryColor = LovelingColors.getPrimary(currentRole);
    final cardBgColor = LovelingColors.getCardBg(currentRole);
    final borderColor = LovelingColors.getBorder(currentRole);
    final textPrimaryColor = LovelingColors.getTextPrimary(currentRole);
    final textMutedColor = LovelingColors.getTextMuted(currentRole);

    final isSticker = _attachedImagePath != null && _attachedImagePath!.startsWith('simulated_');

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Kirim Kejutan',
            style: TextStyle(
              fontFamily: 'Georgia',
              fontSize: 32,
              color: textPrimaryColor,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Kirim pesan manis, foto/video kamera langsung, atau voice note romantis.',
            style: TextStyle(fontSize: 14, color: textMutedColor),
          ),
          const SizedBox(height: 24),

          // Replied Message Context Header Card
          if (_state.replyingToPost != null) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: primaryColor.withOpacity(0.08),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: primaryColor.withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  Icon(Icons.reply, color: primaryColor, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Membalas pesan ${_state.replyingToPost!.senderName}:',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: primaryColor),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _state.replyingToPost!.content,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 13, color: textPrimaryColor.withOpacity(0.8), fontStyle: FontStyle.italic),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () => _state.setReplyingToPost(null),
                    child: Icon(Icons.close, color: textMutedColor, size: 18),
                  )
                ],
              ),
            ),
          ],

          // Note Input Container
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardBgColor,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: borderColor, width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _noteController,
                  maxLines: 6,
                  decoration: InputDecoration(
                    hintText: 'Tulis pesan manis untuk ${_state.partnerName}...',
                    hintStyle: TextStyle(color: textMutedColor.withOpacity(0.7)),
                    border: InputBorder.none,
                  ),
                  style: TextStyle(color: textPrimaryColor, fontSize: 16),
                ),
                
                // Attached Media Thumbnail
                if (_attachedImagePath != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 12.0),
                    child: Stack(
                      children: [
                        Container(
                          width: 110,
                          height: 110,
                          decoration: BoxDecoration(
                            color: primaryColor.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: primaryColor, width: 1.5),
                          ),
                          child: isSticker
                              ? Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        _attachedIsVideo ? Icons.videocam : Icons.auto_awesome,
                                        size: 28,
                                        color: primaryColor,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        _attachedImagePath!.split('_').last.toUpperCase(),
                                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: primaryColor),
                                      ),
                                      Text(
                                        _attachedIsVideo ? 'VIDEO' : 'STIKER',
                                        style: TextStyle(fontSize: 8, color: textMutedColor),
                                      ),
                                    ],
                                  ),
                                )
                              : const Center(
                                  child: Icon(Icons.image, size: 36, color: Colors.blueAccent),
                                ),
                        ),
                        Positioned(
                          top: 4,
                          right: 4,
                          child: GestureDetector(
                            onTap: () => setState(() {
                              _attachedImagePath = null;
                              _attachedIsVideo = false;
                            }),
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
                              ),
                              child: const Icon(Icons.close, size: 14, color: Colors.red),
                            ),
                          ),
                        )
                      ],
                    ),
                  ),

                // Attached Audio Voice Note info
                if (_hasAudio)
                  Padding(
                    padding: const EdgeInsets.only(top: 12.0),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: primaryColor.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.mic, color: primaryColor, size: 18),
                          const SizedBox(width: 8),
                          Text(
                            'Pesan Suara Terlampir (0:12)',
                            style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold, fontSize: 12),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: () => setState(() => _hasAudio = false),
                            child: const Icon(Icons.cancel, color: Colors.grey, size: 16),
                          )
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Attachment Action buttons: Kamera & Galeri
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: _showCameraOptions,
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: cardBgColor,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: borderColor, width: 1.5),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.camera_alt_outlined, color: textPrimaryColor),
                        const SizedBox(width: 8),
                        Text(
                          'Kamera',
                          style: TextStyle(fontWeight: FontWeight.bold, color: textPrimaryColor),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: InkWell(
                  onTap: _pickImageFromGallery,
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: cardBgColor,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: borderColor, width: 1.5),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.photo_library_outlined, color: textPrimaryColor),
                        const SizedBox(width: 8),
                        Text(
                          'Galeri',
                          style: TextStyle(fontWeight: FontWeight.bold, color: textPrimaryColor),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Hold-to-record Voice Note component
          GestureDetector(
            onLongPressStart: (_) => _startVoiceRecording(),
            onLongPressEnd: (_) => _stopVoiceRecording(),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: _isRecording
                    ? Colors.red.withOpacity(0.1)
                    : (_hasAudio ? primaryColor.withOpacity(0.1) : cardBgColor),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: _isRecording ? Colors.red : (_hasAudio ? primaryColor : borderColor),
                  width: 1.5,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Blinking mic or static mic
                  _isRecording
                      ? _BlinkingMicIcon()
                      : Icon(
                          _hasAudio ? Icons.check_circle : Icons.mic,
                          color: _hasAudio ? primaryColor : textPrimaryColor,
                        ),
                  const SizedBox(width: 10),
                  Text(
                    _isRecording
                        ? 'Merekam VN... 0:${_recordingSeconds.toString().padLeft(2, '0')} (Lepaskan)'
                        : (_hasAudio
                            ? 'VN Direkam (Tahan lama untuk rekam ulang)'
                            : 'Tahan lama untuk merekam VN'),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: _isRecording
                          ? Colors.red
                          : (_hasAudio ? primaryColor : textPrimaryColor),
                    ),
                  ),
                  if (_isRecording) ...[
                    const SizedBox(width: 12),
                    _AudioWaveIndicator(),
                  ]
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Locked Message Configuration Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardBgColor,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: borderColor, width: 1.5),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Icon(Icons.lock_outline, color: primaryColor),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Kirim sebagai Surat Tertutup',
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: textPrimaryColor),
                                ),
                                const Text(
                                  'Penerima harus memenuhi syarat untuk membuka',
                                  style: TextStyle(fontSize: 11, color: Colors.grey),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: _isLocked,
                      onChanged: (val) {
                        setState(() {
                          _isLocked = val;
                          if (val) {
                            _lockType = 'mood';
                            _lockValue = 'Senang';
                          }
                        });
                      },
                      activeColor: primaryColor,
                    ),
                  ],
                ),
                if (_isLocked) ...[
                  const Divider(height: 24),
                  
                  // Selection of Lock Type
                  Row(
                    children: [
                      const Text('Syarat: ', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(width: 12),
                      DropdownButton<String>(
                        value: _lockType,
                        dropdownColor: cardBgColor,
                        onChanged: (val) {
                          if (val != null) {
                            setState(() {
                              _lockType = val;
                              if (val == 'mood') _lockValue = 'Sedih';
                              if (val == 'time') _lockValue = _formatDateSimple(DateTime.now().add(const Duration(days: 1)));
                              if (val == 'location') _lockValue = 'Cirebon';
                            });
                          }
                        },
                        items: const [
                          DropdownMenuItem(value: 'mood', child: Text('Mood Penerima')),
                          DropdownMenuItem(value: 'time', child: Text('Waktu / Tanggal')),
                          DropdownMenuItem(value: 'location', child: Text('Lokasi Penerima')),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Value selector based on Type
                  if (_lockType == 'mood')
                    Row(
                      children: [
                        const Text('Buka saat mood: ', style: TextStyle(fontSize: 13)),
                        const SizedBox(width: 8),
                        DropdownButton<String>(
                          value: _lockValue,
                          dropdownColor: cardBgColor,
                          onChanged: (val) {
                            if (val != null) setState(() => _lockValue = val);
                          },
                          items: LovelingState.availableMoods.map((m) {
                            return DropdownMenuItem(
                              value: m['name']!,
                              child: Text('${m['emoji']} ${m['name']}'),
                            );
                          }).toList(),
                        )
                      ],
                    )
                  else if (_lockType == 'time')
                    Row(
                      children: [
                        const Text('Buka setelah tanggal: ', style: TextStyle(fontSize: 13)),
                        const SizedBox(width: 8),
                        OutlinedButton(
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: DateTime.now().add(const Duration(days: 1)),
                              firstDate: DateTime.now(),
                              lastDate: DateTime.now().add(const Duration(days: 30)),
                            );
                            if (picked != null) {
                              setState(() {
                                _lockValue = _formatDateSimple(picked);
                              });
                            }
                          },
                          child: Text(_lockValue),
                        )
                      ],
                    )
                  else if (_lockType == 'location')
                    Row(
                      children: [
                        const Text('Buka saat berada di: ', style: TextStyle(fontSize: 13)),
                        const SizedBox(width: 8),
                        DropdownButton<String>(
                          value: _lockValue,
                          dropdownColor: cardBgColor,
                          onChanged: (val) {
                            if (val != null) setState(() => _lockValue = val);
                          },
                          items: const [
                            DropdownMenuItem(value: 'Bandung', child: Text('Bandung 🏙')),
                            DropdownMenuItem(value: 'Cirebon', child: Text('Cirebon 🌊')),
                          ],
                        )
                      ],
                    ),

                  const SizedBox(height: 12),
                  TextField(
                    controller: _promptController,
                    decoration: InputDecoration(
                      labelText: 'Pesan Petunjuk Kustom (Opsional)',
                      hintText: 'e.g. Buka saat kamu lelah sepulang kantor...',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: primaryColor),
                      ),
                    ),
                    style: const TextStyle(fontSize: 13),
                  ),
                ]
              ],
            ),
          ),
          const SizedBox(height: 32),

          // Send button
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              onPressed: _send,
              child: const Text(
                'Kirim Kejutan Instan',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDateSimple(DateTime date) {
    return '${date.day}-${date.month}-${date.year}';
  }
}

// Blinking recording mic widget
class _BlinkingMicIcon extends StatefulWidget {
  @override
  State<_BlinkingMicIcon> createState() => _BlinkingMicIconState();
}

class _BlinkingMicIconState extends State<_BlinkingMicIcon> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _controller,
      child: const Icon(Icons.fiber_manual_record, color: Colors.red, size: 24),
    );
  }
}

// Simple moving audio waves visualizer
class _AudioWaveIndicator extends StatefulWidget {
  @override
  State<_AudioWaveIndicator> createState() => _AudioWaveIndicatorState();
}

class _AudioWaveIndicatorState extends State<_AudioWaveIndicator> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final rand = math.Random();
        return Row(
          children: List.generate(4, (index) {
            final h = 5.0 + rand.nextDouble() * 15.0;
            return Container(
              width: 3,
              height: h,
              margin: const EdgeInsets.symmetric(horizontal: 1.5),
              color: Colors.red,
            );
          }),
        );
      },
    );
  }
}

// Immersive Camera Simulator supporting Photo & Video
class _CameraSimulatorView extends StatefulWidget {
  final Function(String, bool) onMediaCaptured;

  const _CameraSimulatorView({required this.onMediaCaptured});

  @override
  State<_CameraSimulatorView> createState() => _CameraSimulatorViewState();
}

class _CameraSimulatorViewState extends State<_CameraSimulatorView> with TickerProviderStateMixin {
  String _selectedSticker = 'kangen';
  bool _flashOn = false;
  bool _isFrontCamera = true;
  bool _isFlashing = false;
  
  // Camera Mode: true = PHOTO, false = VIDEO
  bool _isPhotoMode = true;
  bool _isRecordingVideo = false;
  int _videoRecordSeconds = 0;
  async_timer.Timer? _videoTimer;

  // Viewfinder particles animation
  final List<Offset> _floatHearts = [];
  late AnimationController _heartsController;

  final List<Map<String, String>> _stickers = [
    {'id': 'kangen', 'label': '🥺 Kangen', 'title': 'Kangen Kamu!'},
    {'id': 'semangat', 'label': '⭐ Semangat', 'title': 'Semangat Cinta!'},
    {'id': 'peluk', 'label': '🐱 Peluk', 'title': 'Peluk Erat!'},
    {'id': 'lovey', 'label': '🎈 Lovey', 'title': 'Love You So Much!'},
    {'id': 'naughty', 'label': '😈 Naughty', 'title': 'Naughty Mood... 😏'},
  ];

  @override
  void initState() {
    super.initState();
    final rand = math.Random();
    for (int i = 0; i < 8; i++) {
      _floatHearts.add(Offset(rand.nextDouble() * 250 + 20, rand.nextDouble() * 250 + 50));
    }

    _heartsController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..addListener(() {
        if (mounted) {
          setState(() {
            for (int i = 0; i < _floatHearts.length; i++) {
              final dy = _floatHearts[i].dy - 1.2;
              _floatHearts[i] = Offset(
                _floatHearts[i].dx + math.sin(dy / 20) * 0.5,
                dy < 0 ? 350 : dy,
              );
            }
          });
        }
      })..repeat();
  }

  @override
  void dispose() {
    _videoTimer?.cancel();
    _heartsController.dispose();
    super.dispose();
  }

  void _triggerShutter() {
    if (_isPhotoMode) {
      // Photo Mode Shutter action
      setState(() => _isFlashing = true);
      Future.delayed(const Duration(milliseconds: 200), () {
        if (mounted) {
          setState(() => _isFlashing = false);
          widget.onMediaCaptured('simulated_card_$_selectedSticker', false);
          Navigator.pop(context);
        }
      });
    } else {
      // Video Mode Shutter: Start/Stop recording
      if (!_isRecordingVideo) {
        setState(() {
          _isRecordingVideo = true;
          _videoRecordSeconds = 0;
        });
        _videoTimer = async_timer.Timer.periodic(const Duration(seconds: 1), (timer) {
          setState(() {
            _videoRecordSeconds++;
          });
        });
      } else {
        _videoTimer?.cancel();
        setState(() {
          _isRecordingVideo = false;
        });
        widget.onMediaCaptured('simulated_video_$_selectedSticker', true);
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final frameBorderColor = _isRecordingVideo ? Colors.red : Colors.white24;

    return Material(
      color: Colors.black,
      child: SafeArea(
        child: Column(
          children: [
            // Top control bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white, size: 28),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Text(
                    _isRecordingVideo ? 'REKAMING VIDEO' : 'KAMERA LOVELING',
                    style: TextStyle(
                      color: _isRecordingVideo ? Colors.red : Colors.white60,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      _flashOn ? Icons.flash_on : Icons.flash_off,
                      color: _flashOn ? Colors.yellow : Colors.white,
                    ),
                    onPressed: () => setState(() => _flashOn = !_flashOn),
                  ),
                ],
              ),
            ),

            // Main Viewfinder Frame
            Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E1C1F),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: frameBorderColor, width: 2.5),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(26),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Viewfinder Gradient Background
                      Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Color(0xFF281C30), Color(0xFF15111B)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                      ),

                      // Moving Viewfinder Hearts particles
                      ..._floatHearts.map((pos) => Positioned(
                            left: pos.dx,
                            top: pos.dy,
                            child: Icon(
                              Icons.favorite,
                              color: LovelingColors.getPrimary(LovelingState().currentRole).withOpacity(0.16),
                              size: 22,
                            ),
                          )),

                      // Camera Grid Lines
                      if (!_isRecordingVideo) ...[
                        Column(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            Container(height: 1, color: Colors.white10),
                            Container(height: 1, color: Colors.white10),
                          ],
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            Container(width: 1, color: Colors.white10),
                            Container(width: 1, color: Colors.white10),
                          ],
                        ),
                      ],

                      // Video recording indicators
                      if (_isRecordingVideo) ...[
                        Positioned(
                          top: 20,
                          right: 20,
                          child: Row(
                            children: [
                              const _BlinkingRedRecordDot(),
                              const SizedBox(width: 6),
                              Text(
                                'REC 0:${_videoRecordSeconds.toString().padLeft(2, '0')}',
                                style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 14),
                              ),
                            ],
                          ),
                        ),
                        // Live Audio soundwaves in recording view
                        Positioned(
                          bottom: 100,
                          child: _ViewfinderAudioWave(),
                        ),
                      ],

                      // Active Selected Sticker Overlay Card
                      Positioned(
                        bottom: _isRecordingVideo ? 30 : 40,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 10)],
                          ),
                          child: Row(
                            children: [
                              Icon(
                                _isPhotoMode ? Icons.auto_awesome : Icons.videocam,
                                color: LovelingColors.getPrimary(LovelingState().currentRole),
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                _stickers.firstWhere((s) => s['id'] == _selectedSticker)['title']!,
                                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black, fontSize: 13),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Flash overlay Shutter simulation
                      if (_isFlashing)
                        Positioned.fill(
                          child: Container(color: Colors.white),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Select Mode Toggle: FOTO or VIDEO
            if (!_isRecordingVideo) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  GestureDetector(
                    onTap: () => setState(() => _isPhotoMode = true),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      decoration: BoxDecoration(
                        color: _isPhotoMode ? Colors.white24 : Colors.transparent,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text('FOTO', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(width: 24),
                  GestureDetector(
                    onTap: () => setState(() => _isPhotoMode = false),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      decoration: BoxDecoration(
                        color: !_isPhotoMode ? Colors.white24 : Colors.transparent,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text('VIDEO', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],

            // Selected Sticker List
            if (!_isRecordingVideo) ...[
              SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  itemCount: _stickers.length,
                  separatorBuilder: (context, index) => const SizedBox(width: 10),
                  itemBuilder: (context, index) {
                    final sticker = _stickers[index];
                    final isSel = sticker['id'] == _selectedSticker;
                    final roleColor = LovelingColors.getPrimary(LovelingState().currentRole);

                    return InkWell(
                      onTap: () => setState(() => _selectedSticker = sticker['id']!),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: isSel ? roleColor : Colors.white10,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: isSel ? Colors.transparent : Colors.white24),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          sticker['label']!,
                          style: TextStyle(
                            color: isSel ? Colors.white : Colors.white70,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),
            ],

            // Shutter & Camera rotate Controls
            Padding(
              padding: const EdgeInsets.only(bottom: 24.0, left: 40, right: 40),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Spacer / Gallery link
                  const Opacity(
                    opacity: 0.5,
                    child: Icon(Icons.photo_library, color: Colors.white, size: 28),
                  ),

                  // Circular capture Shutter button
                  GestureDetector(
                    onTap: _triggerShutter,
                    child: Container(
                      width: 76,
                      height: 76,
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.black,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 4),
                        ),
                        child: Center(
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            width: _isRecordingVideo ? 30 : 50,
                            height: _isRecordingVideo ? 30 : 50,
                            decoration: BoxDecoration(
                              color: _isPhotoMode ? Colors.white : Colors.red,
                              borderRadius: BorderRadius.circular(_isRecordingVideo ? 6 : 25),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Rotate / Flip camera toggle
                  IconButton(
                    icon: const Icon(Icons.flip_camera_android, color: Colors.white, size: 28),
                    onPressed: () => setState(() => _isFrontCamera = !_isFrontCamera),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Blinking recording indicator dot
class _BlinkingRedRecordDot extends StatefulWidget {
  const _BlinkingRedRecordDot();

  @override
  State<_BlinkingRedRecordDot> createState() => _BlinkingRedRecordDotState();
}

class _BlinkingRedRecordDotState extends State<_BlinkingRedRecordDot> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _controller,
      child: Container(width: 12, height: 12, decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle)),
    );
  }
}

// Moving audio soundwaves inside viewfinder
class _ViewfinderAudioWave extends StatefulWidget {
  @override
  State<_ViewfinderAudioWave> createState() => _ViewfinderAudioWaveState();
}

class _ViewfinderAudioWaveState extends State<_ViewfinderAudioWave> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 400))..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rand = math.Random();
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(8, (i) {
            final h = 10.0 + rand.nextDouble() * 30.0;
            return Container(
              width: 3.5,
              height: h,
              margin: const EdgeInsets.symmetric(horizontal: 2),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(2)),
            );
          }),
        );
      },
    );
  }
}
