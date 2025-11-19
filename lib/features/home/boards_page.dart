import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../widgets/app_drawer.dart';
import 'chat_page.dart';

class BoardsPage extends StatelessWidget {
  const BoardsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final boards = FirebaseFirestore.instance
        .collection('boards')
        .orderBy('name');

    return Scaffold(
      appBar: AppBar(title: const Text('Message Boards')),
      drawer: const AppDrawer(),
      body: StreamBuilder<QuerySnapshot>(
        stream: boards.snapshots(),
        builder: (context, snap) {
          if (snap.hasError) return const Center(child: Text('Error loading boards'));
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final docs = snap.data!.docs;
          if (docs.isEmpty) {
            // optional seed UI
            return Center(
              child: TextButton(
                onPressed: () async {
                  final seed = [
                    {'name':'General','icon':'💬'},
                    {'name':'Help','icon':'🛠️'},
                    {'name':'Random','icon':'🎲'},
                  ];
                  final ref = FirebaseFirestore.instance.collection('boards');
                  for (final b in seed) { await ref.add(b); }
                },
                child: const Text('Seed sample boards'),
              ),
            );
          }
          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (_, i) {
              final d = docs[i].data() as Map<String, dynamic>;
              final id = docs[i].id;
              return ListTile(
                leading: Text(d['icon'] ?? '💬', style: const TextStyle(fontSize: 24)),
                title: Text(d['name'] ?? 'Board'),
                trailing: const Icon(Icons.chevron_right),
                onTap: ()=>Navigator.push(context, MaterialPageRoute(builder: (_)=>ChatPage(boardId: id, boardName: d['name']))),
              );
            },
          );
        },
      ),
    );
  }
}
