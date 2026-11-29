import 'package:flutter/material.dart';

import '../../core/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../widgets/common.dart';
import 'auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    try {
      await login(_emailController.text.trim(), _passwordController.text);
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(context, AppRoutes.home, (route) => false);
    } on AuthException catch (e) {
      _showMessage(e.message);
    } catch (_) {
      _showMessage('Sunucuya ulaşılamadı');
    }
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            children: [
              
              const Text(
                'Tekrar hoş geldin',
                style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800, letterSpacing: -0.6),
              ),
              
              const SizedBox(height: 6),
              const Text(
                'Hesabına giriş yap.',
                style: TextStyle(fontSize: 16, color: AppColors.muted),
              ),
              
              const SizedBox(height: 28),
              const FieldLabel('E-posta'),
              
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(hintText: 'ornek@mail.com'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'E-posta gerekli' : null,
              ),
              
              const SizedBox(height: 16),
              const FieldLabel('Şifre'),
              
              TextFormField(
                controller: _passwordController,
                obscureText: true,
                validator: (v) => (v == null || v.isEmpty) ? 'Şifre gerekli' : null,
              ),
              
              const SizedBox(height: 24),
              
              FilledButton(
                onPressed: _submit,
                child: const Text('Giriş yap'),
              ),

              const SizedBox(height: 16),
              
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Hesabın yok mu?', style: TextStyle(color: AppColors.muted)),
                  TextButton(
                    onPressed: () => Navigator.pushReplacementNamed(context, AppRoutes.register),
                    child: const Text('Kayıt ol'),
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
