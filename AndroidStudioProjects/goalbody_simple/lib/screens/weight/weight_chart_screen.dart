import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../providers/app_providers.dart';
import 'package:goalbody_simple/models/weight.dart';
class WeightChartScreen extends ConsumerWidget {
  const WeightChartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weights = ref.watch(lastSevenWeightsProvider);
    final userProfileAsync = ref.watch(userProfileProvider);

    if (weights.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('წონის გრაფიკი'),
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
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.show_chart,
                size: 80,
                color: Colors.grey.shade300,
              ),
              const SizedBox(height: 20),
              Text(
                'არ არის საკმარისი მონაცემები',
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'დაამატეთ მინიმუმ 1 ჩანაწერი',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade500,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final chartData = weights.reversed.toList();
    final minWeight = weights.map((w) => w.weight).reduce((a, b) => a < b ? a : b);
    final maxWeight = weights.map((w) => w.weight).reduce((a, b) => a > b ? a : b);
    final range = maxWeight - minWeight;

    final double minY, maxY;
    if (weights.length == 1) {
      minY = minWeight - 2;
      maxY = maxWeight + 2;
    } else {
      minY = minWeight - 1;
      maxY = maxWeight + 1;
    }

    double? targetWeight;
    userProfileAsync.whenData((userInfo) {
      if (userInfo != null) {
        targetWeight = (userInfo['targetWeight'] as num?)?.toDouble();
      }
    });

    return userProfileAsync.when(
      data: (userInfo) {
        targetWeight = (userInfo?['targetWeight'] as num?)?.toDouble();

        return Scaffold(
          appBar: AppBar(
            title: const Text('წონის გრაფიკი'),
            centerTitle: true,
          ),
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          weights.length == 1 
                            ? 'ბოლო ჩანაწერი' 
                            : 'ბოლო ${weights.length} დღის ტენდენცია',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'საშუალო წონა: ${_calculateAverage(weights).toStringAsFixed(1)} კგ',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                Expanded(
                  child: Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: LineChart(
                        LineChartData(
                          gridData: FlGridData(
                            show: true,
                            drawVerticalLine: weights.length > 1,
                            horizontalInterval: range > 0 ? range / 4 : 1,
                            getDrawingHorizontalLine: (value) {
                              return FlLine(
                                color: Colors.grey.shade300,
                                strokeWidth: 1,
                              );
                            },
                            getDrawingVerticalLine: (value) {
                              return FlLine(
                                color: Colors.grey.shade300,
                                strokeWidth: 1,
                              );
                            },
                          ),
                          titlesData: FlTitlesData(
                            show: true,
                            rightTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            topTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 32,
                                interval: 1,
                                getTitlesWidget: (value, meta) {
                                  if (value.toInt() >= 0 && value.toInt() < chartData.length) {
                                    return Padding(
                                      padding: const EdgeInsets.only(top: 8),
                                      child: Text(
                                        _formatDateShort(chartData[value.toInt()].date),
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                    );
                                  }
                                  return const Text('');
                                },
                              ),
                            ),
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                interval: range > 0 ? range / 4 : 1,
                                reservedSize: 40,
                                getTitlesWidget: (value, meta) {
                                  return Text(
                                    '${value.toInt()}',
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: Colors.grey.shade600,
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                          borderData: FlBorderData(
                            show: true,
                            border: Border.all(
                              color: Colors.grey.shade300,
                            ),
                          ),
                          minX: 0,
                          maxX: (chartData.length - 1).toDouble(),
                          minY: minY,
                          maxY: maxY,
                          extraLinesData: ExtraLinesData(
                            horizontalLines: targetWeight != null
                                ? [
                                    HorizontalLine(
                                      y: targetWeight!,
                                      color: Colors.green.shade500,
                                      strokeWidth: 2,
                                      dashArray: [5, 5],
                                      label: HorizontalLineLabel(
                                        show: true,
                                        alignment: Alignment.topRight,
                                        padding: const EdgeInsets.all(8),
                                        labelResolver: (line) => '${targetWeight!.toStringAsFixed(1)} კგ',
                                        style: TextStyle(
                                          color: Colors.green.shade600,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  ]
                                : [],
                          ),
                          lineBarsData: [
                            LineChartBarData(
                              spots: chartData.asMap().entries.map((entry) {
                                return FlSpot(
                                  entry.key.toDouble(),
                                  entry.value.weight,
                                );
                              }).toList(),
                              isCurved: weights.length > 1, 

                              color: Colors.blue.shade800,
                              barWidth: 3,
                              isStrokeCapRound: true,
                              dotData: FlDotData(
                                show: true,
                                getDotPainter: (spot, percent, barData, index) {

                                  if (targetWeight != null && spot.y <= targetWeight!) {
                                    return FlDotCirclePainter(
                                      radius: 5,
                                      color: Colors.green,
                                      strokeWidth: 0,
                                    );
                                  }

                                  return FlDotCirclePainter(
                                    radius: 5,
                                    color: Colors.blue.shade800,
                                    strokeWidth: 0,
                                  );
                                },
                              ),
                              belowBarData: BarAreaData(
                                show: weights.length > 1, 

                                color: Colors.blue.shade100.withOpacity(0.3),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                color: Colors.blue.shade800,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Text('წონის ცვლილება'),
                            if (weights.length > 1) ...[
                              const Spacer(),
                              Icon(
                                _getTrendIcon(weights),
                                color: _getTrendColor(weights),
                                size: 24,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                _getTrendText(weights),
                                style: TextStyle(
                                  color: _getTrendColor(weights),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ],
                        ),
                        if (targetWeight != null) ...[
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Container(
                                width: 12,
                                height: 12,
                                decoration: const BoxDecoration(
                                  color: Colors.green,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Text('სამიზნე წონა'),
                              const Spacer(),
                              Text(
                                '${targetWeight!.toStringAsFixed(1)} კგ',
                                style: const TextStyle(
                                  color: Colors.green,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (error, stack) => Scaffold(
        appBar: AppBar(
          title: const Text('წონის გრაფიკი'),
          centerTitle: true,
        ),
        body: Center(
          child: Text('შეცდომა: $error'),
        ),
      ),
    );
  }

  double _calculateAverage(List<Weight> weights) {
    if (weights.isEmpty) return 0;
    final total = weights.map((w) => w.weight).reduce((a, b) => a + b);
    return total / weights.length;
  }

  String _formatDateShort(DateTime date) {
    return '${date.day}/${date.month}';
  }

  IconData _getTrendIcon(List<Weight> weights) {
    if (weights.length < 2) return Icons.trending_flat;

    final first = weights.last.weight;
    final last = weights.first.weight;

    if (last > first) {
      return Icons.trending_up;
    } else if (last < first) {
      return Icons.trending_down;
    } else {
      return Icons.trending_flat;
    }
  }

  Color _getTrendColor(List<Weight> weights) {
    if (weights.length < 2) return Colors.grey;

    final first = weights.last.weight;
    final last = weights.first.weight;

    if (last > first) {
      return Colors.red;
    } else if (last < first) {
      return Colors.green;
    } else {
      return Colors.grey;
    }
  }

  String _getTrendText(List<Weight> weights) {
    if (weights.length < 2) return 'დამატებულია 1 ჩანაწერი';

    final first = weights.last.weight;
    final last = weights.first.weight;
    final difference = last - first;

    if (difference > 0) {
      return '+${difference.toStringAsFixed(1)} კგ';
    } else if (difference < 0) {
      return '${difference.toStringAsFixed(1)} კგ';
    } else {
      return '0.0 კგ';
    }
  }
}