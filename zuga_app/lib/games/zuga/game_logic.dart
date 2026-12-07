import 'dart:math';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

class _Snowflake {
  double x, y, radius, speed, drift;
  _Snowflake(this.x, this.y, this.radius, this.speed, this.drift);
}

class AltoStyleGame extends FlameGame {
  final Function(int score, int flips) onGameOver;
  AltoStyleGame({required this.onGameOver});

  double scrollX = 0, currentSpeed = 280, playerY = 0, playerVelocityY = 0, playerAngle = 0, spinRemaining = 0, nextRockX = 700, flipGlowTimer = 0, elapsedTime = 0;
  int backflips = 0;
  bool isOnGround = true, isDead = false;
  final List<double> rockPositions = [];
  final List<_Snowflake> snowflakes = [];
  final List<Offset> stars = [];
  final Random _rng = Random();

  @override
  Future<void> onLoad() async {
    playerY = getTerrainHeight(size.x * 0.22);
    for (int i = 0; i < 65; i++) {
      snowflakes.add(_Snowflake(_rng.nextDouble() * 1400, _rng.nextDouble() * 900, 1.5 + _rng.nextDouble() * 2.5, 45 + _rng.nextDouble() * 65, (_rng.nextDouble() - 0.5) * 40));
    }
    for (int i = 0; i < 45; i++) {
      stars.add(Offset(_rng.nextDouble(), _rng.nextDouble() * 0.55));
    }
  }

  double getTerrainHeight(double wx) => size.y * 0.72 + sin(wx * 0.0022) * 85 + sin(wx * 0.0055) * 30;
  double getTerrainSlope(double wx) => atan2(getTerrainHeight(wx + 5) - getTerrainHeight(wx - 5), 10);

  void startAction() {
    if (isDead) return;
    if (isOnGround) {
      playerVelocityY = -630;
      isOnGround = false;
    } else if (spinRemaining <= 0) {
      spinRemaining = 2 * pi;
    }
  }

  void endAction() {}

  @override
  void update(double dt) {
    if (isDead) return;
    super.update(dt);
    elapsedTime += dt;
    if (flipGlowTimer > 0) flipGlowTimer -= dt;

    int distanceMeters = (scrollX / 15).floor();
    int speedLevel = distanceMeters ~/ 2000;
    double speedMultiplier = pow(1.25, speedLevel).toDouble();

    double pwx = scrollX + size.x * 0.22;
    double slope = getTerrainSlope(pwx);
    if (isOnGround) {
      currentSpeed = ((290 + sin(slope) * 150) * speedMultiplier).clamp(250 * speedMultiplier, 540 * speedMultiplier);
    }
    scrollX += currentSpeed * dt;
    pwx = scrollX + size.x * 0.22;
    double groundY = getTerrainHeight(pwx);

    if (isOnGround) {
      playerY = groundY;
      playerVelocityY = 0;
      playerAngle = slope;
    } else {
      playerVelocityY += 1280 * dt;
      playerY += playerVelocityY * dt;

      if (spinRemaining > 0) {
        double step = 10.5 * dt;
        if (step >= spinRemaining) {
          playerAngle -= spinRemaining;
          spinRemaining = 0;
          backflips++;
          currentSpeed += 90 * speedMultiplier;
          flipGlowTimer = 0.8;
        } else {
          playerAngle -= step;
          spinRemaining -= step;
        }
      }

      if (playerY >= groundY) {
        playerY = groundY;
        playerVelocityY = 0;
        isOnGround = true;
        spinRemaining = 0;
        playerAngle = slope;
      }
    }

    for (var s in snowflakes) {
      s.x -= (currentSpeed * 0.35 - s.drift) * dt;
      s.y += s.speed * dt;
      if (s.x < 0) s.x += size.x;
      if (s.x > size.x) s.x -= size.x;
      if (s.y > size.y) { s.y = -5; s.x = _rng.nextDouble() * size.x; }
    }

    if (pwx + size.x > nextRockX) { rockPositions.add(nextRockX); nextRockX += 420 + _rng.nextDouble() * 380; }
    rockPositions.removeWhere((rx) => rx < scrollX - 100);
    for (double rx in rockPositions) {
      if (Offset(pwx - rx, playerY - getTerrainHeight(rx)).distance < 24) { isDead = true; onGameOver((scrollX / 15).floor(), backflips); }
    }
  }

  @override
  void render(Canvas canvas) {
    // 60 секунд (1 минут) тутамд үдшийн бүрий болон шөнийн хооронд солигдоно (0.0 = үдэш, 1.0 = шөнө)
    double nightFactor = (1 - cos(elapsedTime * pi / 60)) / 2;

    final skyColors = [
      Color.lerp(const Color(0xFF140726), const Color(0xFF03010A), nightFactor)!,
      Color.lerp(const Color(0xFF5A189A), const Color(0xFF0D1B2A), nightFactor)!,
      Color.lerp(const Color(0xFFFF6D00), const Color(0xFF1B263B), nightFactor)!,
      Color.lerp(const Color(0xFFFFB703), const Color(0xFF415A77), nightFactor)!,
    ];

    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.x, size.y),
      Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: skyColors).createShader(Rect.fromLTWH(0, 0, size.x, size.y)),
    );

    if (nightFactor > 0.15) {
      final starPaint = Paint()..color = Colors.white.withOpacity((nightFactor * 0.85).clamp(0.0, 1.0));
      for (var st in stars) {
        canvas.drawCircle(Offset(st.dx * size.x, st.dy * size.y), 1.4, starPaint);
      }
    }

    canvas.drawCircle(
      Offset(size.x * 0.75, size.y * 0.25),
      45,
      Paint()..color = Color.lerp(Colors.white.withOpacity(0.85), const Color(0xFFE0FBFC), nightFactor)!,
    );

    final hill = Path()..moveTo(0, size.y);
    for (double x = 0; x <= size.x; x += 8) { hill.lineTo(x, getTerrainHeight(scrollX + x)); }
    canvas.drawPath(hill..lineTo(size.x, size.y)..close(), Paint()..color = Color.lerp(const Color(0xFF10002B), const Color(0xFF080A14), nightFactor)!);

    for (double rx in rockPositions) {
      double sx = rx - scrollX, sy = getTerrainHeight(rx);
      canvas.drawPath(Path()..moveTo(sx, sy - 26)..lineTo(sx + 16, sy + 4)..lineTo(sx - 16, sy + 4)..close(), Paint()..color = Color.lerp(const Color(0xFF3C096C), const Color(0xFF2B2D42), nightFactor)!);
    }

    canvas.save();
    canvas.translate(size.x * 0.22, playerY - 10);
    canvas.rotate(playerAngle);
    if (flipGlowTimer > 0) canvas.drawCircle(const Offset(0, -10), 34, Paint()..color = Colors.amberAccent.withOpacity(0.35 * flipGlowTimer));
    canvas.drawPath(Path()..moveTo(-22, 5)..quadraticBezierTo(-26, 2, -28, -2)..lineTo(-24, 8)..lineTo(24, 8)..lineTo(28, -2)..quadraticBezierTo(26, 2, 22, 5)..close(), Paint()..color = Colors.amberAccent);
    double crouch = isOnGround ? 0 : -4;
    final legPaint = Paint()..color = const Color(0xFF0D0221)..strokeWidth = 4..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(-8, 5), Offset(-4, -5 + crouch), legPaint);
    canvas.drawLine(const Offset(8, 5), Offset(4, -5 + crouch), legPaint);
    canvas.drawPath(Path()..moveTo(-9, -4 + crouch)..lineTo(9, -4 + crouch)..lineTo(5, -22 + crouch)..lineTo(-5, -22 + crouch)..close(), Paint()..color = const Color(0xFF0D0221));
    double w1 = sin(scrollX * 0.06) * 4, w2 = cos(scrollX * 0.06) * 6;
    canvas.drawPath(Path()..moveTo(-3, -21 + crouch)..quadraticBezierTo(-16, -24 + crouch + w1, -28, -19 + crouch + w2)..quadraticBezierTo(-36, -16 + crouch - w1, -44, -22 + crouch + w2), Paint()..color = const Color(0xFFFF2A55)..style = PaintingStyle.stroke..strokeWidth = 5..strokeCap = StrokeCap.round);
    canvas.drawCircle(Offset(0, -26 + crouch), 5, Paint()..color = const Color(0xFF0D0221));
    canvas.drawPath(Path()..moveTo(-11, -28 + crouch)..lineTo(11, -28 + crouch)..lineTo(0, -42 + crouch)..close(), Paint()..color = const Color(0xFF0D0221));
    canvas.drawCircle(Offset(0, -43 + crouch), 2.5, Paint()..color = Colors.amberAccent);
    canvas.restore();

    final snowPaint = Paint()..color = Colors.white.withOpacity(0.75);
    for (var s in snowflakes) {
      canvas.drawCircle(Offset(s.x, s.y), s.radius, snowPaint);
    }

    int distanceMeters = (scrollX / 15).floor();
    double speedMultiplier = pow(1.25, distanceMeters ~/ 2000).toDouble();
    (TextPainter(
      text: TextSpan(
        text: 'v4 | $distanceMeters м  |  🔄 $backflips  |  ⚡ ${speedMultiplier.toStringAsFixed(2)}x',
        style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
      ),
      textDirection: TextDirection.ltr,
    )..layout()).paint(canvas, const Offset(24, 45));
  }
}
