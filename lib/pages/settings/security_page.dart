import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:local_auth/local_auth.dart';

import '../../services/security_prefs.dart';

class SecurityPage extends StatefulWidget {
  const SecurityPage({super.key});

  @override
  State<SecurityPage> createState() => _SecurityPageState();
}

class _SecurityPageState extends State<SecurityPage> {
  static const green = Color(0xFF16A34A);

  bool _loading = true;
  bool lockApp = false;
  bool hideSensitive = true;

  final _auth = LocalAuthentication();

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final a = await SecurityPrefs.getLockEnabled();
    final b = await SecurityPrefs.getHideSensitive();
    if (!mounted) return;
    setState(() {
      lockApp = a;
      hideSensitive = b;
      _loading = false;
    });
  }

  Future<bool> _authenticateNow() async {
    try {
      final supported = await _auth.isDeviceSupported();
      final canBio = await _auth.canCheckBiometrics;

      if (!supported && !canBio) return false;

      final ok = await _auth.authenticate(
        localizedReason: 'Verifikasi untuk mengaktifkan Kunci Aplikasi',
        options: const AuthenticationOptions(
          biometricOnly: false, // boleh biometrik ATAU PIN/Pattern
          stickyAuth: true,
        ),
      );
      return ok;
    } catch (_) {
      return false;
    }
  }

  Future<void> _toggleLock(bool v) async {
    // kalau mau aktifin, minta verifikasi dulu
    if (v == true) {
      final ok = await _authenticateNow();
      if (!ok) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Verifikasi gagal. Kunci Aplikasi tidak diaktifkan.')),
        );
        return;
      }
    }

    setState(() => lockApp = v);
    await SecurityPrefs.setLockEnabled(v);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(v ? 'Kunci Aplikasi aktif.' : 'Kunci Aplikasi nonaktif.')),
    );
  }

  Future<void> _toggleHideSensitive(bool v) async {
    setState(() => hideSensitive = v);
    await SecurityPrefs.setHideSensitive(v);
  }

  Future<void> _openResetPasswordDialog() async {
    final cs = Theme.of(context).colorScheme;
    final emailCtrl = TextEditingController(text: FirebaseAuth.instance.currentUser?.email ?? '');

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: cs.primary.withOpacity(0.14),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.lock_reset_rounded, color: cs.primary),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Text('Ganti Sandi', style: TextStyle(fontWeight: FontWeight.w900)),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Masukkan email akun kamu. Kami akan kirim link untuk reset password.',
              style: TextStyle(
                height: 1.25,
                fontWeight: FontWeight.w600,
                color: cs.onSurface.withOpacity(0.80),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: 'Email',
                prefixIcon: const Icon(Icons.mail_rounded),
                filled: true,
                fillColor: cs.surfaceVariant.withOpacity(0.35),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Batal',
              style: TextStyle(fontWeight: FontWeight.w900, color: cs.onSurface.withOpacity(0.70)),
            ),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: cs.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () async {
              final email = emailCtrl.text.trim();
              if (email.isEmpty || !email.contains('@')) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Masukkan email yang valid.')),
                );
                return;
              }

              Navigator.pop(ctx);

              try {
                await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Jika email terdaftar, link reset sudah dikirim. Cek Inbox/Spam.'),
                  ),
                );
              } catch (_) {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Gagal mengirim reset. Coba lagi.')),
                );
              }
            },
            child: const Text('Kirim', style: TextStyle(fontWeight: FontWeight.w900)),
          ),
        ],
      ),
    );

    emailCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Keamanan', style: TextStyle(fontWeight: FontWeight.w900)),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _SwitchCard(
                  green: green,
                  icon: Icons.lock_rounded,
                  title: 'Kunci Aplikasi',
                  subtitle: 'Minta biometrik/PIN saat membuka fitur sensitif',
                  value: lockApp,
                  onChanged: _toggleLock,
                ),
                _SwitchCard(
                  green: green,
                  icon: Icons.visibility_off_rounded,
                  title: 'Sembunyikan Data Sensitif',
                  subtitle: 'Sembunyikan info tertentu di layar profil',
                  value: hideSensitive,
                  onChanged: _toggleHideSensitive,
                ),

                const SizedBox(height: 12),

                // ✅ Ganti sandi (reset email)
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: cs.outlineVariant.withOpacity(0.55)),
                    color: isDark ? Colors.white.withOpacity(0.04) : Colors.white,
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    leading: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: green.withOpacity(isDark ? 0.18 : 0.10),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.lock_reset_rounded, color: green),
                    ),
                    title: const Text('Ganti Sandi', style: TextStyle(fontWeight: FontWeight.w900)),
                    subtitle: Text(
                      'Kirim link reset password ke email',
                      style: TextStyle(fontWeight: FontWeight.w600, color: cs.onSurface.withOpacity(0.60)),
                    ),
                    trailing: Icon(Icons.chevron_right_rounded, color: cs.onSurface.withOpacity(0.35)),
                    onTap: _openResetPasswordDialog,
                  ),
                ),

                const SizedBox(height: 12),

                // Catatan profesional
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: cs.outlineVariant.withOpacity(0.55)),
                    color: isDark ? Colors.white.withOpacity(0.04) : Colors.white,
                  ),
                  child: Text(
                    'Catatan: Pengaturan ini disimpan di perangkat. '
                    'Jika “Kunci Aplikasi” aktif, sistem akan meminta verifikasi saat kamu mengaktifkannya dan dapat kamu pakai untuk fitur sensitif.',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      height: 1.35,
                      color: cs.onSurface.withOpacity(0.70),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _SwitchCard extends StatelessWidget {
  final Color green;
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SwitchCard({
    required this.green,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cs.outlineVariant.withOpacity(0.55)),
        color: isDark ? Colors.white.withOpacity(0.04) : Colors.white,
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        leading: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: green.withOpacity(isDark ? 0.18 : 0.10),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: green),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w900)),
        subtitle: Text(
          subtitle,
          style: TextStyle(fontWeight: FontWeight.w600, color: cs.onSurface.withOpacity(0.60)),
        ),
        trailing: Switch(
          value: value,
          activeColor: green,
          onChanged: onChanged,
        ),
      ),
    );
  }
}
