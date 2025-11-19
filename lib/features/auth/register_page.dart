import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});
  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _first = TextEditingController();
  final _last = TextEditingController();

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
      email: _email.text.trim(),
      password: _pass.text,
    );
    final uid = cred.user!.uid;
    await FirebaseFirestore.instance.collection('users').doc(uid).set({
      'firstName': _first.text.trim(),
      'lastName': _last.text.trim(),
      'role': 'member',
      'createdAt': FieldValue.serverTimestamp(),
    });
    if (mounted) Navigator.pop(context); // go back to login
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Register')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _form,
          child: ListView(
            children: [
              TextFormField(controller: _first, decoration: const InputDecoration(labelText: 'First name'), validator: (v)=>v!.isEmpty?'Required':null),
              TextFormField(controller: _last,  decoration: const InputDecoration(labelText: 'Last name'),  validator: (v)=>v!.isEmpty?'Required':null),
              TextFormField(controller: _email, decoration: const InputDecoration(labelText: 'Email'), keyboardType: TextInputType.emailAddress, validator: (v)=>v!.contains('@')?null:'Enter a valid email'),
              TextFormField(controller: _pass,  decoration: const InputDecoration(labelText: 'Password'), obscureText: true, validator: (v)=>v!.length>=6?null:'Min 6 chars'),
              const SizedBox(height: 16),
              FilledButton(onPressed: _submit, child: const Text('Create account')),
            ],
          ),
        ),
      ),
    );
  }
}
