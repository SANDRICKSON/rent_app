import 'package:shared_preferences/shared_preferences.dart';

class SharedPrefsService {
  static final SharedPrefsService _instance = SharedPrefsService._internal();
  factory SharedPrefsService() => _instance;
  SharedPrefsService._internal();

  static const String _currentUserIdKey = 'current_user_id';
  static const String _isLoggedInKey = 'is_logged_in';
  static const String _themeModeKey = 'theme_mode';

  String _userIdKey(String userId) => '${userId}_id';
  String _userEmailKey(String userId) => '${userId}_email';
  String _userNameKey(String userId) => '${userId}_name';
  String _userGenderKey(String userId) => '${userId}_gender';
  String _userAgeKey(String userId) => '${userId}_age';
  String _userCurrentWeightKey(String userId) => '${userId}_current_weight';
  String _userTargetWeightKey(String userId) => '${userId}_target_weight';
  String _isProfileCompleteKey(String userId) => '${userId}_profile_complete';

  Future<void> setCurrentUserId(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currentUserIdKey, userId);
    print('Set current user ID: $userId');
  }

  Future<String?> getCurrentUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_currentUserIdKey);
  }

  Future<void> saveUserBasicInfo({
    required String id,
    required String email,
    required String name,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userIdKey(id), id);
    await prefs.setString(_userEmailKey(id), email);
    await prefs.setString(_userNameKey(id), name);
    await prefs.setString(_currentUserIdKey, id);
    await prefs.setBool(_isLoggedInKey, true);

    print('Saved user basic info: id=$id, email=$email, name=$name');
  }

  Future<void> saveUserProfileInfo({
    required String gender,
    required int age,
    required double currentWeight,
    required double targetWeight,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final userId = await getCurrentUserId();

    if (userId == null) {
      throw Exception('No user logged in');
    }

    if (gender.isEmpty) throw Exception('Gender is required');
    if (age <= 0) throw Exception('Age must be positive');
    if (currentWeight <= 0) throw Exception('Current weight must be positive');
    if (targetWeight <= 0) throw Exception('Target weight must be positive');
    if (currentWeight <= targetWeight) {
      throw Exception('Current weight must be greater than target weight');
    }

    await prefs.setString(_userGenderKey(userId), gender);
    await prefs.setInt(_userAgeKey(userId), age);
    await prefs.setDouble(_userCurrentWeightKey(userId), currentWeight);
    await prefs.setDouble(_userTargetWeightKey(userId), targetWeight);
    await prefs.setBool(_isProfileCompleteKey(userId), true);

    final savedCurrentWeight = prefs.getDouble(_userCurrentWeightKey(userId));
    final savedTargetWeight = prefs.getDouble(_userTargetWeightKey(userId));

    print('Saved profile info:');
    print('  Gender: $gender');
    print('  Age: $age');
    print('  Current Weight: $currentWeight (saved as: $savedCurrentWeight)');
    print('  Target Weight: $targetWeight (saved as: $savedTargetWeight)');
    print('  Profile Complete: true');
  }

  Future<Map<String, dynamic>?> getUserBasicInfo() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = await getCurrentUserId();

    if (userId == null) {
      print('No current user ID found');
      return null;
    }

    final id = prefs.getString(_userIdKey(userId));
    final email = prefs.getString(_userEmailKey(userId));
    final name = prefs.getString(_userNameKey(userId));

    if (id == null || email == null || name == null) {
      print('Basic user info not found or incomplete');
      return null;
    }

    final info = {
      'id': id,
      'email': email,
      'name': name,
    };

    print('Retrieved basic user info: $info');
    return info;
  }

  Future<Map<String, dynamic>?> getUserProfileInfo() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = await getCurrentUserId();

    if (userId == null) {
      print('No current user ID found');
      return null;
    }

    final gender = prefs.getString(_userGenderKey(userId));
    final age = prefs.getInt(_userAgeKey(userId));
    final currentWeight = prefs.getDouble(_userCurrentWeightKey(userId));
    final targetWeight = prefs.getDouble(_userTargetWeightKey(userId));

    print('Reading profile info from SharedPreferences:');
    print('  Gender: $gender');
    print('  Age: $age');
    print('  Current Weight: $currentWeight');
    print('  Target Weight: $targetWeight');

    final hasAllFields = gender != null && 
                        age != null && 
                        currentWeight != null && 
                        targetWeight != null;

    if (!hasAllFields) {
      print('Some profile fields are missing');
      return null;
    }

    final info = {
      'gender': gender,
      'age': age,
      'currentWeight': currentWeight,
      'targetWeight': targetWeight,
    };

    print('Successfully retrieved profile info: $info');
    return info;
  }

  Future<Map<String, dynamic>?> getCompleteUserInfo() async {
    final basicInfo = await getUserBasicInfo();
    final profileInfo = await getUserProfileInfo();

    if (basicInfo == null) {
      print('No basic user info found');
      return null;
    }

    final completeInfo = {
      ...basicInfo,
      ...?profileInfo,
    };

    print('Complete user info: $completeInfo');
    return completeInfo;
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final isLoggedIn = prefs.getBool(_isLoggedInKey) ?? false;
    print('isLoggedIn check: $isLoggedIn');
    return isLoggedIn;
  }

  Future<bool> isProfileComplete() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = await getCurrentUserId();

    if (userId == null) {
      print('No current user ID found');
      return false;
    }

    final isCompleteFlag = prefs.getBool(_isProfileCompleteKey(userId)) ?? false;

    if (!isCompleteFlag) {
      print('Profile complete flag is false');
      return false;
    }

    final profileInfo = await getUserProfileInfo();
    final isComplete = profileInfo != null;

    print('Profile completeness check: $isComplete');
    return isComplete;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_currentUserIdKey);
    await prefs.setBool(_isLoggedInKey, false);

    print('User logged out (profile data preserved)');
  }

  Future<void> clearAllUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = await getCurrentUserId();

    if (userId == null) return;

    await prefs.remove(_userIdKey(userId));
    await prefs.remove(_userEmailKey(userId));
    await prefs.remove(_userNameKey(userId));
    await prefs.remove(_userGenderKey(userId));
    await prefs.remove(_userAgeKey(userId));
    await prefs.remove(_userCurrentWeightKey(userId));
    await prefs.remove(_userTargetWeightKey(userId));
    await prefs.remove(_isProfileCompleteKey(userId));
    await prefs.remove(_currentUserIdKey);
    await prefs.setBool(_isLoggedInKey, false);

    print('All user data cleared for user: $userId');
  }

  Future<double?> getCurrentWeight() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = await getCurrentUserId();

    if (userId == null) return null;

    final weight = prefs.getDouble(_userCurrentWeightKey(userId));
    print('getCurrentWeight: $weight');
    return weight;
  }

  Future<double?> getTargetWeight() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = await getCurrentUserId();

    if (userId == null) return null;

    final weight = prefs.getDouble(_userTargetWeightKey(userId));
    print('getTargetWeight: $weight');
    return weight;
  }

  Future<void> updateCurrentWeight(double weight) async {
    if (weight <= 0) {
      throw Exception('Weight must be positive');
    }

    final prefs = await SharedPreferences.getInstance();
    final userId = await getCurrentUserId();

    if (userId == null) {
      throw Exception('No user logged in');
    }

    await prefs.setDouble(_userCurrentWeightKey(userId), weight);

    print('Updated current weight to: $weight');
  }

  Future<void> updateTargetWeight(double weight) async {
    if (weight <= 0) {
      throw Exception('Target weight must be positive');
    }

    final prefs = await SharedPreferences.getInstance();
    final userId = await getCurrentUserId();

    if (userId == null) {
      throw Exception('No user logged in');
    }

    await prefs.setDouble(_userTargetWeightKey(userId), weight);

    print('Updated target weight to: $weight');
  }

  Future<void> setProfileComplete(bool complete) async {
    final prefs = await SharedPreferences.getInstance();
    final userId = await getCurrentUserId();

    if (userId == null) {
      throw Exception('No user logged in');
    }

    await prefs.setBool(_isProfileCompleteKey(userId), complete);

    print('Set profile complete to: $complete');
  }

  Future<DateTime?> getLastWorkoutDate() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = await getCurrentUserId();

    if (userId == null) return null;

    final dateString = prefs.getString('${userId}_last_workout_date');
    if (dateString == null) return null;

    try {
      return DateTime.parse(dateString);
    } catch (e) {
      print('Error parsing last workout date: $e');
      return null;
    }
  }

  Future<void> setLastWorkoutDate(DateTime date) async {
    final prefs = await SharedPreferences.getInstance();
    final userId = await getCurrentUserId();

    if (userId == null) throw Exception('No user logged in');

    await prefs.setString('${userId}_last_workout_date', date.toIso8601String());

    print('Set last workout date to: $date');
  }

  Future<Map<String, dynamic>> getAllStoredData() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys();

    final Map<String, dynamic> data = {};
    for (final key in keys) {
      final value = prefs.get(key);
      data[key] = value;
    }

    return data;
  }

  Future<void> saveThemeMode(String mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeModeKey, mode);
    print('Saved theme mode: $mode');
  }

  Future<String?> getThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    final mode = prefs.getString(_themeModeKey);
    print('Loaded theme mode: $mode');
    return mode;
  }

  Future<bool> validateProfileData() async {
    final profileInfo = await getUserProfileInfo();
    if (profileInfo == null) return false;

    try {
      final gender = profileInfo['gender'] as String;
      final age = profileInfo['age'] as int;
      final currentWeight = profileInfo['currentWeight'] as double;
      final targetWeight = profileInfo['targetWeight'] as double;

      return gender.isNotEmpty &&
             age > 0 &&
             currentWeight > 0 &&
             targetWeight > 0 &&
             currentWeight > targetWeight;
    } catch (e) {
      print('Error validating profile data: $e');
      return false;
    }
  }
}