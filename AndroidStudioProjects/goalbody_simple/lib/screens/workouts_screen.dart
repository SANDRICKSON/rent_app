import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../providers/app_providers.dart';
import '../widgets/custom_card.dart';

class WorkoutsScreen extends ConsumerStatefulWidget {
  const WorkoutsScreen({super.key});

  @override
  ConsumerState<WorkoutsScreen> createState() => _WorkoutsScreenState();
}

class _WorkoutsScreenState extends ConsumerState<WorkoutsScreen> {
  Future<void> _startWorkout(String planName, String duration) async {
    final appDataBox = Hive.box('app_data');
    final user = ref.read(authProvider);

    final currentWorkout = appDataBox.get('currentWorkout_${user?.id}');
    if (currentWorkout != null) {
      _showAlert('თქვენ უკვე გაქვთ აქტიური workout! ჯერ გააუქმეთ ის.');
      return;
    }

    final lastWorkoutDateString = appDataBox.get('lastWorkoutDate_${user?.id}');
    final currentStreak = appDataBox.get('streak_${user?.id}', defaultValue: 0);

    final now = DateTime.now();
    int newStreak = 1;

    if (lastWorkoutDateString != null) {
      final lastWorkoutDate = DateTime.parse(lastWorkoutDateString);
      
      final lastDate = DateTime(lastWorkoutDate.year, lastWorkoutDate.month, lastWorkoutDate.day);
      final today = DateTime(now.year, now.month, now.day);
      
      final difference = today.difference(lastDate).inDays;
      
      if (difference == 1) {
        newStreak = currentStreak + 1;
      } else if (difference == 0) {
        newStreak = currentStreak;
      } else {
        newStreak = 0;
      }
    }

    await appDataBox.put('streak_${user?.id}', newStreak);
    await appDataBox.put('lastWorkoutDate_${user?.id}', now.toIso8601String());
    await appDataBox.put('currentWorkout_${user?.id}', planName);
    await appDataBox.put('currentWorkoutDuration_${user?.id}', duration);

    ref.invalidate(streakProvider);
    ref.invalidate(currentWorkoutProvider);

    _showAlertWithAnimation('Workout "$planName" დაიწყო! 🔥');
  }

  Future<void> _cancelWorkout() async {
    final user = ref.read(authProvider);
    final appDataBox = Hive.box('app_data');

    await appDataBox.delete('currentWorkout_${user?.id}');
    await appDataBox.delete('currentWorkoutDuration_${user?.id}');

    ref.invalidate(streakProvider);
    ref.invalidate(currentWorkoutProvider);

    _showAlertWithAnimation('Workout გაუქმდა!');
  }

  void _showAlert(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Workout'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('დახურვა'),
          ),
        ],
      ),
    );
  }

  void _showAlertWithAnimation(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Workout'),
        content: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          transitionBuilder: (child, animation) {
            return ScaleTransition(
              scale: animation,
              child: child,
            );
          },
          child: Text(
            message,
            key: ValueKey(message),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('დახურვა'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentWorkout = ref.watch(currentWorkoutProvider);
    final plans = ref.watch(workoutPlansProvider);
    final streak = ref.watch(streakProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Workout გეგმები'),
        centerTitle: true,
        actions: [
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
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (child, animation) {
                return FadeTransition(
                  opacity: animation,
                  child: SizeTransition(
                    sizeFactor: animation,
                    axisAlignment: -1.0,
                    child: child,
                  ),
                );
              },
              child: currentWorkout != null && streak > 0
                  ? Column(
                      key: ValueKey('streak_$streak'),
                      children: [
                        CustomCard(
                          padding: const EdgeInsets.all(16),
                          color: Colors.orange.shade50,
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.orange.shade100,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(
                                  Icons.local_fire_department,
                                  color: Colors.orange.shade800,
                                  size: 28,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'მიმდინარე სტრიქი',
                                      style: TextStyle(
                                        color: Colors.grey.shade500,
                                        fontSize: 12,
                                      ),
                                    ),
                                    AnimatedSwitcher(
                                      duration: const Duration(milliseconds: 500),
                                      child: Text(
                                        '$streak დღე',
                                        key: ValueKey(streak),
                                        style: const TextStyle(
                                          fontSize: 24,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              TextButton(
                                onPressed: () {},
                                child: const Text('დეტალები'),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                    )
                  : const SizedBox.shrink(key: ValueKey('empty_streak')),
            ),
            Text(
              'ხელმისაწვდომი გეგმები',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: AnimatedList(
                key: ValueKey(plans.length),
                initialItemCount: plans.length,
                itemBuilder: (context, index, animation) {
                  final plan = plans[index];
                  final isActive = currentWorkout == plan['name'];
                  
                  return SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.5),
                      end: Offset.zero,
                    ).animate(CurvedAnimation(
                      parent: animation,
                      curve: Curves.easeOut,
                    )),
                    child: FadeTransition(
                      opacity: animation,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: _buildPlanCard(plan, isActive),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlanCard(Map<String, String> plan, bool isActive) {
    final zoneColors = {
      'Abs': Colors.blue,
      'Full Body': Colors.green,
      'Arms': Colors.orange,
      'Legs': Colors.purple,
      'Cardio': Colors.red,
    };

    final color = zoneColors[plan['zone']] ?? Colors.blue;

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      transitionBuilder: (child, animation) {
        return ScaleTransition(
          scale: animation,
          child: child,
        );
      },
      child: CustomCard(
        key: ValueKey('${plan['name']}_$isActive'),
        padding: const EdgeInsets.all(16),
        color: isActive ? color.withOpacity(0.15) : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    plan['name']!,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: color.withOpacity(0.3)),
                  ),
                  child: Text(
                    plan['zone']!,
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.schedule, size: 16, color: Colors.grey.shade600),
                const SizedBox(width: 4),
                Text(
                  plan['duration']!,
                  style: TextStyle(color: Colors.grey.shade600),
                ),
                const Spacer(),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: isActive
                      ? Container(
                          key: ValueKey('active_${plan['name']}'),
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.green.shade100,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.check_circle, size: 14, color: Colors.green.shade700),
                              const SizedBox(width: 4),
                              Text(
                                'აქტიური',
                                style: TextStyle(
                                  color: Colors.green.shade700,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        )
                      : Row(
                          key: ValueKey('inactive_${plan['name']}'),
                          children: [
                            Icon(Icons.fitness_center, size: 16, color: Colors.grey.shade600),
                            const SizedBox(width: 4),
                            Text('დეტალები', style: TextStyle(color: Colors.grey.shade600)),
                          ],
                        ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: isActive
                  ? ElevatedButton(
                      key: ValueKey('cancel_${plan['name']}'),
                      onPressed: _cancelWorkout,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.close, size: 20),
                          SizedBox(width: 8),
                          Text('გაუქმება'),
                        ],
                      ),
                    )
                  : ElevatedButton(
                      key: ValueKey('start_${plan['name']}'),
                      onPressed: () => _startWorkout(plan['name']!, plan['duration']!),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: color,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.play_arrow, size: 20),
                          SizedBox(width: 8),
                          Text('დაწყება'),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}