import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'DataRepository.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key, required this.loginName});
  final String loginName;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late final TextEditingController _firstController;
  late final TextEditingController _lastController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;

  @override
  void initState() {
    super.initState();

    // Seed from repo (repo is loaded in main())
    _firstController = TextEditingController(text: userRepo.firstName);
    _lastController  = TextEditingController(text: userRepo.lastName);
    _phoneController = TextEditingController(text: userRepo.phone);
    _emailController = TextEditingController(text: userRepo.email);

    // Auto-save changes
    _firstController.addListener(_saveAll);
    _lastController.addListener(_saveAll);
    _phoneController.addListener(_saveAll);
    _emailController.addListener(_saveAll);

    // Show SnackBar on arrival
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Welcome Back ${widget.loginName}')),
      );
    });
  }

  @override
  void dispose() {
    _firstController.dispose();
    _lastController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _saveAll() {
    userRepo
      ..firstName = _firstController.text.trim()
      ..lastName  = _lastController.text.trim()
      ..phone     = _digitsOnly(_phoneController.text)
      ..email     = _emailController.text.trim();
    userRepo.saveData(); // fire-and-forget OK for lab
  }

  String _digitsOnly(String s) => s.replaceAll(RegExp(r'[^0-9]'), '');

  Future<void> _launchOrDialog(Uri uri) async {
    final supported = await canLaunchUrl(uri);
    if (!supported) {
      if (!mounted) return;
      await showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Not Supported'),
          content: Text('This device cannot open:\n${uri.toString()}'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK')),
          ],
        ),
      );
      return;
    }
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  void _onCall() {
    final number = _digitsOnly(_phoneController.text);
    if (number.isEmpty) {
      _showFieldNeeded('phone number');
      return;
    }
    _launchOrDialog(Uri.parse('tel:$number'));
  }

  void _onSms() {
    final number = _digitsOnly(_phoneController.text);
    if (number.isEmpty) {
      _showFieldNeeded('phone number');
      return;
    }
    _launchOrDialog(Uri.parse('sms:$number'));
  }

  void _onMail() {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      _showFieldNeeded('email address');
      return;
    }
    final uri = Uri(scheme: 'mailto', path: email);
    _launchOrDialog(uri);
  }

  void _showFieldNeeded(String field) {
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Missing Info'),
        content: Text('Please enter a $field first.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile Page')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Welcome Back ${widget.loginName}',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(height: 16),

              TextField(
                controller: _firstController,
                decoration: const InputDecoration(
                  labelText: 'First Name',
                  border: OutlineInputBorder(),
                ),
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _lastController,
                decoration: const InputDecoration(
                  labelText: 'Last Name',
                  border: OutlineInputBorder(),
                ),
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 12),

              // Phone row: TextField + (call/sms icons side-by-side)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Flexible(
                    child: TextField(
                      controller: _phoneController,
                      decoration: const InputDecoration(
                        labelText: 'Phone Number',
                        hintText: 'e.g., 6135551234',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.next,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed: _onCall,
                        icon: const Icon(Icons.call),
                        tooltip: 'Call',
                      ),
                      const SizedBox(width: 4),
                      IconButton(
                        onPressed: _onSms,
                        icon: const Icon(Icons.sms),
                        tooltip: 'SMS',
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Email row: TextField + (mail icon)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Flexible(
                    child: TextField(
                      controller: _emailController,
                      decoration: const InputDecoration(
                        labelText: 'Email address',
                        hintText: 'name@example.com',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.done,
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: _onMail,
                    icon: const Icon(Icons.mail),
                    tooltip: 'Email',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
