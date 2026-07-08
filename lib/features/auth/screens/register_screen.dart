import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/validators.dart';
import '../../../providers/auth_provider.dart';
import '../widgets/auth_text_field.dart';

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
  bool _obscure = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final success = await auth.register(
      email: _emailController.text.trim(),
      password: _passwordController.text,
      fullName: _nameController.text.trim(),
    );
    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Registrasi berhasil! Silakan login.'), backgroundColor: AppColors.success),
        );
        Navigator.of(context).pop();
      } else if (auth.errorMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(auth.errorMessage!), backgroundColor: AppColors.error),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Akun')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 16),
                const Text('Buat Akun Baru', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('Isi data diri Anda untuk mendaftar', style: TextStyle(color: Theme.of(context).brightness == Brightness.dark ? AppColors.textSecondaryDark : AppColors.textSecondary)),
                const SizedBox(height: 32),
                AuthTextField(controller: _nameController, label: 'Nama Lengkap', hint: 'Masukkan nama lengkap', prefixIcon: Icons.person_outlined, validator: Validators.fullName),
                const SizedBox(height: 20),
                AuthTextField(controller: _emailController, label: 'Email', hint: 'Masukkan email', prefixIcon: Icons.email_outlined, keyboardType: TextInputType.emailAddress, validator: Validators.email),
                const SizedBox(height: 20),
                AuthTextField(
                  controller: _passwordController, label: 'Password', hint: 'Minimal 6 karakter', prefixIcon: Icons.lock_outlined, obscureText: _obscure, validator: Validators.password,
                  suffixIcon: IconButton(icon: Icon(_obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 20), onPressed: () => setState(() => _obscure = !_obscure)),
                ),
                const SizedBox(height: 32),
                Consumer<AuthProvider>(builder: (_, auth, __) {
                  return SizedBox(
                    height: 52,
                    child: ElevatedButton(
                      onPressed: auth.status == AuthStatus.loading ? null : _register,
                      child: auth.status == AuthStatus.loading
                          ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : const Text('Daftar', style: TextStyle(fontSize: 16)),
                    ),
                  );
                }),
                const SizedBox(height: 16),
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Text('Sudah punya akun? '),
                  TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Masuk')),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
