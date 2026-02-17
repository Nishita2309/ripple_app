import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  int totalCompletedDays = 0;
  int currentStreak = 0;

  @override
  void initState() {
    super.initState();
    loadStats();
  }

  Future<void> loadStats() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      totalCompletedDays = prefs.getInt('totalCompletedDays') ?? 0;
      currentStreak = prefs.getInt('streakCount') ?? 0;
    });
  }

  BoxDecoration rippleCardDecoration() {
    return BoxDecoration(
      color: Colors.white.withOpacity(0.9),
      borderRadius: BorderRadius.circular(24),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF6AB8DD),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              const SizedBox(height: 32),

              const Text(
                "Your Progress",
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),

              const SizedBox(height: 30),

              // 🔥 Current Streak Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: rippleCardDecoration(),
                child: Column(
                  children: [
                    const Icon(
                      Icons.local_fire_department_rounded,
                      color: Color(0xFF6AB8DD),
                      size: 50,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      "$currentStreak",
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Text(
                      "Current Streak",
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // 📊 Total Days Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: rippleCardDecoration(),
                child: Column(
                  children: [
                    const Icon(
                      Icons.bar_chart_rounded,
                      color: Color(0xFF6AB8DD),
                      size: 50,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      "$totalCompletedDays",
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Text(
                      "Total Days Practiced",
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 40),

              const Text(
                "Consistency builds momentum. Momentum builds confidence.",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
