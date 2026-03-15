import 'package:flutter/material.dart';
import 'dart:math';

class NumberOrderGame extends StatefulWidget {
  const NumberOrderGame({Key? key}) : super(key: key);

  @override
  State<NumberOrderGame> createState() => _NumberOrderGameState();
}

class _NumberOrderGameState extends State<NumberOrderGame> {
  final Random _random = Random();
  List<int> _numbers = [];
  List<int> _correctOrder = [];
  int _score = 0;
  int _round = 1;

  @override
  void initState() {
    super.initState();
    _generateRound();
  }

  void _generateRound() {
    final start = _random.nextInt(6) + 1; // 1-6
    _correctOrder = List.generate(5, (i) => start + i);
    _numbers = [..._correctOrder]..shuffle();
    setState(() {});
  }

  void _checkOrder() {
    bool isCorrect = true;
    for (int i = 0; i < _numbers.length; i++) {
      if (_numbers[i] != _correctOrder[i]) {
        isCorrect = false;
        break;
      }
    }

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
          content: const Text('Bạn đã sắp xếp đúng!'),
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
          content: Text('❌ Chưa đúng, thử lại!'),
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
            colors: [Color(0xFF2196F3), Color(0xFF64B5F6)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              const SizedBox(height: 30),
              const Text(
                '🔢 Sắp xếp số theo thứ tự',
                style: TextStyle(fontSize: 24, color: Colors.white, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 50),
              Expanded(
                child: ReorderableListView(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  onReorder: (oldIndex, newIndex) {
                    setState(() {
                      if (newIndex > oldIndex) newIndex--;
                      final item = _numbers.removeAt(oldIndex);
                      _numbers.insert(newIndex, item);
                    });
                  },
                  children: _numbers.map((number) {
                    return Container(
                      key: ValueKey(number),
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 5,
                          ),
                        ],
                      ),
                      child: ListTile(
                        leading: const Icon(Icons.drag_handle),
                        title: Center(
                          child: Text(
                            number.toString(),
                            style: const TextStyle(
                              fontSize: 48,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF2196F3),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: ElevatedButton(
                  onPressed: _checkOrder,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
                  ),
                  child: const Text(
                    'Kiểm tra',
                    style: TextStyle(fontSize: 24, color: Color(0xFF2196F3)),
                  ),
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