import 'package:flutter/material.dart';

class AnimalHabitatGame extends StatefulWidget {
  const AnimalHabitatGame({Key? key}) : super(key: key);

  @override
  State<AnimalHabitatGame> createState() => _AnimalHabitatGameState();
}

class _AnimalHabitatGameState extends State<AnimalHabitatGame> {
  int _score = 0;

  final Map<String, String> _correctMatches = {
    '🐟': '💧 Nước',
    '🐕': '🏠 Nhà',
    '🐦': '🌳 Cây',
    '🐄': '🌾 Đồng cỏ',
    '🐵': '🌴 Rừng',
  };

  List<String> _animals = [];
  List<String> _habitats = [];
  Map<String, String?> _matches = {};
  String? _selectedAnimal;

  @override
  void initState() {
    super.initState();
    _generateRound();
  }

  void _generateRound() {
    _animals = _correctMatches.keys.toList();
    _habitats = _correctMatches.values.toList()..shuffle();
    _matches = {};
    _selectedAnimal = null;
    setState(() {});
  }

  void _onTap(dynamic item, bool isAnimal) {
    if (isAnimal) {
      setState(() => _selectedAnimal = item as String);
    } else {
      if (_selectedAnimal != null) {
        setState(() {
          _matches[_selectedAnimal!] = item as String;
          _selectedAnimal = null;
        });
        _checkCompletion();
      }
    }
  }

  void _checkCompletion() {
    if (_matches.length == 5) {
      int correct = 0;
      _matches.forEach((animal, habitat) {
        if (_correctMatches[animal] == habitat) correct++;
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
            colors: [Color(0xFF9C27B0), Color(0xFFBA68C8)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              const SizedBox(height: 20),
              const Text(
                '🏡 Môi trường sống',
                style: TextStyle(fontSize: 24, color: Colors.white, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              const Text(
                'Ghép động vật với nơi ở',
                style: TextStyle(fontSize: 16, color: Colors.white70),
              ),
              const SizedBox(height: 40),
              Expanded(
                child: Row(
                  children: [
                    // Left - Animals
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: _animals.map((animal) => _buildAnimalBox(animal)).toList(),
                      ),
                    ),
                    // Center - Lines
                    SizedBox(
                      width: 80,
                      child: CustomPaint(
                        painter: HabitatLinesPainter(_matches, _animals, _habitats),
                      ),
                    ),
                    // Right - Habitats
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: _habitats.map((habitat) => _buildHabitatBox(habitat)).toList(),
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

  Widget _buildAnimalBox(String animal) {
    final isSelected = _selectedAnimal == animal;
    final isMatched = _matches.containsKey(animal);

    return GestureDetector(
      onTap: isMatched ? null : () => _onTap(animal, true),
      child: Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          color: isMatched ? Colors.green : (isSelected ? Colors.yellow : Colors.white),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.white, width: 3),
        ),
        child: Center(
          child: Text(
            animal,
            style: const TextStyle(fontSize: 48),
          ),
        ),
      ),
    );
  }

  Widget _buildHabitatBox(String habitat) {
    final isMatched = _matches.containsValue(habitat);

    return GestureDetector(
      onTap: () => _onTap(habitat, false),
      child: Container(
        width: 120,
        height: 80,
        decoration: BoxDecoration(
          color: isMatched ? Colors.green.withOpacity(0.3) : Colors.white.withOpacity(0.9),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: isMatched ? Colors.green : Colors.white,
            width: isMatched ? 4 : 3,
          ),
        ),
        child: Center(
          child: Text(
            habitat,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.purple,
            ),
          ),
        ),
      ),
    );
  }
}

class HabitatLinesPainter extends CustomPainter {
  final Map<String, String?> matches;
  final List<String> animals;
  final List<String> habitats;

  HabitatLinesPainter(this.matches, this.animals, this.habitats);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 3.0;

    matches.forEach((animal, habitat) {
      if (habitat != null) {
        final leftIndex = animals.indexOf(animal);
        final rightIndex = habitats.indexOf(habitat);

        final y1 = (size.height / 5) * (leftIndex + 0.5);
        final y2 = (size.height / 5) * (rightIndex + 0.5);

        canvas.drawLine(Offset(0, y1), Offset(size.width, y2), paint);
      }
    });
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}