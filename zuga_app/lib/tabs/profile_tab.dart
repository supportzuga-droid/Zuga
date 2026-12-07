import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileTabScreen extends StatefulWidget {
  const ProfileTabScreen({super.key});
  @override
  State<ProfileTabScreen> createState() => _ProfileTabScreenState();
}

class _ProfileTabScreenState extends State<ProfileTabScreen> {
  int highScore = 0, totalDist = 0, totalFlips = 0;
  @override
  void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    setState(() { highScore = p.getInt('highScore') ?? 0; totalDist = p.getInt('totalDist') ?? 0; totalFlips = p.getInt('totalFlips') ?? 0; });
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F051D),
      appBar: AppBar(backgroundColor: const Color(0xFF1A0B2E), title: const Text('Миний Профайл', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
      body: Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const CircleAvatar(radius: 45, backgroundColor: Color(0xFFFF6D00), child: Icon(Icons.person, size: 50, color: Colors.white)),
          const SizedBox(height: 14),
          const Text('Тоглогч #001', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 24),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: const Color(0xFF1A0B2E), borderRadius: BorderRadius.circular(20)),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
              Column(children: [Text('$highScore м', style: const TextStyle(color: Colors.amberAccent, fontSize: 18, fontWeight: FontWeight.bold)), const Text('🏆 Дээд оноо', style: TextStyle(color: Colors.white60, fontSize: 12))]),
              Column(children: [Text('$totalDist м', style: const TextStyle(color: Colors.amberAccent, fontSize: 18, fontWeight: FontWeight.bold)), const Text('🎿 Нийт зай', style: TextStyle(color: Colors.white60, fontSize: 12))]),
              Column(children: [Text('$totalFlips', style: const TextStyle(color: Colors.amberAccent, fontSize: 18, fontWeight: FontWeight.bold)), const Text('🔄 Эргэлт', style: TextStyle(color: Colors.white60, fontSize: 12))]),
            ]),
          ),
        ]),
      ),
    );
  }
}
