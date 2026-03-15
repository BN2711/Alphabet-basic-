import 'package:flutter/material.dart';

class ColorMatchGame extends StatefulWidget {
  const ColorMatchGame({Key? key}) : super(key: key);

  @override
  State<ColorMatchGame> createState() => _ColorMatchGameState();
}

class _ColorMatchGameState extends State<ColorMatchGame> {
  int _score = 0;

  final List<Map<String, dynamic>> _colors = [
    {'name': 'Đỏ', 'color': Colors.red},
    {'name': 'Vàng', 'color': Colors.yellow},
    {'name': 'Xanh lá', 'color': Colors.green},
    {'name': 'Xanh dương', 'color': Colors.blue},
    {'name': 'Cam', 'color': Colors.orange},
  ];

  List<String> _leftNames = [];
  List<Color> _rightColors = [];
  Map<String, Color?> _matches = {};
  String? _selectedName;

  @override
  void initState() {
    super.initState();
    _generateRound();
  }

  void _generateRound() {
    _leftNames = _colors.map((c) => c['name'] as String).toList();
    _rightColors = _colors.map((c) => c['color'] as Color).toList()..shuffle();
    _matches = {};
    _selectedName = null;
    setState(() {});
  }

  void _onTap(dynamic item, bool isName) {
    if (isName) {
      setState(() => _selectedName = item as String);
    } else {
      if (_selectedName != null) {
        setState(() {
          _matches[_selectedName!] = item as Color;
          _selectedName = null;
        });
        _checkCompletion();
      }
    }
  }

  void _checkCompletion() {
    if (_matches.length == 5) {
      int correct = 0;
      _matches.forEach((name, color) {
        final expected = _colors.firstWhere((c) => c['name'] == name)['color'];
        if (color == expected) correct++;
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
            colors: [Color(0xFFFF9800), Color(0xFFFFB74D)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              const SizedBox(height: 20),
              const Text(
                '🎯 Nối tên màu với màu',
                style: TextStyle(fontSize: 24, color: Colors.white, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 40),
              Expanded(
                child: Row(
                  children: [
                    // Left - Color names
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: _leftNames.map((name) => _buildNameBox(name)).toList(),
                      ),
                    ),
                    // Center - Lines
                    SizedBox(
                      width: 80,
                      child: CustomPaint(
                        painter: ColorLinesPainter(_matches, _leftNames, _rightColors),
                      ),
                    ),
                    // Right - Color boxes
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: _rightColors.map((color) => _buildColorBox(color)).toList(),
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

  Widget _buildNameBox(String name) {
    final isSelected = _selectedName == name;
    final isMatched = _matches.containsKey(name);

    return GestureDetector(
      onTap: isMatched ? null : () => _onTap(name, true),
      child: Container(
        width: 120,
        height: 50,
        decoration: BoxDecoration(
          color: isMatched ? Colors.green : (isSelected ? Colors.yellow : Colors.white),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.white, width: 3),
        ),
        child: Center(
          child: Text(
            name,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }

  Widget _buildColorBox(Color color) {
    final isMatched = _matches.containsValue(color);

    return GestureDetector(
      onTap: () => _onTap(color, false),
      child: Container(
        width: 80,
        height: 50,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: isMatched ? Colors.green : Colors.white,
            width: isMatched ? 4 : 3,
          ),
        ),
      ),
    );
  }
}

class ColorLinesPainter extends CustomPainter {
  final Map<String, Color?> matches;
  final List<String> leftNames;
  final List<Color> rightColors;

  ColorLinesPainter(this.matches, this.leftNames, this.rightColors);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 3.0;

    matches.forEach((name, color) {
      if (color != null) {
        final leftIndex = leftNames.indexOf(name);
        final rightIndex = rightColors.indexOf(color);

        final y1 = (size.height / 5) * (leftIndex + 0.5);
        final y2 = (size.height / 5) * (rightIndex + 0.5);

        canvas.drawLine(Offset(0, y1), Offset(size.width, y2), paint);
      }
    });
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}