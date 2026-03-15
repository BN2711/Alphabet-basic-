import 'package:flutter/material.dart';
import '../services/tts_service.dart';

class AnimalsScreen extends StatefulWidget {
  const AnimalsScreen({Key? key}) : super(key: key);

  @override
  State<AnimalsScreen> createState() => _AnimalsScreenState();
}

class _AnimalsScreenState extends State<AnimalsScreen> {
  String? _playingAnimal;

  final List<Map<String, String>> animals = [
    {'name': 'Trâu', 'emoji': '🐃'},
    {'name': 'Bò', 'emoji': '🐄'},
    {'name': 'Gà', 'emoji': '🐔'},
    {'name': 'Vịt', 'emoji': '🦆'},
    {'name': 'Lợn', 'emoji': '🐷'},
    {'name': 'Chó', 'emoji': '🐕'},
    {'name': 'Mèo', 'emoji': '🐈'},
    {'name': 'Cá', 'emoji': '🐟'},
    {'name': 'Voi', 'emoji': '🐘'},
    {'name': 'Hổ', 'emoji': '🐯'},
    {'name': 'Khỉ', 'emoji': '🐵'},
    {'name': 'Rắn', 'emoji': '🐍'},
    {'name': 'Rùa', 'emoji': '🐢'},
    {'name': 'Ếch', 'emoji': '🐸'},
    {'name': 'Cua', 'emoji': '🦀'},
    {'name': 'Bướm', 'emoji': '🦋'},
    {'name': 'Ong', 'emoji': '🐝'},
    {'name': 'Chuột', 'emoji': '🐭'},
    {'name': 'Thỏ', 'emoji': '🐰'},
    {'name': 'Chim', 'emoji': '🐦'},
  ];

  final List<List<Color>> gradients = [
    [Color(0xFFFF6B6B), Color(0xFFFF8E8E)],
    [Color(0xFF4ECDC4), Color(0xFF44A08D)],
    [Color(0xFFFFA07A), Color(0xFFFF7F50)],
    [Color(0xFF667EEA), Color(0xFF764BA2)],
    [Color(0xFFF093FB), Color(0xFFF5576C)],
    [Color(0xFF4FACFE), Color(0xFF00F2FE)],
    [Color(0xFFFFD89B), Color(0xFFFF8A5B)],
    [Color(0xFFA8E6CF), Color(0xFF7BC8A4)],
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

  Future<void> _playSound(String animalName) async {
    setState(() => _playingAnimal = animalName);
    await TTSService.speak("Con $animalName");

    Future.delayed(const Duration(milliseconds: 1000), () {
      if (mounted) setState(() => _playingAnimal = null);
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
                    '🐾 Động Vật',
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
                  itemCount: animals.length,
                  itemBuilder: (context, index) {
                    final item = animals[index];
                    final isPlaying = _playingAnimal == item['name'];
                    final gradient = gradients[index % gradients.length];

                    return GestureDetector(
                      onTap: () => _playSound(item['name']!),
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
                              item['emoji']!,
                              style: const TextStyle(fontSize: 52),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              item['name']!,
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                shadows: [
                                  Shadow(
                                    blurRadius: 4,
                                    color: Colors.black.withOpacity(0.3),
                                    offset: const Offset(0, 1),
                                  ),
                                ],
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