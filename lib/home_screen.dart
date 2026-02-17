import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'practice_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool isCompletedToday = false;
  int streakCount = 0;

  final List<String> tasks = const [
    "Introduce yourself in 30 seconds as if you're meeting someone new.",
    "Explain your favorite project in simple terms.",
    "Talk about a challenge you overcame recently.",
    "Describe your strengths in under one minute.",
  ];

  @override
  void initState() {
    super.initState();
    loadStreakData();
  }

  String getTodayDateKey() {
    return DateTime.now().toIso8601String().substring(0, 10);
  }

  int getTodayTaskIndex() {
    return DateTime.now().day % tasks.length;
  }

  Future<void> loadStreakData() async {
    final prefs = await SharedPreferences.getInstance();
    final today = getTodayDateKey();
    final lastDate = prefs.getString('lastCompletedDate');

    setState(() {
      isCompletedToday = lastDate == today;
      streakCount = prefs.getInt('streakCount') ?? 0;
    });
  }

  Future<void> completeToday() async {
    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now();
    final todayKey = getTodayDateKey();

    final lastDateString = prefs.getString('lastCompletedDate');
    int newStreak = 1;

    if (lastDateString != null) {
      final lastDate = DateTime.parse(lastDateString);
      final difference = today.difference(lastDate).inDays;

      if (difference == 1) {
        newStreak = (prefs.getInt('streakCount') ?? 0) + 1;
      } else if (difference == 0) {
        return; // already completed
      } else {
        newStreak = 1; // streak broken
      }
    }

    await prefs.setString('lastCompletedDate', todayKey);
    await prefs.setInt('streakCount', newStreak);

    setState(() {
      isCompletedToday = true;
      streakCount = newStreak;
    });
  }

  @override
  Widget build(BuildContext context) {
    final todayTask = tasks[getTodayTaskIndex()];

    return Scaffold(
      backgroundColor: const Color(0xFF6AB8DD),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 32),

              const Text(
                "Today’s Ripple",
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),

              const SizedBox(height: 16),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Text(
                  todayTask,
                  style: const TextStyle(fontSize: 18),
                ),
              ),

              const SizedBox(height: 24),

              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF6AB8DD),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PracticeScreen(prompt: todayTask),
                    ),
                  );
                },
                child: const Text("Start Practice"),
              ),

              const SizedBox(height: 16),

              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF6AB8DD),
                ),
                onPressed: isCompletedToday ? null : completeToday,
                child: Text(
                  isCompletedToday
                      ? "Ripple completed 🌊"
                      : "Mark today as completed",
                ),
              ),

              const SizedBox(height: 20),

              Text(
                "🔥 Current Streak: $streakCount days",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
