import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:goalbody_simple/providers/app_providers.dart';
import 'package:goalbody_simple/screens/photos/photos_list_screen.dart';
import 'package:goalbody_simple/screens/steak_screen.dart';
import 'package:goalbody_simple/screens/weight/weight_list_screen.dart';
import 'package:goalbody_simple/screens/workouts_screen.dart';
import 'package:goalbody_simple/widgets/custom_card.dart';

enum DashboardSection { dashboard, photos, weight, workouts }

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  DashboardSection _currentSection = DashboardSection.dashboard;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _currentSection == DashboardSection.dashboard
          ? _buildAppBar()
          : null,
      body: _buildCurrentSection(),
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      title: Consumer(
        builder: (context, ref, child) {
          final userProfileAsync = ref.watch(userProfileProvider);
          return userProfileAsync.when(
            data: (userInfo) {
              if (userInfo == null) {
                return const Text('გამარჯობა! 👋');
              }
              final name = userInfo['name'] ?? 'მომხმარებელი';
              return Text('გამარჯობა, $name! 👋');
            },
            loading: () => const Text('გამარჯობა! 👋'),
            error: (error, stack) => const Text('გამარჯობა! 👋'),
          );
        },
      ),
      actions: _currentSection == DashboardSection.dashboard
          ? [

              IconButton(
                icon: Icon(
                  ref.watch(themeModeProvider) == ThemeMode.dark
                      ? Icons.dark_mode
                      : Icons.light_mode,
                ),
                onPressed: () async {
                  final current = ref.read(themeModeProvider);
                  final notifier = ref.read(themeModeProvider.notifier);

                  final newMode = current == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
                  notifier.state = newMode;

                  final sharedPrefs = ref.read(sharedPrefsServiceProvider);
                  await sharedPrefs.saveThemeMode(newMode == ThemeMode.dark ? 'dark' : 'light');
                },
              ),

              IconButton(
                icon: const Icon(Icons.logout),
                onPressed: () async {

                  final sharedPrefs = ref.read(sharedPrefsServiceProvider);
                  await sharedPrefs.logout();

                  final authNotifier = ref.read(authProvider.notifier);
                  authNotifier.state = null;

                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    '/login',
                    (route) => false,
                  );
                },
              ),
            ]
          : null,
    );
  }

  Widget _buildCurrentSection() {
    switch (_currentSection) {
      case DashboardSection.photos:
        return const PhotosListScreen();
      case DashboardSection.workouts:
        return const WorkoutsScreen();
      case DashboardSection.weight:
        return const WeightListScreen();
      case DashboardSection.dashboard:
        return _buildDashboardContent();
    }
  }

  Widget _buildDashboardContent() {
    final userProfileAsync = ref.watch(userProfileProvider);
    final streak = ref.watch(streakProvider);
    final weights = ref.watch(weightsProvider);
    final photos = ref.watch(photosProvider);

    return userProfileAsync.when(
      data: (userInfo) {
        if (userInfo == null) {
          return _buildLoadingState();
        }

        final currentWeight = weights.isNotEmpty 
            ? weights.first.weight 
            : (userInfo['currentWeight'] as num?)?.toDouble() ?? 0.0;

        final targetWeight = 
            (userInfo['targetWeight'] as num?)?.toDouble() ?? currentWeight;

        final progress = currentWeight > targetWeight && currentWeight > 0
            ? ((currentWeight - targetWeight) / currentWeight) * 100
            : 0;

        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [

                CustomCard(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'წონის პროგრესი',
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.bold, color: Colors.black),
                          ),
                          Icon(
                            currentWeight <= targetWeight 
                                ? Icons.trending_down 
                                : Icons.trending_up,
                            color: currentWeight <= targetWeight 
                                ? Colors.green 
                                : Colors.red,
                            size: 24,
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      LinearProgressIndicator(
                        value: progress / 100,
                        backgroundColor: Colors.grey.shade200,
                        color: currentWeight <= targetWeight 
                            ? Colors.green 
                            : Colors.blue.shade800,
                        minHeight: 12,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'მიმდინარე',
                                style: TextStyle(
                                  color: Colors.grey.shade500,
                                  fontSize: 14,
                                ),
                              ),
                              Consumer(
                                builder: (context, ref, child) {
                                  final latestWeights = ref.watch(weightsProvider);
                                  final latestWeight = latestWeights.isNotEmpty 
                                      ? latestWeights.first.weight 
                                      : currentWeight;

                                  return Text(
                                    '${latestWeight.toStringAsFixed(1)} კგ',
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.grey,
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                'სამიზნე',
                                style: TextStyle(
                                  color: Colors.grey.shade500,
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                '${targetWeight.toStringAsFixed(1)} კგ',
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                if (ref.watch(currentWorkoutInfoProvider) != null)
                  CustomCard(
                    padding: const EdgeInsets.all(20),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const StreakScreen(),
                        ),
                      );
                    },
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '🔥 სტრიქი',
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(fontWeight: FontWeight.bold, color: Colors.black),
                            ),
                            const Icon(Icons.chevron_right, size: 24),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.orange.shade50,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                Icons.local_fire_department,
                                color: Colors.orange.shade800,
                                size: 32,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    ref.watch(currentWorkoutInfoProvider)?['name'] ?? 'Workout სტრიქი',
                                    style: TextStyle(
                                      color: Colors.grey.shade500,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '$streak დღე • ${ref.watch(currentWorkoutInfoProvider)?['duration'] ?? ''}',
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                if (ref.watch(currentWorkoutInfoProvider) != null)
                  const SizedBox(height: 20),

                Text(
                  'სწრაფი ქმედებები',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),

                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  children: [
                    _buildActionCard(
                      context,
                      Icons.add_a_photo,
                      'ფოტოს დამატება',
                      Colors.blue,
                      () {
                        setState(() {
                          _currentSection = DashboardSection.photos;
                        });
                      },
                      count: photos.length,
                    ),
                    _buildActionCard(
                      context,
                      Icons.monitor_weight,
                      'წონის ჩაწერა',
                      Colors.green,
                      () {
                        setState(() {
                          _currentSection = DashboardSection.weight;
                        });
                      },
                      count: weights.length,
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                CustomCard(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'ბოლო აქტივობები',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (weights.isNotEmpty)
                        _buildActivityItem(
                          Icons.monitor_weight,
                          'წონა დაფიქსირდა',
                          '${weights.first.weight} კგ',
                          weights.first.date,
                        ),
                      if (photos.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        _buildActivityItem(
                          Icons.add_a_photo,
                          'ახალი ფოტო',
                          'პროგრესის ფოტო',
                          photos.first.date,
                        ),
                      ],
                      if (weights.isEmpty && photos.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 20),
                          child: Text(
                            'ჯერ არ არის აქტივობები',
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontStyle: FontStyle.italic,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
      loading: () => _buildLoadingState(),
      error: (error, stack) => _buildErrorState(error.toString()),
    );
  }

  Widget _buildActionCard(
    BuildContext context,
    IconData icon,
    String title,
    Color color,
    VoidCallback onTap, {
    int? count,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: CustomCard(
        color: color.withOpacity(0.1),
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(fontWeight: FontWeight.w600, color: color),
              textAlign: TextAlign.center,
            ),
            if (count != null) ...[
              const SizedBox(height: 4),
              Text(
                '$count ჩანაწერი',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildActivityItem(
    IconData icon,
    String title,
    String subtitle,
    DateTime date,
  ) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.blue.shade900.withOpacity(0.3)
                : Colors.blue.shade50,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            size: 20,
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.blue.shade300
                : Colors.blue.shade800,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              _formatDate(date),
              style: const TextStyle(
                fontSize: 11,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              _formatDuration(DateTime.now().difference(date)),
              style: const TextStyle(
                fontSize: 10,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _formatDuration(Duration duration) {
    if (duration.inMinutes < 60) {
      return 'წ ${duration.inMinutes} წუთი';
    } else if (duration.inHours < 24) {
      return 'წ ${duration.inHours} საათი';
    } else if (duration.inDays < 7) {
      return 'წ ${duration.inDays} დღე';
    } else {
      final weeks = (duration.inDays / 7).floor();
      return 'წ $weeks კვირა';
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return 'დღეს';
    } else if (difference.inDays == 1) {
      return 'გუშინ';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} დღის წინ';
    } else {
      return '${date.day}/${date.month}';
    }
  }

  Widget _buildLoadingState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 20),
          Text('მონაცემების ჩატვირთვა...'),
        ],
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error, color: Colors.red.shade600, size: 64),
            const SizedBox(height: 20),
            Text(
              'შეცდომა მონაცემების ჩატვირთვისას',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.red.shade600,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              error,
              style: const TextStyle(color: Colors.grey),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                ref.invalidate(userProfileProvider);
              },
              child: const Text('ხელახლა ცდა'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNavigationBar() {
    return BottomNavigationBar(
      currentIndex: _currentSection.index,
      onTap: (index) {
        setState(() {
          _currentSection = DashboardSection.values[index];
        });
      },
      type: BottomNavigationBarType.fixed,
      selectedItemColor: Colors.blue.shade800,
      unselectedItemColor: Colors.grey,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.dashboard),
          label: 'დეშბორდი',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.photo_library),
          label: 'ფოტოები',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.balance),
          label: 'წონა',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.fitness_center),
          label: 'Workouts',
        ),
      ],
    );
  }
}