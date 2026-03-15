import 'package:flutter/material.dart';
import 'dart:math';

class ColorBasketGame extends StatefulWidget {
  const ColorBasketGame({Key? key}) : super(key: key);

  @override
  State<ColorBasketGame> createState() => _ColorBasketGameState();
}

class _ColorBasketGameState extends State<ColorBasketGame> {
  final Random _random = Random();
  int _score = 0;
  List<BallData> _balls = [];

  final List<BasketData> _baskets = [
    BasketData('Đỏ', Colors.red),
    BasketData('Xanh', Colors.blue),
    BasketData('Vàng', Colors.yellow),
  ];

  @override
  void initState() {
    super.initState();
    _generateBalls();
  }

  void _generateBalls() {
    _balls = List.generate(6, (i) {
      final basket = _baskets[_random.nextInt(_baskets.length)];
      return BallData(i, basket.name, basket.color);
    });
    setState(() {});
  }

  void _onBallAccepted(BallData ball, BasketData basket) {
    if (ball.colorName == basket.name) {
      setState(() {
        _score += 10;
        _balls.remove(ball);
      });

      if (_balls.isEmpty) {
        Future.delayed(const Duration(milliseconds: 500), () {
          _generateBalls();
        });
      }
    } else {
      setState(() => _score = max(0, _score - 5));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('❌ Sai màu rồi!'),
          duration: Duration(milliseconds: 800),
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
            colors: [Color(0xFFFF9800), Color(0xFFFFB74D)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              const SizedBox(height: 20),
              const Text(
                '🧺 Kéo bóng vào giỏ cùng màu',
                style: TextStyle(fontSize: 22, color: Colors.white, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 30),
              // Balls area
              Expanded(
                child: Center(
                  child: Wrap(
                    spacing: 15,
                    runSpacing: 15,
                    children: _balls.map((ball) => _buildDraggableBall(ball)).toList(),
                  ),
                ),
              ),
              // Baskets
              Container(
                height: 150,
                padding: const EdgeInsets.all(20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: _baskets.map((basket) => _buildBasket(basket)).toList(),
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

  Widget _buildDraggableBall(BallData ball) {
    return Draggable<BallData>(
      data: ball,
      feedback: _buildBall(ball.color, 70, 0.7),
      childWhenDragging: _buildBall(ball.color, 60, 0.3),
      child: _buildBall(ball.color, 60, 1.0),
    );
  }

  Widget _buildBall(Color color, double size, double opacity) {
    return Opacity(
      opacity: opacity,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBasket(BasketData basket) {
    return DragTarget<BallData>(
      onAccept: (ball) => _onBallAccepted(ball, basket),
      builder: (context, candidateData, rejectedData) {
        final isHovering = candidateData.isNotEmpty;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 90,
          height: 100,
          decoration: BoxDecoration(
            color: basket.color.withOpacity(isHovering ? 0.8 : 0.5),
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(15),
              bottomRight: Radius.circular(15),
            ),
            border: Border.all(color: basket.color, width: 3),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                basket.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }
}

class BallData {
  final int id;
  final String colorName;
  final Color color;

  BallData(this.id, this.colorName, this.color);
}

class BasketData {
  final String name;
  final Color color;

  BasketData(this.name, this.color);
}