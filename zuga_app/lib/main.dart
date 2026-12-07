import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';
import 'auth_screen.dart';
import 'tabs/feed_tab.dart';
import 'tabs/chats_tab.dart';
import 'tabs/games_tab.dart';
import 'tabs/profile_tab.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.web);
  runApp(const MaterialApp(debugShowCheckedModeBanner: false, home: AuthGate()));
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (_, snap) => snap.hasData ? const MainAppShell() : const AuthScreen(),
    );
  }
}

class MainAppShell extends StatefulWidget {
  const MainAppShell({super.key});
  @override
  State<MainAppShell> createState() => _MainAppShellState();
}

class _MainAppShellState extends State<MainAppShell> {
  int _idx = 0;
  final _pages = const [FeedTabScreen(), ChatsTabScreen(), GamesTabScreen(), ProfileTabScreen()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_idx],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: const Color(0xFF1A0B2E),
        selectedItemColor: const Color(0xFFFF6D00),
        unselectedItemColor: Colors.white54,
        currentIndex: _idx,
        onTap: (i) => setState(() => _idx = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.newspaper_rounded), label: 'Мэдээ'),
          BottomNavigationBarItem(icon: Icon(Icons.chat_bubble_rounded), label: 'Чат'),
          BottomNavigationBarItem(icon: Icon(Icons.sports_esports_rounded), label: 'Тоглоом'),
          BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: 'Профайл'),
        ],
      ),
    );
  }
}
