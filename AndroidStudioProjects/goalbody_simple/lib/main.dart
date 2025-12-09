import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'models/user.dart';
import 'models/photo.dart';
import 'models/weight.dart';
import 'providers/app_providers.dart';
import 'screens/auth/login_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/profile_setup_screen.dart';
import 'theme/app_theme.dart';
import 'services/shared_prefs_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  
  await Hive.initFlutter();
  
  
  if (!Hive.isAdapterRegistered(0)) {
    Hive.registerAdapter(_UserAdapter());
  }
  if (!Hive.isAdapterRegistered(1)) {
    Hive.registerAdapter(_PhotoAdapter());
  }
  if (!Hive.isAdapterRegistered(2)) {
    Hive.registerAdapter(_WeightAdapter());
  }
  
  
  await Hive.openBox<User>('users');
  await Hive.openBox<Photo>('photos');
  await Hive.openBox<Weight>('weights');
  await Hive.openBox('app_data');
  
  runApp(const ProviderScope(child: GoalBodyApp()));
}


class _UserAdapter extends TypeAdapter<User> {
  @override
  final int typeId = 0;

  @override
  User read(BinaryReader reader) {
    final id = reader.readString();
    final email = reader.readString();
    final name = reader.readString();
    final password = reader.readString();
    final gender = reader.readString();
    final age = reader.readInt();
    final currentWeight = reader.readDouble();
    final targetWeight = reader.readDouble();
    final createdAt = DateTime.parse(reader.readString());

    return User(
      id: id,
      email: email,
      name: name,
      password: password,
      gender: gender.isEmpty ? null : gender,
      age: age == 0 ? null : age,
      currentWeight: currentWeight == 0 ? null : currentWeight,
      targetWeight: targetWeight == 0 ? null : targetWeight,
      createdAt: createdAt,
    );
  }

  @override
  void write(BinaryWriter writer, User obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.email);
    writer.writeString(obj.name);
    writer.writeString(obj.password);
    writer.writeString(obj.gender ?? '');
    writer.writeInt(obj.age ?? 0);
    writer.writeDouble(obj.currentWeight ?? 0);
    writer.writeDouble(obj.targetWeight ?? 0);
    writer.writeString(obj.createdAt.toIso8601String());
  }
}

class _PhotoAdapter extends TypeAdapter<Photo> {
  @override
  final int typeId = 1;

  @override
  Photo read(BinaryReader reader) {
    return Photo(
      id: reader.readString(),
      userId: reader.readString(),
      imagePath: reader.readString(),
      date: DateTime.parse(reader.readString()),
    );
  }

  @override
  void write(BinaryWriter writer, Photo obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.userId);
    writer.writeString(obj.imagePath);
    writer.writeString(obj.date.toIso8601String());
  }
}

class _WeightAdapter extends TypeAdapter<Weight> {
  @override
  final int typeId = 2;

  @override
  Weight read(BinaryReader reader) {
    return Weight(
      id: reader.readString(),
      userId: reader.readString(),
      weight: reader.readDouble(),
      date: DateTime.parse(reader.readString()),
    );
  }

  @override
  void write(BinaryWriter writer, Weight obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.userId);
    writer.writeDouble(obj.weight);
    writer.writeString(obj.date.toIso8601String());
  }
}

class GoalBodyApp extends ConsumerStatefulWidget {
  const GoalBodyApp({super.key});

  @override
  ConsumerState<GoalBodyApp> createState() => _GoalBodyAppState();
}

class _GoalBodyAppState extends ConsumerState<GoalBodyApp> {
  @override
  void initState() {
    super.initState();
    _loadSavedTheme();
  }

  Future<void> _loadSavedTheme() async {
    final sharedPrefs = SharedPrefsService();
    final savedTheme = await sharedPrefs.getThemeMode();

    ThemeMode mode = ThemeMode.system;
    if (savedTheme != null) {
      if (savedTheme == 'light') mode = ThemeMode.light;
      if (savedTheme == 'dark') mode = ThemeMode.dark;
      if (savedTheme == 'system') mode = ThemeMode.system;
    }

    ref.read(themeModeProvider.notifier).state = mode;
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp(
      title: 'GoalBody Visualiser',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      initialRoute: '/',
      routes: {
        '/': (context) => const AuthWrapper(),
        '/login': (context) => const LoginScreen(),
        '/dashboard': (context) => const DashboardScreen(),
        '/profile-setup': (context) => const ProfileSetupScreen(),
      },
    );
  }
}

class AuthWrapper extends ConsumerWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authStatusAsync = ref.watch(authStatusProvider);

    return authStatusAsync.when(
      data: (isLoggedIn) {
        if (!isLoggedIn) {
          return const LoginScreen();
        }

        return const DashboardScreen();
      },
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (error, stack) => const LoginScreen(),
    );
  }
}