import 'package:dio/dio.dart';
import 'package:flutter/services.dart';

class ErrorHandler {
  static String getUserFriendlyMessage(dynamic error) {
    if (error == null) return 'An unexpected error occurred. Please try again.';

    // 1. PlatformException (Native SDKs, Google Sign-In, Firebase)
    if (error is PlatformException) {
      final code = error.code.toLowerCase();
      final message = (error.message ?? '').toLowerCase();
      final details = (error.details ?? '').toString().toLowerCase();

      // Developer error / SHA-1 / configuration mismatch (m3.h:10, 10, DEVELOPER_ERROR)
      if (code.contains('sign_in_failed') ||
          message.contains('10') ||
          details.contains('10') ||
          message.contains('developer_error') ||
          code == '10') {
        return 'Google Sign-In is not configured for this build. Please sign in with your email/phone and password.';
      }

      // User cancelled
      if (code.contains('canceled') || code.contains('cancelled') || code == '12501') {
        return 'Sign in was cancelled.';
      }

      // Network errors
      if (code.contains('network') || message.contains('network') || code == '7') {
        return 'Unable to connect. Please check your internet connection.';
      }

      // Account disabled
      if (code.contains('disabled') || message.contains('disabled') || message.contains('suspended')) {
        return 'Your account has been suspended. Please contact support.';
      }

      return 'Authentication is temporarily unavailable. Please sign in with your email and password.';
    }

    // 2. DioException (HTTP and Network communication)
    if (error is DioException) {
      if (error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout ||
          error.type == DioExceptionType.sendTimeout ||
          error.type == DioExceptionType.connectionError) {
        return 'Unable to connect to NIVARA servers. Please check your internet connection and try again.';
      }

      final statusCode = error.response?.statusCode;
      final data = error.response?.data;
      final path = error.requestOptions.path.toLowerCase();

      // Extract custom backend message if present
      String? backendMsg;
      if (data is Map) {
        final detail = data['detail'];
        if (detail is Map) {
          backendMsg = detail['message']?.toString();
        } else if (detail is String) {
          backendMsg = detail;
        } else if (data['message'] != null) {
          backendMsg = data['message'].toString();
        } else if (data['error'] != null) {
          backendMsg = data['error'].toString();
        }
      }

      if (backendMsg != null && backendMsg.isNotEmpty) {
        final lower = backendMsg.toLowerCase();
        if (lower.contains('invalid') && (lower.contains('password') || lower.contains('credential') || lower.contains('username'))) {
          return 'Incorrect email/phone or password.';
        }
        if (lower.contains('user not found') || lower.contains('no account matches')) {
          return 'Incorrect email/phone or password.';
        }
        if (lower.contains('inactive') || lower.contains('suspended') || lower.contains('locked')) {
          return 'Your account has been suspended. Please contact support.';
        }
        return backendMsg;
      }

      switch (statusCode) {
        case 400:
          return 'Unable to process request. Please check your input.';
        case 401:
          if (path.contains('/login') || path.contains('/auth') || path.contains('/token')) {
            return 'Incorrect email/phone or password.';
          }
          return 'Your session has expired. Please log in again.';
        case 402:
          return 'Insufficient wallet balance. Please add money to your wallet to continue.';
        case 403:
          return 'You do not have permission to perform this action.';
        case 404:
          return 'The requested specialist or consultation session could not be found.';
        case 409:
          return 'You already have an active consultation in progress.';
        case 422:
          return 'Invalid request details. Please check your inputs.';
        case 429:
          return 'Too many requests. Please pause for a moment before trying again.';
        case 500:
        case 502:
        case 503:
          return 'We are experiencing temporary server difficulties. Please try again shortly.';
        default:
          return 'An unexpected error occurred. Please try again.';
      }
    }

    // 3. General Exception
    if (error is Exception) {
      final str = error.toString().replaceAll('Exception: ', '').trim();
      if (str.contains('PlatformException')) {
        return 'Google Sign-In is not configured for this build. Please sign in with your email/phone and password.';
      }
      return str.isNotEmpty ? str : 'Unable to sign in. Please try again.';
    }

    final strErr = error.toString();
    if (strErr.contains('PlatformException') || strErr.contains('sign_in_failed')) {
      return 'Google Sign-In is not configured for this build. Please sign in with your email/phone and password.';
    }

    return 'Unable to sign in. Please try again.';
  }
}
