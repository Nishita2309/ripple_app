import 'package:flutter/material.dart';
import 'package:record/record.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'dart:async';
import 'package:http/http.dart' as http;
import 'dart:convert';

class PracticeScreen extends StatefulWidget {
  final String prompt;

  const PracticeScreen({super.key, required this.prompt});

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  final AudioRecorder _recorder = AudioRecorder();
  final AudioPlayer _player = AudioPlayer();

  bool isRecording = false;
  bool isAnalyzing = false;

  String? audioPath;
  String? transcript;
  String? feedback;

  int seconds = 0;
  Timer? timer;

  // ========================
  // START RECORDING
  // ========================

  Future<void> startRecording() async {
    final hasPermission = await _recorder.hasPermission();
    if (!hasPermission) return;

    final dir = await getApplicationDocumentsDirectory();
    final path =
        '${dir.path}/ripple_${DateTime.now().millisecondsSinceEpoch}.m4a';

    await _recorder.start(
      const RecordConfig(encoder: AudioEncoder.aacLc),
      path: path,
    );

    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => seconds++);
    });

    setState(() {
      isRecording = true;
      seconds = 0;
      transcript = null;
      feedback = null;
    });
  }

  // ========================
  // STOP RECORDING
  // ========================

  Future<void> stopRecording() async {
    timer?.cancel();

    final path = await _recorder.stop(); // IMPORTANT FIX

    setState(() {
      isRecording = false;
      audioPath = path;
    });

    if (audioPath != null && File(audioPath!).existsSync()) {
      await analyzeRecording();
    }
  }

  // ========================
  // ANALYZE RECORDING
  // ========================

  Future<void> analyzeRecording() async {
    if (audioPath == null) return;

    setState(() {
      isAnalyzing = true;
    });

    try {
      var request = http.MultipartRequest(
        'POST',
          Uri.parse('http://localhost:8000/analyze')
      );

      request.files.add(
        await http.MultipartFile.fromPath('file', audioPath!),
      );

      var response = await request.send();
      var responseData = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        var decoded = json.decode(responseData);

        setState(() {
          transcript = decoded['transcript'];
          feedback = decoded['feedback'];
          isAnalyzing = false;
        });
      } else {
        setState(() {
          feedback = "Server error: ${response.statusCode}";
          isAnalyzing = false;
        });
      }
    } catch (e) {
      setState(() {
        feedback = "Connection error. Is backend running?";
        isAnalyzing = false;
      });
    }
  }

  // ========================
  // PLAY RECORDING
  // ========================

  Future<void> playRecording() async {
    if (audioPath != null && File(audioPath!).existsSync()) {
      await _player.play(DeviceFileSource(audioPath!));
    }
  }

  // ========================
  // DISPOSE
  // ========================

  @override
  void dispose() {
    timer?.cancel();
    _recorder.dispose();
    _player.dispose();
    super.dispose();
  }

  // ========================
  // UI
  // ========================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF6AB8DD),
      appBar: AppBar(
        title: const Text("Practice"),
        backgroundColor: const Color(0xFF6AB8DD),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Prompt Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Text(
                widget.prompt,
                style: const TextStyle(fontSize: 18),
              ),
            ),

            const SizedBox(height: 30),

            // Status
            Text(
              isRecording
                  ? "Recording... $seconds s"
                  : "Ready to speak",
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
              ),
            ),

            const SizedBox(height: 20),

            // Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: isRecording ? null : startRecording,
                  child: const Text("🎙 Record"),
                ),
                ElevatedButton(
                  onPressed: isRecording ? stopRecording : null,
                  child: const Text("⏹ Stop"),
                ),
                ElevatedButton(
                  onPressed: audioPath != null ? playRecording : null,
                  child: const Text("▶ Play"),
                ),
              ],
            ),

            const SizedBox(height: 30),

            if (isAnalyzing)
              const CircularProgressIndicator(color: Colors.white),

            if (transcript != null) ...[
              const SizedBox(height: 20),
              _resultCard("Transcript", transcript!),
            ],

            if (feedback != null) ...[
              const SizedBox(height: 20),
              _resultCard("AI Feedback", feedback!),
            ],
          ],
        ),
      ),
    );
  }

  Widget _resultCard(String title, String content) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 10),
          Text(content),
        ],
      ),
    );
  }
}
