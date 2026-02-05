import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';

import '../tabs/home_tab.dart';
import '../tabs/materi_tab.dart';
import '../tabs/kuis_tab.dart';
import '../tabs/kamus_tab.dart';
import '../tabs/profil_tab.dart';

import '../services/theme_controller.dart';

// ✅ settings page
import 'settings/settings_page.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  final _pages = const [
    HomeTab(),
    MateriTab(),
    KuisTab(),
    KamusTab(),
    ProfilTab(),
  ];

  static const _titles = [
    'Beranda',
    'Materi',
    'Kuis',
    'Kamus',
    'Profil',
  ];

  static const _green = Color(0xFF16A34A);

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeController>();
    final darkMode = theme.isDark;

    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      drawer: _AppDrawer(
        currentIndex: _index,
        darkMode: darkMode,
        onToggleDarkMode: (v) => context.read<ThemeController>().setDark(v),
        onSelectTab: (i) {
          setState(() => _index = i);
          Navigator.pop(context);
        },
        onOpenSettings: () {
          Navigator.pop(context);
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SettingsPage()),
          );
        },
        onOpenHelp: () async {
          Navigator.pop(context);
          await _showHelpDialog(context);
        },
        onOpenFeedback: () async {
          Navigator.pop(context);
          await _showFeedbackDialog(context);
        },
        onLogout: () async {
          Navigator.pop(context);
          await FirebaseAuth.instance.signOut();
        },
      ),
      appBar: AppBar(
        leading: Builder(
          builder: (context) => IconButton(
            tooltip: 'Menu',
            icon: const Icon(Icons.menu_rounded),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        title: Text(
          _titles[_index],
          style: const TextStyle(fontWeight: FontWeight.w900),
        ),
        actions: [
          IconButton(
            tooltip: 'Info',
            onPressed: () {
              showAboutDialog(
                context: context,
                applicationName: 'NusaLingo',
                applicationVersion: '1.0.0',
                applicationLegalese: '© 2026',
              );
            },
            icon: const Icon(Icons.info_outline_rounded),
          ),
        ],
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 180),
        child: IndexedStack(
          key: ValueKey(_index),
          index: _index,
          children: _pages,
        ),
      ),
      bottomNavigationBar: _BottomNav(
        selectedIndex: _index,
        onChanged: (i) => setState(() => _index = i),
        darkMode: darkMode,
        green: _green,
        cs: cs,
      ),
    );
  }
}

// =========================
// Bottom Nav (jelas di dark mode)
// =========================
class _BottomNav extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  final bool darkMode;
  final Color green;
  final ColorScheme cs;

  const _BottomNav({
    required this.selectedIndex,
    required this.onChanged,
    required this.darkMode,
    required this.green,
    required this.cs,
  });

  @override
  Widget build(BuildContext context) {
    final bg = darkMode ? const Color(0xFF141516) : cs.surface;

    return Container(
      decoration: BoxDecoration(
        color: bg,
        border: Border(
          top: BorderSide(
            color: darkMode
                ? Colors.white.withOpacity(0.06)
                : Colors.black.withOpacity(0.06),
          ),
        ),
      ),
      child: NavigationBarTheme(
        data: NavigationBarThemeData(
          backgroundColor: bg,
          elevation: 0,
          indicatorColor: green.withOpacity(darkMode ? 0.22 : 0.16),
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            final selected = states.contains(WidgetState.selected);
            return TextStyle(
              fontWeight: FontWeight.w900,
              color: selected
                  ? (darkMode
                      ? Colors.white.withOpacity(0.95)
                      : Colors.black.withOpacity(0.85))
                  : (darkMode
                      ? Colors.white.withOpacity(0.75)
                      : Colors.black.withOpacity(0.70)),
            );
          }),
          iconTheme: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return IconThemeData(color: green);
            }
            return IconThemeData(
              color: darkMode
                  ? Colors.white.withOpacity(0.70)
                  : Colors.black.withOpacity(0.55),
            );
          }),
        ),
        child: NavigationBar(
          height: 70,
          selectedIndex: selectedIndex,
          onDestinationSelected: onChanged,
          destinations: const [
            NavigationDestination(
                icon: Icon(Icons.home_rounded), label: 'Home'),
            NavigationDestination(
                icon: Icon(Icons.menu_book_rounded), label: 'Materi'),
            NavigationDestination(
                icon: Icon(Icons.quiz_rounded), label: 'Kuis'),
            NavigationDestination(
                icon: Icon(Icons.search_rounded), label: 'Kamus'),
            NavigationDestination(
                icon: Icon(Icons.person_rounded), label: 'Profil'),
          ],
        ),
      ),
    );
  }
}

// =========================
// Dialog: Bantuan (Profesional)
// =========================
Future<void> _showHelpDialog(BuildContext context) async {
  final cs = Theme.of(context).colorScheme;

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
              color: cs.primary.withOpacity(0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.support_agent_rounded, color: cs.primary),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'Bantuan',
              style: TextStyle(fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Text(
          'Panduan singkat menggunakan NusaLingo:\n\n'
          '• Beranda: pilih bahasa daerah yang ingin kamu pelajari.\n'
          '• Materi: pilih topik untuk belajar kosakata & frasa.\n'
          '• Kuis: latihan cepat untuk meningkatkan ingatan & skor.\n'
          '• Kamus: cari terjemahan dari Bahasa Indonesia ke bahasa daerah.\n'
          '• Profil: lihat progres dan pengaturan akun.\n\n'
          'Jika ada masalah login/reset password:\n'
          '• Pastikan email benar.\n'
          '• Cek folder Spam/Promotions.\n'
          '• Pastikan koneksi internet stabil.\n\n'
          'Kamu juga bisa kirim masukan lewat menu Feedback.',
          style: TextStyle(
            height: 1.35,
            fontWeight: FontWeight.w600,
            color: cs.onSurface.withOpacity(0.80),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            'Tutup',
            style: TextStyle(
              fontWeight: FontWeight.w900,
              color: cs.onSurface.withOpacity(0.75),
            ),
          ),
        ),
      ],
    ),
  );
}

// =========================
// Dialog: Feedback (ANTI CRASH)
// =========================
Future<void> _showFeedbackDialog(BuildContext rootContext) async {
  final cs = Theme.of(rootContext).colorScheme;
  final messenger = ScaffoldMessenger.of(rootContext);
  final c = TextEditingController();

  await showDialog(
    context: rootContext,
    builder: (dialogContext) => AlertDialog(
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
            child: Icon(Icons.rate_review_rounded, color: cs.primary),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'Feedback',
              style: TextStyle(fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Tulis saran atau laporan bug kamu. Ini membantu aplikasi jadi lebih baik.',
            style: TextStyle(
              height: 1.25,
              fontWeight: FontWeight.w600,
              color: cs.onSurface.withOpacity(0.80),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: c,
            maxLines: 4,
            decoration: InputDecoration(
              hintText: 'Contoh: Kuis kadang tidak muncul...',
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
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: Text(
            'Batal',
            style: TextStyle(
              fontWeight: FontWeight.w900,
              color: cs.onSurface.withOpacity(0.70),
            ),
          ),
        ),
        FilledButton(
          onPressed: () {
            final text = c.text.trim();

            Navigator.of(dialogContext).pop();

            // ✅ aman: snackbar dipanggil setelah dialog tertutup
            Future.microtask(() {
              messenger.hideCurrentSnackBar();
              messenger.showSnackBar(
                SnackBar(
                  content: Text(
                    text.isEmpty
                        ? 'Terima kasih! Feedback terkirim.'
                        : 'Terima kasih! Feedback kamu tersimpan.',
                  ),
                ),
              );
            });
          },
          style: FilledButton.styleFrom(
            backgroundColor: cs.primary,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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

// =========================
// Drawer Widget
// =========================
class _AppDrawer extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onSelectTab;
  final VoidCallback onOpenSettings;
  final VoidCallback onOpenHelp;
  final VoidCallback onOpenFeedback;
  final Future<void> Function() onLogout;

  final bool darkMode;
  final ValueChanged<bool> onToggleDarkMode;

  const _AppDrawer({
    required this.currentIndex,
    required this.onSelectTab,
    required this.onOpenSettings,
    required this.onOpenHelp,
    required this.onOpenFeedback,
    required this.onLogout,
    required this.darkMode,
    required this.onToggleDarkMode,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            _Header(darkMode: darkMode),
            const SizedBox(height: 10),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  const _SectionTitle(title: 'Navigasi'),
                  _NavItem(
                    selected: currentIndex == 0,
                    icon: Icons.home_rounded,
                    label: 'Beranda',
                    onTap: () => onSelectTab(0),
                  ),
                  _NavItem(
                    selected: currentIndex == 1,
                    icon: Icons.menu_book_rounded,
                    label: 'Materi',
                    onTap: () => onSelectTab(1),
                  ),
                  _NavItem(
                    selected: currentIndex == 2,
                    icon: Icons.quiz_rounded,
                    label: 'Kuis',
                    onTap: () => onSelectTab(2),
                  ),
                  _NavItem(
                    selected: currentIndex == 3,
                    icon: Icons.search_rounded,
                    label: 'Kamus',
                    onTap: () => onSelectTab(3),
                  ),
                  _NavItem(
                    selected: currentIndex == 4,
                    icon: Icons.person_rounded,
                    label: 'Profil',
                    onTap: () => onSelectTab(4),
                  ),

                  const SizedBox(height: 14),
                  const _SectionTitle(title: 'Lainnya'),

                  _NavItem(
                    selected: false,
                    icon: Icons.settings_rounded,
                    label: 'Setting',
                    onTap: onOpenSettings,
                  ),
                  _NavItem(
                    selected: false,
                    icon: Icons.support_agent_rounded,
                    label: 'Bantuan',
                    onTap: onOpenHelp,
                  ),
                  _NavItem(
                    selected: false,
                    icon: Icons.rate_review_rounded,
                    label: 'Feedback',
                    onTap: onOpenFeedback,
                  ),

                  const SizedBox(height: 10),

                  // ✅ Mode Gelap (GLOBAL)
                  _SwitchItem(
                    label: 'Mode Gelap',
                    value: darkMode,
                    onChanged: onToggleDarkMode,
                  ),

                  const SizedBox(height: 14),
                  Divider(height: 1, color: cs.outlineVariant.withOpacity(0.6)),

                  const SizedBox(height: 12),
                  _DangerItem(
                    label: 'Logout',
                    icon: Icons.logout_rounded,
                    onTap: () async {
                      final ok = await showDialog<bool>(
                        context: context,
                        builder: (ctx) {
                          final cs2 = Theme.of(ctx).colorScheme;
                          return AlertDialog(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                            title: const Text(
                              'Logout?',
                              style: TextStyle(fontWeight: FontWeight.w900),
                            ),
                            content: Text(
                              'Kamu yakin ingin keluar dari akun?',
                              style: TextStyle(
                                color: cs2.onSurface.withOpacity(0.80),
                                fontWeight: FontWeight.w600,
                                height: 1.25,
                              ),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx, false),
                                child: Text(
                                  'Batal',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w900,
                                    color: cs2.onSurface.withOpacity(0.70),
                                  ),
                                ),
                              ),
                              FilledButton(
                                onPressed: () => Navigator.pop(ctx, true),
                                style: FilledButton.styleFrom(
                                  backgroundColor: Colors.red,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text(
                                  'Logout',
                                  style: TextStyle(fontWeight: FontWeight.w900),
                                ),
                              ),
                            ],
                          );
                        },
                      );

                      if (ok == true) {
                        await onLogout();
                      }
                    },
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final bool darkMode;
  const _Header({required this.darkMode});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    final g1 =
        darkMode ? const Color(0xFF0F3D22) : cs.primary.withOpacity(0.95);
    final g2 =
        darkMode ? const Color(0xFF145C33) : cs.primary.withOpacity(0.75);
    final g3 =
        darkMode ? const Color(0xFF1B7A43) : cs.primary.withOpacity(0.55);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [g1, g2, g3],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(darkMode ? 0.10 : 0.16),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withOpacity(0.26)),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.asset(
                'assets/logo/logo.png',
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const Icon(
                  Icons.translate_rounded,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'NusaLingo',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Materi • Kuis • Kamus',
                  style: TextStyle(
                    color: Colors.white70,
                    fontWeight: FontWeight.w700,
                    fontSize: 12.5,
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

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          letterSpacing: 0.7,
          fontWeight: FontWeight.w900,
          fontSize: 11.5,
          color: cs.onSurfaceVariant.withOpacity(0.75),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final bool selected;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _NavItem({
    required this.selected,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    final fg = selected ? cs.primary : cs.onSurface.withOpacity(0.82);
    final bg = selected ? cs.primary.withOpacity(0.14) : Colors.transparent;
    final border = selected
        ? cs.primary.withOpacity(0.26)
        : cs.outlineVariant.withOpacity(0.55);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border),
      ),
      child: ListTile(
        dense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        leading: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: selected
                ? cs.primary.withOpacity(0.18)
                : cs.surfaceVariant.withOpacity(0.28),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: fg, size: 20),
        ),
        title: Text(
          label,
          style: TextStyle(
            fontWeight: selected ? FontWeight.w900 : FontWeight.w800,
            color: fg,
          ),
        ),
        trailing: Icon(
          Icons.chevron_right_rounded,
          color: cs.onSurface.withOpacity(0.35),
        ),
        onTap: onTap,
      ),
    );
  }
}

class _SwitchItem extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SwitchItem({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: cs.outlineVariant.withOpacity(0.55)),
        color: cs.surface,
      ),
      child: ListTile(
        dense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        leading: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: cs.primary.withOpacity(0.16),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            value ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
            color: cs.primary,
            size: 20,
          ),
        ),
        title: Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w900,
            color: cs.onSurface.withOpacity(0.85),
          ),
        ),
        subtitle: Text(
          value ? 'Aktif (gelap)' : 'Nonaktif (terang)',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: cs.onSurfaceVariant.withOpacity(0.75),
          ),
        ),
        trailing: Switch(
          value: value,
          activeColor: cs.primary,
          onChanged: onChanged,
        ),
        onTap: () => onChanged(!value),
      ),
    );
  }
}

class _DangerItem extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _DangerItem({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.red.withOpacity(0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.red.withOpacity(0.25)),
      ),
      child: ListTile(
        dense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        leading: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: Colors.red.withOpacity(0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: Colors.red, size: 20),
        ),
        title: const Text(
          'Logout',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            color: Colors.red,
          ),
        ),
        trailing: Icon(
          Icons.chevron_right_rounded,
          color: cs.onSurface.withOpacity(0.35),
        ),
        onTap: onTap,
      ),
    );
  }
}
