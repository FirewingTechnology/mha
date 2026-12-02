import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mental_health_flutter/core/errors/error_handler.dart';

void main() {
  group('ErrorHandler Tests', () {
    test('Maps 401 to session expired message', () {
      final dioException = DioException(
        requestOptions: RequestOptions(path: '/test'),
        response: Response(
          requestOptions: RequestOptions(path: '/test'),
          statusCode: 401,
        ),
      );

      final message = ErrorHandler.getUserFriendlyMessage(dioException);
      expect(message, 'Your session has expired. Please log in again.');
    });

    test('Maps 402 to insufficient balance message', () {
      final dioException = DioException(
        requestOptions: RequestOptions(path: '/test'),
        response: Response(
          requestOptions: RequestOptions(path: '/test'),
          statusCode: 402,
        ),
      );

      final message = ErrorHandler.getUserFriendlyMessage(dioException);
      expect(message, 'Insufficient wallet balance. Please add money to your wallet to continue.');
    });

    test('Maps 404 to not found message', () {
      final dioException = DioException(
        requestOptions: RequestOptions(path: '/test'),
        response: Response(
          requestOptions: RequestOptions(path: '/test'),
          statusCode: 404,
        ),
      );

      final message = ErrorHandler.getUserFriendlyMessage(dioException);
      expect(message, 'The requested specialist or consultation session could not be found.');
    });

    test('Maps 409 to active session conflict message', () {
      final dioException = DioException(
        requestOptions: RequestOptions(path: '/test'),
        response: Response(
          requestOptions: RequestOptions(path: '/test'),
          statusCode: 409,
        ),
      );

      final message = ErrorHandler.getUserFriendlyMessage(dioException);
      expect(message, 'You already have an active consultation in progress.');
    });

    test('Maps connection timeout to internet connection message', () {
      final dioException = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.connectionTimeout,
      );

      final message = ErrorHandler.getUserFriendlyMessage(dioException);
      expect(message, 'Unable to connect to NIVARA servers. Please check your internet connection and try again.');
    });

    test('Extracts custom backend detail message if present', () {
      final dioException = DioException(
        requestOptions: RequestOptions(path: '/test'),
        response: Response(
          requestOptions: RequestOptions(path: '/test'),
          statusCode: 400,
          data: {'detail': 'Specialist is currently taking another call'},
        ),
      );

      final message = ErrorHandler.getUserFriendlyMessage(dioException);
      expect(message, 'Specialist is currently taking another call');
    });

    test('Maps PlatformException sign_in_failed m3.h:10 cleanly without raw leak', () {
      final platformException = PlatformException(
        code: 'sign_in_failed',
        message: 'm3.h:10',
        details: null,
      );

      final message = ErrorHandler.getUserFriendlyMessage(platformException);
      expect(message, 'Google Sign-In is not configured for this build. Please sign in with your email/phone and password.');
    });

    test('Maps 401 on login endpoint to invalid credentials', () {
      final dioException = DioException(
        requestOptions: RequestOptions(path: '/auth/login'),
        response: Response(
          requestOptions: RequestOptions(path: '/auth/login'),
          statusCode: 401,
        ),
      );

      final message = ErrorHandler.getUserFriendlyMessage(dioException);
      expect(message, 'Incorrect email/phone or password.');
    });
  });
}
