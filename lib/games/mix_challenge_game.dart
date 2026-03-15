import 'package:flutter/material.dart';
import 'dart:math';

class MixChallengeGame extends StatefulWidget {
  const MixChallengeGame({Key? key}) : super(key: key);

  @override
  State<MixChallengeGame> createState() => _MixChallengeGameState();
}

class _MixChallengeGameState extends State<MixChallengeGame> {
  final Random _random = Random();
  int _score = 0;
  int _round = 1;
  int _currentChallengeType = 0;

  // Challenge types: 0=Letter, 1=Count, 2=Color
  final List<String> _challengeNames = ['Tìm chữ', 'Đếm số', 'Nhận màu'];
  final List<String> _letters = ['A', 'B', 'C', 'D', 'E', 'G', 'H'];
  final Map<String, Color> _colors = {
    'Đỏ': Colors.red,
    'Xanh': Colors.blue,
    'Vàng': Colors.yellow,
  };

  String _targetAnswer = '';
  List<String> _options = [];
  String? _selectedAnswer;

  @override
  void initState() {
    super.initState();
    _generateRound();
  }

  void _generateRound() {
    _currentChallengeType = _random.nextInt(3);
    _selectedAnswer = null;

    if (_currentChallengeType == 0) {
      // Letter challenge
      _targetAnswer = _letters[_random.nextInt(_letters.length)];
      final wrong = _letters.where((l) => l != _targetAnswer).toList()..shuffle();
      _options = [_targetAnswer, ...wrong.take(2)].toList()..shuffle();
    } else if (_currentChallengeType == 1) {
      // Count challenge
      final count = _random.nextInt(7) + 1;
      _targetAnswer = count.toString();
      final wrong1 = ((count + 1) % 8).toString();
      final wrong2 = ((count - 1).abs() % 8).toString();
      _options = [_targetAnswer, wrong1, wrong2]..shuffle();
    } else {
      // Color challenge
      final colorNames = _colors.keys.toList();
      _targetAnswer = colorNames[_random.nextInt(colorNames.length)];
      _options = [...colorNames]..shuffle();
    }

    setState(() {});
  }

  void _checkAnswer(String answer) {
    setState(() => _selectedAnswer = answer);

    final isCorrect = answer == _targetAnswer;
    if (isCorrect) {
      _score += 10;
      _round++;
    }

    Future.delayed(const Duration(milliseconds: 1000), () {
      if (_round <= 15) {
        _generateRound();
      } else {
        _showCompletionDialog();
      }
    });
  }

  void _showCompletionDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('🎉 Hoàn thành!'),
        content: Text('Điểm: $_score/150'),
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
            colors: [Color(0xFFE91E63), Color(0xFFF48FB1)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              const SizedBox(height: 20),
              Text(
                '⭐ ${_challengeNames[_currentChallengeType]}',
                style: const TextStyle(fontSize: 28, color: Colors.white, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 40),
              // Challenge content
              Expanded(
                child: Center(
                  child: _buildChallengeContent(),
                ),
              ),
              // Options
              Padding(
                padding: const EdgeInsets.all(20),
                child: _buildOptions(),
              ),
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
            'Vòng $_round/15 | Điểm: $_score',
            style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _buildChallengeContent() {
    if (_currentChallengeType == 0) {
      // Letter: Show letter in bubble
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Tìm chữ:',
            style: TextStyle(fontSize: 20, color: Colors.white70),
          ),
          const SizedBox(height: 20),
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [Colors.white, Colors.blue.shade200],
              ),
            ),
            child: Center(
              child: Text(
                _targetAnswer,
                style: TextStyle(
                  fontSize: 64,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue.shade700,
                ),
              ),
            ),
          ),
        ],
      );
    } else if (_currentChallengeType == 1) {
      // Count: Show apples
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Có bao nhiêu quả?',
            style: TextStyle(fontSize: 20, color: Colors.white70),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: List.generate(
              int.parse(_targetAnswer),
                  (index) => const Icon(Icons.apple, size: 50, color: Colors.red),
            ),
          ),
        ],
      );
    } else {
      // Color: Show color
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Đây là màu gì?',
            style: TextStyle(fontSize: 20, color: Colors.white70),
          ),
          const SizedBox(height: 20),
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: _colors[_targetAnswer],
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 4),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 10,
                ),
              ],
            ),
          ),
        ],
      );
    }
  }

  Widget _buildOptions() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: _options.map((option) {
        final isSelected = _selectedAnswer == option;
        final isCorrect = option == _targetAnswer;
        final color = isSelected ? (isCorrect ? Colors.green : Colors.red) : Colors.white;

        return ElevatedButton(
          onPressed: _selectedAnswer == null ? () => _checkAnswer(option) : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            padding: const EdgeInsets.all(20),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
          ),
          child: Text(
            option,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: isSelected ? Colors.white : Colors.pink.shade700,
            ),
          ),
        );
      }).toList(),
    );
  }
}