import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/curriculum_data.dart';
import '../models/models.dart';

enum AuthLoginStatus { success, accountNotFound, wrongPassword }

class AppState extends ChangeNotifier {
  SharedPreferences? _prefs;

  // Onboarding & Auth
  bool onboardingComplete = false;
  bool isSignedIn = false;
  String userGoal = 'Pass the JLPT';
  String displayName = 'RamenClimber';
  String email = 'learner@rameen.app';
  String bio = 'Learning Japanese with Rameen';
  bool isProfilePublic = false;
  Map<String, String> registeredAccounts = {};
  Map<String, Map<String, dynamic>> accountSnapshots = {};

  // Learning Progress
  JlptLevel currentLevel = JlptLevel.n5;
  int currentChapterIndex = 0;
  int streakDays = 1;
  int todayXp = 0;
  int totalXp = 120;
  Set<String> completedLessonIds = {};
  Set<String> learnedWordIds = {};
  Set<String> missedWordIds = {};
  Set<String> bookmarkedWordIds = {};
  List<CustomWordList> customLists = [];
  Set<String> likedCommunityIds = {};
  Set<String> savedCommunityIds = {};
  Set<String> followedAuthors = {};

  // Stamps
  Set<String> unlockedStampIds = {'cuisine_01', 'cuisine_02'};

  // Mock Tests & Exam Target
  List<MockTestResult> mockHistory = [];
  String targetExamDate = 'Dec 6, 2026';

  // Avatar
  AvatarConfig avatar = const AvatarConfig();

  // Preferences & Settings
  ThemeMode themeMode = ThemeMode.light;
  String appLanguage = 'en'; // 'en' or 'id'
  bool showFurigana = true;
  bool notificationsEnabled = true;
  int drillTimeLimitSec = 0; // 0 = No limit
  double textScale = 1.0;
  String geminiApiKey = '';

  // Radio Player (persistent across tabs for floating Mini-Player!)
  String? activeRadioEpisodeId;
  bool isRadioPlaying = false;
  int radioElapsedSec = 0;
  double radioSpeed = 1.0;
  int? radioSleepMinutes;
  Set<String> completedRadioEpisodeIds = {};
  Timer? _radioTimer;
  Timer? _radioSleepTimer;

  // Local Posts (Profile -> Posts)
  List<Map<String, String>> userPosts = [];

  // Per-word Spaced Repetition (SM-2) card states persisted locally
  Map<String, Map<String, dynamic>> srsCards = {};

  bool get isId => appLanguage == 'id';

  String t(String en, String id) => isId ? id : en;

  String formatWordCount(int count, {bool capitalized = false}) {
    if (isId) return '$count kata';
    final noun = count == 1
        ? (capitalized ? 'Word' : 'word')
        : (capitalized ? 'Words' : 'words');
    return '$count $noun';
  }

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    onboardingComplete = _prefs?.getBool('onboardingComplete') ?? false;
    isSignedIn = _prefs?.getBool('isSignedIn') ?? false;
    userGoal = _prefs?.getString('userGoal') ?? 'Pass the JLPT';
    displayName = _prefs?.getString('displayName') ?? 'RamenClimber';
    email = _prefs?.getString('email') ?? 'learner@rameen.app';
    bio = _prefs?.getString('bio') ?? 'Learning Japanese with Rameen';
    isProfilePublic = _prefs?.getBool('isProfilePublic') ?? false;

    final lvl = _prefs?.getString('currentLevel') ?? 'N5';
    currentLevel = JlptLevel.values.firstWhere(
      (l) => l.code == lvl,
      orElse: () => JlptLevel.n5,
    );
    currentChapterIndex = _prefs?.getInt('currentChapterIndex') ?? 0;
    streakDays = _prefs?.getInt('streakDays') ?? 1;
    todayXp = _prefs?.getInt('todayXp') ?? 0;
    totalXp = _prefs?.getInt('totalXp') ?? 120;

    completedLessonIds =
        (_prefs?.getStringList('completedLessonIds') ?? []).toSet();
    learnedWordIds = (_prefs?.getStringList('learnedWordIds') ?? []).toSet();
    missedWordIds = (_prefs?.getStringList('missedWordIds') ?? []).toSet();
    bookmarkedWordIds =
        (_prefs?.getStringList('bookmarkedWordIds') ?? []).toSet();
    likedCommunityIds =
        (_prefs?.getStringList('likedCommunityIds') ?? []).toSet();
    savedCommunityIds =
        (_prefs?.getStringList('savedCommunityIds') ?? []).toSet();
    followedAuthors = (_prefs?.getStringList('followedAuthors') ?? []).toSet();
    unlockedStampIds =
        (_prefs?.getStringList('unlockedStampIds') ?? ['cuisine_01', 'cuisine_02'])
            .toSet();
    completedRadioEpisodeIds =
        (_prefs?.getStringList('completedRadioEpisodeIds') ?? []).toSet();

    final customRaw = _prefs?.getString('customLists');
    if (customRaw != null) {
      final decoded = jsonDecode(customRaw) as List;
      customLists = decoded
          .map((e) => CustomWordList.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    final mockRaw = _prefs?.getString('mockHistory');
    if (mockRaw != null) {
      final decoded = jsonDecode(mockRaw) as List;
      mockHistory = decoded
          .map((e) => MockTestResult.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    final avatarRaw = _prefs?.getString('avatar');
    if (avatarRaw != null) {
      avatar = AvatarConfig.fromJson(
        jsonDecode(avatarRaw) as Map<String, dynamic>,
      );
    }

    final postsRaw = _prefs?.getString('userPosts');
    if (postsRaw != null) {
      final decoded = jsonDecode(postsRaw) as List;
      userPosts =
          decoded.map((e) => Map<String, String>.from(e as Map)).toList();
    }

    final srsRaw = _prefs?.getString('srsCards');
    if (srsRaw != null) {
      final decoded = jsonDecode(srsRaw) as Map<String, dynamic>;
      srsCards = decoded.map(
        (k, v) => MapEntry(k, Map<String, dynamic>.from(v as Map)),
      );
    }

    final accountsRaw = _prefs?.getString('registeredAccounts');
    if (accountsRaw != null) {
      final decoded = jsonDecode(accountsRaw) as Map<String, dynamic>;
      registeredAccounts = decoded.map(
        (k, v) => MapEntry(k, v.toString()),
      );
    }

    final snapshotsRaw = _prefs?.getString('accountSnapshots');
    if (snapshotsRaw != null) {
      final decoded = jsonDecode(snapshotsRaw) as Map<String, dynamic>;
      accountSnapshots = decoded.map(
        (k, v) => MapEntry(k, Map<String, dynamic>.from(v as Map)),
      );
    }

    targetExamDate = _prefs?.getString('targetExamDate') ?? 'Dec 6, 2026';
    final tm = _prefs?.getString('themeMode') ?? 'light';
    themeMode = tm == 'dark'
        ? ThemeMode.dark
        : tm == 'system'
            ? ThemeMode.system
            : ThemeMode.light;
    appLanguage = _prefs?.getString('appLanguage') ?? 'en';
    showFurigana = _prefs?.getBool('showFurigana') ?? true;
    notificationsEnabled = _prefs?.getBool('notificationsEnabled') ?? true;
    drillTimeLimitSec = _prefs?.getInt('drillTimeLimitSec') ?? 0;
    textScale = _prefs?.getDouble('textScale') ?? 1.0;
    geminiApiKey = _prefs?.getString('geminiApiKey') ?? '';

    final chapters = CurriculumData.chaptersForLevel(currentLevel);
    if (currentChapterIndex < 0 ||
        currentChapterIndex >= chapters.length ||
        !isChapterUnlocked(chapters, currentChapterIndex)) {
      currentChapterIndex = highestUnlockedChapterIndex(chapters);
    }

    notifyListeners();
  }

  Future<void> _save() async {
    final p = _prefs;
    if (p == null) return;
    await p.setBool('onboardingComplete', onboardingComplete);
    await p.setBool('isSignedIn', isSignedIn);
    await p.setString('userGoal', userGoal);
    await p.setString('displayName', displayName);
    await p.setString('email', email);
    await p.setString('bio', bio);
    await p.setBool('isProfilePublic', isProfilePublic);
    await p.setString('currentLevel', currentLevel.code);
    await p.setInt('currentChapterIndex', currentChapterIndex);
    await p.setInt('streakDays', streakDays);
    await p.setInt('todayXp', todayXp);
    await p.setInt('totalXp', totalXp);
    await p.setStringList('completedLessonIds', completedLessonIds.toList());
    await p.setStringList('learnedWordIds', learnedWordIds.toList());
    await p.setStringList('missedWordIds', missedWordIds.toList());
    await p.setStringList('bookmarkedWordIds', bookmarkedWordIds.toList());
    await p.setStringList('likedCommunityIds', likedCommunityIds.toList());
    await p.setStringList('savedCommunityIds', savedCommunityIds.toList());
    await p.setStringList('followedAuthors', followedAuthors.toList());
    await p.setStringList('unlockedStampIds', unlockedStampIds.toList());
    await p.setStringList(
        'completedRadioEpisodeIds', completedRadioEpisodeIds.toList());
    await p.setString(
        'customLists', jsonEncode(customLists.map((e) => e.toJson()).toList()));
    await p.setString(
        'mockHistory', jsonEncode(mockHistory.map((e) => e.toJson()).toList()));
    await p.setString('avatar', jsonEncode(avatar.toJson()));
    await p.setString('userPosts', jsonEncode(userPosts));
    await p.setString('srsCards', jsonEncode(srsCards));
    await p.setString('registeredAccounts', jsonEncode(registeredAccounts));
    if (isSignedIn || onboardingComplete) {
      accountSnapshots[email.trim().toLowerCase()] = _exportAccountSnapshot();
    }
    await p.setString('accountSnapshots', jsonEncode(accountSnapshots));
    await p.setString('targetExamDate', targetExamDate);
    await p.setString(
      'themeMode',
      themeMode == ThemeMode.dark
          ? 'dark'
          : themeMode == ThemeMode.system
              ? 'system'
              : 'light',
    );
    await p.setString('appLanguage', appLanguage);
    await p.setBool('showFurigana', showFurigana);
    await p.setBool('notificationsEnabled', notificationsEnabled);
    await p.setInt('drillTimeLimitSec', drillTimeLimitSec);
    await p.setDouble('textScale', textScale);
    await p.setString('geminiApiKey', geminiApiKey);
  }

  String _hashPassword(String normalizedEmail, String password) {
    final input = utf8.encode('$normalizedEmail::$password');
    int h1 = 0x811c9dc5;
    int h2 = 0x9e3779b9;
    for (final byte in input) {
      h1 ^= byte;
      h1 = (h1 * 0x01000193) & 0xffffffff;
      h2 = ((h2 << 5) + h2 + byte) & 0xffffffff;
    }
    return '${h1.toRadixString(16).padLeft(8, '0')}${h2.toRadixString(16).padLeft(8, '0')}';
  }

  void registerEmailAccount({
    required String goal,
    required String userEmail,
    required String password,
    String? name,
  }) {
    final normalized = userEmail.trim().toLowerCase();
    registeredAccounts[normalized] = _hashPassword(normalized, password);
    completeOnboarding(goal: goal, userEmail: userEmail.trim(), name: name);
  }

  AuthLoginStatus verifyEmailLogin({
    required String userEmail,
    required String password,
  }) {
    final normalized = userEmail.trim().toLowerCase();
    final storedHash = registeredAccounts[normalized];
    if (storedHash == null) return AuthLoginStatus.accountNotFound;
    if (storedHash != _hashPassword(normalized, password)) {
      return AuthLoginStatus.wrongPassword;
    }
    return AuthLoginStatus.success;
  }

  Map<String, dynamic> _exportAccountSnapshot() => {
        'userGoal': userGoal,
        'displayName': displayName,
        'bio': bio,
        'isProfilePublic': isProfilePublic,
        'currentLevel': currentLevel.code,
        'currentChapterIndex': currentChapterIndex,
        'streakDays': streakDays,
        'todayXp': todayXp,
        'totalXp': totalXp,
        'completedLessonIds': completedLessonIds.toList(),
        'learnedWordIds': learnedWordIds.toList(),
        'missedWordIds': missedWordIds.toList(),
        'bookmarkedWordIds': bookmarkedWordIds.toList(),
        'customLists': customLists.map((e) => e.toJson()).toList(),
        'likedCommunityIds': likedCommunityIds.toList(),
        'savedCommunityIds': savedCommunityIds.toList(),
        'followedAuthors': followedAuthors.toList(),
        'unlockedStampIds': unlockedStampIds.toList(),
        'completedRadioEpisodeIds': completedRadioEpisodeIds.toList(),
        'mockHistory': mockHistory.map((e) => e.toJson()).toList(),
        'targetExamDate': targetExamDate,
        'avatar': avatar.toJson(),
        'userPosts': userPosts,
        'srsCards': srsCards,
      };

  void _resetAccountProgressToDefaults() {
    userGoal = 'Pass the JLPT';
    displayName = 'RamenClimber';
    bio = 'Learning Japanese with Rameen';
    isProfilePublic = false;
    currentLevel = JlptLevel.n5;
    currentChapterIndex = 0;
    streakDays = 1;
    todayXp = 0;
    totalXp = 120;
    completedLessonIds = {};
    learnedWordIds = {};
    missedWordIds = {};
    bookmarkedWordIds = {};
    customLists = [];
    likedCommunityIds = {};
    savedCommunityIds = {};
    followedAuthors = {};
    unlockedStampIds = {'cuisine_01', 'cuisine_02'};
    completedRadioEpisodeIds = {};
    mockHistory = [];
    targetExamDate = 'Dec 6, 2026';
    avatar = const AvatarConfig();
    userPosts = [];
    srsCards = {};
  }

  void _applyAccountSnapshot(Map<String, dynamic> snap) {
    userGoal = (snap['userGoal'] as String?) ?? 'Pass the JLPT';
    displayName = (snap['displayName'] as String?) ?? 'RamenClimber';
    bio = (snap['bio'] as String?) ?? 'Learning Japanese with Rameen';
    isProfilePublic = (snap['isProfilePublic'] as bool?) ?? false;
    final lvl = (snap['currentLevel'] as String?) ?? 'N5';
    currentLevel = JlptLevel.values.firstWhere(
      (l) => l.code == lvl,
      orElse: () => JlptLevel.n5,
    );
    currentChapterIndex = (snap['currentChapterIndex'] as int?) ?? 0;
    streakDays = (snap['streakDays'] as int?) ?? 1;
    todayXp = (snap['todayXp'] as int?) ?? 0;
    totalXp = (snap['totalXp'] as int?) ?? 120;
    completedLessonIds =
        Set<String>.from(snap['completedLessonIds'] as List? ?? const []);
    learnedWordIds =
        Set<String>.from(snap['learnedWordIds'] as List? ?? const []);
    missedWordIds =
        Set<String>.from(snap['missedWordIds'] as List? ?? const []);
    bookmarkedWordIds =
        Set<String>.from(snap['bookmarkedWordIds'] as List? ?? const []);
    customLists = (snap['customLists'] as List? ?? const [])
        .map((e) => CustomWordList.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    likedCommunityIds =
        Set<String>.from(snap['likedCommunityIds'] as List? ?? const []);
    savedCommunityIds =
        Set<String>.from(snap['savedCommunityIds'] as List? ?? const []);
    followedAuthors =
        Set<String>.from(snap['followedAuthors'] as List? ?? const []);
    unlockedStampIds = Set<String>.from(
      snap['unlockedStampIds'] as List? ?? const ['cuisine_01', 'cuisine_02'],
    );
    completedRadioEpisodeIds =
        Set<String>.from(snap['completedRadioEpisodeIds'] as List? ?? const []);
    mockHistory = (snap['mockHistory'] as List? ?? const [])
        .map((e) => MockTestResult.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    targetExamDate = (snap['targetExamDate'] as String?) ?? 'Dec 6, 2026';
    final av = snap['avatar'];
    avatar = av is Map
        ? AvatarConfig.fromJson(Map<String, dynamic>.from(av))
        : const AvatarConfig();
    userPosts = (snap['userPosts'] as List? ?? const [])
        .map((e) => Map<String, String>.from(e as Map))
        .toList();
    final srs = snap['srsCards'];
    srsCards = srs is Map
        ? srs.map((k, v) => MapEntry(k.toString(), Map<String, dynamic>.from(v as Map)))
        : {};
    final chapters = CurriculumData.chaptersForLevel(currentLevel);
    if (currentChapterIndex < 0 ||
        currentChapterIndex >= chapters.length ||
        !isChapterUnlocked(chapters, currentChapterIndex)) {
      currentChapterIndex = highestUnlockedChapterIndex(chapters);
    }
  }

  void completeOnboarding({
    required String goal,
    String? userEmail,
    String? name,
    bool preserveExistingGoal = false,
  }) {
    final prevKey = email.trim().toLowerCase();
    if (isSignedIn ||
        onboardingComplete ||
        accountSnapshots.containsKey(prevKey)) {
      accountSnapshots[prevKey] = _exportAccountSnapshot();
    }

    final targetEmail =
        (userEmail != null && userEmail.isNotEmpty) ? userEmail.trim() : email;
    final newKey = targetEmail.toLowerCase();

    if (accountSnapshots.containsKey(newKey)) {
      _applyAccountSnapshot(accountSnapshots[newKey]!);
      if (!preserveExistingGoal) userGoal = goal;
      if (name != null && name.isNotEmpty) displayName = name;
    } else {
      if (prevKey != newKey &&
          (accountSnapshots.isNotEmpty || isSignedIn || onboardingComplete)) {
        _resetAccountProgressToDefaults();
      }
      userGoal = goal;
      if (name != null && name.isNotEmpty) displayName = name;
    }

    email = targetEmail;
    onboardingComplete = true;
    isSignedIn = true;
    accountSnapshots[newKey] = _exportAccountSnapshot();
    _save();
    notifyListeners();
  }

  void signOut() {
    accountSnapshots[email.trim().toLowerCase()] = _exportAccountSnapshot();
    _radioTimer?.cancel();
    _radioSleepTimer?.cancel();
    _radioSleepTimer = null;
    isRadioPlaying = false;
    activeRadioEpisodeId = null;
    radioElapsedSec = 0;
    radioSleepMinutes = null;
    isSignedIn = false;
    onboardingComplete = false;
    _save();
    notifyListeners();
  }

  String lessonKey(String chapterId, int stepIndex) =>
      '${chapterId}_step_$stepIndex';

  int completedLessonsInChapter(String chapterId, {int? maxLessons}) {
    final steps = <int>{};
    for (final id in completedLessonIds) {
      if (id.startsWith('${chapterId}_step_')) {
        final n = int.tryParse(id.substring('${chapterId}_step_'.length));
        if (n != null) steps.add(n);
      } else if (id.startsWith('${chapterId}_l')) {
        final n = int.tryParse(id.substring('${chapterId}_l'.length));
        if (n != null) steps.add(n);
      }
    }
    if (maxLessons != null && steps.length > maxLessons) return maxLessons;
    return steps.length;
  }

  bool isStepCompleted(String chapterId, int stepIndex) {
    return completedLessonIds.contains(lessonKey(chapterId, stepIndex)) ||
        completedLessonIds.contains('${chapterId}_l$stepIndex');
  }

  bool isChapterCompleted(StudyChapter chapter) {
    return completedLessonsInChapter(chapter.id) >= chapter.totalLessons;
  }

  bool isChapterUnlocked(List<StudyChapter> chapters, int index) {
    if (index <= 0) return true;
    if (index >= chapters.length) return false;
    for (int i = 0; i < index; i++) {
      if (!isChapterCompleted(chapters[i])) return false;
    }
    return true;
  }

  int highestUnlockedChapterIndex(List<StudyChapter> chapters) {
    int last = 0;
    for (int i = 0; i < chapters.length; i++) {
      if (isChapterUnlocked(chapters, i)) {
        last = i;
      } else {
        break;
      }
    }
    return last;
  }

  int completedChaptersCount(List<StudyChapter> chapters) {
    return chapters.where(isChapterCompleted).length;
  }

  void setLevel(JlptLevel level) {
    currentLevel = level;
    final chapters = CurriculumData.chaptersForLevel(level);
    currentChapterIndex = highestUnlockedChapterIndex(chapters);
    _save();
    notifyListeners();
  }

  bool setChapterIndex(int idx) {
    final chapters = CurriculumData.chaptersForLevel(currentLevel);
    if (idx < 0 || idx >= chapters.length) return false;
    if (!isChapterUnlocked(chapters, idx)) return false;
    currentChapterIndex = idx;
    _save();
    notifyListeners();
    return true;
  }

  void completeChapterSteps({
    required List<StudyChapter> chaptersToComplete,
    required int earnedXp,
    String? unlockStampId,
    bool advanceToNext = true,
  }) {
    for (final ch in chaptersToComplete) {
      for (int s = 1; s <= ch.totalLessons; s++) {
        completedLessonIds.add(lessonKey(ch.id, s));
      }
    }
    todayXp += earnedXp;
    totalXp += earnedXp;
    if (streakDays == 0) streakDays = 1;
    if (unlockStampId != null) unlockedStampIds.add(unlockStampId);
    if (advanceToNext) {
      final levelChapters = CurriculumData.chaptersForLevel(currentLevel);
      currentChapterIndex = highestUnlockedChapterIndex(levelChapters);
    }
    _save();
    notifyListeners();
  }

  void recordDrillResult({
    required String lessonId,
    required int earnedXp,
    required List<String> correctVocabIds,
    required List<String> wrongVocabIds,
    String? unlockStampId,
  }) {
    completedLessonIds.add(lessonId);
    todayXp += earnedXp;
    totalXp += earnedXp;
    if (streakDays == 0) streakDays = 1;
    learnedWordIds.addAll(correctVocabIds);
    missedWordIds.addAll(wrongVocabIds);
    for (final id in correctVocabIds) {
      missedWordIds.remove(id);
    }
    if (unlockStampId != null) {
      unlockedStampIds.add(unlockStampId);
    }
    _save();
    notifyListeners();
  }

  void recordArcadeMiss(String wordId) {
    missedWordIds.add(wordId);
    _save();
    notifyListeners();
  }

  void addXp(int xp, {String? unlockStampId}) {
    todayXp += xp;
    totalXp += xp;
    if (unlockStampId != null) unlockedStampIds.add(unlockStampId);
    _save();
    notifyListeners();
  }

  void toggleBookmark(String wordId) {
    if (bookmarkedWordIds.contains(wordId)) {
      bookmarkedWordIds.remove(wordId);
    } else {
      bookmarkedWordIds.add(wordId);
    }
    _save();
    notifyListeners();
  }

  void createCustomList(String name, String desc, int colorValue) {
    customLists.add(
      CustomWordList(
        id: 'list_${DateTime.now().millisecondsSinceEpoch}',
        name: name,
        description: desc,
        colorValue: colorValue,
        wordIds: [],
      ),
    );
    _save();
    notifyListeners();
  }

  void addWordToCustomList(String listId, String wordId) {
    final idx = customLists.indexWhere((l) => l.id == listId);
    if (idx == -1) return;
    final current = customLists[idx];
    if (!current.wordIds.contains(wordId)) {
      customLists[idx] = CustomWordList(
        id: current.id,
        name: current.name,
        description: current.description,
        colorValue: current.colorValue,
        wordIds: [...current.wordIds, wordId],
        isPublic: current.isPublic,
      );
      _save();
      notifyListeners();
    }
  }

  void deleteCustomList(String listId) {
    customLists.removeWhere((l) => l.id == listId);
    _save();
    notifyListeners();
  }

  void toggleLikeCommunity(String id) {
    if (!likedCommunityIds.remove(id)) likedCommunityIds.add(id);
    _save();
    notifyListeners();
  }

  void toggleSaveCommunity(String id) {
    if (!savedCommunityIds.remove(id)) savedCommunityIds.add(id);
    _save();
    notifyListeners();
  }

  void toggleFollowAuthor(String author) {
    if (!followedAuthors.remove(author)) followedAuthors.add(author);
    _save();
    notifyListeners();
  }

  void saveMockResult(MockTestResult result, {String? unlockStampId}) {
    mockHistory.insert(0, result);
    todayXp += result.score * 5;
    totalXp += result.score * 5;
    if (unlockStampId != null) unlockedStampIds.add(unlockStampId);
    _save();
    notifyListeners();
  }

  void setTargetExamDate(String date) {
    targetExamDate = date;
    _save();
    notifyListeners();
  }

  void updateProfile({
    String? name,
    String? newBio,
    AvatarConfig? newAvatar,
    bool? publicProfile,
  }) {
    if (name != null && name.trim().isNotEmpty) displayName = name.trim();
    if (newBio != null) bio = newBio.trim();
    if (newAvatar != null) avatar = newAvatar;
    if (publicProfile != null) isProfilePublic = publicProfile;
    _save();
    notifyListeners();
  }

  void addPost(String text) {
    userPosts.insert(0, {
      'text': text,
      'date': 'Just now',
      'level': currentLevel.code,
    });
    _save();
    notifyListeners();
  }

  Map<String, dynamic> getWordSrsState(String wordId) {
    return srsCards[wordId] ??
        const {
          'repetitions': 0,
          'interval_days': 0,
          'ease_factor': 2.5,
          'mastery_percent': 0,
        };
  }

  void saveWordSrsState(String wordId, Map<String, dynamic> next) {
    srsCards[wordId] = next;
    _save();
    notifyListeners();
  }

  // Settings setters
  void setThemeMode(ThemeMode mode) {
    themeMode = mode;
    _save();
    notifyListeners();
  }

  void setLanguage(String lang) {
    appLanguage = lang;
    _save();
    notifyListeners();
  }

  void setFurigana(bool v) {
    showFurigana = v;
    _save();
    notifyListeners();
  }

  void setNotifications(bool v) {
    notificationsEnabled = v;
    _save();
    notifyListeners();
  }

  void setDrillTimeLimit(int sec) {
    drillTimeLimitSec = sec;
    _save();
    notifyListeners();
  }

  void setTextScale(double scale) {
    textScale = scale;
    _save();
    notifyListeners();
  }

  void setGeminiApiKey(String key) {
    geminiApiKey = key.trim();
    _save();
    notifyListeners();
  }

  int _activeRadioDurationSec() {
    final id = activeRadioEpisodeId;
    if (id == null) return 0;
    final ep = CurriculumData.radioEpisodes.firstWhere(
      (e) => e.id == id,
      orElse: () => CurriculumData.radioEpisodes.first,
    );
    return ep.lines.last.startSec + 12;
  }

  // Radio Player controls
  void startRadioEpisode(String episodeId, {bool resetTime = false}) {
    if (activeRadioEpisodeId != episodeId || resetTime) {
      activeRadioEpisodeId = episodeId;
      radioElapsedSec = 0;
    } else {
      final maxSec = _activeRadioDurationSec();
      if (maxSec > 0 && radioElapsedSec >= maxSec) {
        radioElapsedSec = 0;
      }
    }
    isRadioPlaying = true;
    _startRadioTicker();
    notifyListeners();
  }

  void toggleRadioPlayPause() {
    if (activeRadioEpisodeId == null) return;
    isRadioPlaying = !isRadioPlaying;
    if (isRadioPlaying) {
      final maxSec = _activeRadioDurationSec();
      if (maxSec > 0 && radioElapsedSec >= maxSec) {
        radioElapsedSec = 0;
      }
      _startRadioTicker();
    } else {
      _radioTimer?.cancel();
    }
    notifyListeners();
  }

  void seekRadio(int deltaSec, int maxSec) {
    radioElapsedSec = (radioElapsedSec + deltaSec).clamp(0, maxSec);
    notifyListeners();
  }

  void setRadioTime(int sec) {
    final maxSec = _activeRadioDurationSec();
    radioElapsedSec = maxSec > 0 ? sec.clamp(0, maxSec) : sec.clamp(0, 3600);
    notifyListeners();
  }

  void cycleRadioSpeed() {
    const speeds = [0.75, 1.0, 1.25, 1.5];
    final idx = speeds.indexOf(radioSpeed);
    radioSpeed = speeds[(idx + 1) % speeds.length];
    if (isRadioPlaying) {
      _startRadioTicker();
    }
    notifyListeners();
  }

  void setRadioSleep(int? minutes) {
    _radioSleepTimer?.cancel();
    _radioSleepTimer = null;
    radioSleepMinutes = minutes;
    if (minutes != null && minutes > 0) {
      _radioSleepTimer = Timer(Duration(minutes: minutes), () {
        _radioTimer?.cancel();
        isRadioPlaying = false;
        radioSleepMinutes = null;
        _radioSleepTimer = null;
        notifyListeners();
      });
    }
    notifyListeners();
  }

  void stopRadio() {
    _radioTimer?.cancel();
    _radioSleepTimer?.cancel();
    _radioSleepTimer = null;
    isRadioPlaying = false;
    activeRadioEpisodeId = null;
    radioElapsedSec = 0;
    radioSleepMinutes = null;
    notifyListeners();
  }

  void markRadioEpisodeCompleted(String episodeId) {
    completedRadioEpisodeIds.add(episodeId);
    _save();
    notifyListeners();
  }

  void _startRadioTicker() {
    _radioTimer?.cancel();
    final intervalMs = (1000 / radioSpeed).round().clamp(400, 2000);
    _radioTimer = Timer.periodic(Duration(milliseconds: intervalMs), (_) {
      if (!isRadioPlaying) return;
      final maxSec = _activeRadioDurationSec();
      if (maxSec > 0 && radioElapsedSec >= maxSec) {
        isRadioPlaying = false;
        _radioTimer?.cancel();
        notifyListeners();
        return;
      }
      radioElapsedSec = maxSec > 0
          ? (radioElapsedSec + 1).clamp(0, maxSec)
          : radioElapsedSec + 1;
      if (maxSec > 0 && radioElapsedSec >= maxSec) {
        isRadioPlaying = false;
        _radioTimer?.cancel();
      }
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _radioTimer?.cancel();
    _radioSleepTimer?.cancel();
    super.dispose();
  }
}

/// Simple InheritedNotifier provider (zero extra dependencies!)
class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    super.key,
    required AppState state,
    required super.child,
  }) : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'AppStateScope not found in widget tree');
    return scope!.notifier!;
  }
}
