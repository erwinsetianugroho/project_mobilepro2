import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ubsi_sport/core/theme/app_theme.dart';

class FieldRulesScreen extends StatefulWidget {
  const FieldRulesScreen({super.key});

  @override
  State<FieldRulesScreen> createState() => _FieldRulesScreenState();
}

class _FieldRulesScreenState extends State<FieldRulesScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _showTopBar = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_handleScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_handleScroll)
      ..dispose();
    super.dispose();
  }

  void _handleScroll() {
    final show = _scrollController.hasClients && _scrollController.offset > 180;
    if (show != _showTopBar) {
      setState(() => _showTopBar = show);
    }
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppTheme.pageBg(context),
        body: Stack(
          children: [
            SingleChildScrollView(
              controller: _scrollController,
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  _buildHero(topInset),
                  Transform.translate(
                    offset: const Offset(0, -28),
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppTheme.pageBg(context),
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(28),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF0F172A).withOpacity(0.10),
                            blurRadius: 24,
                            offset: const Offset(0, -8),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          20,
                          32,
                          20,
                          28 + bottomInset,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildHighlightCard(),
                            const SizedBox(height: 18),
                            _buildSection(
                              icon: Icons.groups_2_rounded,
                              color: const Color(0xFF0D6EFD),
                              title: 'Ketentuan Umum',
                              items: const [
                                'Lapangan hanya dapat digunakan sesuai jadwal yang telah dipesan melalui aplikasi.',
                                'Datang minimal 10 menit sebelum jadwal untuk persiapan dan pemanasan.',
                                'Tunjukkan bukti booking kepada petugas saat diminta.',
                                'Penggunaan lapangan hanya untuk aktivitas olahraga yang sesuai.',
                              ],
                            ),
                            const SizedBox(height: 14),
                            _buildSection(
                              icon: Icons.checkroom_rounded,
                              color: const Color(0xFFF59E0B),
                              title: 'Perlengkapan & Pakaian',
                              items: const [
                                'Gunakan sepatu olahraga bersol lembut (non-marking) saat bermain.',
                                'Kenakan pakaian olahraga yang sopan, nyaman, dan tidak membahayakan.',
                                'Bawa botol minum sendiri; makanan berat tidak diperbolehkan di area lapangan.',
                                'Gunakan pelindung diri bila diperlukan selama bermain.',
                              ],
                            ),
                            const SizedBox(height: 14),
                            _buildSection(
                              icon: Icons.cleaning_services_rounded,
                              color: const Color(0xFF10B981),
                              title: 'Penggunaan & Kebersihan',
                              items: const [
                                'Jaga kebersihan lapangan dan buang sampah pada tempatnya.',
                                'Dilarang merokok, vaping, atau membawa minuman beralkohol di area fasilitas.',
                                'Rapikan peralatan yang dipinjam setelah selesai digunakan.',
                                'Dilarang menempel, mencoret, atau mengubah fasilitas tanpa izin.',
                              ],
                            ),
                            const SizedBox(height: 14),
                            _buildSection(
                              icon: Icons.health_and_safety_rounded,
                              color: const Color(0xFF8B5CF6),
                              title: 'Keselamatan & Tanggung Jawab',
                              items: const [
                                'Lakukan pemanasan dan kenali batas kemampuan sebelum bermain.',
                                'Bermainlah sportif; hindari kontak fisik yang berlebihan.',
                                'Jaga barang bawaan masing-masing; pengelola tidak bertanggung jawab atas kehilangan.',
                                'Kerusakan fasilitas akibat kelalaian menjadi tanggung jawab pengguna.',
                              ],
                            ),
                            const SizedBox(height: 14),
                            _buildSection(
                              icon: Icons.event_busy_rounded,
                              color: const Color(0xFF0EA5E9),
                              title: 'Pembatalan & Keterlambatan',
                              items: const [
                                'Pembatalan booking dilakukan melalui aplikasi sesuai kebijakan yang berlaku.',
                                'Keterlambatan tidak menambah durasi penggunaan lapangan.',
                                'Jadwal dapat disesuaikan jika ada kegiatan resmi kampus.',
                                'Informasi perubahan jadwal akan disampaikan melalui aplikasi.',
                              ],
                            ),
                            const SizedBox(height: 14),
                            _buildBanCard(),
                            const SizedBox(height: 16),
                            _buildNoteCard(),
                            const SizedBox(height: 22),
                            _buildAcknowledgeButton(context),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            _buildTopBar(topInset),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(double topInset) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      height: topInset + 56,
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              ignoring: !_showTopBar,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                decoration: BoxDecoration(
                  color: _showTopBar
                      ? const Color(0xFF0A192F)
                      : Colors.transparent,
                  boxShadow: _showTopBar
                      ? [
                          BoxShadow(
                            color: const Color(0xFF0F172A).withOpacity(0.18),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ]
                      : null,
                ),
              ),
            ),
          ),
          Positioned(
            left: 20,
            top: topInset + 8,
            child: const _GlassBackButton(),
          ),
          Positioned(
            left: 72,
            right: 20,
            top: topInset + 8,
            height: 40,
            child: IgnorePointer(
              child: AnimatedOpacity(
                opacity: _showTopBar ? 1 : 0,
                duration: const Duration(milliseconds: 200),
                child: const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Aturan & Tata Tertib',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHero(double topInset) {
    return SizedBox(
      height: 240 + topInset,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF0A192F), Color(0xFF0D6EFD)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          Positioned(
            top: -50,
            right: -40,
            child: _buildBlob(170, Colors.white.withOpacity(0.08)),
          ),
          Positioned(
            bottom: -70,
            left: -50,
            child: _buildBlob(200, Colors.white.withOpacity(0.06)),
          ),
          Positioned(
            top: topInset + 58,
            right: -22,
            child: Icon(
              Icons.sports_soccer_rounded,
              size: 150,
              color: Colors.white.withOpacity(0.05),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(20, topInset + 8, 20, 38),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.14),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.20),
                        ),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.bookmark_added_rounded,
                            size: 13,
                            color: Colors.white,
                          ),
                          SizedBox(width: 5),
                          Text(
                            'Wajib dibaca',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.14),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.18),
                        ),
                      ),
                      child: const Icon(
                        Icons.rule_folder_rounded,
                        color: Colors.white,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Aturan & Tata Tertib',
                            style: TextStyle(
                              fontSize: 23,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              height: 1.15,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Lapangan UBSI Sport • Tegal',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFFD6E4FF),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBlob(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [color, color.withOpacity(0)]),
      ),
    );
  }

  Widget _buildHighlightCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: Theme.of(context).brightness == Brightness.dark
              ? const [Color(0xFF162B45), Color(0xFF11243B)]
              : const [Color(0xFFEAF2FF), Color(0xFFF7FAFF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Theme.of(context).brightness == Brightness.dark
              ? const Color(0xFF27486E)
              : const Color(0xFFD7E6FF),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFF0D6EFD).withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.verified_user_rounded,
              size: 21,
              color: Color(0xFF0D6EFD),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Bermain dengan nyaman & aman',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.titleText(context),
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Dengan menggunakan lapangan, kamu dianggap telah membaca dan menyetujui seluruh aturan berikut.',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: AppTheme.subtleText(context),
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection({
    required IconData icon,
    required Color color,
    required String title,
    required List<String> items,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      decoration: BoxDecoration(
        color: AppTheme.cardSurface(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.border(context)),
        boxShadow: [
          BoxShadow(
            color:
                (Theme.of(context).brightness == Brightness.dark
                        ? Colors.black
                        : const Color(0xFF0F172A))
                    .withOpacity(
                      Theme.of(context).brightness == Brightness.dark
                          ? 0.22
                          : 0.05,
                    ),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, size: 19, color: color),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.titleText(context),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${items.length}',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < items.length; i++) ...[
            _buildRuleItem(items[i], color),
            if (i != items.length - 1) const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }

  Widget _buildRuleItem(String text, Color color) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.only(top: 5),
          width: 6,
          height: 6,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 12.5,
              color: AppTheme.subtleText(context),
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBanCard() {
    const items = [
      'Membawa senjata, narkoba, atau minuman beralkohol.',
      'Menggunakan lapangan tanpa booking resmi.',
      'Mencoret, menempel, atau merusak fasilitas kampus.',
      'Bertindak kasar atau mengganggu ketertiban kampus.',
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFF3A1D24)
            : const Color(0xFFFFF5F5),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Theme.of(context).brightness == Brightness.dark
              ? const Color(0xFF7F2A3A)
              : const Color(0xFFFECACA),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: const Color(0xFFEF4444).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.gpp_bad_rounded,
                  size: 19,
                  color: Color(0xFFEF4444),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Dilarang Keras',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: Theme.of(context).brightness == Brightness.dark
                        ? const Color(0xFFFCA5A5)
                        : const Color(0xFFB91C1C),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < items.length; i++) ...[
            _buildBanItem(items[i]),
            if (i != items.length - 1) const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }

  Widget _buildBanItem(String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 1),
          child: Icon(Icons.close_rounded, size: 14, color: Color(0xFFEF4444)),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 12.5,
              color: Theme.of(context).brightness == Brightness.dark
                  ? const Color(0xFFFECACA)
                  : const Color(0xFF7F1D1D),
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNoteCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFF3A2F12)
            : const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).brightness == Brightness.dark
              ? const Color(0xFF6B5316)
              : const Color(0xFFFDE68A),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_rounded, size: 18, color: Color(0xFFD97706)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Pelanggaran terhadap aturan dapat mengakibatkan teguran, penghentian penggunaan lapangan, hingga pemblokiran akun.',
              style: TextStyle(
                fontSize: 11.5,
                color: Theme.of(context).brightness == Brightness.dark
                    ? const Color(0xFFFDE68A)
                    : const Color(0xFF92400E),
                height: 1.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAcknowledgeButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          gradient: const LinearGradient(
            colors: [Color(0xFF0A192F), Color(0xFF0D6EFD)],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0A192F).withOpacity(0.22),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ElevatedButton.icon(
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.check_circle_rounded, size: 19),
          label: const Text(
            'Saya Mengerti',
            style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(26),
            ),
          ),
        ),
      ),
    );
  }
}

class _GlassBackButton extends StatelessWidget {
  const _GlassBackButton();

  @override
  Widget build(BuildContext context) {
    return ClipOval(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Material(
          color: Colors.white.withOpacity(0.18),
          child: InkWell(
            onTap: () => Navigator.of(context).maybePop(),
            child: const SizedBox(
              width: 40,
              height: 40,
              child: Icon(
                Icons.arrow_back_rounded,
                size: 20,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
