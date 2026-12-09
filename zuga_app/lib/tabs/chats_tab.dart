import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:zuga_app/services/ai_assistant_service.dart';

class ChatsTabScreen extends StatelessWidget {
  const ChatsTabScreen({super.key});

  void _addFriend(BuildContext context, String myUid) {
    final currentUser = FirebaseAuth.instance.currentUser;
    final defaultName = currentUser?.displayName ??
        currentUser?.email?.split('@').first ??
        'Тоглогч';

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

              final docs = snap.data!.docs;
              DocumentSnapshot? myDoc;
              for (final d in docs) {
                if (d.id == myUid) {
                  myDoc = d;
                  break;
                }
              }

              final myData = myDoc?.data() as Map<String, dynamic>?;
              final friends = List<String>.from(myData?['friends'] ?? []);
              final others = docs.where((d) => d.id != myUid).toList();

              if (others.isEmpty) {
                return const Center(
                  child: Text('Өөр тоглогч алга', style: TextStyle(color: Colors.white54)),
                );
              }

              return ListView.builder(
                itemCount: others.length,
                itemBuilder: (_, i) {
                  final u = others[i].data() as Map<String, dynamic>;
                  final isF = friends.contains(others[i].id);
                  return ListTile(
                    title: Text(u['name'] ?? 'Тоглогч', style: const TextStyle(color: Colors.white)),
                    trailing: isF
                        ? const Text('Найз ✓', style: TextStyle(color: Colors.greenAccent))
                        : ElevatedButton(
                            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFF6D00)),
                            onPressed: () async {
                              await FirebaseFirestore.instance
                                  .collection('users')
                                  .doc(myUid)
                                  .set({
                                'name': myData?['name'] ?? defaultName,
                                'friends': FieldValue.arrayUnion([others[i].id]),
                              }, SetOptions(merge: true));
                              await FirebaseFirestore.instance
                                  .collection('users')
                                  .doc(others[i].id)
                                  .set({
                                'friends': FieldValue.arrayUnion([myUid]),
                              }, SetOptions(merge: true));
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
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Эхлээд найз нэмнэ үү!')),
        );
      }
      return;
    }
    final snap = await FirebaseFirestore.instance
        .collection('users')
        .where(FieldPath.documentId, whereIn: fIds)
        .get();
    final selected = <String>{myUid};
    final gCtrl = TextEditingController();
    if (!context.mounted) return;
    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          backgroundColor: const Color(0xFF1A0B2E),
          title: const Text('Групп чат', style: TextStyle(color: Colors.white)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: gCtrl,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  hintText: 'Группийн нэр...',
                  hintStyle: TextStyle(color: Colors.white38),
                ),
              ),
              ...snap.docs.map(
                (d) => CheckboxListTile(
                  title: Text(d['name'] ?? 'Тоглогч', style: const TextStyle(color: Colors.white)),
                  value: selected.contains(d.id),
                  onChanged: (v) => setS(() => v! ? selected.add(d.id) : selected.remove(d.id)),
                ),
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFF6D00)),
              onPressed: () async {
                if (gCtrl.text.trim().isNotEmpty && selected.length > 1) {
                  await FirebaseFirestore.instance.collection('chats').add({
                    'name': gCtrl.text.trim(),
                    'members': selected.toList(),
                  });
                  if (ctx.mounted) Navigator.pop(ctx);
                }
              },
              child: const Text('Үүсгэх', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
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
          IconButton(
            icon: const Icon(Icons.person_add, color: Colors.white),
            onPressed: () => _addFriend(context, myUid),
          ),
          IconButton(
            icon: const Icon(Icons.group_add, color: Color(0xFFFF6D00)),
            onPressed: () => _createGroup(context, myUid),
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('chats').where('members', arrayContains: myUid).snapshots(),
        builder: (_, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final docs = snap.data!.docs;
          if (docs.isEmpty) {
            return const Center(
              child: Text('Найз нэмээд групп чат үүсгээрэй!', style: TextStyle(color: Colors.white54)),
            );
          }
          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (_, i) {
              final c = docs[i].data() as Map<String, dynamic>;
              return ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFF5A189A),
                  child: Icon(Icons.group, color: Colors.white),
                ),
                title: Text(
                  c['name'] ?? 'Групп',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => GroupChatScreen(
                      chatId: docs[i].id,
                      chatName: c['name'] ?? 'Групп',
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class GroupChatScreen extends StatefulWidget {
  final String chatId, chatName;
  const GroupChatScreen({super.key, required this.chatId, required this.chatName});

  @override
  State<GroupChatScreen> createState() => _GroupChatScreenState();
}

class _GroupChatScreenState extends State<GroupChatScreen> {
  final TextEditingController _ctrl = TextEditingController();
  bool _isSending = false;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty || _isSending) return;

    final uid = FirebaseAuth.instance.currentUser!.uid;
    _ctrl.clear();
    setState(() => _isSending = true);

    try {
      final u = await FirebaseFirestore.instance.collection('users').doc(uid).get();
      final senderName = u.data()?['name'] ?? 'Тоглогч';
      final messagesRef = FirebaseFirestore.instance
          .collection('chats')
          .doc(widget.chatId)
          .collection('messages');

      await messagesRef.add({
        'senderId': uid,
        'senderName': senderName,
        'text': text,
        'isAi': false,
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (AiAssistantService.isAiMentioned(text)) {
        final aiReply = await AiAssistantService.askZugaAi(
          text,
          senderName: senderName,
        );
        await messagesRef.add({
          'senderId': 'zuga_ai',
          'senderName': 'Zuga AI 🤖',
          'text': aiReply,
          'isAi': true,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
    } finally {
      if (mounted) {
        setState(() => _isSending = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return Scaffold(
      backgroundColor: const Color(0xFF0F051D),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A0B2E),
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(widget.chatName, style: const TextStyle(color: Colors.white)),
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('chats')
                  .doc(widget.chatId)
                  .collection('messages')
                  .orderBy('createdAt')
                  .snapshots(),
              builder: (_, snap) {
                if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                final docs = snap.data!.docs;
                return ListView.builder(
                  padding: const EdgeInsets.all(14),
                  itemCount: docs.length,
                  itemBuilder: (_, i) {
                    final m = docs[i].data() as Map<String, dynamic>;
                    final isMe = m['senderId'] == uid;
                    final isAi = m['isAi'] == true || m['senderId'] == 'zuga_ai';
                    final bubbleColor = isAi
                        ? const Color(0xFF3C096C)
                        : (isMe ? const Color(0xFFFF6D00) : const Color(0xFF240046));
                    return Align(
                      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: bubbleColor,
                          borderRadius: BorderRadius.circular(12),
                          border: isAi ? Border.all(color: Colors.amberAccent.withValues(alpha: 0.6)) : null,
                        ),
                        child: Text('${m['senderName']}: ${m['text']}', style: const TextStyle(color: Colors.white)),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          if (_isSending)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text('Zuga AI бодож байна...', style: TextStyle(color: Colors.amberAccent, fontSize: 12)),
              ),
            ),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _ctrl,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    hintText: 'Мессеж... (@zuga гэж бичээд асуугаарай)',
                    hintStyle: TextStyle(color: Colors.white38),
                    contentPadding: EdgeInsets.all(14),
                  ),
                  onSubmitted: (_) => _sendMessage(),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.send, color: Color(0xFFFF6D00)),
                onPressed: _sendMessage,
              ),
            ],
          ),
        ],
      ),
    );
  }
}