import 'package:flutter/material.dart';
import 'package:ubsi_sport/core/theme/app_theme.dart';
import 'package:ubsi_sport/models/event_model.dart';
import 'package:ubsi_sport/services/event_service.dart';
import 'package:ubsi_sport/views/admin/event_form_screen.dart';
import 'package:ubsi_sport/widgets/event_cover.dart';

class ManageEventsScreen extends StatefulWidget {
  const ManageEventsScreen({super.key});

  @override
  State<ManageEventsScreen> createState() => _ManageEventsScreenState();
}

class _ManageEventsScreenState extends State<ManageEventsScreen> {
  final _eventService = EventService();

  List<EventModel> _events = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadEvents();
  }

  Future<void> _loadEvents({bool showLoading = true}) async {
    if (showLoading) setState(() => _isLoading = true);
    try {
      final list = await _eventService.getAllEventsForAdmin();
      if (!mounted) return;
      setState(() {
        _events = list;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memuat kegiatan: ${e.toString()}'),
          backgroundColor: AppTheme.statusDanger,
        ),
      );
    }
  }

  Future<void> _openForm([EventModel? event]) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => EventFormScreen(event: event)),
    );
    if (saved == true) {
      await _loadEvents(showLoading: false);
    }
  }

  Future<void> _confirmDelete(EventModel event) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.cardSurface(context),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Hapus Kegiatan?'),
        content: Text('"${event.title}" akan dihapus permanen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Hapus',
              style: TextStyle(
                color: AppTheme.statusDanger,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await _eventService.deleteEvent(event.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Kegiatan berhasil dihapus'),
          backgroundColor: AppTheme.statusSuccess,
        ),
      );
      await _loadEvents(showLoading: false);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menghapus kegiatan: ${e.toString()}'),
          backgroundColor: AppTheme.statusDanger,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.pageBg(context),
      appBar: AppBar(
        title: const Text('Turnamen & Kegiatan'),
        backgroundColor: const Color(0xFF0A192F),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Muat ulang',
            onPressed: () => _loadEvents(),
          ),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 110),
        child: FloatingActionButton.extended(
          onPressed: () => _openForm(),
          backgroundColor: AppTheme.primaryBlue,
          foregroundColor: Colors.white,
          icon: const Icon(Icons.add_rounded),
          label: const Text(
            'Tambah Kegiatan',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _loadEvents,
        color: AppTheme.primaryBlue,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _events.isEmpty
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                padding: const EdgeInsets.fromLTRB(32, 32, 32, 180),
                children: [
                  const SizedBox(height: 80),
                  Icon(
                    Icons.emoji_events_outlined,
                    size: 64,
                    color: AppTheme.iconMuted(context),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Belum Ada Kegiatan',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.titleText(context),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Tambahkan turnamen atau kegiatan kampus untuk ditampilkan ke pengguna.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.subtleText(context),
                    ),
                  ),
                ],
              )
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 180),
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                itemCount: _events.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) =>
                    _buildEventCard(_events[index]),
              ),
      ),
    );
  }

  Widget _buildEventCard(EventModel event) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.cardSurface(context),
        borderRadius: BorderRadius.circular(18),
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
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: EventCover(event: event, width: 74, height: 74),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    EventCategoryChip(event: event, compact: true),
                    const SizedBox(width: 6),
                    if (!event.isPublished) _buildDraftBadge(),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  event.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.titleText(context),
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(
                      Icons.calendar_today_outlined,
                      size: 13,
                      color: AppTheme.isDark(context)
                          ? const Color(0xFF8FC2FF)
                          : const Color(0xFF0D6EFD),
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        event.formattedDate,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.subtleText(context),
                        ),
                      ),
                    ),
                  ],
                ),
                if (event.sportDisplayList.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.sports_rounded,
                        size: 13,
                        color: AppTheme.isDark(context)
                            ? const Color(0xFF8FC2FF)
                            : const Color(0xFF0D6EFD),
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          event.sportDisplay,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.subtleText(context),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 4),
                _buildStatusLabel(event),
              ],
            ),
          ),
          PopupMenuButton<String>(
            color: AppTheme.cardSurface(context),
            onSelected: (value) {
              if (value == 'edit') {
                _openForm(event);
              } else {
                _confirmDelete(event);
              }
            },
            icon: Icon(
              Icons.more_vert_rounded,
              color: AppTheme.iconMuted(context),
            ),
            itemBuilder: (_) => [
              PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    Icon(
                      Icons.edit_outlined,
                      size: 18,
                      color: AppTheme.titleText(context),
                    ),
                    SizedBox(width: 8),
                    Text('Edit'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(
                      Icons.delete_outline_rounded,
                      size: 18,
                      color: AppTheme.statusDanger,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Hapus',
                      style: TextStyle(color: AppTheme.statusDanger),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDraftBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppTheme.isDark(context)
            ? const Color(0xFF3A2F12)
            : const Color(0xFFFEF3C7),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: AppTheme.isDark(context)
              ? const Color(0xFF6B5316)
              : const Color(0xFFFDE68A),
        ),
      ),
      child: Text(
        'Draft',
        style: TextStyle(
          fontSize: 9.5,
          fontWeight: FontWeight.w800,
          color: AppTheme.isDark(context)
              ? const Color(0xFFFCD34D)
              : const Color(0xFFF59E0B),
        ),
      ),
    );
  }

  Widget _buildStatusLabel(EventModel event) {
    final label = event.isUpcoming
        ? 'Coming Soon'
        : event.isToday
        ? 'Hari Ini'
        : 'Selesai';
    final color = event.isUpcoming
        ? const Color(0xFFF59E0B)
        : event.isToday
        ? (AppTheme.isDark(context)
              ? const Color(0xFF8FC2FF)
              : const Color(0xFF0D6EFD))
        : AppTheme.iconMuted(context);

    return Row(
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    );
  }
}
