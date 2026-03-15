import 'package:flutter/material.dart';
import '../services/tts_service.dart';

class ColorsScreen extends StatefulWidget {
  const ColorsScreen({Key? key}) : super(key: key);

  @override
  State<ColorsScreen> createState() => _ColorsScreenState();
}

class _ColorsScreenState extends State<ColorsScreen> {
  String? _playingColor;

  final List<Map<String, dynamic>> colors = [
    {'name': 'Đỏ', 'color': Color(0xFFE74C3C)},
    {'name': 'Vàng', 'color': Color(0xFFF39C12)},
    {'name': 'Tím', 'color': Color(0xFF9B59B6)},
    {'name': 'Xanh lá', 'color': Color(0xFF27AE60)},
    {'name': 'Xanh dương', 'color': Color(0xFF3498DB)},
    {'name': 'Nâu', 'color': Color(0xFF8B4513)},
    {'name': 'Cam', 'color': Color(0xFFFF6347)},
    {'name': 'Hồng', 'color': Color(0xFFFF69B4)},
    {'name': 'Trắng', 'color': Color(0xFFF5F5F5)},
    {'name': 'Đen', 'color': Color(0xFF2C3E50)},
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

  Future<void> _playSound(String colorName) async {
    setState(() => _playingColor = colorName);
    await TTSService.speak("Màu $colorName");

    Future.delayed(const Duration(milliseconds: 1000), () {
      if (mounted) setState(() => _playingColor = null);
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
                    '🎨 Bảng Màu Sắc',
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
                  itemCount: colors.length,
                  itemBuilder: (context, index) {
                    final item = colors[index];
                    final isPlaying = _playingColor == item['name'];

                    return GestureDetector(
                      onTap: () => _playSound(item['name']!),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        transform: Matrix4.identity()..scale(isPlaying ? 1.1 : 1.0),
                        decoration: BoxDecoration(
                          color: item['color'],
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white,
                            width: 4,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: (item['color'] as Color).withOpacity(isPlaying ? 0.6 : 0.3),
                              blurRadius: isPlaying ? 20 : 10,
                              offset: Offset(0, isPlaying ? 8 : 4),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            item['name']!,
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: _getTextColor(item['color']),
                              shadows: [
                                Shadow(
                                  blurRadius: 4,
                                  color: Colors.black.withOpacity(0.2),
                                  offset: const Offset(0, 1),
                                ),
                              ],
                            ),
                          ),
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

  Color _getTextColor(Color backgroundColor) {
    final luminance = backgroundColor.computeLuminance();
    return luminance > 0.5 ? Colors.black87 : Colors.white;
  }
}