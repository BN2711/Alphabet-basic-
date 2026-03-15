import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'dart:math';

class AnimalSoundGame extends StatefulWidget {
  const AnimalSoundGame({Key? key}) : super(key: key);

  @override
  State<AnimalSoundGame> createState() => _AnimalSoundGameState();
}

class _AnimalSoundGameState extends State<AnimalSoundGame> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  final Random _random = Random();
  int _score = 0;
  int _round = 1;
  String _correctAnimal = '';
  List<String> _options = [];
  String? _selectedAnswer;

  final List<Map<String, String>> _animals = [
    {'name': 'Gà', 'emoji': '🐔', 'file': 'ga.mp3'},
    {'name': 'Chó', 'emoji': '🐕', 'file': 'cho.mp3'},
    {'name': 'Mèo', 'emoji': '🐈', 'file': 'meo.mp3'},
    {'name': 'Bò', 'emoji': '🐄', 'file': 'bo.mp3'},
    {'name': 'Lợn', 'emoji': '🐷', 'file': 'lon.mp3'},
    {'name': 'Vịt', 'emoji': '🦆', 'file': 'vit.mp3'},
  ];

  @override
  void initState() {
    super.initState();
    _generateRound();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  void _generateRound() {
    final correct = _animals[_random.nextInt(_animals.length)];
    _correctAnimal = correct['name']!;

    List<String> wrong = [];
    while (wrong.length < 2) {
      final animal = _animals[_random.nextInt(_animals.length)]['name']!;
      if (animal != _correctAnimal && !wrong.contains(animal)) {
        wrong.add(animal);
      }
    }

    _options = [_correctAnimal, ...wrong]..shuffle();
    _selectedAnswer = null;
    setState(() {});

    _playSound(correct['file']!);
  }

  Future<void> _playSound(String filename) async {
    try {
      await _audioPlayer.stop();
      await _audioPlayer.play(AssetSource('audio/animals_vi/$filename'));
    } catch (e) {
      debugPrint('Audio error: $e');
    }
  }

  void _checkAnswer(String answer) {
    setState(() => _selectedAnswer = answer);

    if (answer == _correctAnimal) {
      _score += 10;
      _round++;

      Future.delayed(const Duration(milliseconds: 800), () {
        if (_round <= 10) {
          _generateRound();
        } else {
          _showCompletionDialog();
        }
      });
    } else {
      Future.delayed(const Duration(milliseconds: 1000), () {
        setState(() => _selectedAnswer = null);
      });
    }
  }

  void _showCompletionDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('🎉 Hoàn thành!'),
        content: Text('Điểm: $_score/100'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('Thoát'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _score = 0;
                _round = 1;
              });
              _generateRound();
            },
            child: const Text('Chơi lại'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF9C27B0), Color(0xFFBA68C8)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              const SizedBox(height: 20),
              const Text(
                '🔊 Nghe và đoán con vật',
                style: TextStyle(fontSize: 24, color: Colors.white, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 40),
              // Play button
              IconButton(
                onPressed: () {
                  final correct = _animals.firstWhere((a) => a['name'] == _correctAnimal);
                  _playSound(correct['file']!);
                },
                icon: const Icon(Icons.volume_up, size: 100, color: Colors.white),
              ),
              const SizedBox(height: 20),
              const Text(
                'Bấm để nghe lại',
                style: TextStyle(fontSize: 16, color: Colors.white70),
              ),
              const Spacer(),
              // Options
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: _options.map((option) {
                    final animal = _animals.firstWhere((a) => a['name'] == option);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 15),
                      child: _buildOptionButton(animal),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          Text(
            'Vòng $_round/10 | Điểm: $_score',
            style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _buildOptionButton(Map<String, String> animal) {
    final isSelected = _selectedAnswer == animal['name'];
    final isCorrect = animal['name'] == _correctAnimal;
    final color = isSelected ? (isCorrect ? Colors.green : Colors.red) : Colors.white;

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _selectedAnswer == null ? () => _checkAnswer(animal['name']!) : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          padding: const EdgeInsets.all(20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              animal['emoji']!,
              style: const TextStyle(fontSize: 32),
            ),
            const SizedBox(width: 15),
            Text(
              animal['name']!,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.white : Colors.purple.shade700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}