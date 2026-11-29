import 'package:flutter/material.dart';

import '../../core/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../widgets/common.dart';
import 'auth_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    try {
      await register(_nameController.text.trim(), _emailController.text.trim(), _passwordController.text);
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(context, AppRoutes.home, (route) => false);
    } 
    on AuthException catch (e) {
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
                'Hesap oluştur',
                style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800, letterSpacing: -0.6),
              ),
              const SizedBox(height: 24),
              const FieldLabel('Görünen ad'),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(hintText: 'Uygulamada görünecek adın'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Ad gerekli' : null,
              ),
              const SizedBox(height: 14),
              const FieldLabel('E-posta'),
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(hintText: 'ornek@mail.com'),
                validator: (v) =>
                    RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v?.trim() ?? '')
                        ? null
                        : 'Geçerli bir e-posta girin',
              ),
              const SizedBox(height: 14),
              const FieldLabel('Şifre'),
              TextFormField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(hintText: 'En az 8 karakter'),
                validator: (v) =>
                    (v == null || v.length < 8) ? 'Şifre en az 8 karakter olmalı' : null,
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _submit,
                child: const Text('Kayıt ol'),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Zaten hesabın var mı?', style: TextStyle(color: AppColors.muted)),
                  TextButton(
                    onPressed: () => Navigator.pushReplacementNamed(context, AppRoutes.login),
                    child: const Text('Giriş yap'),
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