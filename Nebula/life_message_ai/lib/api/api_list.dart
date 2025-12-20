class ApiList {
  static const String baseUrl = 'http://192.168.1.101:8000';

  // Authentication Endpoints
  static const String login = '$baseUrl/api/auth/login/';
  static const String register = '$baseUrl/api/auth/register/';

  static const String secretMessage = '$baseUrl/api/secret/';

  //Generate Endpoints
  static const String generateMessage = '$baseUrl/api/generate/';
  static const String generateMeme = '$baseUrl/api/generate/meme/';
  static const String refineMessage = '$baseUrl/api/generate/refine/';

  static String secretMessageById(int id) {
    return '$baseUrl/api/secret/$id/';
  }

  
}
