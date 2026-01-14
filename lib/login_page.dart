import 'package:flutter/material.dart';
import 'dashboard.dart';
import 'session.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final usernameC = TextEditingController();
  final passwordC = TextEditingController();
  String error = '';

  void login() {
    final u = usernameC.text;
    final p = passwordC.text;

    if (u == 'pengurus' && p == '123456') {
      Session.isPengurusBarang = true;
    } else if (u == 'sekretaris' && p == '123456') {
      Session.isPengurusBarang = false;
    } else {
      setState(() => error = 'Username atau password salah');
      return;
    }

        Navigator.pushReplacement(
  context,
  MaterialPageRoute(
    builder: (_) => Dashboard(
  isPengurusBarang: Session.isPengurusBarang,
  ),
  ),
);

  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Login")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: usernameC,
              decoration: const InputDecoration(labelText: "Username"),
            ),
            TextField(
              controller: passwordC,
              obscureText: true,
              decoration: const InputDecoration(labelText: "Password"),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: login,
              child: const Text("Login"),
            ),
            if (error.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(error, style: const TextStyle(color: Colors.red)),
              ),
          ],
        ),
      ),
    );
  }
}
