import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/fitness_provider.dart';
import '../services/auth_service.dart';
import '../widgets/summary_card.dart';
import '../widgets/activity_chart.dart';
import 'add_activity_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Consumer<FitnessProvider>(
        builder: (context, fitnessProvider, child) {
          final recentActivities = fitnessProvider.activities.take(15).toList();
          
          return RefreshIndicator(
            onRefresh: () => fitnessProvider.fetchActivities(),
            child: CustomScrollView(
              slivers: [
                SliverAppBar(
                  expandedHeight: 120.0,
                  floating: false,
                  pinned: true,
                  backgroundColor: Colors.white,
                  elevation: 0,
                  flexibleSpace: FlexibleSpaceBar(
                    titlePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    title: const Text(
                      'Fitness Tracker',
                      style: TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                    centerTitle: false,
                  ),
                  actions: [
                    IconButton(
                      icon: const Icon(Icons.logout_rounded, color: Colors.black54),
                      onPressed: () => Provider.of<AuthService>(context, listen: false).logout(),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(right: 16.0),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: _getStatusColor(fitnessProvider.status).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: _getStatusColor(fitnessProvider.status),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              fitnessProvider.status.toUpperCase(),
                              style: TextStyle(
                                color: _getStatusColor(fitnessProvider.status),
                                fontWeight: FontWeight.bold,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                SliverPadding(
                  padding: const EdgeInsets.all(20.0),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      const Text(
                        "Live Activity",
                        style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        "Tracking your movement in real-time",
                        style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          Expanded(
                            child: SummaryCard(
                              title: 'Total Steps',
                              value: fitnessProvider.totalStepsToday.toInt().toString(),
                              unit: 'steps today',
                              icon: Icons.directions_walk,
                              gradientColors: const [Color(0xFF64B5F6), Color(0xFF1976D2)],
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: SummaryCard(
                              title: 'Total Calories',
                              value: fitnessProvider.totalCaloriesToday.toInt().toString(),
                              unit: 'kcal burned',
                              icon: Icons.local_fire_department,
                              gradientColors: const [Color(0xFFFFB74D), Color(0xFFF57C00)],
                            ),
                          ),
                        ],
                      ),
                      if (fitnessProvider.liveSteps > 0) ...[
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.green.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.green.withValues(alpha: 0.1)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.bolt, color: Colors.green),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  "You've walked ${fitnessProvider.liveSteps} steps since opening the app!",
                                  style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.green),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 32),
                      const Text(
                        'Weekly Progress',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        height: 220,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.grey[50],
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: ActivityChart(data: fitnessProvider.getWeeklyData()),
                      ),
                      const SizedBox(height: 32),
                      const Text(
                        'Activity Log',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),
                      if (recentActivities.isEmpty)
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 40),
                            child: Column(
                              children: [
                                Icon(Icons.history, size: 64, color: Colors.grey[300]),
                                const SizedBox(height: 16),
                                Text(
                                  "No activities logged yet",
                                  style: TextStyle(color: Colors.grey[500]),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ]),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final activity = recentActivities[index];
                        return Dismissible(
                          key: Key(activity.id.toString()),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 20),
                            decoration: BoxDecoration(
                              color: Colors.red,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Icon(Icons.delete, color: Colors.white),
                          ),
                          onDismissed: (direction) {
                            if (activity.id != null) {
                              fitnessProvider.removeActivity(activity.id!);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Activity removed')),
                              );
                            }
                          },
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.05),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: _getIconColor(activity.type).withValues(alpha: 0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  _getIconForType(activity.type),
                                  color: _getIconColor(activity.type),
                                ),
                              ),
                              title: Text(
                                activity.type,
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              subtitle: Text('${activity.value.toInt()} ${activity.unit}'),
                              trailing: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '${activity.calories} kcal',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.orange,
                                    ),
                                  ),
                                  Text(
                                    "${activity.date.hour}:${activity.date.minute.toString().padLeft(2, '0')}",
                                    style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                      childCount: recentActivities.length,
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 100)),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (context) => const AddActivityScreen()),
          );
        },
        label: const Text('Log Activity'),
        icon: const Icon(Icons.add),
        backgroundColor: Colors.blue[700],
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  Color _getStatusColor(String status) {
    status = status.toLowerCase();
    if (status.contains('walk')) return Colors.green;
    if (status.contains('stat')) return Colors.blue;
    if (status.contains('denied')) return Colors.red;
    if (status.contains('error')) return Colors.red;
    return Colors.grey;
  }

  IconData _getIconForType(String type) {
    switch (type) {
      case 'Steps':
        return Icons.directions_walk;
      case 'Workout':
        return Icons.fitness_center;
      case 'Running':
        return Icons.directions_run;
      case 'Cycling':
        return Icons.directions_bike;
      default:
        return Icons.bolt;
    }
  }

  Color _getIconColor(String type) {
    switch (type) {
      case 'Steps':
        return Colors.blue;
      case 'Workout':
        return Colors.purple;
      case 'Running':
        return Colors.green;
      case 'Cycling':
        return Colors.orange;
      default:
        return Colors.red;
    }
  }
}
