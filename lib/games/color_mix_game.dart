import 'package:flutter/material.dart';
import 'dart:math';

class ColorMixGame extends StatefulWidget {
  const ColorMixGame({Key? key}) : super(key: key);

  @override
  State<ColorMixGame> createState() => _ColorMixGameState();
}

class _ColorMixGameState extends State<ColorMixGame> {
  final Random _random = Random();
  int _score = 0;
  int _round = 1;

  String _targetColorName = '';
  Color _targetColor = Colors.white;
  List<String> _requiredColors = [];
  List<String> _selectedColors = [];

  final Map<String, Color> _availableColors = {
    'Đỏ': Colors.red,
    'Vàng': Colors.yellow,
    'Xanh dương': Colors.blue,
  };

  final Map<String, List<String>> _mixRules = {
    'Cam': ['Đỏ', 'Vàng'],
    'Tím': ['Đỏ', 'Xanh dương'],
    'Xanh lá': ['Vàng', 'Xanh dương'],
  };

  final Map<String, Color> _resultColors = {
    'Cam': Colors.orange,
    'Tím': Colors.purple,
    'Xanh lá': Colors.green,
  };

  @override
  void initState() {
    super.initState();
    _generateRound();
  }

  void _generateRound() {
    final targets = _mixRules.keys.toList();
    _targetColorName = targets[_random.nextInt(targets.length)];
    _targetColor = _resultColors[_targetColorName]!;
    _requiredColors = _mixRules[_targetColorName]!;
    _selectedColors = [];
    setState(() {});
  }

  void _selectColor(String colorName) {
    if (_selectedColors.length < 2 && !_selectedColors.contains(colorName)) {
      setState(() => _selectedColors.add(colorName));

      if (_selectedColors.length == 2) {
        _checkAnswer();
      }
    }
  }

  void _checkAnswer() {
    final isCorrect = _selectedColors.toSet().containsAll(_requiredColors) &&
        _requiredColors.toSet().containsAll(_selectedColors);

    if (isCorrect) {
      setState(() {
        _score += 10;
        _round++;
      });

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          title: const Text('✅ Chính xác!'),
          content: Text('Bạn đã pha được màu $_targetColorName!'),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                if (_round <= 10) {
                  _generateRound();
                } else {
                  _showCompletionDialog();
                }
              },
              child: const Text('Tiếp tục'),
            ),
          ],
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('❌ Sai rồi, thử lại!'),
          duration: Duration(seconds: 1),
        ),
      );
      Future.delayed(const Duration(milliseconds: 1000), () {
        setState(() => _selectedColors.clear());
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
            colors: [Color(0xFFFF9800), Color(0xFFFFB74D)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              const SizedBox(height: 20),
              const Text(
                '🎨 Pha màu',
                style: TextStyle(fontSize: 28, color: Colors.white, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 30),
              // Target color
              Container(
                padding: const EdgeInsets.all(20),
                margin: const EdgeInsets.symmetric(horizontal: 40),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Column(
                  children: [
                    const Text(
                      'Hãy pha màu:',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        color: _targetColor,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.grey, width: 3),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _targetColorName,
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              // Selected colors
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildColorSlot(0),
                  const SizedBox(width: 20),
                  const Icon(Icons.add, size: 40, color: Colors.white),
                  const SizedBox(width: 20),
                  _buildColorSlot(1),
                ],
              ),
              const Spacer(),
              // Available colors
              Padding(
                padding: const EdgeInsets.all(30),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: _availableColors.entries.map((entry) {
                    return GestureDetector(
                      onTap: () => _selectColor(entry.key),
                      child: Column(
                        children: [
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: entry.value,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 3),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.2),
                                  blurRadius: 8,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            entry.key,
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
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
            'Vòng $_round/10 | Điểm: $_score',
            style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _buildColorSlot(int index) {
    final hasColor = _selectedColors.length > index;

    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        color: hasColor ? _availableColors[_selectedColors[index]] : Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 3),
      ),
      child: hasColor
          ? null
          : const Center(
        child: Icon(Icons.question_mark, size: 40, color: Colors.grey),
      ),
    );
  }
}