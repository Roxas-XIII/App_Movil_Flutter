// contador_page.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ContadorPage extends StatefulWidget {
  const ContadorPage({super.key});

  @override
  State<ContadorPage> createState() => _ContadorPageState();
}

class _ContadorPageState extends State<ContadorPage> {
  Timer? _timer;
  Duration _elapsed = Duration.zero;
  bool _isRunning = false, _isPaused = false;
  DateTime? _startTime;
  String? _horaInicio;

  @override
  void initState() {
    super.initState();
    _loadState();
  }

  Future<void> _loadState() async {
    final prefs = await SharedPreferences.getInstance();
    final startMillis = prefs.getInt('startTime');
    final elapsedMillis = prefs.getInt('elapsed') ?? 0;
    _horaInicio = prefs.getString('horaInicio');

    setState(() {
      _elapsed = Duration(milliseconds: elapsedMillis);
      if (startMillis != null) {
        _startTime = DateTime.fromMillisecondsSinceEpoch(startMillis);
        _isRunning = true;
        _startTimer();
      }
    });
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_isRunning && !_isPaused && _startTime != null) {
        setState(() {
          _elapsed = Duration(
            milliseconds: DateTime.now().millisecondsSinceEpoch -
                _startTime!.millisecondsSinceEpoch,
          );
        });
      }
    });
  }

  Future<void> _saveState() async {
    final prefs = await SharedPreferences.getInstance();
    if (_isRunning && !_isPaused && _startTime != null) {
      prefs
        ..setInt('startTime', _startTime!.millisecondsSinceEpoch)
        ..setInt('elapsed', _elapsed.inMilliseconds)
        ..setString('horaInicio', _horaInicio ?? "");
    } else {
      prefs.setInt('elapsed', _elapsed.inMilliseconds);
      prefs.remove('startTime');
    }
  }

  void _iniciar() {
    setState(() {
      _isRunning = true;
      _isPaused = false;
      _startTime = DateTime.now();
      _horaInicio =
      "${_startTime!.hour.toString().padLeft(2, '0')}:${_startTime!.minute.toString().padLeft(2, '0')}:${_startTime!.second.toString().padLeft(2, '0')}";
      _elapsed = Duration.zero;
      _startTimer();
    });
    _saveState();
  }

  void _pausar() {
    setState(() {
      _isPaused = true;
      _isRunning = false;
    });
    _saveState();
  }

  void _continuar() {
    setState(() {
      _isPaused = false;
      _isRunning = true;
      _startTime = DateTime.now().subtract(_elapsed);
      _startTimer();
    });
    _saveState();
  }

  Future<void> _reiniciar() async {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _isPaused = false;
      _elapsed = Duration.zero;
      _startTime = null;
      _horaInicio = null;
    });
    (await SharedPreferences.getInstance()).clear();
  }

  String _formatDuration(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    return "${twoDigits(d.inHours)}:${twoDigits(d.inMinutes % 60)}:${twoDigits(d.inSeconds % 60)}";
  }

  Widget _buildTimerBox() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 30),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 5))],
      ),
      child: Column(
        children: [
          Text(
            _formatDuration(_elapsed),
            style: TextStyle(
              fontSize: 50,
              fontWeight: FontWeight.bold,
              color: Colors.blue[800],
            ),
          ),
          const SizedBox(height: 10),
          if (_horaInicio != null)
            Text(
              "Iniciado: $_horaInicio",
              style: TextStyle(fontSize: 18, color: Colors.grey[700]),
            ),
        ],
      ),
    );
  }

  Widget _buildButtons() {
    return Wrap(
      spacing: 15,
      runSpacing: 10,
      alignment: WrapAlignment.center,
      children: [
        if (!_isRunning && !_isPaused)
          ElevatedButton(onPressed: _iniciar, child: const Text("Iniciar")),
        if (_isRunning && !_isPaused)
          ElevatedButton(onPressed: _pausar, child: const Text("Pausar")),
        if (!_isRunning && _isPaused)
          ElevatedButton(onPressed: _continuar, child: const Text("Continuar")),
        ElevatedButton(
          onPressed: _reiniciar,
          style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
          child: const Text("Reiniciar"),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildTimerBox(),
              const SizedBox(height: 40),
              _buildButtons(),
            ],
          ),
        ),
      ),
    );
  }
}
