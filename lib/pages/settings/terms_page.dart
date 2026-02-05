import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class TermsPage extends StatelessWidget {
  const TermsPage({super.key});

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF16A34A);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Syarat & Ketentuan',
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
            icon: Icons.description_rounded,
            paragraphs: [
              'Syarat & Ketentuan ini mengatur penggunaan aplikasi NusaLingo (Belajar Bahasa Daerah).',
              'Dengan mengakses atau menggunakan aplikasi, kamu dianggap telah membaca, memahami, dan menyetujui ketentuan di bawah ini.',
            ],
          ),
          SizedBox(height: 12),
          _SectionCard(
            title: 'Tujuan Penggunaan',
            icon: Icons.school_rounded,
            bullets: [
              'Aplikasi digunakan untuk pembelajaran bahasa daerah dan tujuan positif.',
              'Kamu setuju untuk menggunakan fitur Materi, Kuis, dan Kamus secara wajar dan tidak melanggar hukum.',
            ],
            note:
                'Jika kamu menggunakan aplikasi untuk keperluan institusi/kelas, pastikan sudah mendapatkan izin pihak terkait.',
          ),
          SizedBox(height: 12),
          _SectionCard(
            title: 'Akun & Keamanan',
            icon: Icons.person_rounded,
            bullets: [
              'Kamu bertanggung jawab atas aktivitas yang terjadi di akunmu.',
              'Jaga kerahasiaan email dan password. Jangan membagikan kredensial kepada pihak lain.',
              'Jika ada aktivitas mencurigakan, segera ubah password dan hubungi kami melalui kontak yang tersedia.',
            ],
          ),
          SizedBox(height: 12),
          _SectionCard(
            title: 'Konten & Pembaruan',
            icon: Icons.update_rounded,
            paragraphs: [
              'Materi, kuis, dan kamus dapat diperbarui atau diubah sewaktu-waktu untuk meningkatkan kualitas pembelajaran.',
              'Kami berupaya menjaga konten tetap akurat, namun tidak menjamin semua materi selalu bebas dari kekeliruan.',
            ],
            note:
                'Jika kamu menemukan kesalahan terjemahan atau materi, silakan kirim laporan melalui menu Feedback.',
          ),
          SizedBox(height: 12),
          _SectionCard(
            title: 'Larangan',
            icon: Icons.block_rounded,
            bullets: [
              'Menggunakan aplikasi untuk tindakan yang melanggar hukum atau merugikan pihak lain.',
              'Mencoba mengakses sistem/fitur secara tidak sah (misalnya eksploitasi bug, scraping berlebihan, atau merusak layanan).',
              'Mengunggah/menyebarkan konten yang mengandung SARA, kebencian, pelecehan, pornografi, atau kekerasan.',
            ],
          ),
          SizedBox(height: 12),
          _SectionCard(
            title: 'Pembatasan Akses',
            icon: Icons.gpp_bad_rounded,
            paragraphs: [
              'Jika terjadi pelanggaran ketentuan, kami berhak membatasi akses akun, menonaktifkan fitur tertentu, atau melakukan tindakan lain yang diperlukan untuk menjaga keamanan layanan.',
              'Pembatasan dapat bersifat sementara atau permanen sesuai tingkat pelanggaran.',
            ],
          ),
          SizedBox(height: 12),
          _SectionCard(
            title: 'Batasan Tanggung Jawab',
            icon: Icons.warning_amber_rounded,
            paragraphs: [
              'Aplikasi disediakan “sebagaimana adanya”. Kami tidak bertanggung jawab atas kerugian tidak langsung yang timbul akibat penggunaan aplikasi.',
              'Kamu bertanggung jawab untuk memastikan perangkat dan koneksi internet memadai saat menggunakan aplikasi.',
            ],
          ),
          SizedBox(height: 12),
          _SectionCard(
            title: 'Perubahan Ketentuan',
            icon: Icons.refresh_rounded,
            paragraphs: [
              'Syarat & Ketentuan ini dapat diperbarui sewaktu-waktu. Jika ada perubahan penting, kami akan memberikan pemberitahuan melalui aplikasi.',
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
            child: Icon(Icons.rule_rounded, color: green),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Gunakan aplikasi secara bijak.\nKetentuan ini membantu menjaga keamanan dan kenyamanan belajar.',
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
                  'Dengan tetap menggunakan aplikasi setelah perubahan, kamu dianggap setuju dengan ketentuan terbaru. '
                  'Jika kamu tidak setuju, kamu dapat berhenti menggunakan aplikasi.',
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
                        color: green.withOpacity(isDark ? 0.32 : 0.20),
                      ),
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
