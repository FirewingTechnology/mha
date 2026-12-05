import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mental_health_flutter/core/router/app_router.dart';
import 'package:mental_health_flutter/features/session/data/models/consultation_models.dart';
import 'package:mental_health_flutter/screens/patient/audio_call_screen.dart';
import 'package:mental_health_flutter/screens/patient/video_call_screen.dart';

void main() {
  group('Phase 11.3 Flutter Contract & Routing Tests', () {
    test('ConsultationSessionModel parses zegoCallerToken and sessionId', () {
      final model = ConsultationSessionModel.fromJson({
        'sessionId': 'SES-ZEGO123',
        'userId': 'u1',
        'expertId': 'e1',
        'expertName': 'Dr. Test',
        'expertRole': 'psychiatrist',
        'mode': 'video',
        'status': 'active',
        'ratePerMinute': 30,
        'zegoCallerToken': 'token_abc_123',
      });

      expect(model.sessionId, 'SES-ZEGO123');
      expect(model.mode, ConsultationMode.video);
      expect(model.zegoToken, 'token_abc_123');
    });

    test('AppRouter resolves /video-call and /audio-call routes cleanly', () {
      final videoRoute = AppRouter.generateRoute(
        const RouteSettings(
          name: AppRouter.videoCall,
          arguments: {'recipientId': 'e1', 'recipientName': 'Dr. A'},
        ),
      ) as MaterialPageRoute;
      expect(videoRoute, isA<MaterialPageRoute>());

      final audioRoute = AppRouter.generateRoute(
        const RouteSettings(
          name: AppRouter.audioCall,
          arguments: {'recipientId': 'e1', 'recipientName': 'Dr. A'},
        ),
      ) as MaterialPageRoute;
      expect(audioRoute, isA<MaterialPageRoute>());

      expect(AudioCallScreen, isNotNull);
      expect(VideoCallScreen, isNotNull);
    });
  });
}
