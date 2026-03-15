import 'package:flutter/material.dart';
import 'dart:math';

class NumberCountGame extends StatefulWidget {
  const NumberCountGame({Key? key}) : super(key: key);

  @override
  State<NumberCountGame> createState() => _NumberCountGameState();
}

class _NumberCountGameState extends State<NumberCountGame> {
  final Random _random = Random();
  int _correctNumber = 0;
  List<int> _options = [];
  int _score = 0;
  int _round = 1;
  String? _selectedAnswer;

  @override
  void initState() {
    super.initState();
    _generateRound();
  }

  void _generateRound() {
    _correctNumber = _random.nextInt(8) + 1; // 1-8

    final wrong1 = (_correctNumber + _random.nextInt(3) + 1) % 9;
    final wrong2 = (_correctNumber - _random.nextInt(3) - 1).abs() % 9;

    _options = [_correctNumber, wrong1, wrong2]..shuffle();
    _selectedAnswer = null;
    setState(() {});
  }

  void _checkAnswer(int answer) {
    setState(() => _selectedAnswer = answer.toString());

    if (answer == _correctNumber) {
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
            colors: [Color(0xFF2196F3), Color(0xFF64B5F6)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              const SizedBox(height: 30),
              const Text(
                '🍎 Đếm có bao nhiêu quả?',
                style: TextStyle(fontSize: 24, color: Colors.white, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 30),
              // Display apples
              Expanded(
                child: Center(
                  child: Wrap(
                    spacing: 15,
                    runSpacing: 15,
                    alignment: WrapAlignment.center,
                    children: List.generate(
                      _correctNumber,
                          (index) => const Icon(Icons.apple, size: 60, color: Colors.red),
                    ),
                  ),
                ),
              ),
              // Options
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: _options.map((num) => _buildOptionButton(num)).toList(),
                ),
              ),
              const SizedBox(height: 20),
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

  Widget _buildOptionButton(int number) {
    final isSelected = _selectedAnswer == number.toString();
    final isCorrect = number == _correctNumber;
    final color = isSelected ? (isCorrect ? Colors.green : Colors.red) : Colors.white;

    return ElevatedButton(
      onPressed: _selectedAnswer == null ? () => _checkAnswer(number) : null,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        padding: const EdgeInsets.all(25),
        shape: const CircleBorder(),
      ),
      child: Text(
        number.toString(),
        style: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: isSelected ? Colors.white : Colors.blue.shade700,
        ),
      ),
    );
  }
}