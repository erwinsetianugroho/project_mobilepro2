import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ubsi_sport/core/theme/app_theme.dart';
import 'package:ubsi_sport/models/event_model.dart';
import 'package:ubsi_sport/services/event_service.dart';
import 'package:ubsi_sport/widgets/event_cover.dart';

class EventFormScreen extends StatefulWidget {
  final EventModel? event;

  const EventFormScreen({super.key, this.event});

  @override
  State<EventFormScreen> createState() => _EventFormScreenState();
}

class _EventFormScreenState extends State<EventFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _eventService = EventService();

  final _titleController = TextEditingController();
  final _locationController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _posterUrlController = TextEditingController();
  final _registrationUrlController = TextEditingController();

  final _imagePicker = ImagePicker();
  XFile? _posterFile;
  Uint8List? _posterBytes;

  String _category = 'turnamen';
  final Set<String> _selectedSports = {};
  DateTime _eventDate = DateTime.now();
  TimeOfDay? _startTime;
  TimeOfDay? _endTime;
  bool _isPublished = true;
  bool _isLoading = false;

  bool get _isEdit => widget.event != null;

  static const _sportKeys = ['futsal', 'badminton', 'basket', 'voli', 'padel'];
  static const _sportLabels = [
    'Futsal',
    'Badminton',
    'Basket',
    'Voli',
    'Padel',
  ];

  static const _days = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
  static const _months = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  @override
  void initState() {
    super.initState();
    final event = widget.event;

    if (event != null) {
      _titleController.text = event.title;
      _locationController.text = event.location;
      _descriptionController.text = event.description ?? '';
      _posterUrlController.text = event.posterUrl ?? '';
      _registrationUrlController.text = event.registrationUrl ?? '';
      _category = event.category;
      _selectedSports.addAll(event.sportTypes);
      _eventDate = event.eventDate;
      _startTime = _parseTime(event.startTime);
      _endTime = _parseTime(event.endTime);
      _isPublished = event.isPublished;
    } else {
      _locationController.text = 'UBSI Tegal';
    }

    for (final controller in [
      _titleController,
      _locationController,
      _descriptionController,
      _posterUrlController,
      _registrationUrlController,
    ]) {
      controller.addListener(_onFormChanged);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _descriptionController.dispose();
    _posterUrlController.dispose();
    _registrationUrlController.dispose();
    super.dispose();
  }

  void _onFormChanged() {
    if (mounted) setState(() {});
  }

  TimeOfDay? _parseTime(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final parts = raw.split(':');
    if (parts.length < 2) return null;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return null;
    return TimeOfDay(hour: hour, minute: minute);
  }

  String? _formatTime(TimeOfDay? time) {
    if (time == null) return null;
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  String _formatDate(DateTime date) {
    return '${_days[date.weekday - 1]}, ${date.day} ${_months[date.month - 1]} ${date.year}';
  }

  EventModel get _previewEvent {
    final posterUrl = _posterUrlController.text.trim();
    final registrationUrl = _registrationUrlController.text.trim();
    final location = _locationController.text.trim();

    return EventModel(
      id: widget.event?.id ?? 'preview',
      title: _titleController.text.trim().isEmpty
          ? 'Judul Kegiatan'
          : _titleController.text.trim(),
      category: _category,
      sportTypes: _selectedSports.toList(),
      eventDate: _eventDate,
      startTime: _formatTime(_startTime),
      endTime: _formatTime(_endTime),
      location: location.isEmpty ? 'UBSI Tegal' : location,
      description: _descriptionController.text.trim(),
      posterUrl: posterUrl.isEmpty ? null : posterUrl,
      registrationUrl: registrationUrl.isEmpty ? null : registrationUrl,
      isPublished: _isPublished,
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _eventDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(DateTime.now().year + 5, 12, 31),
      helpText: 'Pilih tanggal kegiatan',
    );
    if (picked != null) setState(() => _eventDate = picked);
  }

  Future<void> _pickTime({required bool start}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: (start ? _startTime : _endTime) ?? TimeOfDay.now(),
      helpText: start ? 'Pilih jam mulai' : 'Pilih jam selesai',
    );
    if (picked == null) return;
    setState(() {
      if (start) {
        _startTime = picked;
      } else {
        _endTime = picked;
      }
    });
  }

  Future<void> _pickPoster(ImageSource source) async {
    try {
      final picked = await _imagePicker.pickImage(
        source: source,
        imageQuality: 90,
        maxWidth: 2000,
      );
      if (picked == null) return;

      final bytes = await picked.readAsBytes();
      if (!mounted) return;

      if (bytes.length > EventService.maxPosterSizeBytes) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Ukuran poster maksimal 4 MB. Pilih file yang lebih kecil.',
            ),
            backgroundColor: AppTheme.statusDanger,
          ),
        );
        return;
      }

      setState(() {
        _posterFile = picked;
        _posterBytes = bytes;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memilih poster: ${e.toString()}'),
          backgroundColor: AppTheme.statusDanger,
        ),
      );
    }
  }

  void _showPosterSourceDialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(
                Icons.photo_camera_rounded,
                color: AppTheme.primaryBlue,
              ),
              title: const Text('Ambil Foto Kamera'),
              onTap: () {
                Navigator.pop(context);
                _pickPoster(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.photo_library_rounded,
                color: AppTheme.primaryBlue,
              ),
              title: const Text('Pilih dari Galeri'),
              onTap: () {
                Navigator.pop(context);
                _pickPoster(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _removePoster() {
    setState(() {
      _posterFile = null;
      _posterBytes = null;
      _posterUrlController.clear();
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_startTime != null && _endTime != null) {
      final startMinutes = _startTime!.hour * 60 + _startTime!.minute;
      final endMinutes = _endTime!.hour * 60 + _endTime!.minute;
      if (endMinutes <= startMinutes) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Jam selesai harus lebih besar dari jam mulai.'),
            backgroundColor: AppTheme.statusDanger,
          ),
        );
        return;
      }
    }

    setState(() => _isLoading = true);
    try {
      final title = _titleController.text.trim();
      final location = _locationController.text.trim();
      final description = _descriptionController.text.trim();
      var posterUrl = _posterUrlController.text.trim();
      final registrationUrl = _registrationUrlController.text.trim();

      if (_posterFile != null) {
        posterUrl = await _eventService.uploadEventPoster(_posterFile!);
        _posterUrlController.text = posterUrl;
      }

      if (_isEdit) {
        await _eventService.updateEvent(
          id: widget.event!.id,
          title: title,
          category: _category,
          sportTypes: _selectedSports.toList(),
          eventDate: _eventDate,
          startTime: _formatTime(_startTime),
          endTime: _formatTime(_endTime),
          location: location,
          description: description.isEmpty ? null : description,
          posterUrl: posterUrl.isEmpty ? null : posterUrl,
          registrationUrl: registrationUrl.isEmpty ? null : registrationUrl,
          isPublished: _isPublished,
        );
      } else {
        await _eventService.createEvent(
          title: title,
          category: _category,
          sportTypes: _selectedSports.toList(),
          eventDate: _eventDate,
          startTime: _formatTime(_startTime),
          endTime: _formatTime(_endTime),
          location: location,
          description: description.isEmpty ? null : description,
          posterUrl: posterUrl.isEmpty ? null : posterUrl,
          registrationUrl: registrationUrl.isEmpty ? null : registrationUrl,
          isPublished: _isPublished,
        );
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEdit
                ? 'Kegiatan berhasil diperbarui'
                : 'Kegiatan berhasil ditambahkan',
          ),
          backgroundColor: AppTheme.statusSuccess,
        ),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      final raw = e.toString();
      String message = 'Gagal menyimpan kegiatan: $raw';
      if (raw.contains('row-level security')) {
        message = 'Akses ditolak. Pastikan policy RLS tabel events mengizinkan admin untuk insert/update.';
      } else if (raw.contains('events_category_check')) {
        message = 'Kategori tidak valid. Jalankan ulang SQL tabel events terbaru di Supabase.';
      } else if (raw.contains('maksimal 4 MB') ||
          raw.contains('Payload too large')) {
        message = 'Ukuran poster terlalu besar. Maksimal 4 MB.';
      } else if (raw.contains('Bucket not found')) {
        message = 'Storage poster belum tersedia di Supabase.';
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: AppTheme.statusDanger,
          duration: const Duration(seconds: 5),
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  InputDecoration _inputDecoration({String? hint}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: AppTheme.subtleText(context), fontSize: 13),
      filled: true,
      fillColor: AppTheme.inputFill(context),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: AppTheme.mutedBorder(context)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppTheme.primaryBlue, width: 1.4),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppTheme.statusDanger),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppTheme.statusDanger, width: 1.4),
      ),
    );
  }

  Widget _labeled(String label, Widget child) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppTheme.titleText(context),
          ),
        ),
        const SizedBox(height: 6),
        child,
      ],
    );
  }

  Widget _section(String title, IconData icon, List<Widget> children) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppTheme.cardSurface(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.border(context)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withOpacity(0.06),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
          BoxShadow(
            color: const Color(0xFF0D6EFD).withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppTheme.inputFill(context),
                    AppTheme.cardSurfaceAlt(context),
                  ],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                border: Border(
                  bottom: BorderSide(color: AppTheme.mutedBorder(context)),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0D6EFD).withOpacity(0.10),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, size: 16, color: AppTheme.primaryBlue),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.titleText(context),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: children,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategorySelector() {
    return Row(
      children: [
        _buildChoiceChip(
          label: 'Turnamen',
          selected: _category == 'turnamen',
          onTap: () => setState(() => _category = 'turnamen'),
        ),
        const SizedBox(width: 8),
        _buildChoiceChip(
          label: 'Kegiatan',
          selected: _category == 'kegiatan',
          onTap: () => setState(() => _category = 'kegiatan'),
        ),
      ],
    );
  }

  Widget _buildSportSelector() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: List.generate(_sportKeys.length, (index) {
        final key = _sportKeys[index];
        final selected = _selectedSports.contains(key);
        return _buildChoiceChip(
          label: _sportLabels[index],
          selected: selected,
          onTap: () {
            setState(() {
              if (selected) {
                _selectedSports.remove(key);
              } else {
                _selectedSports.add(key);
              }
            });
          },
        );
      }),
    );
  }

  Widget _buildChoiceChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primaryBlue : AppTheme.inputFill(context),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected
                ? AppTheme.primaryBlue
                : AppTheme.mutedBorder(context),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : AppTheme.titleText(context),
          ),
        ),
      ),
    );
  }

  Widget _buildDateField() {
    return InkWell(
      onTap: _pickDate,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: AppTheme.cardSurfaceAlt(context),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.border(context)),
        ),
        child: Row(
          children: [
            Icon(
              Icons.calendar_today_outlined,
              size: 17,
              color: AppTheme.isDark(context)
                  ? const Color(0xFF8FC2FF)
                  : AppTheme.primaryBlue,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                _formatDate(_eventDate),
                style: TextStyle(
                  fontSize: 13,
                  color: AppTheme.titleText(context),
                ),
              ),
            ),
            Icon(
              Icons.arrow_drop_down_rounded,
              color: AppTheme.subtleText(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeField({required bool start}) {
    final time = start ? _startTime : _endTime;
    return InkWell(
      onTap: () => _pickTime(start: start),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: AppTheme.cardSurfaceAlt(context),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.border(context)),
        ),
        child: Row(
          children: [
            Icon(
              Icons.access_time_rounded,
              size: 17,
              color: AppTheme.isDark(context)
                  ? const Color(0xFF8FC2FF)
                  : AppTheme.primaryBlue,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                time == null ? 'Pilih jam' : _formatTime(time)!,
                style: TextStyle(
                  fontSize: 13,
                  color: time == null
                      ? AppTheme.subtleText(context)
                      : AppTheme.titleText(context),
                ),
              ),
            ),
            if (time != null)
              GestureDetector(
                onTap: () {
                  setState(() {
                    if (start) {
                      _startTime = null;
                    } else {
                      _endTime = null;
                    }
                  });
                },
                child: Icon(
                  Icons.close_rounded,
                  size: 16,
                  color: AppTheme.subtleText(context),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSwitchTile({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.cardSurfaceAlt(context),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.titleText(context),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 10,
                    color: AppTheme.subtleText(context),
                  ),
                ),
              ],
            ),
          ),
          Switch.adaptive(value: value, onChanged: onChanged),
        ],
      ),
    );
  }

  Widget _buildPosterUploader() {
    final existingUrl = _posterUrlController.text.trim();
    final hasImage = _posterBytes != null || existingUrl.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          height: 170,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: AppTheme.cardSurfaceAlt(context),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppTheme.border(context)),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (_posterBytes != null)
                Image.memory(_posterBytes!, fit: BoxFit.cover)
              else if (existingUrl.isNotEmpty)
                Image.network(
                  existingUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      _buildPosterPlaceholder(),
                )
              else
                _buildPosterPlaceholder(),
              if (hasImage)
                Positioned(
                  top: 8,
                  right: 8,
                  child: GestureDetector(
                    onTap: _removePoster,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.55),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close_rounded,
                        size: 16,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _showPosterSourceDialog(),
                icon: const Icon(Icons.upload_rounded, size: 18),
                label: Text(hasImage ? 'Ganti Poster' : 'Upload Poster'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.primaryBlue,
                  side: BorderSide(color: AppTheme.mutedBorder(context)),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'Format JPG, PNG, atau WEBP. Ukuran maksimal 4 MB.',
          style: TextStyle(fontSize: 10, color: AppTheme.subtleText(context)),
        ),
      ],
    );
  }

  Widget _buildPosterPlaceholder() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.image_outlined,
            size: 36,
            color: AppTheme.iconMuted(context),
          ),
          const SizedBox(height: 6),
          Text(
            'Belum ada poster',
            style: TextStyle(fontSize: 11, color: AppTheme.subtleText(context)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.pageBg(context),
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Kegiatan' : 'Tambah Kegiatan'),
        backgroundColor: const Color(0xFF0A192F),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          physics: const BouncingScrollPhysics(),
          children: [
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppTheme.border(context)),
                boxShadow: [
                  BoxShadow(
                    color:
                        (AppTheme.isDark(context)
                                ? Colors.black
                                : const Color(0xFF0F172A))
                            .withOpacity(
                              AppTheme.isDark(context) ? 0.22 : 0.08,
                            ),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: _posterBytes != null
                    ? SizedBox(
                        height: 160,
                        width: double.infinity,
                        child: Image.memory(_posterBytes!, fit: BoxFit.cover),
                      )
                    : EventCover(event: _previewEvent, height: 160),
              ),
            ),
            const SizedBox(height: 16),
            _section('Informasi Kegiatan', Icons.emoji_events_rounded, [
              _labeled(
                'Judul Kegiatan',
                TextFormField(
                  controller: _titleController,
                  style: TextStyle(
                    fontSize: 13,
                    color: AppTheme.titleText(context),
                  ),
                  textCapitalization: TextCapitalization.words,
                  decoration: _inputDecoration(
                    hint: 'Contoh: Futsal Cup UBSI Tegal',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Judul kegiatan wajib diisi';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(height: 12),
              _labeled('Kategori', _buildCategorySelector()),
              const SizedBox(height: 12),
              _labeled(
                'Cabang Olahraga (bisa lebih dari satu)',
                _buildSportSelector(),
              ),
              const SizedBox(height: 6),
              Text(
                'Pilih satu atau lebih cabang olahraga. Kosongkan jika kegiatan umum.',
                style: TextStyle(
                  fontSize: 10,
                  color: AppTheme.subtleText(context),
                ),
              ),
              const SizedBox(height: 12),
              _labeled(
                'Lokasi',
                TextFormField(
                  controller: _locationController,
                  style: TextStyle(
                    fontSize: 13,
                    color: AppTheme.titleText(context),
                  ),
                  decoration: _inputDecoration(
                    hint: 'Contoh: Kampus UBSI Tegal',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Lokasi wajib diisi';
                    }
                    return null;
                  },
                ),
              ),
            ]),
            _section('Jadwal Kegiatan', Icons.event_rounded, [
              _labeled('Tanggal Kegiatan', _buildDateField()),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _labeled('Jam Mulai', _buildTimeField(start: true)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _labeled(
                      'Jam Selesai',
                      _buildTimeField(start: false),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Kosongkan jam jika belum ditentukan.',
                style: TextStyle(
                  fontSize: 10,
                  color: AppTheme.subtleText(context),
                ),
              ),
            ]),
            _section('Detail & Publikasi', Icons.article_outlined, [
              _labeled(
                'Deskripsi',
                TextFormField(
                  controller: _descriptionController,
                  style: TextStyle(
                    fontSize: 13,
                    color: AppTheme.titleText(context),
                  ),
                  maxLines: 4,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: _inputDecoration(
                    hint: 'Jelaskan detail kegiatan...',
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _labeled('Poster Kegiatan (opsional)', _buildPosterUploader()),
              const SizedBox(height: 12),
              _labeled(
                'Link Pendaftaran / Info (opsional)',
                TextFormField(
                  controller: _registrationUrlController,
                  style: TextStyle(
                    fontSize: 13,
                    color: AppTheme.titleText(context),
                  ),
                  keyboardType: TextInputType.url,
                  decoration: _inputDecoration(hint: 'https://...'),
                ),
              ),
              const SizedBox(height: 12),
              _buildSwitchTile(
                title: 'Publikasikan ke pengguna',
                subtitle: 'Jika nonaktif, event hanya terlihat di panel admin.',
                value: _isPublished,
                onChanged: (value) => setState(() => _isPublished = value),
              ),
            ]),
            const SizedBox(height: 6),
            SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryBlue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.5,
                        ),
                      )
                    : Text(
                        _isEdit ? 'Simpan Perubahan' : 'Simpan Kegiatan',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
