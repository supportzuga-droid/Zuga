import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FeedTabScreen extends StatelessWidget {
  const FeedTabScreen({super.key});

  void _createPost(BuildContext context) {
    final tCtrl = TextEditingController(), bCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1A0B2E),
        title: const Text('Шинэ пост', style: TextStyle(color: Colors.white)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: tCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(hintText: 'Гарчиг...', hintStyle: TextStyle(color: Colors.white38))),
          TextField(controller: bCtrl, maxLines: 3, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(hintText: 'Агуулга...', hintStyle: TextStyle(color: Colors.white38))),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Болих')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFF6D00)),
            onPressed: () async {
              if (tCtrl.text.trim().isNotEmpty && bCtrl.text.trim().isNotEmpty) {
                final uid = FirebaseAuth.instance.currentUser!.uid;
                final u = await FirebaseFirestore.instance.collection('users').doc(uid).get();
                await FirebaseFirestore.instance.collection('posts').add({
                  'authorName': u.data()?['name'] ?? 'Тоглогч',
                  'title': tCtrl.text.trim(),
                  'body': bCtrl.text.trim(),
                  'likes': <String>[],
                  'createdAt': FieldValue.serverTimestamp(),
                });
                if (context.mounted) Navigator.pop(context);
              }
            },
            child: const Text('Нийтлэх', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _openComments(BuildContext context, String postId) {
    final cCtrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A0B2E),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('Сэтгэгдэл', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          SizedBox(
            height: 180,
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('posts').doc(postId).collection('comments').orderBy('createdAt').snapshots(),
              builder: (_, snap) {
                if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                final docs = snap.data!.docs;
                if (docs.isEmpty) return const Center(child: Text('Сэтгэгдэл алга', style: TextStyle(color: Colors.white38)));
                return ListView.builder(itemCount: docs.length, itemBuilder: (_, i) => Text('${docs[i]['authorName']}: ${docs[i]['text']}', style: const TextStyle(color: Colors.white)));
              },
            ),
          ),
          Row(children: [
            Expanded(child: TextField(controller: cCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(hintText: 'Сэтгэгдэл бичих...', hintStyle: TextStyle(color: Colors.white38)))),
            IconButton(
              icon: const Icon(Icons.send, color: Color(0xFFFF6D00)),
              onPressed: () async {
                if (cCtrl.text.trim().isNotEmpty) {
                  final uid = FirebaseAuth.instance.currentUser!.uid;
                  final u = await FirebaseFirestore.instance.collection('users').doc(uid).get();
                  await FirebaseFirestore.instance.collection('posts').doc(postId).collection('comments').add({'authorName': u.data()?['name'] ?? 'Тоглогч', 'text': cCtrl.text.trim(), 'createdAt': FieldValue.serverTimestamp()});
                  cCtrl.clear();
                }
              },
            ),
          ]),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return Scaffold(
      backgroundColor: const Color(0xFF0F051D),
      appBar: AppBar(backgroundColor: const Color(0xFF1A0B2E), title: const Text('ZUGA Мэдээ', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
      floatingActionButton: FloatingActionButton(backgroundColor: const Color(0xFFFF6D00), onPressed: () => _createPost(context), child: const Icon(Icons.edit, color: Colors.white)),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('posts').orderBy('createdAt', descending: true).limit(30).snapshots(),
        builder: (_, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final docs = snap.data!.docs;
          if (docs.isEmpty) return const Center(child: Text('Одоогоор пост алга', style: TextStyle(color: Colors.white54)));
          return ListView.builder(
            padding: const EdgeInsets.all(14),
            itemCount: docs.length,
            itemBuilder: (_, i) {
              final doc = docs[i];
              final p = doc.data() as Map<String, dynamic>;
              final likes = List<String>.from(p['likes'] ?? []);
              final liked = likes.contains(uid);
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: const Color(0xFF1A0B2E), borderRadius: BorderRadius.circular(16)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(p['authorName'] ?? 'Тоглогч', style: const TextStyle(color: Colors.amberAccent, fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text(p['title'] ?? '', style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text(p['body'] ?? '', style: const TextStyle(color: Colors.white70)),
                  const SizedBox(height: 12),
                  Row(children: [
                    GestureDetector(onTap: () => doc.reference.update({'likes': liked ? FieldValue.arrayRemove([uid]) : FieldValue.arrayUnion([uid])}), child: Row(children: [Icon(liked ? Icons.favorite : Icons.favorite_border, color: liked ? Colors.pinkAccent : Colors.white54, size: 20), const SizedBox(width: 4), Text('${likes.length}', style: const TextStyle(color: Colors.white70))])),
                    const SizedBox(width: 24),
                    GestureDetector(onTap: () => _openComments(context, doc.id), child: const Row(children: [Icon(Icons.chat_bubble_outline, color: Colors.white54, size: 19), SizedBox(width: 4), Text('Сэтгэгдэл', style: TextStyle(color: Colors.white70))])),
                  ]),
                ]),
              );
            },
          );
        },
      ),
    );
  }
}
