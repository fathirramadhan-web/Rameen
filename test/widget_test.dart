import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rameen/data/curriculum_data.dart';
import 'package:rameen/main.dart';
import 'package:rameen/models/models.dart';
import 'package:rameen/state/app_state.dart';
import 'package:rameen/widgets/level_chapter_sheets.dart';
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
}
