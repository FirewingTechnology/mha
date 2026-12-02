import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:dio/dio.dart';
import 'dart:typed_data';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';
import '../../data/repositories/ai_chat_repository_impl.dart';
import '../../../../services/auth_service.dart';
import '../../../../models/user_model.dart';

class AIChatState {
  final List<ChatMessage> messages;
  final bool isLoading;
  final String? error;

  AIChatState({
    this.messages = const [],
    this.isLoading = false,
    this.error,
  });

  AIChatState copyWith({
    List<ChatMessage>? messages,
    bool? isLoading,
    String? error,
  }) {
    return AIChatState(
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

final aiChatControllerProvider = StateNotifierProvider<AIChatController, AIChatState>((ref) {
  final repository = ref.watch(aiChatRepositoryProvider);
  return AIChatController(repository);
});

class AIChatController extends StateNotifier<AIChatState> {
  final AIChatRepositoryImpl _repository;
  final AudioPlayer _audioPlayer = AudioPlayer();
  final Dio _dio = Dio();
  final AuthService _authService = AuthService();
  User? _currentUser;
  
  // ElevenLabs API Key and Voice ID
  final String _elevenLabsApiKey = const String.fromEnvironment('ELEVENLABS_API_KEY', defaultValue: '');
  // Custom voice "aditi"
  final String _voiceId = const String.fromEnvironment('ELEVENLABS_VOICE_ID', defaultValue: 'iAnVYvfmPCQFiUJbHpdY'); 
  
  static const String _historyKey = 'ai_chat_history';

  AIChatController(this._repository) : super(AIChatState()) {
    _initUser();
    _loadHistory();
  }
  
  Future<void> _initUser() async {
    _currentUser = await _authService.getCurrentUser();
  }
  
  Future<void> _loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final String? historyJson = prefs.getString(_historyKey);
    
    if (historyJson != null && historyJson.isNotEmpty) {
      try {
        final List<dynamic> decoded = jsonDecode(historyJson);
        final messages = decoded.map((e) => ChatMessage.fromJson(e)).toList();
        if (messages.isNotEmpty) {
          state = state.copyWith(messages: messages);
          return;
        }
      } catch (e) {
        debugPrint("Error loading chat history: $e");
      }
    }
    
    _addMessage(ChatMessage(
      role: 'assistant', 
      content: 'Hello! I\'m Nivara AI, your personal mental health companion. 🌸\n\nHow are you feeling right now? Whatever you\'re going through—stress, anxiety, sadness, or burnout—you don\'t have to carry it alone.\n\nTell me what\'s on your mind or select a topic below so we can help you feel better and get immediate mental relief.'
    ));
  }
  
  Future<void> _saveHistory(List<ChatMessage> messages) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String encoded = jsonEncode(messages.map((m) => m.toJson()).toList());
      await prefs.setString(_historyKey, encoded);
    } catch (e) {
      debugPrint("Error saving chat history: $e");
    }
  }

  Future<void> clearHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_historyKey);
      state = state.copyWith(messages: []);
      
      _addMessage(ChatMessage(
        role: 'assistant', 
        content: 'Hello! I\'m Nivara AI, your personal mental health companion. 🌸\n\nHow are you feeling right now? Whatever you\'re going through—stress, anxiety, sadness, or burnout—you don\'t have to carry it alone.\n\nTell me what\'s on your mind or select a topic below so we can help you feel better and get immediate mental relief.'
      ));
    } catch (e) {
      debugPrint("Error clearing chat history: $e");
    }
  }

  Future<void> _speak(String text) async {
    if (_elevenLabsApiKey.isEmpty) {
      return;
    }

    try {
      final response = await _dio.post(
        'https://api.elevenlabs.io/v1/text-to-speech/$_voiceId',
        options: Options(
          headers: {
            'xi-api-key': _elevenLabsApiKey,
            'Content-Type': 'application/json',
            'Accept': 'audio/mpeg',
          },
          responseType: ResponseType.bytes,
        ),
        data: {
          'text': text,
          'model_id': 'eleven_multilingual_v2',
          'voice_settings': {
            'stability': 0.5,
            'similarity_boost': 0.75,
          }
        },
      );

      if (response.statusCode == 200) {
        final bytes = Uint8List.fromList(response.data as List<int>);
        await _audioPlayer.play(BytesSource(bytes));
      } else {
        debugPrint('ElevenLabs API error: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error during ElevenLabs TTS: $e');
    }
  }

  void _addMessage(ChatMessage message) {
    final updatedMessages = [...state.messages, message];
    state = state.copyWith(messages: updatedMessages);
    _saveHistory(updatedMessages);
  }

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    final userMsg = ChatMessage(role: 'user', content: text.trim());
    _addMessage(userMsg);
    
    state = state.copyWith(isLoading: true, error: null);

    try {
      final responseContent = await _repository.sendMessage(state.messages, currentUser: _currentUser);
      
      await _speak(responseContent);
      
      final aiMsg = ChatMessage(role: 'assistant', content: responseContent);
      _addMessage(aiMsg);
      
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false, 
        error: e.toString(),
      );
    }
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }
}
