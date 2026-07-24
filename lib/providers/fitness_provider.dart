import 'dart:async';
import 'package:flutter/material.dart';
import 'package:pedometer/pedometer.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/activity.dart';
import '../services/database_helper.dart';

class FitnessProvider with ChangeNotifier {
  List<Activity> _activities = [];
  final DatabaseHelper _dbHelper = DatabaseHelper();
  
  int _liveSteps = 0;
  int _initialSteps = -1;
  StreamSubscription<StepCount>? _stepSubscription;
  StreamSubscription<PedestrianStatus>? _statusSubscription;
  String _status = 'Initializing';

  List<Activity> get activities => _activities;
  int get liveSteps => _liveSteps;
  String get status => _status;

  Future<void> initStepTracking() async {
    try {
      final status = await Permission.activityRecognition.request();
      if (status.isDenied || status.isPermanentlyDenied) {
        _status = 'Permission Denied';
        notifyListeners();
        return;
      }

      _stepSubscription = Pedometer.stepCountStream.listen(
        onStepCount,
        onError: onStepCountError,
      );
      
      _statusSubscription = Pedometer.pedestrianStatusStream.listen(
        (event) {
          _status = event.status;
          notifyListeners();
        },
        onError: (error) {
          _status = 'Status Error';
          notifyListeners();
        },
      );
    } catch (e) {
      _status = 'Unavailable';
      notifyListeners();
    }
  }

  void onStepCount(StepCount event) {
    if (_initialSteps == -1) {
      _initialSteps = event.steps;
    }
    _liveSteps = event.steps - _initialSteps;
    if (_liveSteps < 0) _liveSteps = 0;
    notifyListeners();
  }

  void onStepCountError(Object error) {
    _status = 'Step Sensor Error';
    notifyListeners();
  }

  @override
  void dispose() {
    _stepSubscription?.cancel();
    _statusSubscription?.cancel();
    super.dispose();
  }

  Future<void> fetchActivities() async {
    try {
      _activities = await _dbHelper.getActivities();
      notifyListeners();
    } catch (e) {
      debugPrint("Database error: $e");
    }
  }

  Future<void> addActivity(Activity activity) async {
    try {
      await _dbHelper.insertActivity(activity);
      await fetchActivities();
    } catch (e) {
      debugPrint("Database insert error: $e");
    }
  }

  Future<void> removeActivity(int id) async {
    try {
      await _dbHelper.deleteActivity(id);
      await fetchActivities();
    } catch (e) {
      debugPrint("Database delete error: $e");
    }
  }

  double get totalCaloriesToday {
    final now = DateTime.now();
    double loggedCalories = _activities
        .where((a) => a.date.year == now.year && a.date.month == now.month && a.date.day == now.day)
        .fold(0.0, (sum, item) => sum + item.calories);
    
    return loggedCalories + (_liveSteps * 0.045); // Using 0.045 for better accuracy
  }

  double get totalStepsToday {
    final now = DateTime.now();
    double loggedSteps = _activities
        .where((a) => a.type == 'Steps' && a.date.year == now.year && a.date.month == now.month && a.date.day == now.day)
        .fold(0.0, (sum, item) => sum + item.value);
    
    return loggedSteps + _liveSteps;
  }
  
  Map<String, double> getWeeklyData() {
    Map<String, double> data = {};
    final now = DateTime.now();
    // Use last 7 days including today
    for (int i = 6; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final dayKey = _getDayLabel(date);
      double dailySum = _activities
          .where((a) => a.date.year == date.year && a.date.month == date.month && a.date.day == date.day)
          .fold(0.0, (sum, item) => sum + item.calories);
      
      if (i == 0) {
        dailySum += (_liveSteps * 0.045);
      }
      
      data[dayKey] = dailySum;
    }
    return data;
  }

  String _getDayLabel(DateTime date) {
    const days = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    // For today, return "Today", otherwise abbreviated day
    final now = DateTime.now();
    if (date.year == now.year && date.month == now.month && date.day == now.day) {
      return 'Today';
    }
    return days[date.weekday % 7];
  }
}
