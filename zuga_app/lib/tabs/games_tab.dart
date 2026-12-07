import 'package:flutter/material.dart';
import '../games/zuga/zuga_menu.dart';

class GamesTabScreen extends StatelessWidget {
  const GamesTabScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F051D),
      appBar: AppBar(backgroundColor: const Color(0xFF1A0B2E), title: const Text('Тоглоомууд', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('ОНЦЛОХ ТОГЛООМ', style: TextStyle(color: Colors.amberAccent, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HomeMenuScreen())),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF5A189A), Color(0xFFFF6D00)]), borderRadius: BorderRadius.circular(20)),
              child: const Row(children: [
                Icon(Icons.downhill_skiing_rounded, size: 48, color: Colors.white),
                SizedBox(width: 16),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('ZUGA: Цанын аялал', style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.bold)),
                  SizedBox(height: 4),
                  Text('Уулын уруу гулгаж, 5 даалгавраа биелүүлээрэй!', style: TextStyle(color: Colors.white70, fontSize: 13)),
                ])),
                Icon(Icons.play_circle_fill, size: 40, color: Colors.white),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}
