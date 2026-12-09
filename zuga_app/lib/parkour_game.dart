import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

class ParkourGamePage extends StatefulWidget {
  const ParkourGamePage({super.key});

  @override
  State<ParkourGamePage> createState() => _ParkourGamePageState();
}

class _ParkourGamePageState extends State<ParkourGamePage>
    with SingleTickerProviderStateMixin {
  late Ticker _ticker;
  final FocusNode _focusNode = FocusNode();
  final Random _random = Random();

  bool isPlaying = false;
  bool isGameOver = false;
  int score = 0;
  int bestScore = 0;
  double gameSpeed = 320.0;

  // Тоглогчийн физик ба анимаци
  double playerY = 0.0;
  double velocityY = 0.0;
  final double gravity = -1800.0;
  final double jumpForce = 680.0;
  int jumpCount = 0;
  final int maxJumps = 2;
  double runAnimTime = 0.0;

  final List<_Obstacle> obstacles = [];
  double spawnTimer = 0.0;
  Duration? _lastTick;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  void _startGame() {
    setState(() {
      isPlaying = true;
      isGameOver = false;
      score = 0;
      gameSpeed = 340.0;
      playerY = 0.0;
      velocityY = 0.0;
      jumpCount = 0;
      runAnimTime = 0.0;
      obstacles.clear();
      spawnTimer = 1.0;
      _lastTick = null;
    });
    if (!_ticker.isActive) {
      _ticker.start();
    }
    _focusNode.requestFocus();
  }

  void _jump() {
    if (!isPlaying && !isGameOver) {
      _startGame();
      return;
    }
    if (isGameOver) return;

    if (jumpCount < maxJumps) {
      setState(() {
        velocityY = jumpCount == 0 ? jumpForce : jumpForce * 0.88;
        jumpCount++;
      });
    }
  }

  void _onTick(Duration elapsed) {
    if (!isPlaying || isGameOver) return;

    final double dt = _lastTick == null
        ? 0.016
        : (elapsed - _lastTick!).inMicroseconds / 1000000.0;
    _lastTick = elapsed;

    final double safeDt = dt.clamp(0.0, 0.05);

    setState(() {
      gameSpeed += 8.0 * safeDt;
      score += (gameSpeed * safeDt * 0.15).round();
      runAnimTime += safeDt * (gameSpeed / 25.0);

      playerY += velocityY * safeDt;
      velocityY += gravity * safeDt;

      if (playerY <= 0) {
        playerY = 0;
        velocityY = 0;
        jumpCount = 0;
      }

      spawnTimer -= safeDt;
      if (spawnTimer <= 0) {
        final bool isHigh = _random.nextBool();
        obstacles.add(
          _Obstacle(
            x: 1.15,
            width: isHigh ? 36 : 48,
            height: isHigh ? 75 : 45,
            isFlying: _random.nextInt(4) == 0,
          ),
        );
        spawnTimer = (1.1 + _random.nextDouble() * 0.9) * (340.0 / gameSpeed);
      }

      const double playerX = 0.18;
      const double playerHeight = 56.0;

      for (int i = obstacles.length - 1; i >= 0; i--) {
        final obs = obstacles[i];
        obs.x -= (gameSpeed / 400.0) * safeDt;

        if (obs.x < -0.2) {
          obstacles.removeAt(i);
          continue;
        }

        final double obsBottom = obs.isFlying ? 55.0 : 0.0;
        final double obsTop = obsBottom + obs.height;
        final double pBottom = playerY;
        final double pTop = playerY + playerHeight;

        final bool xOverlap = (obs.x - playerX).abs() < 0.065;
        final bool yOverlap = pBottom < obsTop - 6 && pTop > obsBottom + 6;

        if (xOverlap && yOverlap) {
          isGameOver = true;
          isPlaying = false;
          if (score > bestScore) {
            bestScore = score;
          }
          _ticker.stop();
          break;
        }
      }
    });
  }

  @override
  void dispose() {
    _ticker.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return KeyboardListener(
      focusNode: _focusNode,
      onKeyEvent: (event) {
        if (event is KeyDownEvent &&
            (event.logicalKey == LogicalKeyboardKey.space ||
                event.logicalKey == LogicalKeyboardKey.arrowUp)) {
          _jump();
        }
      },
      child: GestureDetector(
        onTapDown: (_) => _jump(),
        child: Scaffold(
          backgroundColor: const Color(0xFF0F172A),
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            title: const Text(
              'Zuga Parkour',
              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Center(
                  child: Text(
                    'РЕКОРД: $bestScore',
                    style: const TextStyle(
                      color: Colors.amberAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
            ],
          ),
          body: LayoutBuilder(
            builder: (context, constraints) {
              final double groundHeight = constraints.maxHeight * 0.25;
              final double playerLeft = constraints.maxWidth * 0.18;

              return Stack(
                children: [
                  Positioned.fill(
                    child: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 20,
                    left: 0,
                    right: 0,
                    child: Column(
                      children: [
                        Text(
                          '$score',
                          style: const TextStyle(
                            fontSize: 52,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            letterSpacing: 2,
                          ),
                        ),
                        const Text(
                          'МЕТР / ОНОО',
                          style: TextStyle(color: Colors.white54, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: groundHeight,
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Color(0xFF334155),
                        border: Border(
                          top: BorderSide(color: Colors.cyanAccent, width: 3),
                        ),
                      ),
                    ),
                  ),
                  ...obstacles.map((obs) {
                    return Positioned(
                      left: constraints.maxWidth * obs.x,
                      bottom: groundHeight + (obs.isFlying ? 55.0 : 0.0),
                      child: Container(
                        width: obs.width,
                        height: obs.height,
                        decoration: BoxDecoration(
                          color: obs.isFlying
                              ? Colors.purpleAccent
                              : Colors.redAccent,
                          borderRadius: BorderRadius.circular(6),
                          boxShadow: [
                            BoxShadow(
                              color: (obs.isFlying
                                      ? Colors.purpleAccent
                                      : Colors.redAccent)
                                  .withOpacity(0.5),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                        child: Icon(
                          obs.isFlying ? Icons.bolt : Icons.warning_amber_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    );
                  }),

                  // Шинэчилсэн Паркур Дүр (Runner Character)
                  Positioned(
                    left: playerLeft - 10,
                    bottom: groundHeight + playerY,
                    child: Transform.rotate(
                      angle: jumpCount == 2 ? (runAnimTime * 0.6) : 0.0,
                      child: CustomPaint(
                        size: const Size(54, 62),
                        painter: _ParkourRunnerPainter(
                          animTime: runAnimTime,
                          isJumping: playerY > 0,
                          isDoubleJumping: jumpCount == 2,
                          isGameOver: isGameOver,
                        ),
                      ),
                    ),
                  ),

                  if (!isPlaying)
                    Center(
                      child: Container(
                        padding: const EdgeInsets.all(24),
                        margin: const EdgeInsets.symmetric(horizontal: 32),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E293B).withOpacity(0.95),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.cyanAccent, width: 1.5),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              isGameOver ? 'УНАЧИХЛАА!' : 'ZUGA PARKOUR',
                              style: const TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              isGameOver
                                  ? 'Таны оноо: $score\nДээд рекорд: $bestScore'
                                  : 'Дэлгэц дээр дарж эсвэл SPACE дарж үсэрнэ.\nАгаарт 2 удаа үсрэх (сальто) боломжтой!',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 20),
                            ElevatedButton.icon(
                              onPressed: _startGame,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.cyanAccent,
                                foregroundColor: const Color(0xFF0F172A),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 28,
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              icon: const Icon(Icons.play_arrow),
                              label: Text(
                                isGameOver ? 'ДАХИН ТОГЛОХ' : 'ЭХЛЭХ',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ParkourRunnerPainter extends CustomPainter {
  final double animTime;
  final bool isJumping;
  final bool isDoubleJumping;
  final bool isGameOver;

  _ParkourRunnerPainter({
    required this.animTime,
    required this.isJumping,
    required this.isDoubleJumping,
    required this.isGameOver,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double swing = isJumping ? 0.6 : sin(animTime);
    final double bounce = isJumping ? 0.0 : cos(animTime * 2).abs() * 2.5;

    final Paint bodyPaint = Paint()
      ..color = const Color(0xFF0F172A)
      ..style = PaintingStyle.fill;

    final Paint outlinePaint = Paint()
      ..color = Colors.cyanAccent
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final Paint limbPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 4.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final Paint scarfPaint = Paint()
      ..color = const Color(0xFFFF6D00)
      ..strokeWidth = 4.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // 1. Арын гар
    final Offset shoulder = Offset(28, 25 + bounce);
    final Offset backHand = Offset(
      shoulder.dx - 10 * swing,
      shoulder.dy + 11,
    );
    canvas.drawLine(shoulder, backHand, limbPaint..color = Colors.white60);

    // 2. Арын хөл
    final Offset hip = Offset(25, 40 + bounce);
    final Offset backKnee = Offset(
      hip.dx - 9 * swing,
      hip.dy + 10,
    );
    final Offset backFoot = Offset(
      backKnee.dx - 6 * swing,
      isJumping ? hip.dy + 14 : 60,
    );
    canvas.drawLine(hip, backKnee, limbPaint..color = Colors.white60);
    canvas.drawLine(backKnee, backFoot, limbPaint);

    // 3. Салхинд хийсэх улбар шар ороолт (Zuga өнгө)
    final Path scarfPath = Path()
      ..moveTo(24, 21 + bounce)
      ..quadraticBezierTo(
        10,
        18 + bounce + sin(animTime * 1.5) * 4,
        2,
        23 + bounce + cos(animTime * 1.5) * 5,
      );
    canvas.drawPath(scarfPath, scarfPaint);

    // 4. Их бие (Куртик / Худи)
    final RRect torso = RRect.fromRectAndRadius(
      Rect.fromLTWH(20, 20 + bounce, 14, 22),
      const Radius.circular(6),
    );
    canvas.drawRRect(torso, bodyPaint);
    canvas.drawRRect(torso, outlinePaint);

    // 5. Толгой ба Нүд (Visor)
    final Offset headCenter = Offset(29, 11 + bounce);
    canvas.drawCircle(headCenter, 8.5, bodyPaint);
    canvas.drawCircle(headCenter, 8.5, outlinePaint);

    // Гэрэлтдэг нүдний шил / Visor
    final Paint visorPaint = Paint()
      ..color = isGameOver ? Colors.redAccent : Colors.cyanAccent
      ..style = PaintingStyle.fill;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(29, 8.5 + bounce, 7.5, 4.5),
        const Radius.circular(2),
      ),
      visorPaint,
    );

    // 6. Урд хөл
    final Offset frontKnee = Offset(
      hip.dx + 10 * swing,
      isJumping ? hip.dy + 6 : hip.dy + 10,
    );
    final Offset frontFoot = Offset(
      frontKnee.dx + 5 * swing,
      isJumping ? hip.dy + 15 : 60,
    );
    canvas.drawLine(hip, frontKnee, limbPaint..color = Colors.white);
    canvas.drawLine(frontKnee, frontFoot, limbPaint);

    // 7. Урд гар
    final Offset frontHand = Offset(
      shoulder.dx + 11 * swing,
      isJumping ? shoulder.dy - 4 : shoulder.dy + 10,
    );
    canvas.drawLine(shoulder, frontHand, limbPaint..color = Colors.cyanAccent);
  }

  @override
  bool shouldRepaint(covariant _ParkourRunnerPainter oldDelegate) => true;
}

class _Obstacle {
  double x;
  final double width;
  final double height;
  final bool isFlying;

  _Obstacle({
    required this.x,
    required this.width,
    required this.height,
    this.isFlying = false,
  });
}
