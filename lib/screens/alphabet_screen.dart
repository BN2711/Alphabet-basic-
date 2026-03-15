import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'numbers_screen.dart';
import 'colors_screen.dart';
import 'animals_screen.dart';
import 'games_screen.dart';

class AlphabetScreen extends StatefulWidget {
  const AlphabetScreen({Key? key}) : super(key: key);

  @override
  State<AlphabetScreen> createState() => _AlphabetScreenState();
}

class _AlphabetScreenState extends State<AlphabetScreen> with WidgetsBindingObserver {
  final AudioPlayer _audioPlayer = AudioPlayer();
  final AudioPlayer _bgmPlayer = AudioPlayer();
  String? _playingLetter;
  int _selectedTab = 0;

  static bool isMusicEnabled = true;
  static String currentBGM = 'bgm1.mp3';
  static double volume = 0.3;

  final List<Map<String, String>> alphabet = [
    {'letter': 'Aa', 'file': 'a.mp3'},
    {'letter': 'Ăă', 'file': 'aa.mp3'},
    {'letter': 'Ââ', 'file': 'aw.mp3'},
    {'letter': 'Bb', 'file': 'b.mp3'},
    {'letter': 'Cc', 'file': 'c.mp3'},
    {'letter': 'Dd', 'file': 'd.mp3'},
    {'letter': 'Đđ', 'file': 'dd.mp3'},
    {'letter': 'Ee', 'file': 'e.mp3'},
    {'letter': 'Êê', 'file': 'ee.mp3'},
    {'letter': 'Gg', 'file': 'g.mp3'},
    {'letter': 'Hh', 'file': 'h.mp3'},
    {'letter': 'Ii', 'file': 'i.mp3'},
    {'letter': 'Kk', 'file': 'k.mp3'},
    {'letter': 'Ll', 'file': 'l.mp3'},
    {'letter': 'Mm', 'file': 'm.mp3'},
    {'letter': 'Nn', 'file': 'n.mp3'},
    {'letter': 'Oo', 'file': 'o.mp3'},
    {'letter': 'Ôô', 'file': 'oo.mp3'},
    {'letter': 'Ơơ', 'file': 'ow.mp3'},
    {'letter': 'Pp', 'file': 'p.mp3'},
    {'letter': 'Qq', 'file': 'q.mp3'},
    {'letter': 'Rr', 'file': 'r.mp3'},
    {'letter': 'Ss', 'file': 's.mp3'},
    {'letter': 'Tt', 'file': 't.mp3'},
    {'letter': 'Uu', 'file': 'u.mp3'},
    {'letter': 'Ưư', 'file': 'uw.mp3'},
    {'letter': 'Vv', 'file': 'v.mp3'},
    {'letter': 'Xx', 'file': 'x.mp3'},
    {'letter': 'Yy', 'file': 'y.mp3'},
  ];

  // Màu gradient cho từng chữ
  final List<List<Color>> gradients = [
    [Color(0xFFFF6B6B), Color(0xFFFF8E8E)], // Đỏ
    [Color(0xFF4ECDC4), Color(0xFF44A08D)], // Xanh ngọc
    [Color(0xFFFFA07A), Color(0xFFFF7F50)], // Cam
    [Color(0xFF667EEA), Color(0xFF764BA2)], // Tím
    [Color(0xFFF093FB), Color(0xFFF5576C)], // Hồng
    [Color(0xFF4FACFE), Color(0xFF00F2FE)], // Xanh dương
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _playBackgroundMusic();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _audioPlayer.dispose();
    _bgmPlayer.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _bgmPlayer.pause();
    } else if (state == AppLifecycleState.resumed) {
      if (isMusicEnabled) _bgmPlayer.resume();
    }
  }

  Future<void> _playBackgroundMusic() async {
    if (!isMusicEnabled) return;
    try {
      await _bgmPlayer.setReleaseMode(ReleaseMode.loop);
      await _bgmPlayer.setVolume(volume);
      await _bgmPlayer.play(AssetSource('audio/bgm/$currentBGM'));
    } catch (e) {
      debugPrint('BGM error: $e');
    }
  }

  Future<void> _playSound(String filename, String letter) async {
    try {
      setState(() => _playingLetter = letter);
      await _audioPlayer.stop();
      await _audioPlayer.play(AssetSource('audio/alphabet_vi/$filename'));

      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) setState(() => _playingLetter = null);
      });
    } catch (e) {
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) setState(() => _playingLetter = null);
      });
    }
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
              _buildHeader(),
              const SizedBox(height: 20),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2, // 2 cột
                    crossAxisSpacing: 15,
                    mainAxisSpacing: 15,
                    childAspectRatio: 1.0, // Hình vuông
                  ),
                  itemCount: alphabet.length,
                  itemBuilder: (context, index) {
                    final item = alphabet[index];
                    final isPlaying = _playingLetter == item['letter'];
                    final gradient = gradients[index % gradients.length];

                    return GestureDetector(
                      onTap: () => _playSound(item['file']!, item['letter']!),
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
                        child: Center(
                          child: Text(
                            item['letter']!,
                            style: TextStyle(
                              fontSize: 56,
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
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: const Text(
        '🎓 Bảng Chữ Cái',
        style: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: Color(0xFF2C3E50),
        ),
      ),
    );
  }

  Widget _buildBottomNav() {
    return BottomNavigationBar(
      currentIndex: _selectedTab,
      onTap: (index) {
        setState(() => _selectedTab = index);

        if (index == 1) {
          Navigator.push(context, MaterialPageRoute(builder: (context) => const NumbersScreen()));
        } else if (index == 2) {
          Navigator.push(context, MaterialPageRoute(builder: (context) => const ColorsScreen()));
        } else if (index == 3) {
          Navigator.push(context, MaterialPageRoute(builder: (context) => const AnimalsScreen()));
        } else if (index == 4) {
          Navigator.push(context, MaterialPageRoute(builder: (context) => const GameScreen()));
        }


      },
      type: BottomNavigationBarType.fixed,
      selectedItemColor: const Color(0xFF667eea),
      unselectedItemColor: Colors.grey,
      selectedFontSize: 12,
      unselectedFontSize: 11,
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.text_fields), label: 'Chữ'),
        BottomNavigationBarItem(icon: Icon(Icons.numbers), label: 'Số'),
        BottomNavigationBarItem(icon: Icon(Icons.palette), label: 'Màu'),
        BottomNavigationBarItem(icon: Icon(Icons.pets), label: 'Vật'),
        BottomNavigationBarItem(icon: Icon(Icons.games), label: 'Game'),
      ],
    );
  }
}