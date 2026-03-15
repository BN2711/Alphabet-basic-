import 'package:flutter/material.dart';
import '../services/tts_service.dart';

class NumbersScreen extends StatefulWidget {
  const NumbersScreen({Key? key}) : super(key: key);

  @override
  State<NumbersScreen> createState() => _NumbersScreenState();
}

class _NumbersScreenState extends State<NumbersScreen> {
  String? _playingNumber;

  final List<Map<String, String>> numbers = [
    {'number': '0', 'text': 'Không'},
    {'number': '1', 'text': 'Một'},
    {'number': '2', 'text': 'Hai'},
    {'number': '3', 'text': 'Ba'},
    {'number': '4', 'text': 'Bốn'},
    {'number': '5', 'text': 'Năm'},
    {'number': '6', 'text': 'Sáu'},
    {'number': '7', 'text': 'Bảy'},
    {'number': '8', 'text': 'Tám'},
    {'number': '9', 'text': 'Chín'},
    {'number': '10', 'text': 'Mười'},
  ];

  final List<List<Color>> gradients = [
    [Color(0xFF667EEA), Color(0xFF764BA2)],
    [Color(0xFFFF6B6B), Color(0xFFFF8E8E)],
    [Color(0xFFFFA07A), Color(0xFFFF7F50)],
    [Color(0xFF4FACFE), Color(0xFF00F2FE)],
    [Color(0xFFF093FB), Color(0xFFF5576C)],
    [Color(0xFF4ECDC4), Color(0xFF44A08D)],
  ];

  @override
  void initState() {
    super.initState();
    TTSService.init();
  }

  @override
  void dispose() {
    TTSService.stop();
    super.dispose();
  }

  Future<void> _playSound(String text, String number) async {
    setState(() => _playingNumber = number);
    await TTSService.speak(text);

    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) setState(() => _playingNumber = null);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFF5F7FA), Color(0xFFE8EAF6)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 20),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Color(0xFF2C3E50), size: 30),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Text(
                    '🔢 Bảng Số',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2C3E50),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 15,
                    mainAxisSpacing: 15,
                    childAspectRatio: 1.0,
                  ),
                  itemCount: numbers.length,
                  itemBuilder: (context, index) {
                    final item = numbers[index];
                    final isPlaying = _playingNumber == item['number'];
                    final gradient = gradients[index % gradients.length];

                    return GestureDetector(
                      onTap: () => _playSound(item['text']!, item['number']!),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        transform: Matrix4.identity()..scale(isPlaying ? 1.1 : 1.0),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: gradient,
                          ),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: gradient[0].withOpacity(isPlaying ? 0.6 : 0.3),
                              blurRadius: isPlaying ? 20 : 10,
                              offset: Offset(0, isPlaying ? 8 : 4),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              item['number']!,
                              style: TextStyle(
                                fontSize: 64,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                shadows: [
                                  Shadow(
                                    blurRadius: 8,
                                    color: Colors.black.withOpacity(0.3),
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              item['text']!,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.white.withOpacity(0.9),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}