import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/auth_service.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();

  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _confirm = TextEditingController();

  bool _loading = false;
  bool _obscure1 = true;
  bool _obscure2 = true;

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    _confirm.dispose();
    super.dispose();
  }

  bool _isValidEmail(String v) {
    final s = v.trim();
    final re = RegExp(r'^[\w\.\-]+@([\w\-]+\.)+[\w\-]{2,}$');
    return re.hasMatch(s);
  }

  String _friendlyAuthError(Object e) {
    if (e is FirebaseAuthException) {
      switch (e.code) {
        case 'invalid-email':
          return 'Format email tidak valid. Contoh: nama@gmail.com';
        case 'email-already-in-use':
          return 'Email sudah terdaftar. Silakan login.';
        case 'weak-password':
          return 'Password terlalu lemah. Gunakan minimal 6 karakter.';
        case 'network-request-failed':
          return 'Koneksi internet bermasalah. Coba lagi.';
        default:
          return 'Gagal daftar. Coba lagi.';
      }
    }
    return 'Terjadi kesalahan. Coba lagi.';
  }

  Future<void> _showDialogMsg({
    required String title,
    required String message,
    bool success = false,
  }) async {
    const green = Color(0xFF16A34A);
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: (success ? green : Colors.red).withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                success ? Icons.check_rounded : Icons.error_outline_rounded,
                color: success ? green : Colors.red,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.w900),
              ),
            ),
          ],
        ),
        content: Text(
          message,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.black.withOpacity(0.70),
            height: 1.25,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'OK',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                color: success ? green : Colors.black.withOpacity(0.75),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _register() async {
    FocusScope.of(context).unfocus();

    if (!(_formKey.currentState?.validate() ?? false)) return;

    final auth = context.read<AuthService>();
    setState(() => _loading = true);

    try {
      await auth.registerEmail(_email.text.trim(), _pass.text);

      if (!mounted) return;

      await _showDialogMsg(
        title: 'Berhasil Daftar',
        message: 'Akun kamu sudah dibuat. Silakan login.',
        success: true,
      );

      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      await _showDialogMsg(
        title: 'Gagal Daftar',
        message: _friendlyAuthError(e),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF16A34A);

    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        title: const Text(
          'Daftar Akun',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              green.withOpacity(0.10),
              Colors.white,
              Colors.white,
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: EdgeInsets.only(
                  left: 18,
                  right: 18,
                  top: 18,
                  bottom: 18 + MediaQuery.of(context).viewInsets.bottom,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 460),
                        child: Container(
                          padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                                color: Colors.black.withOpacity(0.06)),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.06),
                                blurRadius: 22,
                                offset: const Offset(0, 12),
                              ),
                            ],
                          ),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Header kecil
                                Row(
                                  children: [
                                    Container(
                                      width: 44,
                                      height: 44,
                                      decoration: BoxDecoration(
                                        color: green.withOpacity(0.10),
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: const Icon(
                                          Icons.person_add_rounded,
                                          color: green),
                                    ),
                                    const SizedBox(width: 12),
                                    const Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Buat akun baru',
                                            style: TextStyle(
                                              fontWeight: FontWeight.w900,
                                              fontSize: 16,
                                            ),
                                          ),
                                          SizedBox(height: 2),
                                          Text(
                                            'Simpan progress belajar & favorit kamu.',
                                            style: TextStyle(
                                              fontWeight: FontWeight.w600,
                                              color: Colors.black54,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 16),

                                // Email
                                TextFormField(
                                  controller: _email,
                                  keyboardType: TextInputType.emailAddress,
                                  textInputAction: TextInputAction.next,
                                  autofillHints: const [AutofillHints.email],
                                  validator: (v) {
                                    final s = (v ?? '').trim();
                                    if (s.isEmpty) return 'Email wajib diisi';
                                    if (!_isValidEmail(s)) {
                                      return 'Format email tidak valid';
                                    }
                                    return null;
                                  },
                                  decoration: InputDecoration(
                                    labelText: 'Email',
                                    prefixIcon: const Icon(Icons.mail_rounded),
                                    filled: true,
                                    fillColor: Colors.black.withOpacity(0.03),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(18),
                                      borderSide: BorderSide.none,
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(18),
                                      borderSide: BorderSide(
                                        color: green.withOpacity(0.6),
                                        width: 1.4,
                                      ),
                                    ),
                                  ),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800),
                                ),

                                const SizedBox(height: 12),

                                // Password
                                TextFormField(
                                  controller: _pass,
                                  obscureText: _obscure1,
                                  textInputAction: TextInputAction.next,
                                  autofillHints: const [
                                    AutofillHints.newPassword
                                  ],
                                  validator: (v) {
                                    final s = (v ?? '');
                                    if (s.trim().isEmpty)
                                      return 'Password wajib diisi';
                                    if (s.length < 6) {
                                      return 'Password minimal 6 karakter';
                                    }
                                    return null;
                                  },
                                  decoration: InputDecoration(
                                    labelText: 'Password',
                                    prefixIcon: const Icon(Icons.lock_rounded),
                                    suffixIcon: IconButton(
                                      tooltip: _obscure1
                                          ? 'Lihat password'
                                          : 'Sembunyikan',
                                      icon: Icon(_obscure1
                                          ? Icons.visibility_rounded
                                          : Icons.visibility_off_rounded),
                                      onPressed: () => setState(
                                          () => _obscure1 = !_obscure1),
                                    ),
                                    filled: true,
                                    fillColor: Colors.black.withOpacity(0.03),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(18),
                                      borderSide: BorderSide.none,
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(18),
                                      borderSide: BorderSide(
                                        color: green.withOpacity(0.6),
                                        width: 1.4,
                                      ),
                                    ),
                                  ),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800),
                                ),

                                const SizedBox(height: 12),

                                // Confirm Password
                                TextFormField(
                                  controller: _confirm,
                                  obscureText: _obscure2,
                                  textInputAction: TextInputAction.done,
                                  validator: (v) {
                                    final s = (v ?? '');
                                    if (s.trim().isEmpty) {
                                      return 'Konfirmasi password wajib diisi';
                                    }
                                    if (s != _pass.text) {
                                      return 'Konfirmasi password tidak sama';
                                    }
                                    return null;
                                  },
                                  onFieldSubmitted: (_) =>
                                      _loading ? null : _register(),
                                  decoration: InputDecoration(
                                    labelText: 'Konfirmasi Password',
                                    prefixIcon:
                                        const Icon(Icons.lock_reset_rounded),
                                    suffixIcon: IconButton(
                                      tooltip: _obscure2
                                          ? 'Lihat password'
                                          : 'Sembunyikan',
                                      icon: Icon(_obscure2
                                          ? Icons.visibility_rounded
                                          : Icons.visibility_off_rounded),
                                      onPressed: () => setState(
                                          () => _obscure2 = !_obscure2),
                                    ),
                                    filled: true,
                                    fillColor: Colors.black.withOpacity(0.03),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(18),
                                      borderSide: BorderSide.none,
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(18),
                                      borderSide: BorderSide(
                                        color: green.withOpacity(0.6),
                                        width: 1.4,
                                      ),
                                    ),
                                  ),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800),
                                ),

                                const SizedBox(height: 16),

                                // Button Daftar
                                SizedBox(
                                  width: double.infinity,
                                  height: 52,
                                  child: FilledButton(
                                    onPressed: _loading ? null : _register,
                                    style: FilledButton.styleFrom(
                                      backgroundColor: green,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(18),
                                      ),
                                    ),
                                    child: _loading
                                        ? const SizedBox(
                                            height: 18,
                                            width: 18,
                                            child: CircularProgressIndicator(
                                                strokeWidth: 2),
                                          )
                                        : const Text(
                                            'Daftar',
                                            style: TextStyle(
                                                fontWeight: FontWeight.w900),
                                          ),
                                  ),
                                ),

                                const SizedBox(height: 12),

                                Text(
                                  'Dengan mendaftar, kamu menyetujui syarat & kebijakan aplikasi.',
                                  style: TextStyle(
                                    color: Colors.black.withOpacity(0.40),
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12,
                                    height: 1.25,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
