import 'dart:async';
import 'package:flutter/material.dart';

void main() {
  runApp(const StopwatchApp());
}

class StopwatchApp extends StatelessWidget {
  const StopwatchApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF121212),
        colorScheme: const ColorScheme.dark(
          primary: Colors.greenAccent,
          secondary: Colors.green,
        ),
        useMaterial3: true,
      ),
      home: const StopwatchPage(),
    );
  }
}

class StopwatchPage extends StatefulWidget {
  const StopwatchPage({Key? key}) : super(key: key);

  @override
  State<StopwatchPage> createState() => _StopwatchPageState();
}

class _StopwatchPageState extends State<StopwatchPage> {
  Timer? _timer;
  int _elapsedMillis = 0;
  bool _running = false;
  final List<int> _laps = [];

  void _startTimer() {
    _timer = Timer.periodic(const Duration(milliseconds: 10), (_) {
      setState(() => _elapsedMillis += 10);
    });
    setState(() => _running = true);
  }

  void _stopTimer() {
    _timer?.cancel();
    setState(() => _running = false);
  }

  void _reset() {
    _timer?.cancel();
    setState(() {
      _elapsedMillis = 0;
      _laps.clear();
      _running = false;
    });
  }

  void _lap() {
    setState(() => _laps.insert(0, _elapsedMillis));
  }

  String _format(int ms) {
    final m = ms ~/ 60000;
    final s = (ms % 60000) ~/ 1000;
    final cs = (ms % 1000) ~/ 10;
    return '${m.toString().padLeft(2, '0')}:'
        '${s.toString().padLeft(2, '0')}.'
        '${cs.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final time = _format(_elapsedMillis);

    return Scaffold(
      appBar: AppBar(title: const Text('Stopwatch'), centerTitle: true),
      body: Column(
        children: [
          const SizedBox(height: 40),

          /// TIME DISPLAY
          Text(
            time,
            style: const TextStyle(
              fontSize: 56,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),

          const SizedBox(height: 40),

          /// BUTTONS
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _circleButton(label: 'Lap', enabled: _running, onTap: _lap),
              _circleButton(
                label: _running ? 'Stop' : 'Start',
                color: _running ? Colors.redAccent : Colors.greenAccent,
                onTap: () {
                  _running ? _stopTimer() : _startTimer();
                },
              ),
              _circleButton(
                label: 'Reset',
                enabled: !_running && _elapsedMillis > 0,
                onTap: _reset,
              ),
            ],
          ),

          const SizedBox(height: 30),

          /// LAPS
          Expanded(
            child: _laps.isEmpty
                ? const Center(
                    child: Text(
                      'No laps recorded',
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                : ListView.separated(
                    itemCount: _laps.length,
                    separatorBuilder: (_, __) =>
                        const Divider(color: Colors.white12),
                    itemBuilder: (context, index) {
                      final lapTime = _laps[index];
                      final lapNumber = _laps.length - index;
                      final diff = index == _laps.length - 1
                          ? lapTime
                          : lapTime - _laps[index + 1];

                      return ListTile(
                        leading: Text(
                          'Lap $lapNumber',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        title: Text(_format(lapTime)),
                        trailing: Text(
                          '+${_format(diff)}',
                          style: const TextStyle(color: Colors.greenAccent),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  /// REUSABLE BUTTON
  Widget _circleButton({
    required String label,
    required VoidCallback onTap,
    Color? color,
    bool enabled = true,
  }) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: enabled
              ? (color ?? Colors.grey.shade800)
              : Colors.grey.shade900,
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: enabled ? Colors.white : Colors.grey,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
