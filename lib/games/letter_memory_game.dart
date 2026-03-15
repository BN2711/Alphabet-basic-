import 'package:flutter/material.dart';
import 'dart:math';

class LetterMemoryGame extends StatefulWidget {
  const LetterMemoryGame({Key? key}) : super(key: key);

  @override
  State<LetterMemoryGame> createState() => _LetterMemoryGameState();
}

class _LetterMemoryGameState extends State<LetterMemoryGame> {
  final Random _random = Random();
  List<String> _cards = [];
  List<bool> _revealed = [];
  List<bool> _matched = [];
  int? _firstIndex;
  int _score = 0;
  int _moves = 0;
  bool _isChecking = false;

  final List<String> _letters = ['A', 'B', 'C', 'D', 'E', 'G', 'H', 'I'];

  @override
  void initState() {
    super.initState();
    _initGame();
  }

  void _initGame() {
    final selected = (_letters..shuffle()).take(6).toList();
    _cards = [...selected, ...selected]..shuffle();
    _revealed = List.filled(12, false);
    _matched = List.filled(12, false);
    _firstIndex = null;
    setState(() {});
  }

  void _onCardTap(int index) {
    if (_isChecking || _revealed[index] || _matched[index]) return;

    setState(() {
      _revealed[index] = true;
      _moves++;
    });

    if (_firstIndex == null) {
      _firstIndex = index;
    } else {
      _isChecking = true;
      final secondIndex = index;

      if (_cards[_firstIndex!] == _cards[secondIndex]) {
        // Match!
        setState(() {
          _matched[_firstIndex!] = true;
          _matched[secondIndex] = true;
          _score += 10;
        });
        _firstIndex = null;
        _isChecking = false;

        if (_matched.every((m) => m)) _showWinDialog();
      } else {
        // No match
        Future.delayed(const Duration(milliseconds: 800), () {
          if (mounted) {
            setState(() {
              _revealed[_firstIndex!] = false;
              _revealed[secondIndex] = false;
              _firstIndex = null;
              _isChecking = false;
            });
          }
        });
      }
    }
  }

  void _showWinDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('🎉 Hoàn thành!'),
        content: Text('Số bước: $_moves\nĐiểm: $_score'),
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
                _moves = 0;
              });
              _initGame();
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
                '🃏 Tìm cặp giống nhau',
                style: TextStyle(fontSize: 24, color: Colors.white, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.all(20),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  itemCount: 12,
                  itemBuilder: (context, index) => _buildCard(index),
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
            'Bước: $_moves | Điểm: $_score',
            style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _buildCard(int index) {
    final isRevealed = _revealed[index] || _matched[index];

    return GestureDetector(
      onTap: () => _onCardTap(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        decoration: BoxDecoration(
          color: _matched[index] ? Colors.green : (isRevealed ? Colors.white : Colors.blue.shade700),
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 5,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Center(
          child: Text(
            isRevealed ? _cards[index] : '?',
            style: TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.bold,
              color: isRevealed ? Colors.blue.shade700 : Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}