import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ubsi_sport/core/theme/app_theme.dart';
import 'package:ubsi_sport/models/event_model.dart';
import 'package:ubsi_sport/widgets/event_cover.dart';

class EventDetailScreen extends StatefulWidget {
  final EventModel event;

  const EventDetailScreen({super.key, required this.event});

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _showTitle = false;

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
    final show = _scrollController.hasClients && _scrollController.offset > 220;
    if (show != _showTitle) {
      setState(() => _showTitle = show);
    }
  }

  @override
  Widget build(BuildContext context) {
    final event = widget.event;
    final description = event.description?.trim() ?? '';
    final registrationUrl = event.registrationUrl?.trim() ?? '';
    final topInset = MediaQuery.of(context).padding.top;
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final headerHeight = 280 + topInset;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppTheme.pageBg(context),
        body: Stack(
          children: [
            CustomScrollView(
              controller: _scrollController,
              physics: const BouncingScrollPhysics(),
              paintOrder: SliverPaintOrder.lastIsTop,
              slivers: [
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: headerHeight,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Hero(
                          tag: 'event-cover-${event.id}',
                          child: EventCover(event: event, height: headerHeight),
                        ),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.black.withOpacity(0.35),
                                Colors.transparent,
                                const Color(0xFF0A192F).withOpacity(0.82),
                              ],
                              stops: const [0, 0.3, 1],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Transform.translate(
                    offset: const Offset(0, -32),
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
                          40,
                          20,
                          40 + bottomInset,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Wrap(
                                    spacing: 6,
                                    runSpacing: 6,
                                    children: [
                                      EventCategoryChip(event: event),
                                      for (final sport
                                          in event.sportDisplayList)
                                        _buildSportPill(sport),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                EventStatusChip(event: event),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Text(
                              event.title,
                              style: TextStyle(
                                fontSize: 23,
                                fontWeight: FontWeight.w900,
                                color: AppTheme.titleText(context),
                                height: 1.2,
                              ),
                            ),
                            const SizedBox(height: 18),
                            _buildSectionTitle(
                              Icons.info_outline_rounded,
                              'Informasi Kegiatan',
                            ),
                            const SizedBox(height: 10),
                            _buildInfoCard(),
                            if (description.isNotEmpty) ...[
                              const SizedBox(height: 22),
                              _buildSectionTitle(
                                Icons.notes_rounded,
                                'Deskripsi Kegiatan',
                              ),
                              const SizedBox(height: 10),
                              Text(
                                description,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: AppTheme.subtleText(context),
                                  height: 1.65,
                                ),
                              ),
                            ],
                            if (registrationUrl.isNotEmpty) ...[
                              const SizedBox(height: 24),
                              _buildRegisterButton(context, registrationUrl),
                            ],
                            if (event.isPast) ...[
                              const SizedBox(height: 16),
                              _buildPastBanner(),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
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
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: topInset + 56,
        padding: EdgeInsets.only(top: topInset, left: 16, right: 16),
        decoration: BoxDecoration(
          color: _showTitle ? const Color(0xFF0A192F) : Colors.transparent,
          boxShadow: _showTitle
              ? [
                  BoxShadow(
                    color: const Color(0xFF0F172A).withOpacity(0.18),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ]
              : null,
        ),
        child: Align(
          alignment: Alignment.center,
          child: Row(
            children: [
              const _GlassBackButton(),
              const SizedBox(width: 12),
              AnimatedOpacity(
                opacity: _showTitle ? 1 : 0,
                duration: const Duration(milliseconds: 200),
                child: const Text(
                  'Detail Kegiatan',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSportPill(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppTheme.cardSurfaceAlt(context),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          color: AppTheme.subtleText(context),
        ),
      ),
    );
  }

  Widget _buildInfoCard() {
    final event = widget.event;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? const [Color(0xFF162B45), Color(0xFF11243B)]
              : const [Colors.white, Color(0xFFF7FAFF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.border(context)),
        boxShadow: [
          BoxShadow(
            color: (isDark ? Colors.black : const Color(0xFF0F172A))
                .withOpacity(isDark ? 0.22 : 0.10),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildInfoRow(
            Icons.calendar_today_rounded,
            'Tanggal',
            event.formattedDate,
            const Color(0xFF0D6EFD),
          ),
          if (event.timeRange.isNotEmpty) ...[
            Divider(
              height: 24,
              indent: 50,
              color: AppTheme.mutedBorder(context),
            ),
            _buildInfoRow(
              Icons.access_time_rounded,
              'Waktu',
              event.timeRange,
              const Color(0xFFF59E0B),
            ),
          ],
          Divider(height: 24, indent: 50, color: AppTheme.mutedBorder(context)),
          _buildInfoRow(
            Icons.location_on_rounded,
            'Lokasi',
            event.location,
            const Color(0xFF10B981),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value, Color color) {
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: color.withOpacity(0.14),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, size: 19, color: color),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label.toUpperCase(),
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                  color: AppTheme.subtleText(context),
                ),
              ),
              const SizedBox(height: 3),
              Text(
                value,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.titleText(context),
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(IconData icon, String title) {
    return Row(
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: const Color(0xFF0D6EFD).withOpacity(0.10),
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(icon, size: 16, color: const Color(0xFF0D6EFD)),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: AppTheme.titleText(context),
          ),
        ),
      ],
    );
  }

  Widget _buildPastBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.check_circle_rounded,
            size: 16,
            color: AppTheme.statusSuccess,
          ),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'Kegiatan ini telah selesai dilaksanakan.',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: AppTheme.subtleText(context),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRegisterButton(BuildContext context, String url) {
    return Container(
      width: double.infinity,
      height: 52,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
          colors: [Color(0xFF0A192F), Color(0xFF0D6EFD)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0A192F).withOpacity(0.25),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ElevatedButton.icon(
        onPressed: () async {
          await Clipboard.setData(ClipboardData(text: url));
          if (!context.mounted) return;
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text('Link pendaftaran disalin: $url'),
                backgroundColor: const Color(0xFF0F2238),
              ),
            );
        },
        icon: const Icon(Icons.link_rounded, size: 19),
        label: const Text(
          'Daftar / Info Kegiatan',
          style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.bold),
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
