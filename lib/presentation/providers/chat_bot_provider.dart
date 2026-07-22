// No material widgets used in this provider
import 'package:google_generative_ai/google_generative_ai.dart';

import 'package:social_haven/core/config/gemini_config.dart';
import 'package:social_haven/presentation/providers/base_provider.dart';

class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;

  ChatMessage({required this.text, required this.isUser, DateTime? timestamp})
    : timestamp = timestamp ?? DateTime.now();
}

class ChatBotProvider extends BaseProvider {
  final List<ChatMessage> _messages = [];
  late final GenerativeModel _model;

  ChatBotProvider() {
    _model = GenerativeModel(
      model: GeminiConfig.model,
      apiKey: GeminiConfig.apiKey,
      systemInstruction: Content.system(GeminiConfig.systemPrompt),
    );
    _addWelcomeMessage();
  }

  List<ChatMessage> get messages => List.unmodifiable(_messages);
  bool get isLoading => super.isLoading;

  void _addWelcomeMessage() {
    _messages.add(
      ChatMessage(
        text:
            'Halo! 👋 Aku SportBot, asisten AI siap membantu kamu seputar olahraga.\n\n'
            'Tanyakan apa saja tentang:\n'
            '🏃 Tips latihan & teknik olahraga\n'
            '🏸 Panduan futsal, badminton, jogging\n'
            '🥗 Nutrisi & kesehatan atlet\n'
            '📍 Rekomendasi tempat olahraga\n\n'
            'Ada yang bisa saya bantu?',
        isUser: false,
      ),
    );
  }

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    _messages.add(ChatMessage(text: text.trim(), isUser: true));
    setLoading(true);
    notifyListeners();

    try {
      final chat = _model.startChat();
      for (final msg in _messages.where(
        (m) => m != _messages.last || !m.isUser,
      )) {
        if (msg.isUser) {
          chat.sendMessage(Content.text(msg.text));
        }
      }

      final response = await chat.sendMessage(Content.text(text.trim()));
      final reply = response.text?.trim();

      if (reply != null && reply.isNotEmpty) {
        _messages.add(ChatMessage(text: reply, isUser: false));
      } else {
        _messages.add(
          ChatMessage(
            text:
                'Maaf, saya tidak bisa menjawab pertanyaan itu saat ini. Coba tanyakan hal lain seputar olahraga!',
            isUser: false,
          ),
        );
      }
    } catch (e) {
      _messages.add(
        ChatMessage(
          text:
              'Maaf, terjadi kesalahan saat menghubungi server AI. Pastikan API Key sudah benar dan koneksi internet stabil.',
          isUser: false,
        ),
      );
    } finally {
      setLoading(false);
      notifyListeners();
    }
  }

  void clearChat() {
    _messages.clear();
    _addWelcomeMessage();
    notifyListeners();
  }
}
