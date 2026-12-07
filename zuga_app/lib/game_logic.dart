import 'dart:math';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

class AltoStyleGame extends FlameGame {
  final Function(int score, int flips) onGameOver;
  AltoStyleGame({required this.onGameOver});

  double scrollX = 0, currentSpeed = 280, playerY = 0, playerVelocityY = 0, playerAngle = 0, spinRemaining = 0, nextRockX = 700, flipGlowTimer = 0;
  int backflips = 0;
  bool isOnGround = true, isDead = false;
  final List<double> rockPositions = [];

  @override
  Future<void> onLoad() async => playerY = getTerrainHeight(size.x * 0.22);
  double getTerrainHeight(double wx) => size.y * 0.72 + sin(wx * 0.0022) * 85 + sin(wx * 0.0055) * 30;
  double getTerrainSlope(double wx) => atan2(getTerrainHeight(wx + 5) - getTerrainHeight(wx - 5), 10);

  void startAction() {
    if (isDead) return;
    if (isOnGround) {
      // 1 дэх даралт: Уулын уруу ч бай, өгсүүр ч бай 100% шууд үсэрнэ!
      playerVelocityY = -630;
      isOnGround = false;
    } else if (spinRemaining <= 0) {
      // 2 дахь даралт (Зөвхөн агаарт хөөрсөн хойно): 360° бүтэн эргэнэ
      spinRemaining = 2 * pi;
    }
  }

  void endAction() {}

  @override
  void update(double dt) {
    if (isDead) return;
    super.update(dt);
    if (flipGlowTimer > 0) flipGlowTimer -= dt;

    double pwx = scrollX + size.x * 0.22;
    double slope = getTerrainSlope(pwx);
    if (isOnGround) currentSpeed = (290 + sin(slope) * 150).clamp(250, 540);
    scrollX += currentSpeed * dt;
    pwx = scrollX + size.x * 0.22;
    double groundY = getTerrainHeight(pwx);

    if (isOnGround) {
      // Уруудах үед газраас огт хөндийрөхгүй бат наалдаж гулгана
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
          currentSpeed += 90;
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

    if (pwx + size.x > nextRockX) { rockPositions.add(nextRockX); nextRockX += 420 + Random().nextDouble() * 380; }
    rockPositions.removeWhere((rx) => rx < scrollX - 100);
    for (double rx in rockPositions) {
      if (Offset(pwx - rx, playerY - getTerrainHeight(rx)).distance < 24) { isDead = true; onGameOver((scrollX / 15).floor(), backflips); }
    }
  }

  @override
  void render(Canvas canvas) {
    canvas.drawRect(Rect.fromLTWH(0, 0, size.x, size.y), Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF140726), Color(0xFF5A189A), Color(0xFFFF6D00), Color(0xFFFFB703)]).createShader(Rect.fromLTWH(0, 0, size.x, size.y)));
    canvas.drawCircle(Offset(size.x * 0.75, size.y * 0.25), 45, Paint()..color = Colors.white.withOpacity(0.85));
    final hill = Path()..moveTo(0, size.y);
    for (double x = 0; x <= size.x; x += 8) { hill.lineTo(x, getTerrainHeight(scrollX + x)); }
    canvas.drawPath(hill..lineTo(size.x, size.y)..close(), Paint()..color = const Color(0xFF10002B));

    for (double rx in rockPositions) {
      double sx = rx - scrollX, sy = getTerrainHeight(rx);
      canvas.drawPath(Path()..moveTo(sx, sy - 26)..lineTo(sx + 16, sy + 4)..lineTo(sx - 16, sy + 4)..close(), Paint()..color = const Color(0xFF3C096C));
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

    (TextPainter(text: TextSpan(text: 'v3 | ${(scrollX / 15).floor()} м  |  🔄 $backflips', style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)), textDirection: TextDirection.ltr)..layout()).paint(canvas, const Offset(24, 45));
  }
}
