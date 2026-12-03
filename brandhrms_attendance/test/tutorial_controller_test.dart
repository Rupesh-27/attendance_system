import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:brandhrms_attendance/screens/profile_screen.dart';
import 'package:brandhrms_attendance/services/api_service.dart';
import 'package:brandhrms_attendance/services/language_service.dart';
import 'package:brandhrms_attendance/services/tts_service.dart';
import 'package:brandhrms_attendance/services/tutorial_controller.dart';
import 'package:brandhrms_attendance/widgets/tutorial_overlay.dart';

void main() {
  test('All 16 tutorial steps have translations in en, de, and be', () async {
    final controller = TutorialController.instance;
    expect(controller.totalSteps, 16);

    for (final lang in AppLanguage.values) {
      await LanguageService.instance.setLanguage(lang);
      expect(tr('app_tutorial'), isNot('app_tutorial'));
      expect(tr('exit_tutorial'), isNot('exit_tutorial'));
      expect(tr('tut_done_title'), isNot('tut_done_title'));
      expect(tr('tut_previous'), isNot('tut_previous'));
      expect(tr('tut_next'), isNot('tut_next'));
      expect(tr('tut_finish'), isNot('tut_finish'));

      for (final step in controller.steps) {
        expect(tr(step.badgeKey), isNot(step.badgeKey),
            reason: 'Missing ${step.badgeKey} for ${lang.code}');
        expect(tr(step.titleKey), isNot(step.titleKey),
            reason: 'Missing ${step.titleKey} for ${lang.code}');
        expect(tr(step.descKey), isNot(step.descKey),
            reason: 'Missing ${step.descKey} for ${lang.code}');
      }
    }

    await LanguageService.instance.setLanguage(AppLanguage.english);
  });

  testWidgets(
      'App Tutorial launches from More drawer with mock data and Exit Tutorial restores real user state',
      (WidgetTester tester) async {
    final realEmployee = EmployeeProfile(
      id: 'real-emp-999',
      employeeCode: 'REAL999',
      fullName: 'Real Logged User',
      role: 'EMPLOYEE',
      officeId: 'real-off-999',
      isActive: true,
    );
    final realOffice = AssignedOffice(
      id: 'real-off-999',
      name: 'Real HQ Office',
      latitude: 12.97,
      longitude: 77.59,
      radiusMeters: 25.0,
      isActive: true,
    );

    ApiService.authToken = 'real-jwt-token-xyz';
    ApiService.currentEmployee = realEmployee;
    ApiService.assignedOffice = realOffice;

    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: TutorialController.navigatorKey,
        builder: (context, child) => Stack(
          children: [
            child!,
            const TutorialOverlay(),
          ],
        ),
        home: const BrandSideMenuDrawer(isEmbedded: true),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('App Tutorial'), findsOneWidget);

    await tester.tap(find.text('App Tutorial'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));

    expect(TutorialController.instance.isActive, isTrue);
    expect(ApiService.currentEmployee?.employeeCode, 'EMP1001');
    expect(find.text('Exit Tutorial'), findsOneWidget);

    // Tap Exit Tutorial and verify exact original live session restoration
    await tester.tap(find.text('Exit Tutorial'));
    await tester.pump(const Duration(milliseconds: 400));

    expect(TutorialController.instance.isActive, isFalse);
    expect(ApiService.authToken, 'real-jwt-token-xyz');
    expect(ApiService.currentEmployee?.id, 'real-emp-999');
    expect(ApiService.assignedOffice?.name, 'Real HQ Office');

    ApiService.authToken = null;
    ApiService.currentEmployee = null;
    ApiService.assignedOffice = null;
  });

  testWidgets(
      'App Tutorial walks cleanly through all 16 steps synchronized with TTS completion without errors',
      (WidgetTester tester) async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('flutter_tts'),
            (MethodCall call) async => 1);
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(const MethodChannel('flutter_tts'), null);
    });

    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: TutorialController.navigatorKey,
        builder: (context, child) => Stack(
          children: [
            child!,
            const TutorialOverlay(),
          ],
        ),
        home: const BrandSideMenuDrawer(isEmbedded: true),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('App Tutorial'));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));

    final controller = TutorialController.instance;
    expect(controller.isActive, isTrue);
    expect(controller.currentIndex, 0);
    expect(controller.isWaitingForSpeech, isTrue);

    expect(controller.steps[12].targetKey, controller.aiBotSheetKey);
    expect(controller.steps[13].targetKey, controller.voiceOverlayCardKey);
    expect(find.text('Previous'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
    expect(controller.canGoPrevious, isFalse);

    // Step through all 16 steps by firing TTS completion + 2s pause each time
    for (int expectedStep = 0; expectedStep < 16; expectedStep++) {
      expect(controller.currentIndex, expectedStep);
      expect(find.text('${expectedStep + 1}/16'), findsOneWidget);

      if (controller.currentStep.id == TutorialStepId.manualCheckOut) {
        expect(controller.mockCheckedIn, isTrue);
      }

      // Wait for transition to settle before triggering TTS completion
      await tester.pump(const Duration(milliseconds: 500));
      while (controller.currentIndex != expectedStep) {
        await tester.pump(const Duration(milliseconds: 200));
      }

      // Simulate TTS finishing its sentence — waits 2s pause then advances cleanly
      TtsService.instance.onSpeechCompleted?.call();
      await tester.pump();
      expect(controller.isWaitingForSpeech, isFalse);
      expect(controller.remainingStepSeconds, 2);

      // Advance past the 2-second post-speech pause and let async step UI settle
      for (int t = 0; t < 5; t++) {
        await tester.pump(const Duration(seconds: 1));
      }
    }

    expect(controller.isCompleted, isTrue);
    expect(find.text('App Tutorial Complete!'), findsOneWidget);

    await tester.tap(find.text('Exit Tutorial').first);
    await tester.pump(const Duration(seconds: 1));
    expect(controller.isActive, isFalse);
  });

  testWidgets(
      'Next and Previous buttons navigate cleanly across routes, modals, and drawer without errors',
      (WidgetTester tester) async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('flutter_tts'),
            (MethodCall call) async => 1);
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(const MethodChannel('flutter_tts'), null);
    });

    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: TutorialController.navigatorKey,
        builder: (context, child) => Stack(
          children: [
            child!,
            const TutorialOverlay(),
          ],
        ),
        home: const BrandSideMenuDrawer(isEmbedded: true),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('App Tutorial'));
    for (int i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }

    final controller = TutorialController.instance;
    controller.togglePause(); // Pause auto-timer so we test manual buttons purely
    await tester.pump();

    expect(controller.currentIndex, 0);
    expect(controller.canGoPrevious, isFalse);
    expect(controller.canGoNext, isTrue);

    // Tap Next -> Step 2 (index 1) on LoginScreen
    await tester.tap(find.text('Next'));
    for (int i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(controller.currentIndex, 1);
    expect(controller.canGoPrevious, isTrue);

    // Tap Previous -> back to Step 1 (index 0)
    await tester.tap(find.text('Previous'));
    for (int i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(controller.currentIndex, 0);

    // Walk forward through all 16 steps (also exercise LocationVerificationScreen step 5 -> 6 -> 5 -> 6)
    for (int i = 0; i < 15; i++) {
      await tester.tap(find.text('Next'));
      for (int p = 0; p < 8; p++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
      expect(controller.currentIndex, i + 1);
      if (controller.currentIndex == 5) {
        await tester.tap(find.text('Previous'));
        for (int p = 0; p < 8; p++) {
          await tester.pump(const Duration(milliseconds: 200));
        }
        expect(controller.currentIndex, 4);
        await tester.tap(find.text('Next'));
        for (int p = 0; p < 8; p++) {
          await tester.pump(const Duration(milliseconds: 200));
        }
        expect(controller.currentIndex, 5);
      }
    }

    // On Step 16/16, Next button turns into Finish
    expect(find.text('Finish'), findsOneWidget);

    // Step backward across Profile -> Drawer -> VoiceOverlay -> BotSheet -> LeavePolicies cleanly
    for (int i = 15; i > 11; i--) {
      await tester.tap(find.text('Previous'));
      for (int p = 0; p < 8; p++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
      expect(controller.currentIndex, i - 1);
    }

    await tester.tap(find.text('Exit Tutorial').first);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(controller.isActive, isFalse);
  });
}
