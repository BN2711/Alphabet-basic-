import 'package:flutter/material.dart';
import 'dart:math';

class NumberMatchGame extends StatefulWidget {
  const NumberMatchGame({Key? key}) : super(key: key);

  @override
  State<NumberMatchGame> createState() => _NumberMatchGameState();
}

class _NumberMatchGameState extends State<NumberMatchGame> {
  final Random _random = Random();
  int _score = 0;
  List<int> _leftNumbers = [];
  List<int> _rightNumbers = [];
  Map<int, int?> _matches = {};
  int? _selectedLeft;

  @override
  void initState() {
    super.initState();
    _generateRound();
  }

  void _generateRound() {
    _leftNumbers = [1, 2, 3, 4, 5];
    _rightNumbers = [1, 2, 3, 4, 5]..shuffle();
    _matches = {};
    _selectedLeft = null;
    setState(() {});
  }

  void _onNumberTap(int number, bool isLeft) {
    if (isLeft) {
      setState(() => _selectedLeft = number);
    } else {
      if (_selectedLeft != null) {
        setState(() {
          _matches[_selectedLeft!] = number;
          _selectedLeft = null;
        });
        _checkCompletion();
      }
    }
  }

  void _checkCompletion() {
    if (_matches.length == 5) {
      int correct = 0;
      _matches.forEach((key, value) {
        if (key == value) correct++;
      });

      setState(() => _score = correct * 20);

      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(correct == 5 ? '🎉 Hoàn hảo!' : '✅ Hoàn thành!'),
          content: Text('Bạn đúng $correct/5\nĐiểm: $_score'),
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
                setState(() => _score = 0);
                _generateRound();
              },
              child: const Text('Chơi lại'),
            ),
          ],
        ),
      );
    }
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
              const SizedBox(height: 20),
              const Text(
                '🎲 Ghép số với hình',
                style: TextStyle(fontSize: 24, color: Colors.white, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 40),
              Expanded(
                child: Row(
                  children: [
                    // Left - Numbers
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: _leftNumbers.map((num) => _buildLeftNumber(num)).toList(),
                      ),
                    ),
                    // Center - Lines
                    SizedBox(
                      width: 80,
                      child: CustomPaint(
                        painter: LinesPainter(_matches, _leftNumbers, _rightNumbers),
                      ),
                    ),
                    // Right - Dots
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: _rightNumbers.map((num) => _buildRightDots(num)).toList(),
                      ),
                    ),
                  ],
                ),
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
            'Điểm: $_score',
            style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _buildLeftNumber(int number) {
    final isSelected = _selectedLeft == number;
    final isMatched = _matches.containsKey(number);

    return GestureDetector(
      onTap: isMatched ? null : () => _onNumberTap(number, true),
      child: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          color: isMatched ? Colors.green : (isSelected ? Colors.yellow : Colors.white),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 3),
        ),
        child: Center(
          child: Text(
            number.toString(),
            style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.blue),
          ),
        ),
      ),
    );
  }

  Widget _buildRightDots(int number) {
    final isMatched = _matches.containsValue(number);

    return GestureDetector(
      onTap: () => _onNumberTap(number, false),
      child: Container(
        width: 100,
        height: 60,
        decoration: BoxDecoration(
          color: isMatched ? Colors.green.withOpacity(0.3) : Colors.white.withOpacity(0.3),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.white, width: 2),
        ),
        child: Center(
          child: Wrap(
            spacing: 5,
            runSpacing: 5,
            children: List.generate(
              number,
                  (index) => Container(
                width: 15,
                height: 15,
                decoration: const BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class LinesPainter extends CustomPainter {
  final Map<int, int?> matches;
  final List<int> leftNumbers;
  final List<int> rightNumbers;

  LinesPainter(this.matches, this.leftNumbers, this.rightNumbers);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 3.0;

    matches.forEach((left, right) {
      if (right != null) {
        final leftIndex = leftNumbers.indexOf(left);
        final rightIndex = rightNumbers.indexOf(right);

        final y1 = (size.height / 5) * (leftIndex + 0.5);
        final y2 = (size.height / 5) * (rightIndex + 0.5);

        canvas.drawLine(Offset(0, y1), Offset(size.width, y2), paint);
      }
    });
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}