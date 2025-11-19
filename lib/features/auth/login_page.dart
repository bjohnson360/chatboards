import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../home/boards_page.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _email = TextEditingController();
  final _pass = TextEditingController();
  String? _error;

  Future<void> _login() async {
    setState(()=>_error=null);
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _email.text.trim(),
        password: _pass.text,
      );
      if (mounted) {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const BoardsPage()));
      }
    } on FirebaseAuthException catch (e) {
      setState(()=>_error=e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            if (_error!=null) Text(_error!, style: const TextStyle(color: Colors.red)),
            TextField(controller: _email, decoration: const InputDecoration(labelText: 'Email')),
            TextField(controller: _pass, decoration: const InputDecoration(labelText: 'Password'), obscureText: true),
            const SizedBox(height: 12),
            FilledButton(onPressed: _login, child: const Text('Sign in')),
            TextButton(
              onPressed: ()=>Navigator.push(context, MaterialPageRoute(builder: (_)=>const RegisterPage())),
              child: const Text('Create an account'),
            ),
          ],
        ),
      ),
    );
  }
}
