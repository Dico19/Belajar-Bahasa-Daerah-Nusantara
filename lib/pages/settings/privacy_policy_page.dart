import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF16A34A);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Kebijakan Privasi',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
        children: const [
          _HeaderCard(green: green),
          SizedBox(height: 14),
          _SectionCard(
            title: 'Ringkasan',
            icon: Icons.shield_rounded,
            paragraphs: [
              'Kami menghargai privasi kamu. Kebijakan ini menjelaskan jenis data yang kami kumpulkan, cara kami menggunakannya, serta pilihan yang kamu miliki.',
              'Dengan menggunakan aplikasi ini, kamu menyetujui pemrosesan data sesuai kebijakan ini.',
            ],
          ),
          SizedBox(height: 12),
          _SectionCard(
            title: 'Data yang Kami Kumpulkan',
            icon: Icons.inventory_2_rounded,
            bullets: [
              'Data akun (misalnya email) untuk login & keamanan akun.',
              'Preferensi belajar (misalnya bahasa yang dipilih) agar pengalaman belajar lebih relevan.',
              'Data penggunaan (misalnya progres materi/kuis) untuk menyimpan perkembangan kamu.',
            ],
            note:
                'Kami tidak meminta data sensitif yang tidak dibutuhkan untuk fungsi aplikasi.',
          ),
          SizedBox(height: 12),
          _SectionCard(
            title: 'Cara Kami Menggunakan Data',
            icon: Icons.auto_graph_rounded,
            bullets: [
              'Menyediakan fitur utama (Materi, Kuis, Kamus, Profil).',
              'Menyimpan progres belajar dan menampilkan ringkasan perkembangan.',
              'Meningkatkan kualitas aplikasi, memperbaiki bug, dan meningkatkan performa.',
              'Mengirim email terkait akun (contoh: reset password) bila kamu memintanya.',
            ],
          ),
          SizedBox(height: 12),
          _SectionCard(
            title: 'Berbagi Data ke Pihak Ketiga',
            icon: Icons.group_rounded,
            paragraphs: [
              'Kami tidak menjual data pribadi pengguna.',
              'Data dapat diproses oleh layanan pihak ketiga yang digunakan untuk menjalankan aplikasi (misalnya layanan autentikasi/penyimpanan cloud). Mereka hanya memproses data sesuai kebutuhan layanan dan kebijakan mereka.',
            ],
          ),
          SizedBox(height: 12),
          _SectionCard(
            title: 'Keamanan Data',
            icon: Icons.lock_rounded,
            paragraphs: [
              'Kami menerapkan langkah-langkah keamanan yang wajar untuk melindungi data dari akses tidak sah, perubahan, atau pengungkapan.',
              'Namun, tidak ada sistem yang 100% aman. Karena itu, gunakan password yang kuat dan jangan bagikan kredensial akunmu.',
            ],
          ),
          SizedBox(height: 12),
          _SectionCard(
            title: 'Penyimpanan & Retensi',
            icon: Icons.storage_rounded,
            bullets: [
              'Data disimpan selama akun kamu aktif atau selama diperlukan untuk menyediakan layanan.',
              'Kamu dapat menghapus data tertentu dengan menghapus akun (jika fitur tersedia) atau menghubungi kami.',
            ],
          ),
          SizedBox(height: 12),
          _SectionCard(
            title: 'Hak Pengguna',
            icon: Icons.verified_user_rounded,
            bullets: [
              'Mengakses dan memperbarui informasi akun (misalnya email/profil) bila fitur tersedia.',
              'Meminta penghapusan akun dan data terkait sesuai ketentuan yang berlaku.',
              'Menolak pemberian data tertentu (dengan konsekuensi beberapa fitur mungkin tidak berfungsi).',
            ],
          ),
          SizedBox(height: 12),
          _SectionCard(
            title: 'Perubahan Kebijakan',
            icon: Icons.update_rounded,
            paragraphs: [
              'Kebijakan ini dapat diperbarui sewaktu-waktu. Jika ada perubahan penting, kami akan memberi pemberitahuan melalui aplikasi.',
              'Tanggal berlaku: 2026',
            ],
          ),
          SizedBox(height: 16),
          _FooterHint(),
        ],
      ),
    );
  }
}

class _HeaderCard extends StatelessWidget {
  final Color green;
  const _HeaderCard({required this.green});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          colors: [
            green.withOpacity(isDark ? 0.35 : 0.16),
            green.withOpacity(isDark ? 0.18 : 0.08),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(
          color: green.withOpacity(isDark ? 0.35 : 0.18),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: green.withOpacity(isDark ? 0.25 : 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(Icons.privacy_tip_rounded, color: green),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Privasi kamu penting.\nKami menggunakan data seperlunya untuk menjalankan fitur belajar.',
              style: TextStyle(
                height: 1.25,
                fontWeight: FontWeight.w700,
                color: isDark
                    ? Colors.white.withOpacity(0.90)
                    : Colors.black.withOpacity(0.75),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<String>? paragraphs;
  final List<String>? bullets;
  final String? note;

  const _SectionCard({
    required this.title,
    required this.icon,
    this.paragraphs,
    this.bullets,
    this.note,
  });

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF16A34A);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withOpacity(0.04) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark
              ? Colors.white.withOpacity(0.10)
              : Colors.black.withOpacity(0.06),
        ),
        boxShadow: isDark
            ? []
            : [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 14,
                  offset: const Offset(0, 10),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: green.withOpacity(isDark ? 0.18 : 0.10),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: green, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 15.5,
                    color: isDark
                        ? Colors.white.withOpacity(0.95)
                        : Colors.black.withOpacity(0.85),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (paragraphs != null) ...[
            for (final p in paragraphs!) _P(p),
          ],
          if (bullets != null) ...[
            for (final b in bullets!) _Bullet(b),
          ],
          if (note != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.white.withOpacity(0.06)
                    : Colors.black.withOpacity(0.03),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isDark
                      ? Colors.white.withOpacity(0.10)
                      : Colors.black.withOpacity(0.06),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline_rounded,
                      size: 18, color: green.withOpacity(0.9)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      note!,
                      style: TextStyle(
                        height: 1.25,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? Colors.white.withOpacity(0.85)
                            : Colors.black.withOpacity(0.70),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _P extends StatelessWidget {
  final String text;
  const _P(this.text);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: TextStyle(
          height: 1.35,
          fontWeight: FontWeight.w600,
          color: isDark
              ? Colors.white.withOpacity(0.86)
              : Colors.black.withOpacity(0.72),
        ),
      ),
    );
  }
}

class _Bullet extends StatelessWidget {
  final String text;
  const _Bullet(this.text);

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF16A34A);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: green,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                height: 1.35,
                fontWeight: FontWeight.w600,
                color: isDark
                    ? Colors.white.withOpacity(0.86)
                    : Colors.black.withOpacity(0.72),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FooterHint extends StatelessWidget {
  const _FooterHint();

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF16A34A);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    const email = 'dicoding19@gmail.com';

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withOpacity(0.06)
            : Colors.black.withOpacity(0.03),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark
              ? Colors.white.withOpacity(0.10)
              : Colors.black.withOpacity(0.06),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.verified_rounded,
              color: green.withOpacity(0.95), size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Catatan',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    color: isDark
                        ? Colors.white.withOpacity(0.92)
                        : Colors.black.withOpacity(0.80),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Kebijakan privasi ini berlaku untuk versi aplikasi saat ini dan dapat diperbarui sewaktu-waktu. '
                  'Jika ada perubahan penting, kami akan memberi pemberitahuan melalui aplikasi.',
                  style: TextStyle(
                    height: 1.35,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? Colors.white.withOpacity(0.78)
                        : Colors.black.withOpacity(0.62),
                  ),
                ),
                const SizedBox(height: 10),

                // Email (tap -> copy)
                GestureDetector(
                  onTap: () async {
                    await Clipboard.setData(const ClipboardData(text: email));
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content:
                            const Text('Email disalin: dicoding19@gmail.com'),
                        behavior: SnackBarBehavior.floating,
                        backgroundColor: green,
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: green.withOpacity(isDark ? 0.16 : 0.10),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                          color: green.withOpacity(isDark ? 0.32 : 0.20)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.mail_rounded, color: green, size: 18),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            email,
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              color: isDark
                                  ? Colors.white.withOpacity(0.92)
                                  : Colors.black.withOpacity(0.80),
                            ),
                          ),
                        ),
                        Icon(Icons.copy_rounded,
                            color: green.withOpacity(0.95), size: 18),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 8),
                Text(
                  'Ketuk email untuk menyalin. Kamu juga bisa menghubungi kami lewat menu Feedback di aplikasi.',
                  style: TextStyle(
                    height: 1.30,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? Colors.white.withOpacity(0.72)
                        : Colors.black.withOpacity(0.55),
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
