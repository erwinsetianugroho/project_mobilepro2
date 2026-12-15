import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ubsi_sport/core/theme/app_theme.dart';
import 'package:url_launcher/url_launcher.dart';

class ContactFacilityScreen extends StatefulWidget {
  const ContactFacilityScreen({super.key});

  @override
  State<ContactFacilityScreen> createState() => _ContactFacilityScreenState();
}

class _ContactFacilityScreenState extends State<ContactFacilityScreen> {
  static const _whatsappDisplay = '0895-3329-99851';
  static const _whatsappRaw = '62895332999851';
  static const _phoneRaw = '0895332999851';
  static const _email = 'kampus_k7@bsi.ac.id';
  static const _address =
      'Jl. Sipelem No. 22, Kel. Kraton, Kec. Tegal Barat, Kota Tegal, Jawa Tengah 52112';
  static const _mapsQuery = 'UBSI Kampus Tegal Jl. Sipelem No. 22 Tegal Barat';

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
                            color:
                                (Theme.of(context).brightness == Brightness.dark
                                        ? Colors.black
                                        : const Color(0xFF0F172A))
                                    .withOpacity(0.10),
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
                            _buildIntroCard(),
                            const SizedBox(height: 20),
                            _buildSectionLabel(
                              Icons.chat_bubble_outline_rounded,
                              'Kanal Kontak',
                            ),
                            const SizedBox(height: 10),
                            _buildContactTile(
                              icon: Icons.chat_rounded,
                              color: const Color(0xFF25D366),
                              label: 'WhatsApp',
                              value: _whatsappDisplay,
                              hint: 'Respons tercepat pada jam layanan',
                              onTap: () => _openWhatsApp(context),
                              onCopy: () => _copy(
                                context,
                                _whatsappDisplay,
                                'Nomor WhatsApp',
                              ),
                            ),
                            const SizedBox(height: 10),
                            _buildContactTile(
                              icon: Icons.call_rounded,
                              color: const Color(0xFF0D6EFD),
                              label: 'Telepon Kampus',
                              value: _whatsappDisplay,
                              hint: 'Layanan mahasiswa UBSI Tegal',
                              onTap: () => _openUrl(context, 'tel:$_phoneRaw'),
                              onCopy: () => _copy(
                                context,
                                _whatsappDisplay,
                                'Nomor telepon',
                              ),
                            ),
                            const SizedBox(height: 10),
                            _buildContactTile(
                              icon: Icons.alternate_email_rounded,
                              color: const Color(0xFFF59E0B),
                              label: 'Email',
                              value: _email,
                              hint: 'Pertanyaan resmi & surat menyurat',
                              onTap: () => _openUrl(
                                context,
                                'mailto:$_email?subject=${Uri.encodeComponent('Pertanyaan Fasilitas UBSI Sport Tegal')}',
                              ),
                              onCopy: () =>
                                  _copy(context, _email, 'Alamat email'),
                            ),
                            const SizedBox(height: 20),
                            _buildSectionLabel(
                              Icons.location_on_outlined,
                              'Lokasi & Jam Layanan',
                            ),
                            const SizedBox(height: 10),
                            _buildLocationCard(context),
                            const SizedBox(height: 10),
                            _buildHoursCard(),
                            const SizedBox(height: 20),
                            _buildSectionLabel(
                              Icons.tips_and_updates_outlined,
                              'Panduan Menghubungi',
                            ),
                            const SizedBox(height: 10),
                            _buildGuideCard(),
                            const SizedBox(height: 20),
                            _buildWhatsAppCta(context),
                            const SizedBox(height: 12),
                            _buildNoteCard(),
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
            right: -18,
            child: Icon(
              Icons.support_agent_rounded,
              size: 150,
              color: Colors.white.withOpacity(0.06),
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
                            Icons.verified_rounded,
                            size: 13,
                            color: Colors.white,
                          ),
                          SizedBox(width: 5),
                          Text(
                            'Layanan Kampus',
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
                        Icons.headset_mic_rounded,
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
                            'Hubungi Pengelola',
                            style: TextStyle(
                              fontSize: 23,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              height: 1.15,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Fasilitas Olahraga UBSI Tegal',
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

  Widget _buildIntroCard() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: isDark
            ? null
            : const LinearGradient(
                colors: [Color(0xFFEAF2FF), Color(0xFFF7FAFF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
        color: isDark ? AppTheme.cardSurface(context) : null,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.border(context)),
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
              Icons.support_agent_rounded,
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
                  'Kami siap membantu',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.titleText(context),
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Sampaikan pertanyaan seputar booking, fasilitas, atau kendala di lapangan. Tim pengelola akan membantu pada jam layanan.',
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

  Widget _buildSectionLabel(IconData icon, String title) {
    return Row(
      children: [
        Container(
          width: 3,
          height: 15,
          decoration: BoxDecoration(
            color: const Color(0xFF0D6EFD),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Icon(icon, size: 15, color: const Color(0xFF0D6EFD)),
        const SizedBox(width: 6),
        Text(
          title,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: AppTheme.titleText(context),
          ),
        ),
      ],
    );
  }

  Widget _buildContactTile({
    required IconData icon,
    required Color color,
    required String label,
    required String value,
    required String hint,
    required VoidCallback onTap,
    required VoidCallback onCopy,
  }) {
    return Material(
      color: AppTheme.cardSurface(context),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppTheme.border(context)),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label.toUpperCase(),
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                        color: AppTheme.subtleText(context),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.titleText(context),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      hint,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10.5,
                        color: AppTheme.subtleText(context),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              IconButton(
                onPressed: onCopy,
                icon: const Icon(Icons.copy_rounded, size: 17),
                color: const Color(0xFF94A3B8),
                tooltip: 'Salin',
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints.tightFor(
                  width: 34,
                  height: 34,
                ),
                visualDensity: VisualDensity.compact,
              ),
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.10),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.arrow_forward_rounded,
                  size: 16,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLocationCard(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardSurface(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.border(context)),
        boxShadow: [
          BoxShadow(
            color: (isDark ? Colors.black : const Color(0xFF0F172A))
                .withOpacity(isDark ? 0.22 : 0.05),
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
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.location_on_rounded,
                  size: 21,
                  color: Color(0xFF10B981),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Kampus UBSI Tegal',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.titleText(context),
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Gedung pengelola fasilitas olahraga',
                      style: TextStyle(
                        fontSize: 10.5,
                        color: AppTheme.subtleText(context),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            _address,
            style: TextStyle(
              fontSize: 12.5,
              color: AppTheme.subtleText(context),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 40,
            child: OutlinedButton.icon(
              onPressed: () => _openUrl(
                context,
                'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(_mapsQuery)}',
              ),
              icon: const Icon(Icons.map_rounded, size: 17),
              label: const Text(
                'Buka di Google Maps',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF0D6EFD),
                backgroundColor: isDark
                    ? AppTheme.cardSurfaceAlt(context)
                    : const Color(0xFFF5F9FF),
                side: BorderSide(
                  color: isDark
                      ? AppTheme.border(context)
                      : const Color(0xFFD7E6FF),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHoursCard() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      decoration: BoxDecoration(
        color: AppTheme.cardSurface(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.border(context)),
        boxShadow: [
          BoxShadow(
            color: (isDark ? Colors.black : const Color(0xFF0F172A))
                .withOpacity(isDark ? 0.22 : 0.05),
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
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFFF59E0B).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.schedule_rounded,
                  size: 21,
                  color: Color(0xFFF59E0B),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Jam Layanan',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.titleText(context),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppTheme.cardSurfaceAlt(context),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'WIB',
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.subtleText(context),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _buildHoursRow('Senin – Jumat', '07.30 – 21.00', isOpen: true),
          Divider(height: 20, color: AppTheme.mutedBorder(context)),
          _buildHoursRow('Sabtu', '07.30 - 14.00', isOpen: true),
          Divider(height: 20, color: AppTheme.mutedBorder(context)),
          _buildHoursRow('Minggu & Libur Nasional', 'Tutup', isOpen: false),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildHoursRow(String day, String time, {required bool isOpen}) {
    final color = isOpen ? const Color(0xFF10B981) : const Color(0xFF94A3B8);
    return Row(
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            day,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: AppTheme.titleText(context),
            ),
          ),
        ),
        Text(
          time,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildGuideCard() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardSurface(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.border(context)),
        boxShadow: [
          BoxShadow(
            color: (isDark ? Colors.black : const Color(0xFF0F172A))
                .withOpacity(isDark ? 0.22 : 0.05),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildGuideStep(
            '1',
            'Siapkan data diri',
            'Cantumkan nama, NIM, dan nomor WhatsApp yang aktif.',
          ),
          const SizedBox(height: 14),
          _buildGuideStep(
            '2',
            'Sertakan detail kendala',
            'Sebutkan lapangan, tanggal, dan jam terkait booking.',
          ),
          const SizedBox(height: 14),
          _buildGuideStep(
            '3',
            'Kirim melalui WhatsApp',
            'Cara tercepat untuk mendapat respons dari pengelola.',
          ),
        ],
      ),
    );
  }

  Widget _buildGuideStep(String number, String title, String description) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            color: const Color(0xFF0D6EFD).withOpacity(0.12),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              number,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: Color(0xFF0D6EFD),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.titleText(context),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                description,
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
                    'Hubungi Pengelola',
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

  Widget _buildWhatsAppCta(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          gradient: const LinearGradient(
            colors: [Color(0xFF25D366), Color(0xFF128C7E)],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF128C7E).withOpacity(0.25),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ElevatedButton.icon(
          onPressed: () => _openWhatsApp(context),
          icon: const Icon(Icons.chat_rounded, size: 19),
          label: const Text(
            'Chat Admin via WhatsApp',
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

  Widget _buildNoteCard() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF3A2F12) : const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? const Color(0xFF6B5316) : const Color(0xFFFDE68A),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_rounded, size: 18, color: Color(0xFFD97706)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Jam layanan dapat berubah pada hari libur nasional. Untuk urusan akademik, hubungi layanan mahasiswa kampus.',
              style: TextStyle(
                fontSize: 11.5,
                color: isDark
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

  Future<void> _openWhatsApp(BuildContext context) {
    final message = Uri.encodeComponent(
      'Halo Admin UBSI Sport Tegal, saya ingin bertanya mengenai fasilitas lapangan.',
    );
    return _openUrl(context, 'https://wa.me/$_whatsappRaw?text=$message');
  }

  Future<void> _openUrl(BuildContext context, String url) async {
    final messenger = ScaffoldMessenger.of(context);
    var launched = false;
    try {
      launched = await launchUrl(Uri.parse(url));
    } catch (_) {
      launched = false;
    }
    if (!launched && context.mounted) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Tidak dapat membuka aplikasi. Silakan salin kontak secara manual.',
            ),
            backgroundColor: Color(0xFF0F2238),
          ),
        );
    }
  }

  Future<void> _copy(BuildContext context, String text, String label) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('$label disalin: $text'),
          backgroundColor: const Color(0xFF0F2238),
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
