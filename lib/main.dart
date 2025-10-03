import 'package:flutter/material.dart';
// NEW: encrypted shared prefs
import 'package:encrypt_shared_preferences/provider.dart';

void main() async {
  // NEW: ensure bindings & initialize the encrypted store with a 16-char key
  WidgetsFlutterBinding.ensureInitialized();
  await EncryptedSharedPreferences.initialize('1234567890ABCDEF'); // 16 chars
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

  // NEW: keys for EncryptedSharedPreferences
  static const _kUserKey = 'saved_username';
  static const _kPassKey = 'saved_password';

  @override
  void initState() {
    super.initState();
    _loginController = TextEditingController();
    _passwordController = TextEditingController();
    _loadSavedCredsIfAny(); // NEW
  }

  @override
  void dispose() {
    _loginController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // NEW: load creds on app start, prefill, and show SnackBar
  Future<void> _loadSavedCredsIfAny() async {
    final store = EncryptedSharedPreferences.getInstance();
    final savedUser = store.getString(_kUserKey);
    final savedPass = store.getString(_kPassKey);

    if (savedUser != null && savedUser.isNotEmpty && savedPass != null && savedPass.isNotEmpty) {
      _loginController.text = savedUser;
      _passwordController.text = savedPass;

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Previous username & password loaded.')),
      );
    }
  }

  // unchanged logic for your image switching
  void _applyPasswordImageLogic(String pwd) {
    setState(() {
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

  Future<void> _onLoginPressed() async {
    // Read current input
    final user = _loginController.text.trim();
    final pwd  = _passwordController.text.trim();

    // keep your icon logic
    _applyPasswordImageLogic(pwd);

    // Show AlertDialog asking to save or not (REQUIRED)
    if (!mounted) return;
    final result = await showDialog<_SaveChoice>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Save login?'),
          content: const Text('Would you like to save your username and password for next time?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, _SaveChoice.no),
              child: const Text('No'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, _SaveChoice.yes),
              child: const Text('Yes'),
            ),
          ],
        );
      },
    );

    final store = EncryptedSharedPreferences.getInstance();

    if (result == _SaveChoice.yes) {
      // Save both strings (REQUIRED)
      store.setString(_kUserKey, user);
      store.setString(_kPassKey, pwd);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Login saved securely.')),
      );
    } else if (result == _SaveChoice.no) {
      // Clear any existing saved data (REQUIRED)
      store.remove(_kUserKey);
      store.remove(_kPassKey);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Saved login cleared.')),
      );
    }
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

              // PASSWORD
              TextField(
                controller: _passwordController,
                decoration: const InputDecoration(
                  labelText: "Password",
                  hintText: "Enter your password",
                  border: OutlineInputBorder(),
                ),
                obscureText: true,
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

              // IMAGE 300x300 with Semantics label
              Semantics(
                label: imageLabel,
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

enum _SaveChoice { yes, no }
