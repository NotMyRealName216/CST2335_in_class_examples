import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CST2335 Lab – Login Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const LoginPage(title: 'Lab: Login Page'),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, required this.title});
  final String title;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  // Controllers for the two TextFields:
  late final TextEditingController _loginController;
  late final TextEditingController _passwordController;

  // Image source & accessible label (Semantics)
  String imageSource = "images/question-mark.png"; // initial image (Question Mark)
  String imageLabel  = "Question mark icon";

  @override
  void initState() {
    super.initState();
    _loginController = TextEditingController();
    _passwordController = TextEditingController();
  }

  @override
  void dispose() {
    _loginController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onLoginPressed() {
    // Read what the user typed (lab requirement: get the password string on press)
    final String pwd = _passwordController.text.trim();

    setState(() {
      // Lab logic:
      // If "QWERTY123" -> light bulb
      // Else if anything other than "ASDF" -> stop sign
      // (If exactly "ASDF", keep the question mark)
      if (pwd == "QWERTY123") {
        imageSource = "images/light-bulb.png";
        imageLabel  = "Light bulb icon";
      } else if (pwd != "ASDF") {
        imageSource = "images/stop-sign.png";
        imageLabel  = "Stop sign icon";
      } else {
        imageSource = "images/question-mark.png";
        imageLabel  = "Question mark icon";
      }
    });

  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // LOGIN NAME
              TextField(
                controller: _loginController,
                decoration: const InputDecoration(
                  labelText: "Login name",
                  hintText: "Enter your login name",
                  border: OutlineInputBorder(),
                ),
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 16),

              // PASSWORD (obscureText:true per lab)
              TextField(
                controller: _passwordController,
                decoration: const InputDecoration(
                  labelText: "Password",
                  hintText: "Enter your password",
                  border: OutlineInputBorder(),
                ),
                obscureText: true, // <-- required by lab
                onSubmitted: (_) => _onLoginPressed(),
              ),
              const SizedBox(height: 16),

              // LOGIN BUTTON
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _onLoginPressed,
                  child: const Text("Login"),
                ),
              ),
              const SizedBox(height: 24),

              // IMAGE 300x300 with Semantics label (screen reader friendly)
              Semantics(
                label: imageLabel, // <- dynamically describes whichever image is shown
                child: SizedBox(
                  width: 300,
                  height: 300,
                  child: Image.asset(
                    imageSource,
                    fit: BoxFit.contain,
                  ),
                ),
              ),

              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}