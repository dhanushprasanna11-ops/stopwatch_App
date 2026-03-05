import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:ui';

void main() {
  runApp(const StopwatchApp());
}

class StopwatchApp extends StatelessWidget {
  const StopwatchApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stopwatch',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blueAccent,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const StopwatchHomePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class StopwatchHomePage extends StatefulWidget {
  const StopwatchHomePage({super.key});

  @override
  State<StopwatchHomePage> createState() => _StopwatchHomePageState();
}

class _StopwatchHomePageState extends State<StopwatchHomePage> {
  late Stopwatch _stopwatch;
  Timer? _timer;
  List<String> _laps = [];

  @override
  void initState() {
    super.initState();
    _stopwatch = Stopwatch();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(milliseconds: 30), (timer) {
      if (_stopwatch.isRunning) {
        setState(() {}); // Update the UI
      }
    });
  }

  void _startStopwatch() {
    if (!_stopwatch.isRunning) {
      _stopwatch.start();
      _startTimer();
      setState(() {});
    }
  }

  void _stopStopwatch() {
    if (_stopwatch.isRunning) {
      _stopwatch.stop();
      _timer?.cancel();
      setState(() {});
    }
  }

  void _resetStopwatch() {
    _stopwatch.reset();
    _laps.clear();
    setState(() {});
  }

  void _recordLap() {
    if (_stopwatch.isRunning) {
      setState(() {
        _laps.insert(0, _formattedTime());
      });
    }
  }

  String _formattedTime() {
    final int milliseconds = _stopwatch.elapsedMilliseconds;
    final int hundreds = (milliseconds / 10).truncate() % 100;
    final int seconds = (milliseconds / 1000).truncate() % 60;
    final int minutes = (milliseconds / (1000 * 60)).truncate() % 60;
    final int hours = (milliseconds / (1000 * 60 * 60)).truncate();

    String timeString = "";
    if (hours > 0) {
      timeString += "${hours.toString().padLeft(2, '0')}:";
    }
    timeString += "${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}.${hundreds.toString().padLeft(2, '0')}";
    return timeString;
  }

  @override
  void dispose() {
    if (_stopwatch.isRunning) {
      _timer?.cancel();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Stopwatch'),
        centerTitle: true,
        elevation: 0,
      ),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Expanded(
              flex: 4,
              child: Center(
                child: Container(
                  width: 280,
                  height: 280,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Theme.of(context).colorScheme.primary.withOpacity(0.5),
                      width: 8,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      _formattedTime(),
                      style: const TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.w300,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              flex: 5,
              child: Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.3),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 30),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        FloatingActionButton(
                          onPressed: _resetStopwatch,
                          heroTag: "resetBtn",
                          backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                          child: const Icon(Icons.refresh),
                        ),
                        FloatingActionButton.large(
                          onPressed: _stopwatch.isRunning ? _stopStopwatch : _startStopwatch,
                          heroTag: "playPauseBtn",
                          backgroundColor: _stopwatch.isRunning ? Colors.redAccent : Colors.green,
                          child: Icon(
                            _stopwatch.isRunning ? Icons.pause : Icons.play_arrow,
                            size: 36,
                          ),
                        ),
                        FloatingActionButton(
                          onPressed: _stopwatch.isRunning ? _recordLap : null,
                          heroTag: "lapBtn",
                          backgroundColor: _stopwatch.isRunning 
                              ? Theme.of(context).colorScheme.secondary 
                              : Theme.of(context).colorScheme.surfaceContainerHighest,
                          child: const Icon(Icons.flag),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const Divider(thickness: 1),
                    Expanded(
                      child: ListView.builder(
                        itemCount: _laps.length,
                        itemBuilder: (context, index) {
                          return ListTile(
                            leading: Text(
                              "#${_laps.length - index}",
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.onSurfaceVariant,
                              ),
                            ),
                            title: Text(
                              _laps[index],
                              style: const TextStyle(
                                fontSize: 18,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                            trailing: index == 0 && _stopwatch.isRunning
                                ? const Icon(Icons.timer, size: 16)
                                : null,
                          );
                        },
                      ),
                    ),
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
