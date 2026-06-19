class ApiConstants {
  static const String baseUrl = 'http://192.168.1.11/backend';
  static const String login = '/api/auth/login';
  static const String register = '/api/auth/register';
  static const String logout = '/api/auth/logout';
  static const String checkToken = '/api/auth/check_token';
  static const String forgotPassword = '/api/auth/forgot_password';
  static const String resetPassword = '/api/auth/reset_password';
  static const String profile = '/api/users/profile';
  static const String searchUsers = '/api/users/search';
  static const String eventsList = '/api/events/list';
  static const String eventCreate = '/api/events/create';
  static const String eventUpdate = '/api/events/update';
  static const String eventDelete = '/api/events/delete';
  static const String eventDetail = '/api/events/detail';
  static const String eventRegister = '/api/events/register';
  static const String eventClose = '/api/events/close';
  static const String friendRequest = '/api/friends/send_request';
  static const String friendHandle = '/api/friends/handle_request';
  static const String friendList = '/api/friends/list';
  static const String friendRequests = '/api/friends/requests';
  static const String chatSend = '/api/chat/send';
  static const String chatList = '/api/chat/list';
  static const String chatMessages = '/api/chat/messages';
  static const String placesCreate = '/api/places/create';
  static const String placesList = '/api/places/list';
  static const String partnerCreate = '/api/partners/create';
  static const String partnerList = '/api/partners/list';
  static const String nearbyUsers = '/api/users/nearby';
  static const String updateLocation = '/api/users/update_location';
  static const String uploads = '/uploads/';
}

class GeminiConfig {
  static const String apiKey = 'YOUR_GEMINI_API_KEY';
  static const String model = 'gemini-1.5-flash';
  static const String systemPrompt = '''
Kamu adalah asisten AI bernama SportBot, ahli dalam dunia olahraga. 
Tugasmu membantu pengguna menjawab pertanyaan seputar:
- Tips latihan dan teknik olahraga (futsal, badminton, jogging, dll.)
- Jadwal dan event olahraga
- Nutrisi dan kesehatan untuk atlet
- Panduan memulai olahraga tertentu
- Istilah-istilah dalam olahraga
- Rekomendasi tempat olahraga

Gunakan bahasa Indonesia yang ramah dan informatif. 
Jawab dengan singkat, jelas, dan bermanfaat (maksimal 3-4 paragraf).
Jika ditanya di luar topik olahraga, arahkan kembali ke topik olahraga dengan sopan.
''';
}

class AppConstants {
  static const String appName = 'SportMate';
  static const String appVersion = '1.0.0';
  static const String defaultPhoto = 'default.jpg';
  static const int connectionTimeout = 30000;
  static const int receiveTimeout = 30000;
}
