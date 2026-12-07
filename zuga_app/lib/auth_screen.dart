import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool isLogin = true, loading = false;
  final _nameCtrl = TextEditingController(), _emailCtrl = TextEditingController(), _passCtrl = TextEditingController();

  Future<void> _submit() async {
    setState(() => loading = true);
    try {
      if (isLogin) {
        await FirebaseAuth.instance.signInWithEmailAndPassword(email: _emailCtrl.text.trim(), password: _passCtrl.text.trim());
      } else {
        final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(email: _emailCtrl.text.trim(), password: _passCtrl.text.trim());
        await FirebaseFirestore.instance.collection('users').doc(cred.user!.uid).set({
          'uid': cred.user!.uid,
          'name': _nameCtrl.text.trim().isEmpty ? 'Тоглогч' : _nameCtrl.text.trim(),
          'email': _emailCtrl.text.trim(),
          'friends': <String>[],
        });
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Алдаа: $e')));
    }
    if (mounted) setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F051D),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 380),
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('ZUGA', style: TextStyle(fontSize: 44, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 8)),
            const SizedBox(height: 20),
            if (!isLogin) TextField(controller: _nameCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(hintText: 'Таны нэр', hintStyle: TextStyle(color: Colors.white38))),
            const SizedBox(height: 12),
            TextField(controller: _emailCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(hintText: 'Имэйл хаяг', hintStyle: TextStyle(color: Colors.white38))),
            const SizedBox(height: 12),
            TextField(controller: _passCtrl, obscureText: true, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(hintText: 'Нууц үг (6+ тэмдэгт)', hintStyle: TextStyle(color: Colors.white38))),
            const SizedBox(height: 24),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFF6D00), minimumSize: const Size(double.infinity, 48)),
              onPressed: loading ? null : _submit,
              child: Text(isLogin ? 'НЭВТРЭХ' : 'БҮРТГҮҮЛЭХ', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
            TextButton(
              onPressed: () => setState(() => isLogin = !isLogin),
              child: Text(isLogin ? 'Шинэ хэрэглэгч үү? Бүртгүүлэх' : 'Бүртгэлтэй юу? Нэвтрэх', style: const TextStyle(color: Colors.white70)),
            ),
          ]),
        ),
      ),
    );
  }
}
