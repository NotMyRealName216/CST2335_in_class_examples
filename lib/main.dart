import 'package:flutter/material.dart';
import 'package:encrypt_shared_preferences/provider.dart';

import 'DataRepository.dart';
import 'OtherPage.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // IMPORTANT: 16-char key for AES-128
  await EncryptedSharedPreferences.initialize('1234567890ABCDEF');

  // Preload repository so ProfilePage can prefill immediately
  await userRepo.loadData();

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
  late final TextEditingController _loginController;
  late final TextEditingController _passwordController;

  // Image logic kept from your original page
  String imageSource = "images/question-mark.png";
  String imageLabel  = "Question mark icon";

  // Keys for saved creds (separate from repository)
  static const _kUserKey = 'saved_username';
  static const _kPassKey = 'saved_password';

  @override
  void initState() {
    super.initState();
    _loginController = TextEditingController();
    _passwordController = TextEditingController();
    _loadSavedCredsIfAny();
  }

  @override
  void dispose() {
    _loginController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _loadSavedCredsIfAny() async {
    final store = EncryptedSharedPreferences.getInstance();
    final savedUser = store.getString(_kUserKey);
    final savedPass = store.getString(_kPassKey);

    if (savedUser != null && savedUser.isNotEmpty &&
        savedPass != null && savedPass.isNotEmpty) {
      _loginController.text = savedUser;
      _passwordController.text = savedPass;

      if (!mounted) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final messenger = ScaffoldMessenger.of(context);
        messenger.clearSnackBars();
        messenger.showSnackBar(
          const SnackBar(
            content: Text('Previous username & password loaded.'),
            duration: Duration(seconds: 3),
          ),
        );
      });
    }
  }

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
    final user = _loginController.text.trim();
    final pwd  = _passwordController.text.trim();

    _applyPasswordImageLogic(pwd);

    // Demo rule for lab: "ASDF" is correct password
    final isPasswordCorrect = (pwd == "ASDF");

    if (!isPasswordCorrect) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid password. Try "ASDF" for the lab demo.')),
      );
      return;
    }

    // Ask to save credentials (same behaviour you had)
    if (!mounted) return;
    final choice = await showDialog<_SaveChoice>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Save login?'),
        content: const Text('Would you like to save your username and password for next time?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, _SaveChoice.no),  child: const Text('No')),
          TextButton(onPressed: () => Navigator.pop(ctx, _SaveChoice.yes), child: const Text('Yes')),
        ],
      ),
    );

    final store = EncryptedSharedPreferences.getInstance();

    if (choice == _SaveChoice.yes) {
      store.setString(_kUserKey, user);
      store.setString(_kPassKey, pwd);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Login saved securely.')),
        );
      }
    } else if (choice == _SaveChoice.no) {
      store.remove(_kUserKey);
      store.remove(_kPassKey);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Saved login cleared.')),
        );
      }
    }

    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ProfilePage(loginName: user)),
    );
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

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _onLoginPressed,
                  child: const Text("Login"),
                ),
              ),
              const SizedBox(height: 24),

              Semantics(
                label: imageLabel,
                child: SizedBox(
                  width: 300,
                  height: 300,
                  child: Image.asset(imageSource, fit: BoxFit.contain),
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
