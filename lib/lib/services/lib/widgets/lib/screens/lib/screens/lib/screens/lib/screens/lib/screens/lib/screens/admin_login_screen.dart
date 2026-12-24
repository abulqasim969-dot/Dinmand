
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../main.dart';
import '../services/firestore_service.dart';

class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final email = TextEditingController();
  final password = TextEditingController();
  bool busy = false;
  bool hidePassword = true;

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> login() async {
    if (email.text.trim().isEmpty || password.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ای میل اور پاس ورڈ درج کریں')),
      );
      return;
    }

    setState(() => busy = true);

    try {
      final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email.text.trim(),
        password: password.text,
      );

      final user = credential.user;

      if (user == null ||
          !await FirestoreService.instance.isAdmin(user.uid)) {
        await FirebaseAuth.instance.signOut();
        throw Exception('admin-access-denied');
      }

      if (!mounted) return;

      Navigator.pushReplacementNamed(context, '/admin');

    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('لاگ اِن ناکام۔ اکاؤنٹ اور ایڈمن اجازت چیک کریں۔'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ایڈمن لاگ اِن')),
      body: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          const Icon(
            Icons.admin_panel_settings,
            size: 70,
            color: brandTeal,
          ),
          const SizedBox(height: 18),
          const Text(
            'صرف مجاز ایڈمن یہاں داخل ہو سکتا ہے۔',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          TextField(
            controller: email,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'ای میل'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: password,
            obscureText: hidePassword,
            decoration: InputDecoration(
              labelText: 'پاس ورڈ',
              suffixIcon: IconButton(
                onPressed: () =>
                    setState(() => hidePassword = !hidePassword),
                icon: Icon(
                  hidePassword ? Icons.visibility : Icons.visibility_off,
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          ElevatedButton(
            onPressed: busy ? null : login,
            child: Text(
              busy ? 'لاگ اِن ہو رہا ہے...' : 'لاگ اِن کریں',
            ),
          ),
        ],
      ),
    );
  }
}
