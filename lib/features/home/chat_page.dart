import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ChatPage extends StatefulWidget {
  final String boardId;
  final String boardName;
  const ChatPage({super.key, required this.boardId, required this.boardName});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final _msg = TextEditingController();

  Future<void> _send() async {
    final user = FirebaseAuth.instance.currentUser!;
    final profile = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
    final name = '${profile.data()?['firstName'] ?? ''} ${profile.data()?['lastName'] ?? ''}'.trim();
    if (_msg.text.trim().isEmpty) return;
    await FirebaseFirestore.instance.collection('boards')
      .doc(widget.boardId)
      .collection('messages')
      .add({
        'text': _msg.text.trim(),
        'userId': user.uid,
        'displayName': name.isEmpty ? user.email : name,
        'createdAt': FieldValue.serverTimestamp(),
      });
    _msg.clear();
  }

  @override
  Widget build(BuildContext context) {
    final messagesQuery = FirebaseFirestore.instance
      .collection('boards').doc(widget.boardId)
      .collection('messages')
      .orderBy('createdAt', descending: true);

    return Scaffold(
      appBar: AppBar(title: Text(widget.boardName)),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: messagesQuery.snapshots(),
              builder: (_, snap) {
                if (snap.hasError) return const Center(child: Text('Error loading messages'));
                if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                final msgs = snap.data!.docs;
                return ListView.builder(
                  reverse: true,
                  itemCount: msgs.length,
                  itemBuilder: (_, i) {
                    final m = msgs[i].data() as Map<String, dynamic>;
                    final ts = (m['createdAt'] as Timestamp?)?.toDate();
                    final time = ts == null ? '' : '${ts.hour.toString().padLeft(2,'0')}:${ts.minute.toString().padLeft(2,'0')}';
                    return ListTile(
                      title: Text(m['displayName'] ?? 'Unknown'),
                      subtitle: Text(m['text'] ?? ''),
                      trailing: Text(time),
                    );
                  },
                );
              },
            ),
          ),
          SafeArea(
            child: Row(
              children: [
                Expanded(child: TextField(controller: _msg, decoration: const InputDecoration(contentPadding: EdgeInsets.all(12), hintText: 'Message…'))),
                IconButton(onPressed: _send, icon: const Icon(Icons.send)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
