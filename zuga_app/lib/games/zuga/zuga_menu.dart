import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'game_logic.dart';


class Mission {
  final String title, type;
  final int target;
  const Mission(this.title, this.type, this.target);
}

const List<List<Mission>> missionLevels = [
  [
    Mission('Нэг гулгалтаар 200 м туулах', 'single_dist', 200),
    Mission('Нэг гулгалтаар 2 удаа агаарт эргэх', 'single_flip', 2),
    Mission('Нийт 500 м гулгах', 'total_dist', 500),
    Mission('Нийт 5 удаа агаарт эргэх', 'total_flip', 5),
    Mission('Нэг гулгалтаар 350 м туулах', 'single_dist', 350),
  ],
  [
    Mission('Нэг гулгалтаар 500 м туулах', 'single_dist', 500),
    Mission('Нэг гулгалтаар 4 удаа агаарт эргэх', 'single_flip', 4),
    Mission('Нийт 1,500 м гулгах', 'total_dist', 1500),
    Mission('Нийт 12 удаа агаарт эргэх', 'total_flip', 12),
    Mission('Нэг гулгалтаар 800 м туулах', 'single_dist', 800),
  ],
  [
    Mission('Нэг гулгалтаар 1,200 м туулах', 'single_dist', 1200),
    Mission('Нэг гулгалтаар 7 удаа агаарт эргэх', 'single_flip', 7),
    Mission('Нийт 4,000 м гулгах', 'total_dist', 4000),
    Mission('Нийт 25 удаа агаарт эргэх', 'total_flip', 25),
    Mission('2,000 м давж хурд нэмэх', 'single_dist', 2000),
  ],
];

class HomeMenuScreen extends StatefulWidget {
  const HomeMenuScreen({super.key});
  @override
  State<HomeMenuScreen> createState() => _HomeMenuScreenState();
}

class _HomeMenuScreenState extends State<HomeMenuScreen> {
  int streak = 1, highScore = 0, level = 0, totalDist = 0, totalFlips = 0;
  List<bool> completed = [false, false, false, false, false];

  @override
  void initState() { super.initState(); _loadData(); }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      streak = prefs.getInt('streak') ?? 1;
      highScore = prefs.getInt('highScore') ?? 0;
      level = (prefs.getInt('missionLevel') ?? 0) % missionLevels.length;
      totalDist = prefs.getInt('totalDist') ?? 0;
      totalFlips = prefs.getInt('totalFlips') ?? 0;
      completed = List.generate(5, (i) => prefs.getBool('m_$i') ?? false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final currentMissions = missionLevels[level];
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF140726), Color(0xFF5A189A), Color(0xFFFF6D00)])),
        child: SafeArea(
          child: Column(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            Column(children: [
              const Text('ZUGA', style: TextStyle(fontSize: 48, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 10)),
              const SizedBox(height: 8),
              Container(padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8), decoration: BoxDecoration(color: Colors.black38, borderRadius: BorderRadius.circular(20)), child: Text('🔥 $streak өдрийн Streak   |   🏆 Дээд: $highScore м', style: const TextStyle(color: Colors.white, fontSize: 15))),
            ]),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(color: Colors.black45, borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.white24)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('🎯 5 ДААЛГАВАР (Түвшин ${level + 1})', style: const TextStyle(color: Colors.amberAccent, fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 8),
                ...List.generate(5, (i) {
                  final m = currentMissions[i];
                  final isDone = completed[i];
                  String progress = (!isDone && m.type == 'total_dist') ? ' ($totalDist/${m.target})' : ((!isDone && m.type == 'total_flip') ? ' ($totalFlips/${m.target})' : '');
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(children: [
                      Icon(isDone ? Icons.check_circle : Icons.radio_button_unchecked, color: isDone ? Colors.greenAccent : Colors.white54, size: 18),
                      const SizedBox(width: 8),
                      Expanded(child: Text('${m.title}$progress', style: TextStyle(color: isDone ? Colors.white54 : Colors.white, decoration: isDone ? TextDecoration.lineThrough : null, fontSize: 13))),
                    ]),
                  );
                }),
              ]),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: const Color(0xFF140726), padding: const EdgeInsets.symmetric(horizontal: 55, vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))),
              onPressed: () async { await Navigator.push(context, MaterialPageRoute(builder: (_) => const GameScreen())); _loadData(); },
              child: const Text('ГУЛГАХ', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
            ),
          ]),
        ),
      ),
    );
  }
}

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});
  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late AltoStyleGame game;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    game = AltoStyleGame(onGameOver: (finalScore, flips) async {
      final prefs = await SharedPreferences.getInstance();
      if (finalScore > (prefs.getInt('highScore') ?? 0)) await prefs.setInt('highScore', finalScore);
      int totalDist = (prefs.getInt('totalDist') ?? 0) + finalScore;
      int totalFlips = (prefs.getInt('totalFlips') ?? 0) + flips;
      await prefs.setInt('totalDist', totalDist);
      await prefs.setInt('totalFlips', totalFlips);

      int level = (prefs.getInt('missionLevel') ?? 0) % missionLevels.length;
      final currentMissions = missionLevels[level];
      List<bool> completed = List.generate(5, (i) => prefs.getBool('m_$i') ?? false);
      List<String> newlyCompleted = [];

      for (int i = 0; i < 5; i++) {
        if (!completed[i]) {
          final m = currentMissions[i];
          bool passed = (m.type == 'single_dist' && finalScore >= m.target) || (m.type == 'single_flip' && flips >= m.target) || (m.type == 'total_dist' && totalDist >= m.target) || (m.type == 'total_flip' && totalFlips >= m.target);
          if (passed) { completed[i] = true; await prefs.setBool('m_$i', true); newlyCompleted.add(m.title); }
        }
      }

      bool leveledUp = completed.every((c) => c);
      if (leveledUp) {
        await prefs.setInt('missionLevel', level + 1);
        for (int i = 0; i < 5; i++) { await prefs.setBool('m_$i', false); }
      }

      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => AlertDialog(
            backgroundColor: const Color(0xFF1A0B2E),
            title: const Text('Гулгалт дууслаа!', style: TextStyle(color: Colors.white)),
            content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Туулсан зай: $finalScore м\nАгаарт эргэлт: $flips удаа', style: const TextStyle(color: Colors.white70)),
              if (newlyCompleted.isNotEmpty) ...[const SizedBox(height: 12), const Text('🎉 Биелүүлсэн даалгавар:', style: TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold)), ...newlyCompleted.map((t) => Text('✓ $t', style: const TextStyle(color: Colors.white, fontSize: 13)))],
              if (leveledUp) ...[const SizedBox(height: 10), const Text('⭐ Бүх даалгавар биелж шинэ түвшинд орлоо!', style: TextStyle(color: Colors.amberAccent, fontWeight: FontWeight.bold, fontSize: 13))],
            ]),
            actions: [
              TextButton(onPressed: () { Navigator.pop(context); Navigator.pop(context); }, child: const Text('Цэс')),
              ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFF6D00)), onPressed: () { Navigator.pop(context); Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const GameScreen())); }, child: const Text('Дахин гулгах', style: TextStyle(color: Colors.white))),
            ],
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: KeyboardListener(
        focusNode: _focusNode..requestFocus(),
        onKeyEvent: (event) { if (event is KeyDownEvent) game.startAction(); if (event is KeyUpEvent) game.endAction(); },
        child: Listener(onPointerDown: (_) => game.startAction(), onPointerUp: (_) => game.endAction(), child: GameWidget(game: game)),
      ),
    );
  }
}
