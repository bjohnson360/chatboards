import 'package:flutter/material.dart';
import '../features/home/boards_page.dart';
import '../features/home/profile_page.dart';
import '../features/home/settings_page.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(children: [
        const DrawerHeader(child: Text('Chatboards')),
        ListTile(
          leading: const Icon(Icons.forum),
          title: const Text('Message Boards'),
          onTap: ()=>Navigator.pushReplacement(context, MaterialPageRoute(builder: (_)=>const BoardsPage())),
        ),
        ListTile(
          leading: const Icon(Icons.person),
          title: const Text('Profile'),
          onTap: ()=>Navigator.pushReplacement(context, MaterialPageRoute(builder: (_)=>const ProfilePage())),
        ),
        ListTile(
          leading: const Icon(Icons.settings),
          title: const Text('Settings'),
          onTap: ()=>Navigator.pushReplacement(context, MaterialPageRoute(builder: (_)=>const SettingsPage())),
        ),
      ]),
    );
  }
}
