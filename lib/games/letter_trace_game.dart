import 'package:flutter/material.dart';
import 'dart:math';

class LetterTraceGame extends StatefulWidget {
  const LetterTraceGame({Key? key}) : super(key: key);

  @override
  State<LetterTraceGame> createState() => _LetterTraceGameState();
}

class _LetterTraceGameState extends State<LetterTraceGame> {
  final Random _random = Random();
  int _score = 0;
  int _round = 1;
  String _currentLetter = 'A';
  List<Offset> _points = [];

  final List<String> _letters = ['A', 'B', 'C', 'D', 'E', 'G', 'H', 'I', 'K', 'M'];

  @override
  void initState() {
    super.initState();
    _generateRound();
  }

  void _generateRound() {
    setState(() {
      _currentLetter = _letters[_random.nextInt(_letters.length)];
      _points.clear();
    });
  }

  void _checkDrawing() {
    if (_points.length > 15) {
      setState(() {
        _score += 10;
        _round++;
      });

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          title: const Text('✅ Tuyệt vời!'),
          content: Text('Bạn đã viết chữ $_currentLetter rất đẹp!'),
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
          content: Text('Hãy vẽ chậm hơn nhé!'),
          duration: Duration(seconds: 1),
        ),
      );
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
            colors: [Color(0xFF4CAF50), Color(0xFF81C784)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              const SizedBox(height: 20),
              const Text(
                '✏️ Viết chữ theo nét',
                style: TextStyle(fontSize: 24, color: Colors.white, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 30),
              // Drawing area with template letter
              Expanded(
                child: Container(
                  margin: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white, width: 3),
                  ),
                  child: Stack(
                    children: [
                      // Template letter (mờ ở giữa)
                      Center(
                        child: Text(
                          _currentLetter,
                          style: TextStyle(
                            fontSize: 200,
                            fontWeight: FontWeight.bold,
                            color: Colors.white.withOpacity(0.3),
                          ),
                        ),
                      ),
                      // Drawing area (phủ toàn bộ)
                      Positioned.fill(
                        child: GestureDetector(
                          onPanStart: (details) {
                            setState(() {
                              _points.add(details.localPosition);
                            });
                          },
                          onPanUpdate: (details) {
                            setState(() {
                              _points.add(details.localPosition);
                            });
                          },
                          onPanEnd: (details) {
                            setState(() {
                              _points.add(Offset.infinite);
                            });
                          },
                          child: CustomPaint(
                            painter: DrawingPainter(_points),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              // Buttons
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton(
                      onPressed: () {
                        setState(() => _points.clear());
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                      ),
                      child: const Text('Xóa', style: TextStyle(fontSize: 18, color: Colors.green)),
                    ),
                    ElevatedButton(
                      onPressed: _checkDrawing,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                      ),
                      child: const Text('Xong', style: TextStyle(fontSize: 18, color: Colors.green)),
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
            'Vòng $_round/10 | Điểm: $_score',
            style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(width: 48),
        ],
      ),
    );
  }
}

class DrawingPainter extends CustomPainter {
  final List<Offset> points;

  DrawingPainter(this.points);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 8.0;

    for (int i = 0; i < points.length - 1; i++) {
      if (points[i] != Offset.infinite && points[i + 1] != Offset.infinite) {
        canvas.drawLine(points[i], points[i + 1], paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}