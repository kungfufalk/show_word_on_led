import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LED String Sender',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const LedControlScreen(),
    );
  }
}

class LedControlScreen extends StatefulWidget {
  const LedControlScreen({super.key});

  @override
  State<LedControlScreen> createState() => _LedControlScreenState();
}

class _LedControlScreenState extends State<LedControlScreen> {
  final TextEditingController _controller = TextEditingController();
  Timer? _timer;
  int _index = 0;
  String _currentString = "";
  // WLED API base URL
  final String wledApiUrl = 'http://4.3.2.1/json/state';

  Future<void> _sendChar(String char) async {
    List<int> ledSegments = [];

    // Generate WLED API payload
    final Map<String, dynamic> payload = {
      "seg": [
        {
          "id": 0,
          "on": true,
          "col": [
            [255, 0, 0],
          ], // Red color for segments
          "start": 0,
          "stop": 70,
          "i": List.generate(
            70,
            (index) => ledSegments.contains(index) ? "FF0000" : "000000",
          ),
        },
      ],
      "on": true,
      "bri": 255,
    };

    try {
      final response = await http.post(
        Uri.parse(wledApiUrl),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(payload),
      );

      if (response.statusCode == 200) {
        print("LED state updated successfully!");
      } else {
        print("Failed to update LED state. Status: ${response.statusCode}");
      }
    } catch (e) {
      debugPrint("Error sending char: $e");
    }
  }

  void _startSending() {
    _timer?.cancel();
    _currentString = _controller.text;
    _index = 0;

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_index >= _currentString.length) {
        timer.cancel();
        return;
      }
      final char = _currentString[_index];
      _sendChar(char);
      setState(() {});
      _index++;
    });
  }

  void _stopSending() {
    _timer?.cancel();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("LED String Sender")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              decoration: const InputDecoration(
                labelText: "Enter string",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                ElevatedButton(
                  onPressed: _startSending,
                  child: const Text("Start"),
                ),
                const SizedBox(width: 16),
                ElevatedButton(
                  onPressed: _stopSending,
                  child: const Text("Stop"),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              _index < _currentString.length
                  ? "Showing: ${_currentString[_index]}"
                  : "Idle",
              style: const TextStyle(fontSize: 24),
            ),
          ],
        ),
      ),
    );
  }
}
