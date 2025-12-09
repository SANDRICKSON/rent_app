import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/user.dart';
import '../models/photo.dart';
import '../models/weight.dart';
import '../services/shared_prefs_service.dart';

final sharedPrefsServiceProvider = Provider<SharedPrefsService>((ref) {
  return SharedPrefsService();
});

final authProvider = StateProvider<User?>((ref) {
  return null; 

});

final authStatusProvider = FutureProvider<bool>((ref) async {
  final sharedPrefs = ref.watch(sharedPrefsServiceProvider);
  final isLoggedIn = await sharedPrefs.isLoggedIn();
  print('Auth Status: $isLoggedIn');

  if (isLoggedIn) {
    try {
      final basicInfo = await sharedPrefs.getUserBasicInfo();
      if (basicInfo != null) {
        final userId = basicInfo['id'];

        final usersBox = Hive.box<User>('users');
        User? existingUser;

        try {
          existingUser = usersBox.values.firstWhere(
            (user) => user.id == userId,
            orElse: () => User(
              id: userId,
              email: basicInfo['email'] ?? '',
              name: basicInfo['name'] ?? '',
              password: '',
            ),
          );
        } catch (e) {
          print('User not found in Hive, creating temp user: $e');
          existingUser = User(
            id: userId,
            email: basicInfo['email'] ?? '',
            name: basicInfo['name'] ?? '',
            password: '',
          );
        }

        ref.read(authProvider.notifier).state = existingUser;
        print('Restored user: ${existingUser.name} (${existingUser.id})');
      }
    } catch (e) {
      print('Error restoring user on startup: $e');
    }
  }

  return isLoggedIn;
});

final userProfileProvider = FutureProvider<Map<String, dynamic>?>((ref) async {
  final sharedPrefs = ref.watch(sharedPrefsServiceProvider);
  final userInfo = await sharedPrefs.getCompleteUserInfo();

  print('User Profile Provider - Data loaded: ${userInfo != null}');
  if (userInfo != null) {
    print('User name: ${userInfo['name']}');
    print('Current weight: ${userInfo['currentWeight']}');
    print('Target weight: ${userInfo['targetWeight']}');
  }

  return userInfo;
});

final photosProvider = StateProvider<List<Photo>>((ref) {
  final user = ref.watch(authProvider);

  String? userId = user?.id;

  if (userId == null) {

    try {
      print('Warning: No user in authProvider for photos');
      return [];
    } catch (e) {
      print('Error getting userId for photos: $e');
      return [];
    }
  }

  try {
    final photosBox = Hive.box<Photo>('photos');
    final userPhotos = photosBox.values
        .where((photo) => photo.userId == userId)
        .toList();

    userPhotos.sort((a, b) => b.date.compareTo(a.date));
    print('Loaded ${userPhotos.length} photos for user $userId');
    return userPhotos;
  } catch (e) {
    print('Error loading photos: $e');
    return [];
  }
});

final weightsProvider = StateProvider<List<Weight>>((ref) {
  final user = ref.watch(authProvider);

  String? userId = user?.id;

  if (userId == null) {
    print('Warning: No user in authProvider for weights');
    return [];
  }

  try {
    final weightsBox = Hive.box<Weight>('weights');
    final userWeights = weightsBox.values
        .where((weight) => weight.userId == userId)
        .toList();

    userWeights.sort((a, b) => b.date.compareTo(a.date));
    print('Loaded ${userWeights.length} weights for user $userId');
    return userWeights;
  } catch (e) {
    print('Error loading weights: $e');
    return [];
  }
});

final streakProvider = StateProvider<int>((ref) {
  try {
    final appDataBox = Hive.box('app_data');
    final streak = appDataBox.get('streak', defaultValue: 0);
    return streak;
  } catch (e) {
    print('Error loading streak: $e');
    return 0;
  }
});

final currentWorkoutProvider = StateProvider<String?>((ref) {
  try {
    final user = ref.watch(authProvider);
    if (user == null) return null;

    final appDataBox = Hive.box('app_data');
    final currentWorkout = appDataBox.get('currentWorkout_${user.id}');
    return currentWorkout;
  } catch (e) {
    print('Error loading current workout: $e');
    return null;
  }
});

final currentWeightProvider = FutureProvider<double?>((ref) async {
  final sharedPrefs = ref.watch(sharedPrefsServiceProvider);
  final weight = await sharedPrefs.getCurrentWeight();
  print('Current Weight Provider: $weight');
  return weight;
});

final targetWeightProvider = FutureProvider<double?>((ref) async {
  final sharedPrefs = ref.watch(sharedPrefsServiceProvider);
  final weight = await sharedPrefs.getTargetWeight();
  print('Target Weight Provider: $weight');
  return weight;
});

final userIdProvider = FutureProvider<String?>((ref) async {
  final sharedPrefs = ref.watch(sharedPrefsServiceProvider);
  final basicInfo = await sharedPrefs.getUserBasicInfo();
  return basicInfo?['id'];
});

final themeModeProvider = StateProvider<ThemeMode>((ref) {
  return ThemeMode.system;
});

final workoutPlansProvider = Provider<List<Map<String, String>>>((ref) {
  return [
    {'name': 'Abs Workout', 'zone': 'Abs', 'duration': '4 კვირა'},
    {'name': 'Full Body', 'zone': 'Full Body', 'duration': '6 კვირა'},
    {'name': 'Arms', 'zone': 'Arms', 'duration': '4 კვირა'},
    {'name': 'Legs', 'zone': 'Legs', 'duration': '5 კვირა'},
    {'name': 'Cardio', 'zone': 'Cardio', 'duration': '3 კვირა'},
  ];
});

final lastSevenWeightsProvider = Provider<List<Weight>>((ref) {
  final weights = ref.watch(weightsProvider);
  return weights.take(7).toList();
});

final hasProfileDataProvider = FutureProvider<bool>((ref) async {
  final userInfo = await ref.watch(userProfileProvider.future);
  if (userInfo == null) return false;

  final hasWeightData = userInfo['currentWeight'] != null && 
                        userInfo['targetWeight'] != null;
  final hasPersonalData = userInfo['gender'] != null && 
                         userInfo['age'] != null;

  return hasWeightData && hasPersonalData;
});

final weightProgressProvider = Provider<double>((ref) {
  final weights = ref.watch(weightsProvider);
  final userInfo = ref.watch(userProfileProvider).value;

  if (weights.isEmpty || userInfo == null) return 0.0;

  final currentWeight = (userInfo['currentWeight'] as num?)?.toDouble() ?? 0.0;
  final targetWeight = (userInfo['targetWeight'] as num?)?.toDouble() ?? 0.0;

  if (currentWeight <= 0 || targetWeight <= 0) return 0.0;

  if (currentWeight > targetWeight) {
    final totalToLose = currentWeight - targetWeight;
    final lastWeight = weights.first.weight;
    final lostSoFar = currentWeight - lastWeight;

    if (lostSoFar <= 0) return 0.0;
    return (lostSoFar / totalToLose * 100).clamp(0, 100);
  }

  return 0.0;
});

final currentWorkoutInfoProvider = Provider<Map<String, String>?>((ref) {
  final currentWorkoutName = ref.watch(currentWorkoutProvider);
  final plans = ref.watch(workoutPlansProvider);

  if (currentWorkoutName == null) return null;

  try {
    final workout = plans.firstWhere(
      (plan) => plan['name'] == currentWorkoutName,
      orElse: () => {},
    );

    if (workout.isEmpty) return null;

    return {
      'name': workout['name'] ?? '',
      'duration': workout['duration'] ?? '',
    };
  } catch (e) {
    print('Error getting current workout info: $e');
    return null;
  }
});

final recentActivityProvider = Provider<List<Map<String, dynamic>>>((ref) {
  final weights = ref.watch(weightsProvider);
  final photos = ref.watch(photosProvider);

  final List<Map<String, dynamic>> activities = [];

  if (weights.isNotEmpty) {
    final weight = weights.first;
    activities.add({
      'type': 'weight',
      'title': 'წონა დაფიქსირდა',
      'subtitle': '${weight.weight} კგ',
      'date': weight.date,
      'icon': Icons.monitor_weight,
    });
  }

  if (photos.isNotEmpty) {
    final photo = photos.first;
    activities.add({
      'type': 'photo',
      'title': 'ახალი ფოტო',
      'subtitle': 'პროგრესის ფოტო',
      'date': photo.date,
      'icon': Icons.add_a_photo,
    });
  }

  activities.sort((a, b) => (b['date'] as DateTime).compareTo(a['date'] as DateTime));

  return activities.take(3).toList();
});