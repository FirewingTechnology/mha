import 'package:flutter_riverpod/flutter_riverpod.dart';

class SocketService {
  // socket.io-client instance would go here

  void connect(String token) {
    // connect to wss://api.nivara.com/ws with token
  }

  void joinWaitingRoom(String expertId) {
    // socket.emit('join_queue', expertId)
  }

  void startLiveSession(String sessionId) {
    // socket.emit('start_session', sessionId)
  }

  void sendMessage(String text, String sessionId) {
    // socket.emit('send_message', {'text': text, 'session': sessionId})
  }

  void disconnect() {
    // socket.disconnect()
  }
}

final socketServiceProvider = Provider<SocketService>((ref) {
  return SocketService();
});
