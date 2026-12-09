import 'dart:math';
import 'package:flutter/material.dart';
import '../games/zuga/zuga_menu.dart';
import '../parkour_game.dart';
import '../quiz_game.dart';

class GamesTabScreen extends StatelessWidget {
  const GamesTabScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F051D),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A0B2E),
        toolbarHeight: 50,
        title: const Text(
          'Тоглоомууд',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'ОНЦЛОХ ТОГЛООМ',
              style: TextStyle(
                color: Colors.amberAccent,
                fontWeight: FontWeight.bold,
                fontSize: 12,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 8),
            _GameCardItem(
              title: 'ZUGA: Цанын аялал',
              subtitle: 'Уулын уруу гулгаж, 5 даалгавраа биелүүлээрэй',
              gradientColors: const [Color(0xFF5A189A), Color(0xFFFF6D00)],
              logoType: _GameLogoType.ski,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const HomeMenuScreen()),
              ),
            ),
            const SizedBox(height: 10),
            _GameCardItem(
              title: 'Zuga Parkour',
              subtitle: 'Саадуудыг давхар үсрэлтээр давж, оноо аваарай',
              gradientColors: const [Color(0xFF0E7490), Color(0xFF2563EB)],
              logoType: _GameLogoType.parkour,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ParkourGamePage()),
              ),
            ),
            const SizedBox(height: 10),
            _GameCardItem(
              title: 'Асуулт Хариулт',
              subtitle: '100 асуулт, хугацаа ба комбо онооны сорил',
              gradientColors: const [Color(0xFF7C3AED), Color(0xFFDB2777)],
              logoType: _GameLogoType.quiz,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const QuizGamePage()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum _GameLogoType { ski, parkour, quiz }

class _GameCardItem extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<Color> gradientColors;
  final _GameLogoType logoType;
  final VoidCallback onTap;

  const _GameCardItem({
    required this.title,
    required this.subtitle,
    required this.gradientColors,
    required this.logoType,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: gradientColors,
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
          ),
          child: Row(
            children: [
              _GameLogoBadge(type: logoType),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.play_circle_fill_rounded,
                size: 32,
                color: Colors.white,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GameLogoBadge extends StatelessWidget {
  final _GameLogoType type;

  const _GameLogoBadge({required this.type});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: const Color(0xFF0F051D).withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.25), width: 1.2),
      ),
      child: CustomPaint(
        painter: _GameLogoPainter(type: type),
      ),
    );
  }
}

class _GameLogoPainter extends CustomPainter {
  final _GameLogoType type;

  _GameLogoPainter({required this.type});

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    if (type == _GameLogoType.ski) {
      // Уулын оргил ба цанын зураас
      final Path mountain = Path()
        ..moveTo(w * 0.14, h * 0.78)
        ..lineTo(w * 0.45, h * 0.26)
        ..lineTo(w * 0.65, h * 0.56)
        ..lineTo(w * 0.80, h * 0.36)
        ..lineTo(w * 0.90, h * 0.78)
        ..close();

      canvas.drawPath(
        mountain,
        Paint()..color = Colors.white.withValues(alpha: 0.92),
      );

      // Улбар шар цанын гулгалтын зураас
      final Paint skiLine = Paint()
        ..color = const Color(0xFFFF9E00)
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;

      final Path slope = Path()
        ..moveTo(w * 0.18, h * 0.64)
        ..quadraticBezierTo(w * 0.52, h * 0.82, w * 0.84, h * 0.50);
      canvas.drawPath(slope, skiLine);
    } else if (type == _GameLogoType.parkour) {
      // Хурдны зураасууд + Visor
      final Paint streakPaint = Paint()
        ..color = Colors.cyanAccent
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round;

      canvas.drawLine(Offset(w * 0.16, h * 0.34), Offset(w * 0.36, h * 0.34), streakPaint);
      canvas.drawLine(Offset(w * 0.22, h * 0.50), Offset(w * 0.42, h * 0.50), streakPaint);
      canvas.drawLine(Offset(w * 0.16, h * 0.66), Offset(w * 0.34, h * 0.66), streakPaint);

      final RRect visor = RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.46, h * 0.36, w * 0.36, h * 0.24),
        const Radius.circular(6),
      );
      canvas.drawRRect(visor, Paint()..color = Colors.white);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.56, h * 0.42, w * 0.22, h * 0.11),
          const Radius.circular(3),
        ),
        Paint()..color = const Color(0xFFFF6D00),
      );
    } else {
      // Quiz лого: Оч / Титэм ба "Q" / гэрэлт цагираг
      final Offset center = Offset(w * 0.5, h * 0.52);
      canvas.drawCircle(
        center,
        w * 0.29,
        Paint()
          ..color = Colors.amberAccent
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.8,
      );

      final Paint starPaint = Paint()
        ..color = Colors.white
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round;

      const double rOuter = 7.0;
      const double rInner = 3.0;
      final Path star = Path();
      for (int i = 0; i < 8; i++) {
        final double angle = (i * pi) / 4 - pi / 2;
        final double r = i.isEven ? rOuter : rInner;
        final double x = center.dx + cos(angle) * r;
        final double y = center.dy + sin(angle) * r;
        if (i == 0) {
          star.moveTo(x, y);
        } else {
          star.lineTo(x, y);
        }
      }
      star.close();
      canvas.drawPath(star, Paint()..color = Colors.amberAccent);
      canvas.drawCircle(center, 2.0, starPaint..color = const Color(0xFF7C3AED));
    }
  }

  @override
  bool shouldRepaint(covariant _GameLogoPainter oldDelegate) =>
      oldDelegate.type != type;
}
