import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'dart:math';

class LetterFindGame extends StatefulWidget {
  const LetterFindGame({Key? key}) : super(key: key);

  @override
  State<LetterFindGame> createState() => _LetterFindGameState();
}

class _LetterFindGameState extends State<LetterFindGame> with SingleTickerProviderStateMixin {
  final AudioPlayer _audioPlayer = AudioPlayer();
  final Random _random = Random();

  late AnimationController _popController;
  int _score = 0;
  int _round = 1;
  String _correctLetter = '';
  List<String> _options = [];
  String? _selectedLetter;
  bool _isPlaying = false;

  final List<String> _allLetters = [
    'A', 'Ă', 'Â', 'B', 'C', 'D', 'Đ', 'E', 'Ê', 'G', 'H', 'I',
    'K', 'L', 'M', 'N', 'O', 'Ô', 'Ơ', 'P', 'Q', 'R', 'S', 'T',
    'U', 'Ư', 'V', 'X', 'Y'
  ];

  @override
  void initState() {
    super.initState();
    _popController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _generateRound();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    _popController.dispose();
    super.dispose();
  }

  void _generateRound() {
    // Chọn chữ đúng
    _correctLetter = _allLetters[_random.nextInt(_allLetters.length)];

    // Tạo 2 chữ sai
    List<String> wrong = [];
    while (wrong.length < 2) {
      String letter = _allLetters[_random.nextInt(_allLetters.length)];
      if (letter != _correctLetter && !wrong.contains(letter)) {
        wrong.add(letter);
      }
    }

    // Trộn lẫn
    _options = [_correctLetter, ...wrong]..shuffle();
    _selectedLetter = null;

    // Phát âm thanh sau 1 giây
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) {
        _playInstruction();
      }
    });

    setState(() {});
  }

  Future<void> _playInstruction() async {
    if (_isPlaying) return;

    setState(() => _isPlaying = true);

    try {
      // Phát "Hãy tìm chữ X"
      final audioFile = _getAudioFileName(_correctLetter);
      await _audioPlayer.play(AssetSource('audio/alphabet_vi/$audioFile'));

      await Future.delayed(const Duration(milliseconds: 1500));
    } catch (e) {
      debugPrint('Error playing audio: $e');
    } finally {
      if (mounted) {
        setState(() => _isPlaying = false);
      }
    }
  }

  String _getAudioFileName(String letter) {
    final Map<String, String> letterToFile = {
      'A': 'a.mp3', 'Ă': 'aw.mp3', 'Â': 'aa.mp3', 'B': 'b.mp3',
      'C': 'c.mp3', 'D': 'd.mp3', 'Đ': 'dd.mp3', 'E': 'e.mp3',
      'Ê': 'ee.mp3', 'G': 'g.mp3', 'H': 'h.mp3', 'I': 'i.mp3',
      'K': 'k.mp3', 'L': 'l.mp3', 'M': 'm.mp3', 'N': 'n.mp3',
      'O': 'o.mp3', 'Ô': 'oo.mp3', 'Ơ': 'ow.mp3', 'P': 'p.mp3',
      'Q': 'q.mp3', 'R': 'r.mp3', 'S': 's.mp3', 'T': 't.mp3',
      'U': 'u.mp3', 'Ư': 'uw.mp3', 'V': 'v.mp3', 'X': 'x.mp3', 'Y': 'y.mp3',
    };
    return letterToFile[letter] ?? 'a.mp3';
  }

  void _selectLetter(String letter) {
    if (_selectedLetter != null) return;

    setState(() => _selectedLetter = letter);

    if (letter == _correctLetter) {
      // Đúng! Bong bóng nổ
      _popController.forward().then((_) {
        _popController.reset();
        setState(() {
          _score += 10;
          _round++;
        });

        Future.delayed(const Duration(milliseconds: 500), () {
          if (_round <= 10) {
            _generateRound();
          } else {
            _showCompletionDialog();
          }
        });
      });
    } else {
      // Sai! Rung lắc
      Future.delayed(const Duration(milliseconds: 800), () {
        setState(() => _selectedLetter = null);
      });
    }
  }

  void _showCompletionDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('🎉 Hoàn thành!'),
        content: Text('Điểm số: $_score/100'),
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
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF4CAF50), Color(0xFF81C784)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white, size: 30),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Column(
                    children: [
                      Text(
                        'Vòng $_round/10',
                        style: const TextStyle(
                          fontSize: 18,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Điểm: $_score',
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.volume_up, color: Colors.white, size: 30),
                    onPressed: _playInstruction,
                  ),
                ],
              ),
              const SizedBox(height: 40),
              const Text(
                '🎯 Hãy tìm chữ',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 20),
              if (_isPlaying)
                const CircularProgressIndicator(color: Colors.white),
              const Spacer(),
              // Bong bóng
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: _options.map((letter) {
                  final isSelected = _selectedLetter == letter;
                  final isCorrect = letter == _correctLetter;
                  final shouldPop = isSelected && isCorrect;

                  return _buildBubble(
                    letter: letter,
                    isSelected: isSelected,
                    isCorrect: isCorrect,
                    shouldPop: shouldPop,
                    onTap: () => _selectLetter(letter),
                  );
                }).toList(),
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBubble({
    required String letter,
    required bool isSelected,
    required bool isCorrect,
    required bool shouldPop,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedBuilder(
        animation: _popController,
        builder: (context, child) {
          if (shouldPop && _popController.value > 0) {
            // Animation nổ
            return Transform.scale(
              scale: 1 + (_popController.value * 2),
              child: Opacity(
                opacity: 1 - _popController.value,
                child: child,
              ),
            );
          }

          if (isSelected && !isCorrect) {
            // Animation rung lắc khi sai
            final shake = sin(_popController.value * pi * 4) * 10;
            return Transform.translate(
              offset: Offset(shake, 0),
              child: child,
            );
          }

          return child!;
        },
        child: Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                Colors.white,
                Colors.blue.shade200,
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Center(
            child: Text(
              letter,
              style: TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.bold,
                color: isSelected && !isCorrect ? Colors.red : Colors.blue.shade700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}