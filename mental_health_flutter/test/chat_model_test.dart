import 'package:flutter_test/flutter_test.dart';
import 'package:mental_health_flutter/features/chat/data/models/chat_model.dart';

void main() {
  group('ChatMessageModel Canonical Tests', () {
    test('Correctly parses canonical backend json with serverTimestamp', () {
      final json = {
        'messageId': 'MSG-123456',
        'clientMessageId': 'msg_client_999',
        'sessionId': 'SES-ABC',
        'senderId': 'USER-1',
        'senderRole': 'user',
        'receiverId': 'PRO-1',
        'receiverRole': 'professional',
        'text': 'Hello doctor',
        'serverTimestamp': '2026-08-31T12:00:00.000Z',
        'createdAt': '2026-08-31T12:00:00.000Z',
        'delivered': true,
        'read': true,
        'status': 'read',
      };

      final msg = ChatMessageModel.fromJson(json);

      expect(msg.messageId, 'MSG-123456');
      expect(msg.clientMessageId, 'msg_client_999');
      expect(msg.sessionId, 'SES-ABC');
      expect(msg.text, 'Hello doctor');
      expect(msg.status, 'read');
      expect(msg.read, true);
      expect(msg.delivered, true);
      expect(msg.serverTimestamp.isUtc, true);
    });

    test('getMessageUniqueKey prioritizes confirmed server messageId', () {
      final msg = ChatMessageModel(
        messageId: 'MSG-SERVER-777',
        clientMessageId: 'msg_client_888',
        sessionId: 'SES-1',
        senderId: 'U1',
        receiverId: 'P1',
        text: 'Test message',
      );

      expect(getMessageUniqueKey(msg), 'MSG-SERVER-777');
    });

    test('getMessageUniqueKey falls back to clientMessageId for temporary optimistic messages', () {
      final msg = ChatMessageModel(
        messageId: 'msg_client_888',
        clientMessageId: 'msg_client_888',
        sessionId: 'SES-1',
        senderId: 'U1',
        receiverId: 'P1',
        text: 'Test message',
      );

      expect(getMessageUniqueKey(msg), 'msg_client_888');
    });

    test('Chronological sorting orders messages strictly by serverTimestamp ascending', () {
      final m1 = ChatMessageModel(
        messageId: 'MSG-1',
        sessionId: 'SES-1',
        senderId: 'U1',
        receiverId: 'P1',
        text: 'First',
        serverTimestamp: DateTime.utc(2026, 8, 31, 10, 0, 0),
      );

      final m2 = ChatMessageModel(
        messageId: 'MSG-2',
        sessionId: 'SES-1',
        senderId: 'P1',
        receiverId: 'U1',
        text: 'Second',
        serverTimestamp: DateTime.utc(2026, 8, 31, 10, 5, 0),
      );

      final m3 = ChatMessageModel(
        messageId: 'MSG-3',
        sessionId: 'SES-1',
        senderId: 'U1',
        receiverId: 'P1',
        text: 'Third',
        serverTimestamp: DateTime.utc(2026, 8, 31, 10, 10, 0),
      );

      final list = [m3, m1, m2];
      list.sort((a, b) => a.serverTimestamp.compareTo(b.serverTimestamp));

      expect(list[0].messageId, 'MSG-1');
      expect(list[1].messageId, 'MSG-2');
      expect(list[2].messageId, 'MSG-3');
    });
  });
}
