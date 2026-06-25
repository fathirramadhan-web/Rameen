import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rameen/data/curriculum_data.dart';
import 'package:rameen/main.dart';
import 'package:rameen/models/models.dart';
import 'package:rameen/screens/arcade_games.dart';
import 'package:rameen/screens/drill_screen.dart';
import 'package:rameen/screens/mock_test_tab.dart';
import 'package:rameen/screens/playground_tab.dart';
import 'package:rameen/state/app_state.dart';
import 'package:rameen/widgets/level_chapter_sheets.dart';
import 'package:rameen/widgets/rameen_brand.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Rameen app mounts cleanly', (WidgetTester tester) async {
    final state = AppState();
    await tester.pumpWidget(RameenApp(state: state));
    expect(find.text('rameen'), findsWidgets);
  });

  group('Sequential chapter locking & completion', () {
    test('Only chapter 0 is unlocked initially and locked chapters cannot be selected', () {
      final state = AppState();
      final chapters = CurriculumData.chaptersForLevel(JlptLevel.n5);

      expect(state.isChapterUnlocked(chapters, 0), isTrue);
      for (int i = 1; i < chapters.length; i++) {
        expect(state.isChapterUnlocked(chapters, i), isFalse);
        expect(state.setChapterIndex(i), isFalse);
      }
      expect(state.currentChapterIndex, 0);
    });

    test('Completing all steps in chapter 0 unlocks chapter 1 but keeps chapter 2 locked', () {
      final state = AppState();
      final chapters = CurriculumData.chaptersForLevel(JlptLevel.n5);
      final ch0 = chapters[0];

      // Partial completion (3 of 4) keeps chapter 1 locked
      for (int s = 1; s < ch0.totalLessons; s++) {
        state.recordDrillResult(
          lessonId: state.lessonKey(ch0.id, s),
          earnedXp: 15,
          correctVocabIds: const [],
          wrongVocabIds: const [],
        );
      }
      expect(state.isChapterCompleted(ch0), isFalse);
      expect(state.isChapterUnlocked(chapters, 1), isFalse);
      expect(state.setChapterIndex(1), isFalse);

      // Final step completes chapter 0 and unlocks chapter 1
      state.recordDrillResult(
        lessonId: state.lessonKey(ch0.id, ch0.totalLessons),
        earnedXp: 15,
        correctVocabIds: const [],
        wrongVocabIds: const [],
      );
      expect(state.isChapterCompleted(ch0), isTrue);
      expect(state.isChapterUnlocked(chapters, 1), isTrue);
      expect(state.isChapterUnlocked(chapters, 2), isFalse);

      expect(state.setChapterIndex(1), isTrue);
      expect(state.currentChapterIndex, 1);
      expect(state.setChapterIndex(2), isFalse);
      expect(state.currentChapterIndex, 1);
    });

    test('AppState.init resets persisted currentChapterIndex if chapter is locked', () async {
      SharedPreferences.setMockInitialValues({
        'currentLevel': 'N5',
        'currentChapterIndex': 3,
        'completedLessonIds': <String>[],
      });
      final state = AppState();
      await state.init();
      expect(state.currentChapterIndex, 0);
    });

    testWidgets('Chapter picker UI blocks tapping locked chapters and allows unlocked ones',
        (WidgetTester tester) async {
      final state = AppState();
      final chapters = CurriculumData.chaptersForLevel(JlptLevel.n5);

      await tester.pumpWidget(
        AppStateScope(
          state: state,
          child: MaterialApp(
            home: Scaffold(
              body: Builder(
                builder: (context) => Center(
                  child: ElevatedButton(
                    onPressed: () => showChapterPickerSheet(context),
                    child: const Text('Open Chapters'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Chapters'));
      await tester.pumpAndSettle();

      // Tapping locked chapter ("Katakana") shows lock warning and keeps sheet open on ch 0
      await tester.tap(find.text('Katakana'));
      await tester.pumpAndSettle();
      expect(state.currentChapterIndex, 0);
      expect(find.textContaining('Complete "Hiragana" (0/4)'), findsOneWidget);
      expect(find.text('Pick a chapter'), findsOneWidget);

      // Complete all steps of Hiragana, reopen sheet, and select Katakana
      for (int s = 1; s <= chapters[0].totalLessons; s++) {
        state.recordDrillResult(
          lessonId: state.lessonKey(chapters[0].id, s),
          earnedXp: 15,
          correctVocabIds: const [],
          wrongVocabIds: const [],
        );
      }
      await tester.pumpAndSettle();
      await tester.tap(find.text('Katakana'));
      await tester.pumpAndSettle();

      expect(state.currentChapterIndex, 1);
      expect(find.text('Pick a chapter'), findsNothing);
    });
  });

  group('BUG-01 EmailAuthScreen validation & login verification', () {
    testWidgets('Rejects malformed email "@." and unregistered credentials in Log In mode',
        (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      final state = AppState();
      await state.init();

      await tester.pumpWidget(RameenApp(state: state));
      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Already have an account? Log in'));
      await tester.pumpAndSettle();

      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), '@.');
      await tester.enterText(fields.at(1), '12345678');
      await tester.tap(find.text('Log In'));
      await tester.pumpAndSettle();

      expect(state.onboardingComplete, isFalse);
      expect(find.text('Please enter a valid email address.'), findsOneWidget);

      await tester.enterText(fields.at(0), 'unknown@rameen.app');
      await tester.enterText(fields.at(1), '12345678');
      await tester.tap(find.text('Log In'));
      await tester.pumpAndSettle();

      expect(state.onboardingComplete, isFalse);

      // Register valid account, sign out, reject wrong password, accept matching password
      await tester.tap(find.text("Don't have an account? Create one"));
      await tester.pumpAndSettle();
      await tester.enterText(fields.at(0), 'fathir@rameen.app');
      await tester.enterText(fields.at(1), 'rameen1234');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Create Account'));
      await tester.pumpAndSettle();

      expect(state.onboardingComplete, isTrue);
      expect(state.email, 'fathir@rameen.app');

      state.signOut();
      await tester.pumpAndSettle();

      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Already have an account? Log in'));
      await tester.pumpAndSettle();

      final loginFields = find.byType(TextField);
      await tester.enterText(loginFields.at(0), 'fathir@rameen.app');
      await tester.enterText(loginFields.at(1), 'wrongpass');
      await tester.tap(find.text('Log In'));
      await tester.pumpAndSettle();
      expect(state.onboardingComplete, isFalse);

      await tester.enterText(loginFields.at(1), 'rameen1234');
      await tester.tap(find.text('Log In'));
      await tester.pumpAndSettle();
      expect(state.onboardingComplete, isTrue);
    });
  });

  group('BUG-02 Indonesian OnboardingScreen overflow', () {
    testWidgets('Renders Indonesian onboarding goal cards without RenderFlex overflow at 1080x1920',
        (WidgetTester tester) async {
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 3.0;

      SharedPreferences.setMockInitialValues({'appLanguage': 'id'});
      final state = AppState();
      await state.init();

      await tester.pumpWidget(RameenApp(state: state));
      await tester.pumpAndSettle();

      expect(
        find.text('Gunakan bahasa Jepang untuk kerja atau tinggal di Jepang'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('BUG-03 Indonesian localization across Settings, Profile, and Talk', () {
    testWidgets('Localizes Settings modals, Profile notifications/post dialogs, and Talk headers in ID',
        (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({
        'onboardingComplete': true,
        'isSignedIn': true,
        'appLanguage': 'id',
      });
      final state = AppState();
      await state.init();

      await tester.pumpWidget(RameenApp(state: state));
      await tester.pumpAndSettle();

      // Open Talk tab and verify subheaders are localized
      await tester.tap(find.text('Bicara'));
      await tester.pumpAndSettle();
      expect(find.text("TODAY'S TOPIC"), findsNothing);
      expect(find.text('TOPIK HARI INI'), findsOneWidget);
      expect(find.text('TARGET'), findsOneWidget);
      expect(find.text('KATA HARI INI'), findsOneWidget);

      // Open Profile tab -> Notifications sheet & SettingsScreen
      await tester.tap(find.text('Profil'));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.notifications_none_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Notifikasi'), findsOneWidget);
      expect(find.text('Selamat datang di Rameen!'), findsOneWidget);
      Navigator.pop(tester.element(find.text('Notifikasi')));
      await tester.pumpAndSettle();

      // Open SettingsScreen from Profile gear icon
      await tester.tap(find.byIcon(Icons.settings_outlined));
      await tester.pumpAndSettle();
      expect(find.text('PAKET ANDA'), findsOneWidget);

      // Account sheet -> Keluar
      await tester.ensureVisible(find.text('Akun'));
      await tester.tap(find.text('Akun'));
      await tester.pumpAndSettle();
      expect(find.text('Keluar'), findsOneWidget);
      expect(find.text('Ubah Avatar Piksel'), findsOneWidget);
      Navigator.pop(tester.element(find.text('Keluar')));
      await tester.pumpAndSettle();

      // Help and legal -> Tentang Rameen
      await tester.drag(find.byType(ListView), const Offset(0, -350));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bantuan & legal'));
      await tester.pumpAndSettle();
      expect(find.text('Tentang Rameen'), findsOneWidget);
      await tester.tap(find.text('Tutup'));
      await tester.pumpAndSettle();

      // Home Screen widget preview -> Pratinjau Widget Layar Utama
      await tester.drag(find.byType(ListView), const Offset(0, 200));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Widget Layar Utama'));
      await tester.pumpAndSettle();
      expect(find.text('Pratinjau Widget Layar Utama'), findsOneWidget);
      await tester.tap(find.text('Mantap!'));
      await tester.pumpAndSettle();

      // Display & Language sheet -> Tampilan & Bahasa
      await tester.tap(find.text('Tampilan & bahasa'));
      await tester.pumpAndSettle();
      expect(find.text('Tampilan & Bahasa'), findsOneWidget);
      expect(find.text('Bahasa Antarmuka'), findsOneWidget);
      Navigator.pop(tester.element(find.text('Tampilan & Bahasa')));
      await tester.pumpAndSettle();

      // Learning Preferences sheet -> Preferensi Belajar
      await tester.drag(find.byType(ListView), const Offset(0, 250));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Belajar'));
      await tester.pumpAndSettle();
      expect(find.text('Preferensi Belajar'), findsOneWidget);
      expect(find.text('Simpan Pengaturan Belajar'), findsOneWidget);
      Navigator.pop(tester.element(find.text('Preferensi Belajar')));
      await tester.pumpAndSettle();

      // Return to Profile -> Share milestone dialog
      Navigator.pop(tester.element(find.text('PAKET ANDA')));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -150));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bagikan progres belajar'));
      await tester.pumpAndSettle();
      expect(find.text('Bagikan progres belajar'), findsNWidgets(2));
      expect(find.text('Kirim'), findsOneWidget);
      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();
    });
  });

  group('BUG-04 JLPT Mock capacity label & timer auto-submit', () {
    testWidgets('Shows accurate 10-question count and auto-submits exam at 00:00',
        (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({
        'onboardingComplete': true,
        'isSignedIn': true,
      });
      final state = AppState();
      await state.init();

      await tester.pumpWidget(RameenApp(state: state));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Mock'));
      await tester.pumpAndSettle();

      expect(find.text('72 questions per full set'), findsNothing);
      expect(find.text('10 questions per set'), findsOneWidget);

      final questions = CurriculumData.mockQuestions.take(10).toList();
      await tester.pumpWidget(
        AppStateScope(
          state: state,
          child: MaterialApp(
            home: MockExamScreen(
              level: JlptLevel.n5,
              modeLabel: 'Mini mock N5',
              timeLimitMinutes: 1,
              questions: questions,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('01:00'), findsOneWidget);

      await tester.pump(const Duration(seconds: 60));
      await tester.pumpAndSettle();

      expect(find.text('JLPT Score Report'), findsOneWidget);
      expect(state.mockHistory.length, 1);
    });
  });

  group('BUG-05 Rameen Radio seek, speed, and sleep timer', () {
    testWidgets('Matches +/-10s seek controls without wrapping 32s, applies speed, and stops on sleep timer',
        (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      final state = AppState();
      await state.init();
      addTearDown(state.dispose);

      final ep2 = CurriculumData.radioEpisodes[1]; // duration 32s (startSec 20 + 12)
      state.startRadioEpisode(ep2.id);

      await tester.pumpWidget(
        AppStateScope(
          state: state,
          child: MaterialApp(home: RadioPlayerScreen(episode: ep2)),
        ),
      );
      await tester.pump();

      // Speed 1.0x -> 1.25x -> 1.5x should tick faster than 1s/s
      await tester.tap(find.text('1.0×'));
      await tester.pump();
      await tester.tap(find.text('1.25×'));
      await tester.pump();
      expect(state.radioSpeed, 1.5);

      final beforeSpeed = state.radioElapsedSec;
      await tester.pump(const Duration(seconds: 3));
      expect(state.radioElapsedSec - beforeSpeed, greaterThanOrEqualTo(4));

      // Seek +10 near 32s should clamp to 0:32 instead of wrapping to 0:00/0:01
      state.setRadioTime(26);
      await tester.pump();
      expect(find.byIcon(Icons.forward_10_rounded), findsOneWidget);
      await tester.tap(find.byIcon(Icons.forward_10_rounded));
      await tester.pump();
      expect(state.radioElapsedSec, 32);
      expect(find.text('0:32'), findsOneWidget);

      // Rewind -10s should go from 32 to 22 (not 17)
      await tester.tap(find.byIcon(Icons.replay_10_rounded));
      await tester.pump();
      expect(state.radioElapsedSec, 22);

      // Sleep timer stops radio after 15 minutes
      state.startRadioEpisode(ep2.id);
      await tester.tap(find.byIcon(Icons.bedtime_outlined));
      await tester.pump();
      expect(state.radioSleepMinutes, 15);
      expect(state.isRadioPlaying, isTrue);

      await tester.pump(const Duration(minutes: 15));
      expect(state.isRadioPlaying, isFalse);
      expect(state.radioSleepMinutes, isNull);
    });
  });

  group('BUG-06 Kanji Maze Game Over XP in _movePlayer', () {
    testWidgets('Awards XP when player loses final heart via D-Pad move into Oni or decoy',
        (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      final state = AppState();
      await state.init();
      expect(state.totalXp, 120);

      await tester.pumpWidget(
        AppStateScope(
          state: state,
          child: const MaterialApp(home: KanjiMazeScreen()),
        ),
      );
      await tester.pump();

      // Step into Oni 3 times via D-Pad when Oni is orthogonally adjacent to (0,5)
      int collisions = 0;
      for (int tick = 0; tick < 60 && collisions < 3; tick++) {
        if (find.text('GAME OVER').evaluate().isNotEmpty) break;
        final playerCenter = tester.getCenter(find.byType(PixelAvatarWidget));
        final oniCenter = tester.getCenter(find.text('👹'));
        final dx = oniCenter.dx - playerCenter.dx;
        final dy = oniCenter.dy - playerCenter.dy;
        final cellStep = tester.getSize(find.byType(GridView)).width / 6;

        if (dy.abs() < 12 && dx > 0 && dx <= cellStep + 6) {
          await tester.tap(find.byIcon(Icons.keyboard_arrow_right_rounded));
          await tester.pump();
          collisions++;
        } else if (dx.abs() < 12 && dy < 0 && -dy <= cellStep + 6) {
          await tester.tap(find.byIcon(Icons.keyboard_arrow_up_rounded));
          await tester.pump();
          collisions++;
        } else {
          await tester.pump(const Duration(milliseconds: 900));
        }
      }

      expect(find.text('GAME OVER'), findsOneWidget);
      expect(state.totalXp, greaterThanOrEqualTo(130));
    });
  });

  group('BUG-07 DrillScreen stamp unlock deduplication', () {
    Future<void> completeHiraganaStep(
      WidgetTester tester,
      AppState state,
      StudyChapter hiragana,
      int stepIndex,
    ) async {
      await tester.pumpWidget(
        AppStateScope(
          state: state,
          child: MaterialApp(
            key: ValueKey('drill_step_$stepIndex'),
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DrillScreen(
                          chapter: hiragana,
                          stepIndex: stepIndex,
                        ),
                      ),
                    ),
                    child: const Text('Launch Drill'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Launch Drill'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Start Drill'));
      await tester.pumpAndSettle();

      for (int i = 0; i < 8; i++) {
        final gridCards = find.descendant(
          of: find.byType(GridView),
          matching: find.byType(InkWell),
        );
        final promptKana = tester
            .widgetList<Text>(find.byType(Text))
            .map((t) => t.data ?? '')
            .firstWhere((s) => CurriculumData.hiraganaList.any((k) => k.kana == s));
        final expectedRomaji = CurriculumData.hiraganaList
            .firstWhere((k) => k.kana == promptKana)
            .romaji;
        await tester.tap(find.descendant(of: gridCards, matching: find.text(expectedRomaji)));
        await tester.pumpAndSettle();
        await tester.tap(find.text(i == 7 ? 'Finish Drill' : 'Continue'));
        await tester.pumpAndSettle();
      }
    }

    testWidgets('Does not announce already-unlocked stamps and hides banner when all stamps unlocked',
        (WidgetTester tester) async {
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 3.0;

      SharedPreferences.setMockInitialValues({});
      final state = AppState();
      await state.init();
      expect(state.unlockedStampIds, {'cuisine_01', 'cuisine_02'});

      final hiragana = CurriculumData.chaptersForLevel(JlptLevel.n5).first;
      await completeHiraganaStep(tester, state, hiragana, 1);

      expect(find.text('Step Complete!'), findsOneWidget);
      expect(find.textContaining('Shoyu Ramen'), findsNothing);
      expect(state.unlockedStampIds.length, 3);
      expect(find.textContaining('Stamp unlocked:'), findsOneWidget);
      await tester.tap(find.text('Back to Climb'));
      await tester.pumpAndSettle();

      // Now unlock all remaining stamps and finish Step 2 -> no "Stamp unlocked" banner
      for (final st in CurriculumData.allStamps) {
        state.unlockedStampIds.add(st.id);
      }
      await completeHiraganaStep(tester, state, hiragana, 2);

      expect(find.text('Step Complete!'), findsOneWidget);
      expect(find.textContaining('Stamp unlocked:'), findsNothing);
    });
  });

  group('BUG-08 Account isolation on sign out & userGoal display', () {
    testWidgets('Renders userGoal on Profile and isolates progress across different accounts',
        (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      final state = AppState();
      await state.init();

      state.registerEmailAccount(
        goal: 'Speak Japanese with confidence',
        userEmail: 'fathir@rameen.app',
        password: 'password123',
        name: 'fathir',
      );
      state.addXp(200);
      state.setThemeMode(ThemeMode.dark);
      expect(state.totalXp, 320);

      await tester.pumpWidget(RameenApp(state: state));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      expect(find.text('Speak Japanese with confidence'), findsOneWidget);

      // Sign out and sign up with a different email
      state.signOut();
      state.registerEmailAccount(
        goal: 'Pass the JLPT',
        userEmail: 'other@rameen.app',
        password: 'password123',
        name: 'other',
      );
      await tester.pumpAndSettle();

      expect(state.totalXp, 120);
      expect(state.themeMode, ThemeMode.dark);
      expect(find.text('Pass the JLPT'), findsOneWidget);

      // Log back in as first user -> restores 320 XP and original goal
      state.signOut();
      state.completeOnboarding(
        goal: 'Pass the JLPT',
        userEmail: 'fathir@rameen.app',
        preserveExistingGoal: true,
      );
      expect(state.totalXp, 320);
      expect(state.userGoal, 'Speak Japanese with confidence');
    });
  });

  group('BUG-09 Word count singular vs plural grammar', () {
    testWidgets('Displays "1 word" instead of "1 words" in Library and Profile lists',
        (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({
        'onboardingComplete': true,
        'isSignedIn': true,
      });
      final state = AppState();
      await state.init();
      state.missedWordIds.add('v01');
      state.bookmarkedWordIds.add('v02');
      state.customLists.add(const CustomWordList(
        id: 'list_1',
        name: 'Single Word List',
        description: 'Test',
        colorValue: 0xFFD94826,
        wordIds: ['v01'],
      ));

      await tester.pumpWidget(RameenApp(state: state));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Library'));
      await tester.pumpAndSettle();

      expect(find.text('1 words'), findsNothing);
      expect(find.text('1 word'), findsNWidgets(3));

      // Profile -> Lists also shows "1 word" instead of "1 words"
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lists'));
      await tester.pumpAndSettle();

      expect(find.textContaining('1 words'), findsNothing);
      expect(find.textContaining('1 word · Test'), findsOneWidget);
    });
  });

  group('BUG-10 Accessibility Semantics labels on icon controls', () {
    testWidgets('Exposes Semantics labels on Home, Profile, Library, and Radio icon controls',
        (WidgetTester tester) async {
      final semantics = tester.ensureSemantics();

      SharedPreferences.setMockInitialValues({
        'onboardingComplete': true,
        'isSignedIn': true,
      });
      final state = AppState();
      await state.init();

      await tester.pumpWidget(RameenApp(state: state));
      await tester.pumpAndSettle();

      // HomeTab avatar, streak, stamps & settings icon semantics
      expect(find.bySemanticsLabel('Open profile'), findsOneWidget);
      expect(find.byTooltip('Settings'), findsOneWidget);
      expect(find.bySemanticsLabel('Streak 1 days'), findsOneWidget);
      expect(find.bySemanticsLabel('Stamps 2'), findsOneWidget);

      // LibraryTab search icon semantics
      await tester.tap(find.text('Library'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Search vocabulary'), findsOneWidget);

      // ProfileTab notifications & settings icon semantics
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Notifications'), findsOneWidget);
      expect(find.byTooltip('Settings'), findsOneWidget);

      // RadioPlayerScreen icon semantics
      state.startRadioEpisode(CurriculumData.radioEpisodes.first.id);
      await tester.pumpWidget(
        AppStateScope(
          state: state,
          child: MaterialApp(
            home: RadioPlayerScreen(episode: CurriculumData.radioEpisodes.first),
          ),
        ),
      );
      await tester.pump();
      expect(find.byTooltip('Minimize radio player'), findsOneWidget);
      expect(find.byTooltip('Rewind 10 seconds'), findsOneWidget);
      expect(find.byTooltip('Forward 10 seconds'), findsOneWidget);
      expect(find.bySemanticsLabel('Pause radio'), findsOneWidget);
      state.stopRadio();
      state.dispose();
      semantics.dispose();
    });
  });
}
