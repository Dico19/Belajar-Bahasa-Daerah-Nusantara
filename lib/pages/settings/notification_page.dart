import 'package:flutter/material.dart';

class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  bool enableNotif = true;
  bool quizReminder = true;
  bool dailyLearn = false;

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF16A34A);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifikasi',
            style: TextStyle(fontWeight: FontWeight.w900)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SwitchTile(
            green: green,
            icon: Icons.notifications_active_rounded,
            title: 'Aktifkan Notifikasi',
            subtitle: 'Hidup/matikan semua notifikasi',
            value: enableNotif,
            onChanged: (v) => setState(() => enableNotif = v),
          ),
          _SwitchTile(
            green: green,
            icon: Icons.quiz_rounded,
            title: 'Pengingat Kuis',
            subtitle: 'Notifikasi untuk latihan kuis',
            value: enableNotif && quizReminder,
            onChanged:
                enableNotif ? (v) => setState(() => quizReminder = v) : null,
          ),
          _SwitchTile(
            green: green,
            icon: Icons.calendar_month_rounded,
            title: 'Belajar Harian',
            subtitle: 'Ingatkan belajar 1x setiap hari',
            value: enableNotif && dailyLearn,
            onChanged:
                enableNotif ? (v) => setState(() => dailyLearn = v) : null,
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.black.withOpacity(0.06)),
            ),
            child: Text(
              'Kalau kamu sudah pakai flutter_local_notifications, nanti toggle di atas tinggal disambungkan ke jadwal notifikasi.',
              style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Colors.black.withOpacity(0.60)),
            ),
          ),
        ],
      ),
    );
  }
}

class _SwitchTile extends StatelessWidget {
  final Color green;
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;

  const _SwitchTile({
    required this.green,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final disabled = onChanged == null;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black.withOpacity(0.06)),
        color: disabled ? Colors.black.withOpacity(0.02) : null,
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        leading: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: green.withOpacity(disabled ? 0.06 : 0.10),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: disabled ? green.withOpacity(0.45) : green),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w900)),
        subtitle: Text(
          subtitle,
          style: TextStyle(
              fontWeight: FontWeight.w600,
              color: Colors.black.withOpacity(0.55)),
        ),
        trailing: Switch(value: value, onChanged: onChanged),
      ),
    );
  }
}
