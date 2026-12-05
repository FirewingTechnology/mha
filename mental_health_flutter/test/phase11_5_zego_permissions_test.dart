import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mental_health_flutter/core/services/zego_call_service.dart';

void main() {
  group('ZegoPermissionCallGate Runtime Permission Tests', () {
    testWidgets('requests permission once and mounts call widget when granted', (tester) async {
      int requestCount = 0;
      int buildCount = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ZegoPermissionCallGate(
              callId: 'SES-TEST01',
              userId: 'u1',
              userName: 'Patient',
              isVideo: true,
              zegoToken: '04testtoken',
              onCallEnded: () {},
              permissionRequester: ({required bool isVideo}) async {
                expect(isVideo, isTrue);
                requestCount++;
                return CallPermissionState.granted;
              },
              callWidgetBuilder: (_) {
                buildCount++;
                return const Text('MOCK_ZEGO_CALL_ACTIVE');
              },
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(requestCount, 1);
      expect(buildCount, 1);
      expect(find.text('MOCK_ZEGO_CALL_ACTIVE'), findsOneWidget);
    });

    testWidgets('blocks call widget and offers retry when permission is denied', (tester) async {
      int buildCount = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ZegoPermissionCallGate(
              callId: 'SES-TEST02',
              userId: 'u1',
              userName: 'Patient',
              isVideo: false,
              onCallEnded: () {},
              permissionRequester: ({required bool isVideo}) async {
                expect(isVideo, isFalse);
                return CallPermissionState.denied;
              },
              callWidgetBuilder: (_) {
                buildCount++;
                return const Text('SHOULD_NOT_MOUNT');
              },
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(buildCount, 0);
      expect(find.text('SHOULD_NOT_MOUNT'), findsNothing);
      expect(find.text('Microphone Permission Required'), findsOneWidget);
      expect(find.text('Retry Permission Check'), findsOneWidget);
      expect(find.text('Open App Settings'), findsNothing);
    });

    testWidgets('offers Open App Settings recovery when permanentlyDenied or restricted', (tester) async {
      bool openedSettings = false;
      int buildCount = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ZegoPermissionCallGate(
              callId: 'SES-TEST03',
              userId: 'u1',
              userName: 'Patient',
              isVideo: true,
              onCallEnded: () {},
              permissionRequester: ({required bool isVideo}) async => CallPermissionState.permanentlyDenied,
              settingsOpener: () async {
                openedSettings = true;
                return true;
              },
              callWidgetBuilder: (_) {
                buildCount++;
                return const Text('SHOULD_NOT_MOUNT');
              },
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(buildCount, 0);
      expect(find.text('Open App Settings'), findsOneWidget);
      await tester.tap(find.text('Open App Settings'));
      await tester.pumpAndSettle();
      expect(openedSettings, isTrue);
    });
  });
}
