import 'dart:convert';
import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:home_widget/home_widget.dart';
import 'package:loveling/services/location_service.dart';

// ═══════════════════════════════════════════════
// DATA MODELS
// ═══════════════════════════════════════════════

class LdrReply {
  final String id;
  final String senderName;
  final String content;
  final DateTime timestamp;

  LdrReply({
    required this.id,
    required this.senderName,
    required this.content,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'senderName': senderName,
        'content': content,
        'timestamp': timestamp.toIso8601String(),
      };

  factory LdrReply.fromJson(Map<String, dynamic> json) => LdrReply(
        id: json['id'] as String,
        senderName: json['senderName'] as String,
        content: json['content'] as String,
        timestamp: DateTime.parse(json['timestamp'] as String),
      );
}

class LdrPost {
  final String id;
  final String content;
  final String? mediaPath;
  final String? audioPath;
  final DateTime timestamp;
  final String senderName;
  final bool isLocked;
  final String? unlockPrompt;
  final List<LdrReply> replies;
  final bool isVideo;
  final String? repliedPostId;
  final String? repliedPostSender;
  final String? repliedPostContent;
  final String? unlockConditionType;
  final String? unlockConditionValue;

  LdrPost({
    required this.id,
    required this.content,
    this.mediaPath,
    this.audioPath,
    required this.timestamp,
    required this.senderName,
    this.isLocked = false,
    this.unlockPrompt,
    List<LdrReply>? replies,
    this.isVideo = false,
    this.repliedPostId,
    this.repliedPostSender,
    this.repliedPostContent,
    this.unlockConditionType,
    this.unlockConditionValue,
  }) : replies = replies ?? [];

  Map<String, dynamic> toJson() => {
        'id': id,
        'content': content,
        'mediaPath': mediaPath,
        'audioPath': audioPath,
        'timestamp': timestamp.toIso8601String(),
        'senderName': senderName,
        'isLocked': isLocked,
        'unlockPrompt': unlockPrompt,
        'replies': replies.map((r) => r.toJson()).toList(),
        'isVideo': isVideo,
        'repliedPostId': repliedPostId,
        'repliedPostSender': repliedPostSender,
        'repliedPostContent': repliedPostContent,
        'unlockConditionType': unlockConditionType,
        'unlockConditionValue': unlockConditionValue,
      };

  factory LdrPost.fromJson(Map<String, dynamic> json) => LdrPost(
        id: json['id'] as String,
        content: json['content'] as String,
        mediaPath: json['mediaPath'] as String?,
        audioPath: json['audioPath'] as String?,
        timestamp: DateTime.parse(json['timestamp'] as String),
        senderName: json['senderName'] as String,
        isLocked: json['isLocked'] as bool? ?? false,
        unlockPrompt: json['unlockPrompt'] as String?,
        replies: (json['replies'] as List?)
            ?.map((r) => LdrReply.fromJson(r as Map<String, dynamic>))
            .toList(),
        isVideo: json['isVideo'] as bool? ?? false,
        repliedPostId: json['repliedPostId'] as String?,
        repliedPostSender: json['repliedPostSender'] as String?,
        repliedPostContent: json['repliedPostContent'] as String?,
        unlockConditionType: json['unlockConditionType'] as String?,
        unlockConditionValue: json['unlockConditionValue'] as String?,
      );
}

class SpecialDayItem {
  final String id;
  final String title;
  final DateTime date;

  SpecialDayItem({required this.id, required this.title, required this.date});

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'date': date.toIso8601String(),
      };

  factory SpecialDayItem.fromJson(Map<String, dynamic> json) => SpecialDayItem(
        id: json['id'] as String,
        title: json['title'] as String,
        date: DateTime.parse(json['date'] as String),
      );
}

// ═══════════════════════════════════════════════
// NAUGHTY MODE MODELS
// ═══════════════════════════════════════════════

class NaughtyMessage {
  final String id;
  final String senderName;
  final String content;
  final String? mediaPath;
  final bool isVideo;
  final DateTime timestamp;
  final int? autoDeleteSeconds; // null = keep forever
  final bool isOpened;
  final bool isDeleted;

  NaughtyMessage({
    required this.id,
    required this.senderName,
    required this.content,
    this.mediaPath,
    this.isVideo = false,
    required this.timestamp,
    this.autoDeleteSeconds,
    this.isOpened = false,
    this.isDeleted = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'senderName': senderName,
        'content': content,
        'mediaPath': mediaPath,
        'isVideo': isVideo,
        'timestamp': timestamp.toIso8601String(),
        'autoDeleteSeconds': autoDeleteSeconds,
        'isOpened': isOpened,
        'isDeleted': isDeleted,
      };

  factory NaughtyMessage.fromJson(Map<String, dynamic> json) => NaughtyMessage(
        id: json['id'] as String,
        senderName: json['senderName'] as String,
        content: json['content'] as String,
        mediaPath: json['mediaPath'] as String?,
        isVideo: json['isVideo'] as bool? ?? false,
        timestamp: DateTime.parse(json['timestamp'] as String),
        autoDeleteSeconds: json['autoDeleteSeconds'] as int?,
        isOpened: json['isOpened'] as bool? ?? false,
        isDeleted: json['isDeleted'] as bool? ?? false,
      );

  NaughtyMessage copyWith({
    bool? isOpened,
    bool? isDeleted,
  }) => NaughtyMessage(
        id: id,
        senderName: senderName,
        content: content,
        mediaPath: mediaPath,
        isVideo: isVideo,
        timestamp: timestamp,
        autoDeleteSeconds: autoDeleteSeconds,
        isOpened: isOpened ?? this.isOpened,
        isDeleted: isDeleted ?? this.isDeleted,
      );
}

class VaultItem {
  final String id;
  final String mediaPath;
  final bool isVideo;
  final DateTime timestamp;
  final String addedBy;
  final bool isFavorite;

  VaultItem({
    required this.id,
    required this.mediaPath,
    this.isVideo = false,
    required this.timestamp,
    required this.addedBy,
    this.isFavorite = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'mediaPath': mediaPath,
        'isVideo': isVideo,
        'timestamp': timestamp.toIso8601String(),
        'addedBy': addedBy,
        'isFavorite': isFavorite,
      };

  factory VaultItem.fromJson(Map<String, dynamic> json) => VaultItem(
        id: json['id'] as String,
        mediaPath: json['mediaPath'] as String,
        isVideo: json['isVideo'] as bool? ?? false,
        timestamp: DateTime.parse(json['timestamp'] as String),
        addedBy: json['addedBy'] as String,
        isFavorite: json['isFavorite'] as bool? ?? false,
      );
}

class DareItem {
  final String id;
  final String dare;
  final String level; // 'soft', 'medium', 'extreme'
  final bool isCompleted;
  final String? completedBy;

  DareItem({
    required this.id,
    required this.dare,
    required this.level,
    this.isCompleted = false,
    this.completedBy,
  });
}

// ═══════════════════════════════════════════════
// PET MODEL
// ═══════════════════════════════════════════════

enum PetMood { happy, sleepy, hungry, playful, love, sad }

class PetState {
  int loveLevel;
  int happiness;
  int energy;
  int hunger;
  String name;
  PetMood mood;
  String outfit; // 'none', 'bow', 'hat', 'scarf', 'crown'
  DateTime lastFed;
  DateTime lastPlayed;
  DateTime lastBathed;
  int totalInteractions;

  PetState({
    this.loveLevel = 50,
    this.happiness = 60,
    this.energy = 70,
    this.hunger = 40,
    this.name = 'Milo',
    this.mood = PetMood.happy,
    this.outfit = 'none',
    DateTime? lastFed,
    DateTime? lastPlayed,
    DateTime? lastBathed,
    this.totalInteractions = 0,
  })  : lastFed = lastFed ?? DateTime.now(),
        lastPlayed = lastPlayed ?? DateTime.now(),
        lastBathed = lastBathed ?? DateTime.now();

  PetMood computeMood() {
    if (hunger > 70) return PetMood.hungry;
    if (energy < 20) return PetMood.sleepy;
    if (happiness < 30) return PetMood.sad;
    if (loveLevel > 80) return PetMood.love;
    if (energy > 70 && happiness > 60) return PetMood.playful;
    return PetMood.happy;
  }

  String get moodEmoji {
    switch (computeMood()) {
      case PetMood.happy: return '😸';
      case PetMood.sleepy: return '😴';
      case PetMood.hungry: return '😿';
      case PetMood.playful: return '😼';
      case PetMood.love: return '😻';
      case PetMood.sad: return '😿';
    }
  }

  String get outfitEmoji {
    switch (outfit) {
      case 'bow': return '🎀';
      case 'hat': return '🎩';
      case 'scarf': return '🧣';
      case 'crown': return '👑';
      default: return '';
    }
  }
}

// ═══════════════════════════════════════════════
// MAIN STATE (Singleton)
// ═══════════════════════════════════════════════

class LovelingState extends ChangeNotifier {
  static final LovelingState _instance = LovelingState._internal();
  factory LovelingState() => _instance;
  LovelingState._internal() { init(); }

  // Ordered mood list
  static const List<Map<String, String>> availableMoods = [
    {'name': 'Senang', 'emoji': '😊'},
    {'name': 'Manja', 'emoji': '🥰'},
    {'name': 'Sedih', 'emoji': '😢'},
    {'name': 'Marah', 'emoji': '😡'},
    {'name': 'Lelah', 'emoji': '😩'},
    {'name': 'Horny', 'emoji': '😏'},
    {'name': 'Kangen', 'emoji': '🥺'},
    {'name': 'Lovey dovey', 'emoji': '😍'},
    {'name': 'Content', 'emoji': '😌'},
    {'name': 'Sakit', 'emoji': '🤒'},
    {'name': 'Cemburu', 'emoji': '😒'},
    {'name': 'Khawatir', 'emoji': '😟'},
    {'name': 'Sleepy', 'emoji': '😴'},
  ];

  // ── Core State ──
  bool _isInitialized = false;
  String _currentRole = 'ryo';
  bool _hasSelectedRole = false;
  String _myMood = 'Senang';
  String _partnerMood = 'Lovey dovey';
  DateTime _nextMeetupDate = DateTime.now().add(const Duration(days: 14, hours: 8));
  LdrPost? _replyingToPost;

  // ── Navigation ──
  int _selectedTabIndex = 0;
  int get selectedTabIndex => _selectedTabIndex;
  void setselectedTabIndex(int val) { _selectedTabIndex = val; notifyListeners(); }

  // ── Widget deep link ──
  bool _triggerCameraShortcut = false;
  bool get triggerCameraShortcut => _triggerCameraShortcut;
  void setTriggerCameraShortcut(bool val) { _triggerCameraShortcut = val; notifyListeners(); }

  String? _activeWidgetAction;
  String? get activeWidgetAction => _activeWidgetAction;
  void setActiveWidgetAction(String? val) { _activeWidgetAction = val; notifyListeners(); }

  // ── Pet ──
  late PetState _pet;
  PetState get pet => _pet;

  // ── Anniversary ──
  DateTime _anniversaryDate = DateTime.now().subtract(const Duration(days: 324));
  DateTime get anniversaryDate => _anniversaryDate;

  // ── Location & Battery ──
  String _ryoLocation = 'Gedung Sate 🏛';
  int _ryoBattery = 92;
  bool _ryoCharging = true;
  double _ryoLat = -6.8915;
  double _ryoLng = 107.6106;

  String _nailaLocation = 'Grage Mall Cirebon 🛍';
  int _nailaBattery = 45;
  bool _nailaCharging = false;
  double _nailaLat = -6.7063;
  double _nailaLng = 108.5554;

  String get ryoLocation => _ryoLocation;
  int get ryoBattery => _ryoBattery;
  bool get ryoCharging => _ryoCharging;
  double get ryoLat => _ryoLat;
  double get ryoLng => _ryoLng;

  String get nailaLocation => _nailaLocation;
  int get nailaBattery => _nailaBattery;
  bool get nailaCharging => _nailaCharging;
  double get nailaLat => _nailaLat;
  double get nailaLng => _nailaLng;

  Timer? _simulationTimer;

  // ── Special Days ──
  final List<SpecialDayItem> _specialDays = [];
  List<SpecialDayItem> get specialDays => List.unmodifiable(_specialDays);

  // ── Daily Sync ──
  int _ryoWater = 4;
  int _nailaWater = 5;
  int _ryoPoop = 1;
  int _nailaPoop = 2;
  String _ryoSleepStatus = 'Nyenyak 😴';
  String _nailaSleepStatus = 'Nyenyak 😴';

  int get ryoWater => _ryoWater;
  int get nailaWater => _nailaWater;
  int get ryoPoop => _ryoPoop;
  int get nailaPoop => _nailaPoop;
  String get ryoSleepStatus => _ryoSleepStatus;
  String get nailaSleepStatus => _nailaSleepStatus;

  // ── Miss U ──
  int _ryoMissUCount = 105;
  int _nailaMissUCount = 208;
  int get ryoMissUCount => _ryoMissUCount;
  int get nailaMissUCount => _nailaMissUCount;
  int get myMissUCount => _currentRole == 'ryo' ? _ryoMissUCount : _nailaMissUCount;
  int get partnerMissUCount => _currentRole == 'ryo' ? _nailaMissUCount : _ryoMissUCount;

  // ── Live Settings ──
  bool _useRealGPS = false;
  bool _liveBatteryAlert = true;
  bool _liveSpeedAlert = true;
  bool _liveDistanceAlert = true;

  bool get useRealGPS => _useRealGPS;
  bool get liveBatteryAlert => _liveBatteryAlert;
  bool get liveSpeedAlert => _liveSpeedAlert;
  bool get liveDistanceAlert => _liveDistanceAlert;

  // ── Notification ──
  String? _activeNotification;

  // ── Posts ──
  final List<LdrPost> _posts = [];

  // ── Music Status ──
  String _currentMusic = '';
  String get currentMusic => _currentMusic;
  void updateMusic(String song) { _currentMusic = song; notifyListeners(); _updateWidgetPrefs(); }

  // ═══════════════════════════════════════════════
  // NAUGHTY MODE STATE
  // ═══════════════════════════════════════════════
  bool _naughtyModeEnabled = false;
  bool _naughtyUnlocked = false;
  String _naughtyPin = '1234';
  final List<NaughtyMessage> _spicyMessages = [];
  final List<VaultItem> _vaultItems = [];

  bool get naughtyModeEnabled => _naughtyModeEnabled;
  bool get naughtyUnlocked => _naughtyUnlocked;
  String get naughtyPin => _naughtyPin;
  List<NaughtyMessage> get spicyMessages => List.unmodifiable(
      _spicyMessages.where((m) => !m.isDeleted).toList());
  List<VaultItem> get vaultItems => List.unmodifiable(_vaultItems);

  // ═══════════════════════════════════════════════
  // GETTERS
  // ═══════════════════════════════════════════════
  bool get isInitialized => _isInitialized;
  String get currentRole => _currentRole;
  bool get hasSelectedRole => _hasSelectedRole;

  String get myName => _currentRole == 'ryo' ? 'Ryo' : 'Naila';
  String get partnerName => _currentRole == 'ryo' ? 'Naila' : 'Ryo';
  String get myLocation => _currentRole == 'ryo' ? 'Bandung' : 'Cirebon';
  String get partnerLocation => _currentRole == 'ryo' ? 'Cirebon' : 'Bandung';

  String get myMood => _myMood;
  String get partnerMood => _partnerMood;
  DateTime get nextMeetupDate => _nextMeetupDate;
  List<LdrPost> get posts => List.unmodifiable(_posts);
  String? get activeNotification => _activeNotification;
  LdrPost? get replyingToPost => _replyingToPost;

  int get myBattery => _currentRole == 'ryo' ? _ryoBattery : _nailaBattery;
  int get partnerBattery => _currentRole == 'ryo' ? _nailaBattery : _ryoBattery;
  String get myLocationDetail => _currentRole == 'ryo' ? _ryoLocation : _nailaLocation;
  String get partnerLocationDetail => _currentRole == 'ryo' ? _nailaLocation : _ryoLocation;

  // ═══════════════════════════════════════════════
  // INITIALIZATION
  // ═══════════════════════════════════════════════
  Future<void> init() async {
    if (_isInitialized) return;
    _pet = PetState();
    try {
      final savedRole = await HomeWidget.getWidgetData<String>('currentRole');
      if (savedRole != null) { _currentRole = savedRole; _hasSelectedRole = true; }

      _myMood = await HomeWidget.getWidgetData<String>('myMood') ?? 'Senang';
      _partnerMood = await HomeWidget.getWidgetData<String>('partnerMood_val') ?? 'Lovey dovey';

      final savedDate = await HomeWidget.getWidgetData<String>('nextMeetupDate');
      if (savedDate != null) _nextMeetupDate = DateTime.parse(savedDate);

      // Pet
      _pet.loveLevel = await HomeWidget.getWidgetData<int>('petLoveLevel') ?? 50;
      _pet.happiness = await HomeWidget.getWidgetData<int>('petHappiness') ?? 60;
      _pet.energy = await HomeWidget.getWidgetData<int>('petEnergy') ?? 70;
      _pet.hunger = await HomeWidget.getWidgetData<int>('petHunger') ?? 40;
      _pet.outfit = await HomeWidget.getWidgetData<String>('petOutfit') ?? 'none';
      _pet.totalInteractions = await HomeWidget.getWidgetData<int>('petInteractions') ?? 0;

      // Special Days
      final specialDaysJson = await HomeWidget.getWidgetData<String>('special_days_json');
      if (specialDaysJson != null) {
        final List decoded = json.decode(specialDaysJson);
        _specialDays.clear();
        _specialDays.addAll(decoded.map((x) => SpecialDayItem.fromJson(x as Map<String, dynamic>)));
      } else {
        _loadDefaultSpecialDays();
        _saveSpecialDaysToPrefs();
      }

      // Daily Sync
      _ryoWater = await HomeWidget.getWidgetData<int>('ryoWater') ?? 4;
      _nailaWater = await HomeWidget.getWidgetData<int>('nailaWater') ?? 5;
      _ryoPoop = await HomeWidget.getWidgetData<int>('ryoPoop') ?? 1;
      _nailaPoop = await HomeWidget.getWidgetData<int>('nailaPoop') ?? 2;
      _ryoSleepStatus = await HomeWidget.getWidgetData<String>('ryoSleepStatus') ?? 'Nyenyak 😴';
      _nailaSleepStatus = await HomeWidget.getWidgetData<String>('nailaSleepStatus') ?? 'Nyenyak 😴';

      // Miss U
      _ryoMissUCount = await HomeWidget.getWidgetData<int>('ryoMissUCount') ?? 105;
      _nailaMissUCount = await HomeWidget.getWidgetData<int>('nailaMissUCount') ?? 208;

      // Live Settings
      _useRealGPS = await HomeWidget.getWidgetData<bool>('useRealGPS') ?? false;
      _liveBatteryAlert = await HomeWidget.getWidgetData<bool>('liveBatteryAlert') ?? true;
      _liveSpeedAlert = await HomeWidget.getWidgetData<bool>('liveSpeedAlert') ?? true;
      _liveDistanceAlert = await HomeWidget.getWidgetData<bool>('liveDistanceAlert') ?? true;

      // Naughty Mode
      _naughtyModeEnabled = await HomeWidget.getWidgetData<bool>('naughtyEnabled') ?? false;
      _naughtyPin = await HomeWidget.getWidgetData<String>('naughtyPin') ?? '1234';

      // Load spicy messages
      final spicyJson = await HomeWidget.getWidgetData<String>('spicy_messages_json');
      if (spicyJson != null) {
        final List decoded = json.decode(spicyJson);
        _spicyMessages.clear();
        _spicyMessages.addAll(decoded.map((x) => NaughtyMessage.fromJson(x as Map<String, dynamic>)));
      }

      // Load vault items
      final vaultJson = await HomeWidget.getWidgetData<String>('vault_items_json');
      if (vaultJson != null) {
        final List decoded = json.decode(vaultJson);
        _vaultItems.clear();
        _vaultItems.addAll(decoded.map((x) => VaultItem.fromJson(x as Map<String, dynamic>)));
      }

      // Posts
      final postsJson = await HomeWidget.getWidgetData<String>('posts_json');
      if (postsJson != null) {
        final List decoded = json.decode(postsJson);
        _posts.clear();
        _posts.addAll(decoded.map((x) => LdrPost.fromJson(x as Map<String, dynamic>)));
      } else {
        _loadDefaultMockPosts();
        _savePostsToPrefs();
      }

      _startSimulation();
    } catch (e) {
      debugPrint("Error loading LovelingState: $e");
    } finally {
      _isInitialized = true;
      notifyListeners();
    }
  }

  // ═══════════════════════════════════════════════
  // NAUGHTY MODE METHODS
  // ═══════════════════════════════════════════════

  void enableNaughtyMode(bool val) {
    _naughtyModeEnabled = val;
    HomeWidget.saveWidgetData<bool>('naughtyEnabled', val);
    if (!val) _naughtyUnlocked = false;
    notifyListeners();
  }

  void setNaughtyPin(String pin) {
    _naughtyPin = pin;
    HomeWidget.saveWidgetData<String>('naughtyPin', pin);
    notifyListeners();
  }

  bool verifyNaughtyPin(String pin) {
    if (pin == _naughtyPin) {
      _naughtyUnlocked = true;
      notifyListeners();
      return true;
    }
    return false;
  }

  void lockNaughtyMode() {
    _naughtyUnlocked = false;
    notifyListeners();
  }

  void addSpicyMessage(String content, {String? mediaPath, bool isVideo = false, int? autoDeleteSeconds}) {
    final msg = NaughtyMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      senderName: myName,
      content: content,
      mediaPath: mediaPath,
      isVideo: isVideo,
      timestamp: DateTime.now(),
      autoDeleteSeconds: autoDeleteSeconds,
    );
    _spicyMessages.insert(0, msg);
    _saveSpicyMessages();
    notifyListeners();

    // Simulate partner reply
    Future.delayed(const Duration(seconds: 3), () {
      final replies = [
        '🥵 Wow... kamu bikin aku gila!',
        '😈 Hmm, aku mau lebih...',
        '🔥 Kamu tahu cara bikin aku ga bisa tidur...',
        '💦 Astaga... kirim lagi dong...',
        '🫦 Kamu nakal banget hari ini...',
      ];
      final reply = NaughtyMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        senderName: partnerName,
        content: replies[math.Random().nextInt(replies.length)],
        timestamp: DateTime.now(),
      );
      _spicyMessages.insert(0, reply);
      _saveSpicyMessages();
      notifyListeners();
    });
  }

  void markSpicyMessageOpened(String id) {
    final idx = _spicyMessages.indexWhere((m) => m.id == id);
    if (idx != -1) {
      _spicyMessages[idx] = _spicyMessages[idx].copyWith(isOpened: true);

      // Auto-delete timer
      final seconds = _spicyMessages[idx].autoDeleteSeconds;
      if (seconds != null) {
        Future.delayed(Duration(seconds: seconds), () {
          final i = _spicyMessages.indexWhere((m) => m.id == id);
          if (i != -1) {
            _spicyMessages[i] = _spicyMessages[i].copyWith(isDeleted: true);
            _saveSpicyMessages();
            notifyListeners();
          }
        });
      }
      _saveSpicyMessages();
      notifyListeners();
    }
  }

  void addToVault(String mediaPath, {bool isVideo = false}) {
    _vaultItems.add(VaultItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      mediaPath: mediaPath,
      isVideo: isVideo,
      timestamp: DateTime.now(),
      addedBy: myName,
    ));
    _saveVaultItems();
    notifyListeners();
  }

  void removeFromVault(String id) {
    _vaultItems.removeWhere((v) => v.id == id);
    _saveVaultItems();
    notifyListeners();
  }

  void _saveSpicyMessages() {
    try {
      final jsonStr = json.encode(_spicyMessages.map((m) => m.toJson()).toList());
      HomeWidget.saveWidgetData<String>('spicy_messages_json', jsonStr);
    } catch (_) {}
  }

  void _saveVaultItems() {
    try {
      final jsonStr = json.encode(_vaultItems.map((v) => v.toJson()).toList());
      HomeWidget.saveWidgetData<String>('vault_items_json', jsonStr);
    } catch (_) {}
  }

  // ═══════════════════════════════════════════════
  // PET METHODS (Enhanced)
  // ═══════════════════════════════════════════════

  void feedPet() {
    _pet.hunger = (_pet.hunger - 25).clamp(0, 100);
    _pet.loveLevel = (_pet.loveLevel + 5).clamp(0, 100);
    _pet.energy = (_pet.energy + 10).clamp(0, 100);
    _pet.happiness = (_pet.happiness + 3).clamp(0, 100);
    _pet.lastFed = DateTime.now();
    _pet.totalInteractions++;
    _pet.mood = _pet.computeMood();
    _savePetToPrefs();
    notifyListeners();
    _updateWidgetPrefs();
    showNotification(myName, 'memberi makan ${_pet.name}! 🍲🐱');
  }

  void bathPet() {
    _pet.loveLevel = (_pet.loveLevel + 3).clamp(0, 100);
    _pet.happiness = (_pet.happiness + 10).clamp(0, 100);
    _pet.energy = (_pet.energy - 5).clamp(0, 100);
    _pet.lastBathed = DateTime.now();
    _pet.totalInteractions++;
    _pet.mood = _pet.computeMood();
    _savePetToPrefs();
    notifyListeners();
    _updateWidgetPrefs();
    showNotification(myName, 'memandikan ${_pet.name}! 🚿🐱');
  }

  void playWithPet() {
    _pet.loveLevel = (_pet.loveLevel + 8).clamp(0, 100);
    _pet.happiness = (_pet.happiness + 15).clamp(0, 100);
    _pet.energy = (_pet.energy - 15).clamp(0, 100);
    _pet.hunger = (_pet.hunger + 10).clamp(0, 100);
    _pet.lastPlayed = DateTime.now();
    _pet.totalInteractions++;
    _pet.mood = _pet.computeMood();
    _savePetToPrefs();
    notifyListeners();
    _updateWidgetPrefs();
    showNotification(myName, 'bermain dengan ${_pet.name}! 🎾🐱');
  }

  void napPet() {
    _pet.energy = (_pet.energy + 30).clamp(0, 100);
    _pet.happiness = (_pet.happiness + 5).clamp(0, 100);
    _pet.totalInteractions++;
    _pet.mood = _pet.computeMood();
    _savePetToPrefs();
    notifyListeners();
    showNotification(myName, 'menidurkan ${_pet.name}! 💤🐱');
  }

  void changePetOutfit(String outfit) {
    _pet.outfit = outfit;
    _pet.happiness = (_pet.happiness + 5).clamp(0, 100);
    _pet.totalInteractions++;
    _savePetToPrefs();
    notifyListeners();
    showNotification(myName, 'mendandani ${_pet.name} dengan ${_pet.outfitEmoji}!');
  }

  void lovePet() {
    _pet.loveLevel = (_pet.loveLevel + 12).clamp(0, 100);
    _pet.happiness = (_pet.happiness + 8).clamp(0, 100);
    _pet.totalInteractions++;
    _pet.mood = _pet.computeMood();
    _savePetToPrefs();
    notifyListeners();
    showNotification(myName, 'memberikan cinta ke ${_pet.name}! 💕🐱');
  }

  void _savePetToPrefs() {
    HomeWidget.saveWidgetData<int>('petLoveLevel', _pet.loveLevel);
    HomeWidget.saveWidgetData<int>('petHappiness', _pet.happiness);
    HomeWidget.saveWidgetData<int>('petEnergy', _pet.energy);
    HomeWidget.saveWidgetData<int>('petHunger', _pet.hunger);
    HomeWidget.saveWidgetData<String>('petOutfit', _pet.outfit);
    HomeWidget.saveWidgetData<int>('petInteractions', _pet.totalInteractions);
  }

  // ═══════════════════════════════════════════════
  // CORE METHODS
  // ═══════════════════════════════════════════════

  void _loadDefaultMockPosts() {
    _posts.addAll([
      LdrPost(
        id: '1',
        content: 'Semangat kerjanya hari ini ya sayang! Jangan lupa makan siang.',
        timestamp: DateTime.now().subtract(const Duration(hours: 3)),
        senderName: 'Naila',
        replies: [
          LdrReply(
            id: 'r1', senderName: 'Ryo',
            content: 'Makasih banyak cintaa! Kamu juga yaa ❤',
            timestamp: DateTime.now().subtract(const Duration(hours: 2)),
          )
        ],
      ),
      LdrPost(
        id: '2',
        content: 'Aku rekam suara bising hujan di Cirebon biar kamu bisa tidur nyenyak di Bandung.',
        timestamp: DateTime.now().subtract(const Duration(days: 1)),
        senderName: 'Naila',
        audioPath: 'simulated_audio.mp3',
      ),
      LdrPost(
        id: '3',
        content: 'Ini surat khusus buat kamu. Jangan dibuka dulu ya sebelum malam minggu!',
        timestamp: DateTime.now().subtract(const Duration(days: 2)),
        senderName: 'Ryo',
        isLocked: true,
        unlockPrompt: 'Buka saat malam minggu tiba',
        unlockConditionType: 'time',
        unlockConditionValue: DateTime.now().add(const Duration(days: 1)).toIso8601String(),
      ),
    ]);
  }

  void _savePostsToPrefs() {
    try {
      final postsJson = json.encode(_posts.map((p) => p.toJson()).toList());
      HomeWidget.saveWidgetData<String>('posts_json', postsJson);
    } catch (e) {
      debugPrint("Error saving posts: $e");
    }
  }

  void _loadDefaultSpecialDays() {
    _specialDays.addAll([
      SpecialDayItem(id: 'anniversary', title: 'Hari Jadian Kita 💖', date: DateTime.now().subtract(const Duration(days: 324))),
      SpecialDayItem(id: 'ryo_birthday', title: 'Ulang Tahun Ryo 🎂', date: DateTime(DateTime.now().year, 12, 15)),
      SpecialDayItem(id: 'naila_birthday', title: 'Ulang Tahun Naila 🎀', date: DateTime(DateTime.now().year, 10, 20)),
      SpecialDayItem(id: 'first_meet', title: 'Pertama Kali Ketemu ✈', date: DateTime.now().subtract(const Duration(days: 200))),
    ]);
  }

  void _saveSpecialDaysToPrefs() {
    try {
      final jsonStr = json.encode(_specialDays.map((d) => d.toJson()).toList());
      HomeWidget.saveWidgetData<String>('special_days_json', jsonStr);
    } catch (e) {
      debugPrint("Error saving special days: $e");
    }
  }

  void addSpecialDay(String title, DateTime date) {
    _specialDays.add(SpecialDayItem(id: DateTime.now().millisecondsSinceEpoch.toString(), title: title, date: date));
    _saveSpecialDaysToPrefs();
    notifyListeners();
    _updateWidgetPrefs();
    showNotification(myName, 'menambahkan hari spesial baru: "$title"');
  }

  void deleteSpecialDay(String id) {
    _specialDays.removeWhere((d) => d.id == id);
    _saveSpecialDaysToPrefs();
    notifyListeners();
    _updateWidgetPrefs();
  }

  void addWater() {
    if (_currentRole == 'ryo') {
      _ryoWater++;
      HomeWidget.saveWidgetData<int>('ryoWater', _ryoWater);
      showNotification('Ryo', 'minum air! 💧 (Total: $_ryoWater gelas)');
    } else {
      _nailaWater++;
      HomeWidget.saveWidgetData<int>('nailaWater', _nailaWater);
      showNotification('Naila', 'minum air! 💧 (Total: $_nailaWater gelas)');
    }
    notifyListeners();
    _updateWidgetPrefs();
  }

  void addPoop() {
    if (_currentRole == 'ryo') {
      _ryoPoop++;
      HomeWidget.saveWidgetData<int>('ryoPoop', _ryoPoop);
      showNotification('Ryo', 'selesai buang air besar! 💩 (Total: $_ryoPoop kali)');
    } else {
      _nailaPoop++;
      HomeWidget.saveWidgetData<int>('nailaPoop', _nailaPoop);
      showNotification('Naila', 'selesai buang air besar! 💩 (Total: $_nailaPoop kali)');
    }
    notifyListeners();
    _updateWidgetPrefs();
  }

  void updateSleepStatus(String status) {
    if (_currentRole == 'ryo') {
      _ryoSleepStatus = status;
      HomeWidget.saveWidgetData<String>('ryoSleepStatus', _ryoSleepStatus);
    } else {
      _nailaSleepStatus = status;
      HomeWidget.saveWidgetData<String>('nailaSleepStatus', _nailaSleepStatus);
    }
    showNotification(myName, 'memperbarui status tidur menjadi: $status');
    notifyListeners();
    _updateWidgetPrefs();
  }

  void sendMissU() {
    if (_currentRole == 'ryo') {
      _ryoMissUCount++;
      HomeWidget.saveWidgetData<int>('ryoMissUCount', _ryoMissUCount);
    } else {
      _nailaMissUCount++;
      HomeWidget.saveWidgetData<int>('nailaMissUCount', _nailaMissUCount);
    }
    showNotification(myName, 'mengirimkan sinyal Kangen! 🥺💖');
    notifyListeners();
    _updateWidgetPrefs();
  }

  void updateNotificationSettings({bool? useGPS, bool? batteryAlert, bool? speedAlert, bool? distanceAlert}) {
    if (useGPS != null) { _useRealGPS = useGPS; HomeWidget.saveWidgetData<bool>('useRealGPS', _useRealGPS); }
    if (batteryAlert != null) { _liveBatteryAlert = batteryAlert; HomeWidget.saveWidgetData<bool>('liveBatteryAlert', _liveBatteryAlert); }
    if (speedAlert != null) { _liveSpeedAlert = speedAlert; HomeWidget.saveWidgetData<bool>('liveSpeedAlert', _liveSpeedAlert); }
    if (distanceAlert != null) { _liveDistanceAlert = distanceAlert; HomeWidget.saveWidgetData<bool>('liveDistanceAlert', _liveDistanceAlert); }
    notifyListeners();
    _updateWidgetPrefs();
  }

  void selectRole(String role) {
    _currentRole = role;
    _hasSelectedRole = true;
    HomeWidget.saveWidgetData<String>('currentRole', role);
    notifyListeners();
    _updateWidgetPrefs();
  }

  void devToggleRole() {
    _currentRole = _currentRole == 'ryo' ? 'naila' : 'ryo';
    HomeWidget.saveWidgetData<String>('currentRole', _currentRole);
    final temp = _myMood;
    _myMood = _partnerMood;
    _partnerMood = temp;
    HomeWidget.saveWidgetData<String>('myMood', _myMood);
    HomeWidget.saveWidgetData<String>('partnerMood_val', _partnerMood);
    notifyListeners();
    _updateWidgetPrefs();
  }

  void updateMyMood(String mood) {
    _myMood = mood;
    HomeWidget.saveWidgetData<String>('myMood', mood);
    notifyListeners();
    _updateWidgetPrefs();
    showNotification(myName, 'memperbarui mood menjadi $mood');

    Future.delayed(const Duration(seconds: 4), () {
      _partnerMood = _currentRole == 'ryo' ? 'Manja' : 'Senang';
      HomeWidget.saveWidgetData<String>('partnerMood_val', _partnerMood);
      showNotification(partnerName, 'melihat mood Anda dan mengubah moodnya menjadi $_partnerMood 😍!');
      notifyListeners();
      _updateWidgetPrefs();
    });
  }

  void showNotification(String sender, String message) {
    _activeNotification = '$sender: $message';
    notifyListeners();
    Future.delayed(const Duration(seconds: 4), () {
      if (_activeNotification == '$sender: $message') {
        _activeNotification = null;
        notifyListeners();
      }
    });
  }

  void updateNextMeetupDate(DateTime date) {
    _nextMeetupDate = date;
    HomeWidget.saveWidgetData<String>('nextMeetupDate', date.toIso8601String());
    notifyListeners();
    _updateWidgetPrefs();
  }

  void setReplyingToPost(LdrPost? post) {
    _replyingToPost = post;
    notifyListeners();
  }

  void addPost(String content, {
    String? mediaPath, String? audioPath, bool isLocked = false,
    String? unlockPrompt, bool isVideo = false,
    String? unlockConditionType, String? unlockConditionValue,
  }) {
    final sender = myName;
    final newPost = LdrPost(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      content: content,
      mediaPath: mediaPath, audioPath: audioPath,
      timestamp: DateTime.now(),
      senderName: sender, isLocked: isLocked,
      unlockPrompt: unlockPrompt, isVideo: isVideo,
      unlockConditionType: unlockConditionType,
      unlockConditionValue: unlockConditionValue,
      repliedPostId: _replyingToPost?.id,
      repliedPostSender: _replyingToPost?.senderName,
      repliedPostContent: _replyingToPost?.content,
    );
    _posts.insert(0, newPost);
    _savePostsToPrefs();
    _replyingToPost = null;
    notifyListeners();
    _updateWidgetPrefs();
    showNotification(sender, 'mengirim pesan baru: "$content"');

    Future.delayed(const Duration(seconds: 4), () {
      final cuteReplies = [
        'Aww manis banget! ❤',
        'Iyaaa, aku juga mikirin kamu terus! 🥰',
        'Kamu emang paling bisa bikin aku senyum 🧸',
        'Makasih ya udah selalu nemenin aku LDR-an ✨',
        'Sabar ya sayang, bentar lagi kita ketemu! 🍡',
      ];
      final randomReply = cuteReplies[math.Random().nextInt(cuteReplies.length)];
      final replyPost = LdrPost(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        content: randomReply,
        timestamp: DateTime.now(),
        senderName: partnerName,
        repliedPostId: newPost.id,
        repliedPostSender: newPost.senderName,
        repliedPostContent: newPost.content,
      );
      _posts.insert(0, replyPost);
      _savePostsToPrefs();
      notifyListeners();
      _updateWidgetPrefs();
      showNotification(partnerName, 'membalas: "$randomReply"');
    });
  }

  void sendInteraction(String type) {
    final sender = myName;
    String message = '';
    if (type == 'hug') message = 'mengirim Pelukan Hangat! 🫂❤';
    if (type == 'kiss') message = 'mengirim Ciuman Manis! 💋😘';
    if (type == 'poke') message = 'mengirim Colekan Gemas! 👉👋';
    if (type == 'pinch') message = 'mengirim Cubitan Manja! 🤏✨';

    showNotification(sender, message);
    final interactionPost = LdrPost(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      content: '$sender $message',
      timestamp: DateTime.now(),
      senderName: sender,
    );
    _posts.insert(0, interactionPost);
    _savePostsToPrefs();
    notifyListeners();
    _updateWidgetPrefs();

    Future.delayed(const Duration(seconds: 3), () {
      final responseTypes = ['hug', 'kiss', 'poke', 'pinch'];
      final randomResponse = responseTypes[math.Random().nextInt(responseTypes.length)];
      String partnerMessage = '';
      if (randomResponse == 'hug') partnerMessage = 'membalas dengan Pelukan Erat! 🫂✨';
      if (randomResponse == 'kiss') partnerMessage = 'membalas dengan Ciuman Balik! 💋🥰';
      if (randomResponse == 'poke') partnerMessage = 'membalas dengan Colekan Balik! 👉😜';
      if (randomResponse == 'pinch') partnerMessage = 'membalas dengan Cubitan Balik! 🤏😆';

      showNotification(partnerName, partnerMessage);
      final replyPost = LdrPost(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        content: '$partnerName $partnerMessage',
        timestamp: DateTime.now(),
        senderName: partnerName,
      );
      _posts.insert(0, replyPost);
      _savePostsToPrefs();
      notifyListeners();
      _updateWidgetPrefs();
    });
  }

  void _updateWidgetPrefs() {
    try {
      if (_posts.isEmpty) return;
      final latestPost = _posts.firstWhere((p) => !p.isLocked, orElse: () => _posts.first);
      final displayContent = latestPost.isLocked ? "Surat tertutup baru untukmu ❤" : latestPost.content;
      
      HomeWidget.saveWidgetData<String>('message', displayContent);
      HomeWidget.saveWidgetData<String>('sender', latestPost.senderName);
      
      final partnerEmoji = availableMoods.firstWhere(
        (m) => m['name'] == _partnerMood,
        orElse: () => {'name': 'Senang', 'emoji': '😊'}
      )['emoji']!;
      HomeWidget.saveWidgetData<String>('partnerMood', '$_partnerMood $partnerEmoji');
      HomeWidget.saveWidgetData<String>('imagePath', latestPost.mediaPath);

      // Sync battery & location for widget
      HomeWidget.saveWidgetData<int>('ryoBattery', _ryoBattery);
      HomeWidget.saveWidgetData<int>('nailaBattery', _nailaBattery);
      HomeWidget.saveWidgetData<String>('ryoLocation', _ryoLocation);
      HomeWidget.saveWidgetData<String>('nailaLocation', _nailaLocation);

      HomeWidget.updateWidget(
        name: 'LovelingWidgetProvider',
        androidName: 'LovelingWidgetProvider',
      );
    } catch (_) {}
  }

  void unlockPost(String id) {
    final index = _posts.indexWhere((p) => p.id == id);
    if (index != -1) {
      final post = _posts[index];
      _posts[index] = LdrPost(
        id: post.id, content: post.content, mediaPath: post.mediaPath,
        audioPath: post.audioPath, timestamp: post.timestamp,
        senderName: post.senderName, isLocked: false,
        unlockPrompt: post.unlockPrompt, replies: post.replies,
        isVideo: post.isVideo, repliedPostId: post.repliedPostId,
        repliedPostSender: post.repliedPostSender,
        repliedPostContent: post.repliedPostContent,
        unlockConditionType: post.unlockConditionType,
        unlockConditionValue: post.unlockConditionValue,
      );
      _savePostsToPrefs();
      notifyListeners();
      _updateWidgetPrefs();
    }
  }

  void _startSimulation() {
    _simulationTimer?.cancel();
    _simulationTimer = Timer.periodic(const Duration(seconds: 10), (timer) {
      // Battery simulation
      if (_ryoCharging) {
        _ryoBattery = (_ryoBattery + 1).clamp(0, 100);
        if (_ryoBattery == 100) _ryoCharging = false;
      } else {
        _ryoBattery = (_ryoBattery - 1).clamp(0, 100);
        if (_ryoBattery == 15) showNotification('Sistem', 'Baterai Ryo lemah! (15% 🔋⚡)');
        if (_ryoBattery == 0) _ryoCharging = true;
      }
      if (_nailaCharging) {
        _nailaBattery = (_nailaBattery + 1).clamp(0, 100);
        if (_nailaBattery == 100) _nailaCharging = false;
      } else {
        _nailaBattery = (_nailaBattery - 1).clamp(0, 100);
        if (_nailaBattery == 15) showNotification('Sistem', 'Baterai Naila lemah! (15% 🔋⚡)');
        if (_nailaBattery == 0) _nailaCharging = true;
      }

      // Pet hunger increases over time
      _pet.hunger = (_pet.hunger + 1).clamp(0, 100);
      _pet.energy = (_pet.energy - 1).clamp(0, 100);
      _pet.mood = _pet.computeMood();

      // Location simulation
      if (_useRealGPS) {
        LocationService().getCurrentPosition().then((pos) {
          if (pos != null) {
            if (_currentRole == 'ryo') {
              _ryoLat = pos.latitude; _ryoLng = pos.longitude;
              _ryoLocation = "Sekitar Bandung (GPS) 📍";
            } else {
              _nailaLat = pos.latitude; _nailaLng = pos.longitude;
              _nailaLocation = "Sekitar Cirebon (GPS) 📍";
            }
            notifyListeners();
          }
        });
      } else {
        final rand = math.Random();
        _ryoLat += (rand.nextDouble() - 0.5) * 0.0005;
        _ryoLng += (rand.nextDouble() - 0.5) * 0.0005;
        _nailaLat += (rand.nextDouble() - 0.5) * 0.0005;
        _nailaLng += (rand.nextDouble() - 0.5) * 0.0005;

        final ryoHotspots = ['Dago Mall 🛍', 'Gedung Sate 🏛', 'Kampus ITB 🏫', 'Warkop Dago ☕', 'Rumah Ryo 🏠'];
        final nailaHotspots = ['Grage Mall Cirebon 🛍', 'Stasiun Kejaksan 🚉', 'Waterland Cirebon 🌊', 'Nasi Jamblang Ibu Nur 🍛', 'Rumah Naila 🏠'];
        _ryoLocation = ryoHotspots[rand.nextInt(ryoHotspots.length)];
        _nailaLocation = nailaHotspots[rand.nextInt(nailaHotspots.length)];
      }

      notifyListeners();
      _updateWidgetPrefs();
    });
  }
}
