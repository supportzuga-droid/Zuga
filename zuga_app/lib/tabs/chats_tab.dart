import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ChatsTabScreen extends StatelessWidget {
  const ChatsTabScreen({super.key});

  void _addFriend(BuildContext context, String myUid) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1A0B2E),
        title: const Text('Найз нэмэх', style: TextStyle(color: Colors.white)),
        content: SizedBox(
          width: 280,
          height: 220,
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('users').snapshots(),
            builder: (_, snap) {
              if (!snap.hasData) return const Center(child: CircularProgressIndicator());
              final myDoc = snap.data!.docs.firstWhere((d) => d.id == myUid);
              final friends = List<String>.from((myDoc.data() as Map<String, dynamic>)['friends'] ?? []);
              final others = snap.data!.docs.where((d) => d.id != myUid).toList();
              if (others.isEmpty) return const Center(child: Text('Өөр тоглогч алга', style: TextStyle(color: Colors.white54)));
              return ListView.builder(
                itemCount: others.length,
                itemBuilder: (_, i) {
                  final u = others[i].data() as Map<String, dynamic>;
                  final isF = friends.contains(others[i].id);
                  return ListTile(
                    title: Text(u['name'] ?? '', style: const TextStyle(color: Colors.white)),
                    trailing: isF
                        ? const Text('Найз ✓', style: TextStyle(color: Colors.greenAccent))
                        : ElevatedButton(
                            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFF6D00)),
                            onPressed: () async {
                              await FirebaseFirestore.instance.collection('users').doc(myUid).update({'friends': FieldValue.arrayUnion([others[i].id])});
                              await FirebaseFirestore.instance.collection('users').doc(others[i].id).update({'friends': FieldValue.arrayUnion([myUid])});
                            },
                            child: const Text('Нэмэх', style: TextStyle(color: Colors.white)),
                          ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  void _createGroup(BuildContext context, String myUid) async {
    final myDoc = await FirebaseFirestore.instance.collection('users').doc(myUid).get();
    final fIds = List<String>.from(myDoc.data()?['friends'] ?? []);
    if (fIds.isEmpty) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Эхлээд найз нэмнэ үү!')));
      return;
    }
    final snap = await FirebaseFirestore.instance.collection('users').where(FieldPath.documentId, whereIn: fIds).get();
    final selected = <String>{myUid};
    final gCtrl = TextEditingController();
    if (!context.mounted) return;
    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(builder: (ctx, setS) => AlertDialog(
        backgroundColor: const Color(0xFF1A0B2E),
        title: const Text('Групп чат', style: TextStyle(color: Colors.white)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: gCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(hintText: 'Группийн нэр...', hintStyle: TextStyle(color: Colors.white38))),
          ...snap.docs.map((d) => CheckboxListTile(
            title: Text(d['name'], style: const TextStyle(color: Colors.white)),
            value: selected.contains(d.id),
            onChanged: (v) => setS(() => v! ? selected.add(d.id) : selected.remove(d.id)),
          )),
        ]),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFF6D00)),
            onPressed: () async {
              if (gCtrl.text.trim().isNotEmpty && selected.length > 1) {
                await FirebaseFirestore.instance.collection('chats').add({'name': gCtrl.text.trim(), 'members': selected.toList()});
                if (ctx.mounted) Navigator.pop(ctx);
              }
            },
            child: const Text('Үүсгэх', style: TextStyle(color: Colors.white)),
          ),
        ],
      )),
    );
  }

  @override
  Widget build(BuildContext context) {
    final myUid = FirebaseAuth.instance.currentUser!.uid;
    return Scaffold(
      backgroundColor: const Color(0xFF0F051D),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A0B2E),
        title: const Text('Найзуудын Чат', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(icon: const Icon(Icons.person_add, color: Colors.white), onPressed: () => _addFriend(context, myUid)),
          IconButton(icon: const Icon(Icons.group_add, color: Color(0xFFFF6D00)), onPressed: () => _createGroup(context, myUid)),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('chats').where('members', arrayContains: myUid).snapshots(),
        builder: (_, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final docs = snap.data!.docs;
          if (docs.isEmpty) return const Center(child: Text('Найз нэмээд групп чат үүсгээрэй!', style: TextStyle(color: Colors.white54)));
          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (_, i) {
              final c = docs[i].data() as Map<String, dynamic>;
              return ListTile(
                leading: const CircleAvatar(backgroundColor: Color(0xFF5A189A), child: Icon(Icons.group, color: Colors.white)),
                title: Text(c['name'] ?? 'Групп', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => GroupChatScreen(chatId: docs[i].id, chatName: c['name']))),
              );
            },
          );
        },
      ),
    );
  }
}

class GroupChatScreen extends StatelessWidget {
  final String chatId, chatName;
  const GroupChatScreen({super.key, required this.chatId, required this.chatName});

  @override
  Widget build(BuildContext context) {
    final ctrl = TextEditingController();
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return Scaffold(
      backgroundColor: const Color(0xFF0F051D),
      appBar: AppBar(backgroundColor: const Color(0xFF1A0B2E), iconTheme: const IconThemeData(color: Colors.white), title: Text(chatName, style: const TextStyle(color: Colors.white))),
      body: Column(children: [
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('chats').doc(chatId).collection('messages').orderBy('createdAt').snapshots(),
            builder: (_, snap) {
              if (!snap.hasData) return const Center(child: CircularProgressIndicator());
              final docs = snap.data!.docs;
              return ListView.builder(
                padding: const EdgeInsets.all(14),
                itemCount: docs.length,
                itemBuilder: (_, i) {
                  final m = docs[i].data() as Map<String, dynamic>;
                  final isMe = m['senderId'] == uid;
                  return Align(
                    alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: isMe ? const Color(0xFFFF6D00) : const Color(0xFF240046), borderRadius: BorderRadius.circular(12)),
                      child: Text('${m['senderName']}: ${m['text']}', style: const TextStyle(color: Colors.white)),
                    ),
                  );
                },
              );
            },
          ),
        ),
        Row(children: [
          Expanded(child: TextField(controller: ctrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(hintText: 'Мессеж...', hintStyle: TextStyle(color: Colors.white38), contentPadding: EdgeInsets.all(14)))),
          IconButton(
            icon: const Icon(Icons.send, color: Color(0xFFFF6D00)),
            onPressed: () async {
              if (ctrl.text.trim().isNotEmpty) {
                final u = await FirebaseFirestore.instance.collection('users').doc(uid).get();
                await FirebaseFirestore.instance.collection('chats').doc(chatId).collection('messages').add({'senderId': uid, 'senderName': u.data()?['name'] ?? 'Тоглогч', 'text': ctrl.text.trim(), 'createdAt': FieldValue.serverTimestamp()});
                ctrl.clear();
              }
            },
          ),
        ]),
      ]),
    );
  }
}
