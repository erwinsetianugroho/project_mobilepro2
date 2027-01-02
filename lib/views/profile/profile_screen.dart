import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:ubsi_sport/core/theme/app_theme.dart';
import 'package:ubsi_sport/core/theme/theme_controller.dart';
import 'package:ubsi_sport/models/profile_model.dart';
import 'package:ubsi_sport/services/auth_service.dart';
import 'package:ubsi_sport/services/booking_service.dart';
import 'package:ubsi_sport/views/auth/auth_wrapper.dart';
import 'package:ubsi_sport/views/profile/contact_facility_screen.dart';
import 'package:ubsi_sport/views/profile/field_rules_screen.dart';

class ProfileScreen extends StatefulWidget {
  final ProfileModel profile;

  const ProfileScreen({super.key, required this.profile});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _bookingService = BookingService();
  int _totalBookings = 0;
  bool _isLoadingStats = true;

  @override
  void initState() {
    super.initState();
    _loadUserStats();
  }

  Future<void> _loadUserStats() async {
    try {
      final list = await _bookingService.getMyBookings();
      if (mounted) {
        setState(() {
          _totalBookings = list.length;
          _isLoadingStats = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoadingStats = false);
    }
  }

  Future<void> _showLogoutDialog() async {
    final isDark = AppTheme.isDark(context);
    final confirmed = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: isDark ? 0.62 : 0.45),
      builder: (_) => _LogoutDialog(onSignOut: () => AuthService().signOut()),
    );

    if (confirmed == true && mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const AuthWrapper()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final userEmail = Supabase.instance.client.auth.currentUser?.email ?? '-';
    final isMahasiswa = widget.profile.isMahasiswa;

    return Scaffold(
      backgroundColor: AppTheme.pageBg(context),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            // Hero Header with glowing profile
            _buildHeroHeader(userEmail, isMahasiswa),

            const SizedBox(height: 18),

            // Quick Stats Card (Floating look)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _buildStatsCard(isMahasiswa),
            ),

            const SizedBox(height: 24),

            // Profile Information Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _buildInfoSection(userEmail, isMahasiswa),
            ),

            const SizedBox(height: 20),

            // Tampilan / tema
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _buildAppearanceSection(),
            ),

            const SizedBox(height: 20),

            // Quick App Features & Help
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _buildSupportSection(),
            ),

            const SizedBox(height: 28),

            // Logout Button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _buildLogoutButton(),
            ),

            const SizedBox(
              height: 110,
            ), // Bottom padding for floating navigation bar
          ],
        ),
      ),
    );
  }

  Widget _buildHeroHeader(String userEmail, bool isMahasiswa) {
    final nim = widget.profile.nim;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 52, 20, 24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0B5ED7), Color(0xFF00B4DB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0072FF).withOpacity(0.22),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header Bar
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Profil Saya',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.16),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withOpacity(0.24)),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.verified_user_rounded,
                      size: 14,
                      color: Colors.white,
                    ),
                    SizedBox(width: 5),
                    Text(
                      'Akun Aktif',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Glass card for avatar, name, email, and role
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.14),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white.withOpacity(0.28)),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF062B5B).withOpacity(0.18),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Row(
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [Colors.white, Color(0xFFB9F3FF)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.18),
                            blurRadius: 14,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: CircleAvatar(
                        radius: 32,
                        backgroundColor: const Color(0xFF0A192F),
                        backgroundImage: widget.profile.avatarUrl != null
                            ? NetworkImage(widget.profile.avatarUrl!)
                            : null,
                        child: widget.profile.avatarUrl == null
                            ? const Icon(
                                Icons.person_rounded,
                                size: 36,
                                color: Color(0xFF00D2FF),
                              )
                            : null,
                      ),
                    ),
                    Positioned(
                      right: 2,
                      bottom: 2,
                      child: Container(
                        width: 15,
                        height: 15,
                        decoration: BoxDecoration(
                          color: const Color(0xFF22C55E),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2.5),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.profile.fullName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        userEmail,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.white.withOpacity(0.75),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.18),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.24),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  isMahasiswa
                                      ? Icons.school_rounded
                                      : Icons.person_outline_rounded,
                                  size: 12,
                                  color: Colors.white,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  isMahasiswa
                                      ? 'Mahasiswa UBSI'
                                      : 'Pengguna Umum',
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (isMahasiswa && nim != null && nim.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.2),
                                ),
                              ),
                              child: Text(
                                'NIM $nim',
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCard(bool isMahasiswa) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
      decoration: BoxDecoration(
        color: AppTheme.cardSurface(context),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.border(context)),
        boxShadow: [
          BoxShadow(
            color: (isDark ? Colors.black : const Color(0xFF0F172A))
                .withOpacity(isDark ? 0.22 : 0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem(
            icon: Icons.sports_soccer_rounded,
            iconColor: const Color(0xFF0D6EFD),
            label: 'Total Sewa',
            value: _isLoadingStats ? '...' : '$_totalBookings x',
          ),
          Container(width: 1, height: 38, color: AppTheme.mutedBorder(context)),
          _buildStatItem(
            icon: Icons.verified_rounded,
            iconColor: const Color(0xFF10B981),
            label: 'Status Akun',
            value: 'Aktif',
          ),
          Container(width: 1, height: 38, color: AppTheme.mutedBorder(context)),
          _buildStatItem(
            icon: Icons.local_offer_rounded,
            iconColor: const Color(0xFFF59E0B),
            label: 'Tarif Khusus',
            value: isMahasiswa ? 'Diskon 70%' : 'Reguler',
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
  }) {
    return Column(
      children: [
        Icon(icon, color: iconColor, size: 22),
        const SizedBox(height: 6),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.68),
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoSection(String userEmail, bool isMahasiswa) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF162B45) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark ? const Color(0xFF27486E) : const Color(0xFFE2EAF4),
        ),
        boxShadow: [
          BoxShadow(
            color: (isDark ? Colors.black : const Color(0xFF0F172A))
                .withOpacity(isDark ? 0.22 : 0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.badge_rounded,
                color: Color(0xFF0D6EFD),
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Informasi Akun',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (isMahasiswa && widget.profile.nim != null) ...[
            _buildInfoTile(
              icon: Icons.badge_outlined,
              label: 'NIM Mahasiswa',
              value: widget.profile.nim!,
              isHighlight: true,
            ),
            Divider(
              height: 24,
              thickness: 1,
              indent: 54,
              color: isDark ? const Color(0xFF2D4F75) : const Color(0xFFDCE5F2),
            ),
          ],
          _buildInfoTile(
            icon: Icons.email_outlined,
            label: 'Email Terdaftar',
            value: userEmail,
          ),
          Divider(
            height: 24,
            thickness: 1,
            indent: 54,
            color: isDark ? const Color(0xFF2D4F75) : const Color(0xFFDCE5F2),
          ),
          _buildInfoTile(
            icon: Icons.phone_android_rounded,
            label: 'No. WhatsApp / HP',
            value: widget.profile.phone ?? '-',
          ),
          Divider(
            height: 24,
            thickness: 1,
            indent: 54,
            color: isDark ? const Color(0xFF2D4F75) : const Color(0xFFDCE5F2),
          ),
          _buildInfoTile(
            icon: Icons.location_city_rounded,
            label: 'Lokasi Kampus',
            value: 'UBSI Kampus Tegal',
          ),
        ],
      ),
    );
  }

  Widget _buildInfoTile({
    required IconData icon,
    required String label,
    required String value,
    bool isHighlight = false,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: isHighlight
                ? (isDark ? const Color(0xFF11243B) : const Color(0xFFEFF6FF))
                : (isDark ? const Color(0xFF11243B) : const Color(0xFFF8FAFC)),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(
            icon,
            color: isHighlight
                ? const Color(0xFF5EA2FF)
                : (isDark ? const Color(0xFFB6C7DA) : const Color(0xFF64748B)),
            size: 20,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  color: isDark ? const Color(0xFFB6C7DA) : AppTheme.textMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: isHighlight
                      ? const Color(0xFF5EA2FF)
                      : Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAppearanceSection() {
    final controller = ThemeController.instance;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF162B45) : Colors.white;
    final borderColor = isDark
        ? const Color(0xFF27486E)
        : const Color(0xFFE2EAF4);
    final titleColor = isDark ? const Color(0xFFF8FAFC) : AppTheme.textDark;
    final subtitleColor = isDark ? const Color(0xFFB6C7DA) : AppTheme.textMuted;

    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final mode = controller.mode;
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: borderColor),
            boxShadow: [
              BoxShadow(
                color: (isDark ? Colors.black : const Color(0xFF0F172A))
                    .withOpacity(isDark ? 0.22 : 0.08),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.dark_mode_rounded,
                    color: const Color(0xFF0D6EFD),
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Tampilan',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: titleColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Default mengikuti sistem. Aktifkan mode gelap untuk tampilan hitam dengan kartu biru tua.',
                style: TextStyle(fontSize: 12, color: subtitleColor),
              ),
              const SizedBox(height: 14),
              SegmentedButton<ThemeMode>(
                segments: const [
                  ButtonSegment<ThemeMode>(
                    value: ThemeMode.system,
                    icon: Icon(Icons.brightness_auto_rounded, size: 16),
                    label: Text('Sistem'),
                  ),
                  ButtonSegment<ThemeMode>(
                    value: ThemeMode.dark,
                    icon: Icon(Icons.dark_mode_rounded, size: 16),
                    label: Text('Gelap'),
                  ),
                ],
                selected: {
                  mode == ThemeMode.dark ? ThemeMode.dark : ThemeMode.system,
                },
                showSelectedIcon: false,
                onSelectionChanged: (selection) {
                  controller.setMode(selection.first);
                },
                style: ButtonStyle(
                  visualDensity: VisualDensity.compact,
                  backgroundColor: WidgetStateProperty.resolveWith((states) {
                    if (states.contains(WidgetState.selected)) {
                      return isDark
                          ? const Color(0xFF1E4F86)
                          : AppTheme.primaryBlue;
                    }
                    return isDark
                        ? const Color(0xFF11243B)
                        : const Color(0xFFF1F5F9);
                  }),
                  foregroundColor: WidgetStateProperty.resolveWith((states) {
                    if (states.contains(WidgetState.selected))
                      return Colors.white;
                    return isDark
                        ? const Color(0xFFD9E8FA)
                        : const Color(0xFF475569);
                  }),
                  side: WidgetStatePropertyAll(
                    BorderSide(
                      color: isDark
                          ? const Color(0xFF27486E)
                          : const Color(0xFFDCE5F2),
                    ),
                  ),
                  textStyle: const WidgetStatePropertyAll(
                    TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSupportSection() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF162B45) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark ? const Color(0xFF27486E) : const Color(0xFFE2EAF4),
        ),
        boxShadow: [
          BoxShadow(
            color: (isDark ? Colors.black : const Color(0xFF0F172A))
                .withOpacity(isDark ? 0.22 : 0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.help_outline_rounded,
                color: Color(0xFF0D6EFD),
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Pusat Bantuan & Info',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _buildActionTile(
            icon: Icons.rule_folder_outlined,
            title: 'Aturan & Tata Tertib Lapangan',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FieldRulesScreen()),
              );
            },
          ),
          Divider(
            height: 22,
            thickness: 1,
            indent: 48,
            color: Theme.of(context).brightness == Brightness.dark
                ? const Color(0xFF2D4F75)
                : const Color(0xFFDCE5F2),
          ),
          _buildActionTile(
            icon: Icons.support_agent_rounded,
            title: 'Hubungi Pengelola Fasilitas Kampus',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ContactFacilityScreen(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildActionTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.dark
                    ? const Color(0xFF1A3558)
                    : const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: Theme.of(context).brightness == Brightness.dark
                    ? const Color(0xFFD7E6F7)
                    : const Color(0xFF475569),
                size: 18,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 14,
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.45),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogoutButton() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      height: 52,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF3A1D24) : const Color(0xFFFEE2E2),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: isDark ? const Color(0xFF7F2A3A) : const Color(0xFFFECACA),
        ),
      ),
      child: TextButton.icon(
        onPressed: _showLogoutDialog,
        icon: const Icon(
          Icons.logout_rounded,
          color: Color(0xFFDC2626),
          size: 20,
        ),
        label: const Text(
          'Keluar dari Akun',
          style: TextStyle(
            color: Color(0xFFDC2626),
            fontWeight: FontWeight.w800,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}

class _LogoutDialog extends StatefulWidget {
  final Future<void> Function() onSignOut;

  const _LogoutDialog({required this.onSignOut});

  @override
  State<_LogoutDialog> createState() => _LogoutDialogState();
}

class _LogoutDialogState extends State<_LogoutDialog> {
  bool _isLoggingOut = false;

  Future<void> _handleLogout() async {
    if (_isLoggingOut) return;

    setState(() => _isLoggingOut = true);
    try {
      await Future.wait([
        widget.onSignOut(),
        Future<void>.delayed(const Duration(milliseconds: 650)),
      ]);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoggingOut = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal keluar: ${e.toString()}'),
          backgroundColor: AppTheme.statusDanger,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppTheme.isDark(context);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Container(
        width: 360,
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
        decoration: BoxDecoration(
          color: AppTheme.cardSurface(context),
          borderRadius: BorderRadius.circular(28),
          border: isDark ? Border.all(color: AppTheme.darkBorder) : null,
          boxShadow: [
            BoxShadow(
              color: (isDark ? Colors.black : const Color(0xFF0A192F))
                  .withValues(alpha: isDark ? 0.45 : 0.18),
              blurRadius: 40,
              offset: const Offset(0, 20),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.statusDanger.withValues(
                  alpha: isDark ? 0.16 : 0.1,
                ),
              ),
              child: Icon(
                Icons.logout_rounded,
                color: isDark ? const Color(0xFFFF6B6B) : AppTheme.statusDanger,
                size: 30,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Keluar Akun?',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: AppTheme.titleText(context),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Apakah kamu yakin ingin keluar dari akun UBSI Tegal Sport?',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                height: 1.5,
                color: AppTheme.subtleText(context),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: OutlinedButton(
                      onPressed: _isLoggingOut
                          ? null
                          : () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: isDark
                            ? AppTheme.cardSurfaceAlt(context)
                            : null,
                        foregroundColor: isDark
                            ? AppTheme.bodyText(context)
                            : const Color(0xFF64748B),
                        side: BorderSide(
                          color: isDark
                              ? AppTheme.mutedBorder(context)
                              : const Color(0xFFE2E8F0),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'Batal',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: _isLoggingOut ? null : _handleLogout,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.statusDanger,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: AppTheme.statusDanger
                            .withOpacity(0.65),
                        disabledForegroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: _isLoggingOut
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2.4,
                              ),
                            )
                          : const Text(
                              'Ya, Keluar',
                              style: TextStyle(fontWeight: FontWeight.w800),
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
