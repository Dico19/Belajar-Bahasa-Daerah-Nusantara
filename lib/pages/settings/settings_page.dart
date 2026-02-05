import 'package:flutter/material.dart';

import 'about_app_page.dart';
import 'security_page.dart';
import 'notification_page.dart';
import 'privacy_policy_page.dart';
import 'terms_page.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  static const green = Color(0xFF16A34A);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Setting',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 18),
        children: [
          _HeaderCard(),
          const SizedBox(height: 12),
          _Section(label: 'Umum'),
          _SettingTile(
            icon: Icons.info_outline_rounded,
            title: 'Tentang Aplikasi',
            subtitle: 'Versi, developer, informasi aplikasi',
            onTap: () => _go(context, const AboutAppPage()),
          ),
          _SettingTile(
            icon: Icons.notifications_active_rounded,
            title: 'Notifikasi',
            subtitle: 'Atur pengingat & notifikasi kuis',
            onTap: () => _go(context, const NotificationPage()),
          ),
          const SizedBox(height: 14),
          _Section(label: 'Privasi & Keamanan'),
          _SettingTile(
            icon: Icons.security_rounded,
            title: 'Keamanan',
            subtitle: 'Kunci aplikasi & perlindungan data',
            onTap: () => _go(context, const SecurityPage()),
          ),
          _SettingTile(
            icon: Icons.privacy_tip_rounded,
            title: 'Kebijakan Privasi',
            subtitle: 'Cara kami menggunakan data',
            onTap: () => _go(context, const PrivacyPolicyPage()),
          ),
          _SettingTile(
            icon: Icons.description_rounded,
            title: 'Syarat & Ketentuan',
            subtitle: 'Aturan penggunaan aplikasi',
            onTap: () => _go(context, const TermsPage()),
          ),
          const SizedBox(height: 18),
          Text(
            'Tips: Pengaturan ini contoh UI agar aplikasi terasa “real”. Nanti tinggal sambungkan ke logic kamu.',
            style: TextStyle(
              color: Colors.black.withOpacity(0.55),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  void _go(BuildContext context, Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }
}

class _HeaderCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    const green = SettingsPage.green;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: green.withOpacity(0.18)),
        gradient: LinearGradient(
          colors: [
            green.withOpacity(0.12),
            green.withOpacity(0.06),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: green.withOpacity(0.14),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.settings_rounded, color: green),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Pengaturan Aplikasi',
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15.5),
                ),
                const SizedBox(height: 4),
                Text(
                  'Sesuaikan pengalaman belajar kamu',
                  style: TextStyle(
                    color: Colors.black.withOpacity(0.55),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String label;
  const _Section({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          letterSpacing: 0.6,
          fontWeight: FontWeight.w900,
          fontSize: 11.5,
          color: Colors.black.withOpacity(0.45),
        ),
      ),
    );
  }
}

class _SettingTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _SettingTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const green = SettingsPage.green;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black.withOpacity(0.06)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        leading: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: green.withOpacity(0.10),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: green),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w900)),
        subtitle: Text(
          subtitle,
          style: TextStyle(
              fontWeight: FontWeight.w600,
              color: Colors.black.withOpacity(0.55)),
        ),
        trailing: Icon(Icons.chevron_right_rounded,
            color: Colors.black.withOpacity(0.35)),
        onTap: onTap,
      ),
    );
  }
}
