import 'package:flutter/material.dart';
import '../games/letter_find_game.dart';
import '../games/letter_memory_game.dart';
import '../games/letter_trace_game.dart';
import '../games/number_count_game.dart';
import '../games/number_order_game.dart';
import '../games/number_match_game.dart';
import '../games/color_basket_game.dart';
import '../games/color_mix_game.dart';
import '../games/color_match_game.dart';
import '../games/animal_sound_game.dart';
import '../games/animal_match_game.dart';
import '../games/animal_habitat_game.dart';
import '../games/mix_challenge_game.dart';

class GameScreen extends StatelessWidget {
  const GameScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF667eea), Color(0xFF764ba2)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 20),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white, size: 30),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Text(
                    '🎮 Trò Chơi',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  padding: const EdgeInsets.all(20),
                  crossAxisSpacing: 15,
                  mainAxisSpacing: 15,
                  children: [
                    _buildChallengeCard(
                      context,
                      icon: '📝',
                      title: 'Thử thách\nChữ cái',
                      color: const Color(0xFF4CAF50),
                      onTap: () => _showLetterChallenges(context),
                    ),
                    _buildChallengeCard(
                      context,
                      icon: '🔢',
                      title: 'Thử thách\nCon số',
                      color: const Color(0xFF2196F3),
                      onTap: () => _showNumberChallenges(context),
                    ),
                    _buildChallengeCard(
                      context,
                      icon: '🎨',
                      title: 'Thử thách\nMàu sắc',
                      color: const Color(0xFFFF9800),
                      onTap: () => _showColorChallenges(context),
                    ),
                    _buildChallengeCard(
                      context,
                      icon: '🐾',
                      title: 'Thử thách\nĐộng vật',
                      color: const Color(0xFF9C27B0),
                      onTap: () => _showAnimalChallenges(context),
                    ),
                    _buildChallengeCard(
                      context,
                      icon: '⭐',
                      title: 'Siêu nhân\nTổng hợp',
                      color: const Color(0xFFE91E63),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const MixChallengeGame(),
                        ),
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

  Widget _buildChallengeCard(
      BuildContext context, {
        required String icon,
        required String title,
        required Color color,
        required VoidCallback onTap,
      }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  icon,
                  style: const TextStyle(fontSize: 40),
                ),
              ),
            ),
            const SizedBox(height: 15),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showLetterChallenges(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(25),
            topRight: Radius.circular(25),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 20),
            const Text(
              '📝 Thử thách Chữ cái',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF4CAF50),
              ),
            ),
            const SizedBox(height: 20),
            _buildGameOption(
              context,
              icon: '🎯',
              title: 'Game 1: Tìm chữ',
              description: 'Nghe và tìm đúng chữ cái',
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const LetterFindGame(),
                  ),
                );
              },
            ),
            _buildGameOption(
              context,
              icon: '🃏',
              title: 'Game 2: Ghép đôi',
              description: 'Tìm các cặp chữ giống nhau',
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const LetterMemoryGame(),
                  ),
                );
              },
            ),
            _buildGameOption(
              context,
              icon: '✏️',
              title: 'Game 3: Viết chữ',
              description: 'Tập viết chữ cái theo nét',
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const LetterTraceGame(),
                  ),
                );
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _showNumberChallenges(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(25),
            topRight: Radius.circular(25),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 20),
            const Text(
              '🔢 Thử thách Con số',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2196F3),
              ),
            ),
            const SizedBox(height: 20),
            _buildGameOption(
              context,
              icon: '🍎',
              title: 'Game 1: Đếm số',
              description: 'Đếm đồ vật và chọn số đúng',
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const NumberCountGame(),
                  ),
                );
              },
            ),
            _buildGameOption(
              context,
              icon: '🔢',
              title: 'Game 2: Sắp xếp số',
              description: 'Sắp xếp các số theo thứ tự',
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const NumberOrderGame(),
                  ),
                );
              },
            ),
            _buildGameOption(
              context,
              icon: '🎲',
              title: 'Game 3: Ghép số',
              description: 'Nối số với số lượng tương ứng',
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const NumberMatchGame(),
                  ),
                );
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _showColorChallenges(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(25),
            topRight: Radius.circular(25),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 20),
            const Text(
              '🎨 Thử thách Màu sắc',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFFFF9800),
              ),
            ),
            const SizedBox(height: 20),
            _buildGameOption(
              context,
              icon: '🧺',
              title: 'Game 1: Thu hoạch',
              description: 'Kéo bóng vào giỏ cùng màu',
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ColorBasketGame(),
                  ),
                );
              },
            ),
            _buildGameOption(
              context,
              icon: '🎨',
              title: 'Game 2: Pha màu',
              description: 'Trộn 2 màu để ra màu mới',
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ColorMixGame(),
                  ),
                );
              },
            ),
            _buildGameOption(
              context,
              icon: '🎯',
              title: 'Game 3: Nối màu',
              description: 'Nối tên màu với màu tương ứng',
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ColorMatchGame(),
                  ),
                );
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _showAnimalChallenges(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(25),
            topRight: Radius.circular(25),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 20),
            const Text(
              '🐾 Thử thách Động vật',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF9C27B0),
              ),
            ),
            const SizedBox(height: 20),
            _buildGameOption(
              context,
              icon: '🔊',
              title: 'Game 1: Tiếng kêu',
              description: 'Nghe tiếng và đoán con vật',
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AnimalSoundGame(),
                  ),
                );
              },
            ),
            _buildGameOption(
              context,
              icon: '🃏',
              title: 'Game 2: Ghép đôi',
              description: 'Tìm các cặp động vật giống nhau',
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AnimalMatchGame(),
                  ),
                );
              },
            ),
            _buildGameOption(
              context,
              icon: '🏡',
              title: 'Game 3: Môi trường sống',
              description: 'Ghép động vật với nơi ở',
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AnimalHabitatGame(),
                  ),
                );
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildGameOption(
      BuildContext context, {
        required String icon,
        required String title,
        required String description,
        required VoidCallback onTap,
      }) {
    return ListTile(
      leading: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          color: Colors.grey[200],
          shape: BoxShape.circle,
        ),
        child: Center(
          child: Text(icon, style: const TextStyle(fontSize: 24)),
        ),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 16,
        ),
      ),
      subtitle: Text(description),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }
}