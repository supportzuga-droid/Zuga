import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'game_logic.dart';

void main() => runApp(const MaterialApp(debugShowCheckedModeBanner: false, home: HomeMenuScreen()));

class HomeMenuScreen extends StatefulWidget {
  const HomeMenuScreen({super.key});
  @override
  State<HomeMenuScreen> createState() => _HomeMenuScreenState();
}

class _HomeMenuScreenState extends State<HomeMenuScreen> {
  int streak = 1, highScore = 0;
  @override
  void initState() { super.initState(); _loadData(); }
  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() { streak = prefs.getInt('streak') ?? 1; highScore = prefs.getInt('highScore') ?? 0; });
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF140726), Color(0xFF5A189A), Color(0xFFFF6D00)])),
        child: SafeArea(
          child: Column(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            Column(children: [
              const Text('ZUGA', style: TextStyle(fontSize: 54, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 10)),
              const SizedBox(height: 12),
              Container(padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8), decoration: BoxDecoration(color: Colors.black38, borderRadius: BorderRadius.circular(20)), child: Text('🔥 $streak өдрийн Streak   |   🏆 Дээд: $highScore м', style: const TextStyle(color: Colors.white, fontSize: 16))),
            ]),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: const Color(0xFF140726), padding: const EdgeInsets.symmetric(horizontal: 55, vertical: 18), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))),
              onPressed: () async { await Navigator.push(context, MaterialPageRoute(builder: (_) => const GameScreen())); _loadData(); },
              child: const Text('ГУЛГАХ', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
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
      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => AlertDialog(
            backgroundColor: const Color(0xFF1A0B2E),
            title: const Text('Гулгалт дууслаа!', style: TextStyle(color: Colors.white)),
            content: Text('Туулсан зай: $finalScore м\nАгаарт эргэлт: $flips удаа', style: const TextStyle(color: Colors.white70)),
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
        onKeyEvent: (event) {
          if (event is KeyDownEvent) game.startAction();
          if (event is KeyUpEvent) game.endAction();
        },
        child: Listener(
          onPointerDown: (_) => game.startAction(),
          onPointerUp: (_) => game.endAction(),
          child: GameWidget(game: game),
        ),
      ),
    );
  }
}
