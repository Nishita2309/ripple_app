import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StreakScreen extends StatefulWidget {
  const StreakScreen({super.key});

  @override
  State<StreakScreen> createState() => _StreakScreenState();
}

class _StreakScreenState extends State<StreakScreen> {
  int streakCount = 0;

  @override
  void initState() {
    super.initState();
    loadStreak();
  }

  Future<void> loadStreak() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      streakCount = prefs.getInt('streakCount') ?? 0;
    });
  }

  List<bool> generateWeekData() {
    // Simple demo logic:
    // If streak is 3 → first 3 days filled
    return List.generate(7, (index) => index < streakCount);
  }

  @override
  Widget build(BuildContext context) {
    final weekData = generateWeekData();

    return Scaffold(
      backgroundColor: const Color(0xFF6AB8DD),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

              // 🔥 Streak Display
              const Icon(
                Icons.local_fire_department,
                size: 90,
                color: Colors.orange,
              ),

              const SizedBox(height: 8),

              Text(
                "$streakCount",
                style: const TextStyle(
                  fontSize: 42,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                "Day Streak",
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.white70,
                ),
              ),

              const SizedBox(height: 40),

              // 📅 Week View
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("S", style: TextStyle(color: Colors.white)),
                  Text("M", style: TextStyle(color: Colors.white)),
                  Text("T", style: TextStyle(color: Colors.white)),
                  Text("W", style: TextStyle(color: Colors.white)),
                  Text("T", style: TextStyle(color: Colors.white)),
                  Text("F", style: TextStyle(color: Colors.white)),
                  Text("S", style: TextStyle(color: Colors.white)),
                ],
              ),

              const SizedBox(height: 12),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(7, (index) {
                  return Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: weekData[index]
                          ? Colors.orange
                          : Colors.white.withValues(alpha: 0.3),
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
