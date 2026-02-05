import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/auth_service.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _email = TextEditingController();
  final _pass = TextEditingController();

  bool _loading = false;
  bool _obscure = true;

  // tanda error halus (tanpa teks rame)
  bool _emailInvalid = false;
  bool _passInvalid = false;

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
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
        case 'user-not-found':
          return 'Akun tidak ditemukan. Silakan daftar dulu.';
        case 'wrong-password':
          return 'Password salah. Coba lagi.';
        case 'invalid-credential':
          return 'Email atau password salah.';
        case 'too-many-requests':
          return 'Terlalu banyak percobaan. Coba lagi beberapa saat.';
        case 'network-request-failed':
          return 'Koneksi internet bermasalah. Coba lagi.';
        default:
          return 'Login gagal. Coba lagi.';
      }
    }
    return 'Terjadi kesalahan. Coba lagi.';
  }

  Future<void> _showInfoDialog({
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

  // validasi rapi (tanpa teks panjang di bawah field)
  bool _validateInputs() {
    final email = _email.text.trim();
    final pass = _pass.text;

    final emailOk = email.isNotEmpty && _isValidEmail(email);
    final passOk = pass.trim().isNotEmpty && pass.length >= 6;

    setState(() {
      _emailInvalid = !emailOk;
      _passInvalid = !passOk;
    });

    if (!emailOk && !passOk) {
      _showInfoDialog(
        title: 'Data belum valid',
        message:
            'Email dan password belum benar.\nPastikan email valid dan password minimal 6 karakter.',
      );
      return false;
    }

    if (!emailOk) {
      _showInfoDialog(
        title: 'Email tidak valid',
        message: 'Format email tidak benar.\nContoh: nama@gmail.com',
      );
      return false;
    }

    if (!passOk) {
      _showInfoDialog(
        title: 'Password tidak valid',
        message: 'Password wajib diisi dan minimal 6 karakter.',
      );
      return false;
    }

    return true;
  }

  Future<void> _loginEmail() async {
    FocusScope.of(context).unfocus();
    if (!_validateInputs()) return;

    final auth = context.read<AuthService>();
    setState(() => _loading = true);

    try {
      await auth.loginEmail(_email.text.trim(), _pass.text);
    } catch (e) {
      if (!mounted) return;
      await _showInfoDialog(
        title: 'Gagal Login',
        message: _friendlyAuthError(e),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _loginGoogle() async {
    FocusScope.of(context).unfocus();
    final auth = context.read<AuthService>();
    setState(() => _loading = true);

    try {
      await auth.loginGoogle();
    } catch (e) {
      if (!mounted) return;
      await _showInfoDialog(
        title: 'Gagal Login Google',
        message: _friendlyAuthError(e),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _forgotPasswordDialog() async {
    const green = Color(0xFF16A34A);
    final c = TextEditingController(text: _email.text.trim());

    if (!mounted) return;

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text(
          'Lupa Password',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Masukkan email akun kamu, nanti kami kirim link reset password.',
              style: TextStyle(
                color: Colors.black.withOpacity(0.65),
                fontWeight: FontWeight.w600,
                height: 1.25,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: c,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                labelText: 'Email',
                prefixIcon: const Icon(Icons.mail_rounded),
                filled: true,
                fillColor: Colors.black.withOpacity(0.03),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide:
                      BorderSide(color: green.withOpacity(0.6), width: 1.4),
                ),
              ),
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              'Batal',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                color: Colors.black.withOpacity(0.65),
              ),
            ),
          ),
          FilledButton(
            onPressed: () async {
              final email = c.text.trim();

              if (email.isEmpty || !_isValidEmail(email)) {
                Navigator.of(ctx).pop();
                if (!mounted) return;
                await _showInfoDialog(
                  title: 'Email tidak valid',
                  message: 'Masukkan email yang benar.\nContoh: nama@gmail.com',
                );
                return;
              }

              Navigator.of(ctx).pop();

              if (!mounted) return;
              setState(() => _loading = true);

              try {
                await FirebaseAuth.instance
                    .sendPasswordResetEmail(email: email);

                if (!mounted) return;
                _email.text = email;

                await _showInfoDialog(
                  title: 'Cek Email Kamu',
                  message:
                      'Jika email tersebut terdaftar, kami sudah mengirim link reset password.\n\nCek Inbox / Spam / Promosi.',
                  success: true,
                );
              } on FirebaseAuthException catch (e) {
                if (!mounted) return;
                await _showInfoDialog(
                  title: 'Gagal Mengirim Reset',
                  message: _friendlyAuthError(e),
                );
              } catch (_) {
                if (!mounted) return;
                await _showInfoDialog(
                  title: 'Gagal Mengirim Reset',
                  message: 'Terjadi kesalahan. Coba lagi.',
                );
              } finally {
                if (mounted) setState(() => _loading = false);
              }
            },
            style: FilledButton.styleFrom(
              backgroundColor: green,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Kirim',
              style: TextStyle(fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ),
    );

    c.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF16A34A);

    OutlineInputBorder _border(Color c) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: c, width: 1.3),
        );

    return Scaffold(
      resizeToAvoidBottomInset: true,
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
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // ✅ LOGO (langsung logo, tanpa background)
                              SizedBox(
                                width: 78,
                                height: 78,
                                child: Image.asset(
                                  'assets/logo/logo_apk.png',
                                  fit: BoxFit
                                      .contain, // aman untuk logo kotak/bulat
                                ),
                              ),

                              const SizedBox(height: 14),

                              const Text(
                                'Belajar Bahasa Daerah',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),

                              const SizedBox(height: 6),
                              Text(
                                'Login untuk simpan progress & favorit.',
                                style: TextStyle(
                                  color: Colors.black.withOpacity(0.55),
                                  fontWeight: FontWeight.w600,
                                ),
                                textAlign: TextAlign.center,
                              ),

                              const SizedBox(height: 18),

                              // EMAIL
                              TextField(
                                controller: _email,
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                onChanged: (_) {
                                  if (_emailInvalid) {
                                    setState(() => _emailInvalid = false);
                                  }
                                },
                                decoration: InputDecoration(
                                  labelText: 'Email',
                                  prefixIcon: const Icon(Icons.mail_rounded),
                                  suffixIcon: _emailInvalid
                                      ? const Icon(Icons.error_outline_rounded,
                                          color: Colors.red)
                                      : null,
                                  filled: true,
                                  fillColor: Colors.black.withOpacity(0.03),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(18),
                                    borderSide: BorderSide.none,
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(18),
                                    borderSide: BorderSide(
                                      color: _emailInvalid
                                          ? Colors.red.withOpacity(0.55)
                                          : Colors.transparent,
                                    ),
                                  ),
                                  focusedBorder: _border(
                                    _emailInvalid
                                        ? Colors.red.withOpacity(0.70)
                                        : green.withOpacity(0.60),
                                  ),
                                ),
                                style: const TextStyle(
                                    fontWeight: FontWeight.w800),
                              ),

                              const SizedBox(height: 12),

                              // PASSWORD
                              TextField(
                                controller: _pass,
                                obscureText: _obscure,
                                textInputAction: TextInputAction.done,
                                onChanged: (_) {
                                  if (_passInvalid) {
                                    setState(() => _passInvalid = false);
                                  }
                                },
                                onSubmitted: (_) =>
                                    _loading ? null : _loginEmail(),
                                decoration: InputDecoration(
                                  labelText: 'Password',
                                  prefixIcon: const Icon(Icons.lock_rounded),
                                  suffixIcon: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (_passInvalid)
                                        const Padding(
                                          padding: EdgeInsets.only(right: 2),
                                          child: Icon(
                                              Icons.error_outline_rounded,
                                              color: Colors.red),
                                        ),
                                      IconButton(
                                        tooltip: _obscure
                                            ? 'Lihat password'
                                            : 'Sembunyikan',
                                        icon: Icon(
                                          _obscure
                                              ? Icons.visibility_rounded
                                              : Icons.visibility_off_rounded,
                                        ),
                                        onPressed: () => setState(
                                            () => _obscure = !_obscure),
                                      ),
                                    ],
                                  ),
                                  filled: true,
                                  fillColor: Colors.black.withOpacity(0.03),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(18),
                                    borderSide: BorderSide.none,
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(18),
                                    borderSide: BorderSide(
                                      color: _passInvalid
                                          ? Colors.red.withOpacity(0.55)
                                          : Colors.transparent,
                                    ),
                                  ),
                                  focusedBorder: _border(
                                    _passInvalid
                                        ? Colors.red.withOpacity(0.70)
                                        : green.withOpacity(0.60),
                                  ),
                                ),
                                style: const TextStyle(
                                    fontWeight: FontWeight.w800),
                              ),

                              const SizedBox(height: 8),

                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton(
                                  onPressed:
                                      _loading ? null : _forgotPasswordDialog,
                                  child: Text(
                                    'Lupa sandi?',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w900,
                                      color: green
                                          .withOpacity(_loading ? 0.45 : 0.95),
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 6),

                              // LOGIN BUTTON
                              SizedBox(
                                width: double.infinity,
                                height: 52,
                                child: FilledButton(
                                  onPressed: _loading ? null : _loginEmail,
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
                                          'Login',
                                          style: TextStyle(
                                              fontWeight: FontWeight.w900),
                                        ),
                                ),
                              ),

                              const SizedBox(height: 12),

                              // GOOGLE BUTTON
                              SizedBox(
                                width: double.infinity,
                                height: 52,
                                child: OutlinedButton(
                                  onPressed: _loading ? null : _loginGoogle,
                                  style: OutlinedButton.styleFrom(
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(18),
                                    ),
                                    side: BorderSide(
                                      color: Colors.black.withOpacity(0.10),
                                    ),
                                    backgroundColor: Colors.white,
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Container(
                                        width: 24,
                                        height: 24,
                                        decoration: BoxDecoration(
                                          color: Colors.black.withOpacity(0.04),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        alignment: Alignment.center,
                                        child: const Text(
                                          'G',
                                          style: TextStyle(
                                            fontWeight: FontWeight.w900,
                                            fontSize: 16,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      const Text(
                                        'Login dengan Google',
                                        style: TextStyle(
                                            fontWeight: FontWeight.w900),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              const SizedBox(height: 14),

                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'Belum punya akun? ',
                                    style: TextStyle(
                                      color: Colors.black.withOpacity(0.60),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: _loading
                                        ? null
                                        : () => Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    const RegisterPage(),
                                              ),
                                            ),
                                    child: const Text(
                                      'Daftar',
                                      style: TextStyle(
                                          fontWeight: FontWeight.w900),
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 6),

                              Text(
                                '© 2026 • Belajar Bahasa Daerah',
                                style: TextStyle(
                                  color: Colors.black.withOpacity(0.35),
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
                                ),
                              ),
                            ],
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
