import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:ubsi_sport/core/theme/app_theme.dart';
import 'package:ubsi_sport/models/field_model.dart';
import 'package:ubsi_sport/services/field_service.dart';
import 'package:ubsi_sport/views/admin/field_form_screen.dart';
import 'package:ubsi_sport/widgets/field_artwork.dart';

class ManageFieldsScreen extends StatefulWidget {
  const ManageFieldsScreen({super.key});

  @override
  State<ManageFieldsScreen> createState() => _ManageFieldsScreenState();
}

class _ManageFieldsScreenState extends State<ManageFieldsScreen> {
  final _fieldService = FieldService();
  final _currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp',
    decimalDigits: 0,
  );

  List<FieldModel> _fields = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFields();
  }

  Future<void> _loadFields({bool showLoading = true}) async {
    if (showLoading) setState(() => _isLoading = true);
    try {
      final list = await _fieldService.getAllFieldsForAdmin();
      if (!mounted) return;
      setState(() {
        _fields = list;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memuat lapangan: ${e.toString()}'),
          backgroundColor: AppTheme.statusDanger,
        ),
      );
    }
  }

  Future<void> _openForm([FieldModel? field]) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => FieldFormScreen(field: field)),
    );
    if (saved == true) {
      await _loadFields(showLoading: false);
    }
  }

  Future<void> _confirmDelete(FieldModel field) async {
    final deleted = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.45),
      builder: (_) => _DeleteFieldDialog(
        field: field,
        onDelete: () => _fieldService.deleteField(field.id),
      ),
    );

    if (deleted != true || !mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Lapangan berhasil dihapus'),
        backgroundColor: AppTheme.statusSuccess,
      ),
    );
    await _loadFields(showLoading: false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.pageBg(context),
      appBar: AppBar(
        title: const Text('Kelola Lapangan'),
        backgroundColor: const Color(0xFF0A192F),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Muat ulang',
            onPressed: () => _loadFields(),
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
            'Tambah Lapangan',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _loadFields,
        color: AppTheme.primaryBlue,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _fields.isEmpty
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                padding: const EdgeInsets.fromLTRB(32, 32, 32, 180),
                children: [
                  const SizedBox(height: 80),
                  Icon(
                    Icons.stadium_outlined,
                    size: 64,
                    color: AppTheme.iconMuted(context),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Belum Ada Lapangan',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.titleText(context),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Tekan tombol "Tambah Lapangan" untuk membuat lapangan baru.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.subtleText(context),
                    ),
                  ),
                ],
              )
            : ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 180),
                itemCount: _fields.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) =>
                    _buildFieldCard(_fields[index]),
              ),
      ),
    );
  }

  Widget _buildFieldCard(FieldModel field) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.cardSurface(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.border(context), width: 1),
        boxShadow: [
          BoxShadow(
            color: (isDark ? Colors.black : const Color(0xFF0A192F))
                .withOpacity(isDark ? 0.25 : 0.09),
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
          BoxShadow(
            color: (isDark ? Colors.black : const Color(0xFF0A192F))
                .withOpacity(isDark ? 0.12 : 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: field.imageUrl != null
                ? Image.network(
                    field.imageUrl!,
                    width: 76,
                    height: 86,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        FieldArtwork(field: field, width: 76, height: 86),
                  )
                : FieldArtwork(field: field, width: 76, height: 86),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        field.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 15,
                          color: AppTheme.titleText(context),
                          letterSpacing: -0.1,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: field.isActive
                            ? (Theme.of(context).brightness == Brightness.dark
                                  ? const Color(0xFF123527)
                                  : const Color(0xFFDCFCE7))
                            : AppTheme.cardSurfaceAlt(context),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        field.isActive ? 'Aktif' : 'Nonaktif',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          color: field.isActive
                              ? (Theme.of(context).brightness == Brightness.dark
                                    ? const Color(0xFF86EFAC)
                                    : const Color(0xFF15803D))
                              : AppTheme.bodyText(context),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${field.typeDisplayName} • ${field.isIndoor ? "Indoor" : "Outdoor"} • ${field.location}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    color: AppTheme.subtleText(context),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.cardSurfaceAlt(context),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.mutedBorder(context)),
                  ),
                  child: Column(
                    children: [
                      _buildPriceRow(
                        'Siang Umum',
                        _currencyFormat.format(field.hargaUmum),
                      ),
                      const SizedBox(height: 4),
                      _buildPriceRow(
                        'Siang Mhs',
                        _currencyFormat.format(field.hargaMahasiswa),
                      ),
                      const SizedBox(height: 4),
                      _buildPriceRow(
                        'Malam Umum',
                        _currencyFormat.format(field.getNightPrice(false)),
                      ),
                      const SizedBox(height: 4),
                      _buildPriceRow(
                        'Malam Mhs',
                        _currencyFormat.format(field.getNightPrice(true)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            color: AppTheme.cardSurface(context),
            icon: Icon(
              Icons.more_vert_rounded,
              color: AppTheme.iconMuted(context),
              size: 20,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            onSelected: (value) {
              if (value == 'edit') {
                _openForm(field);
              } else if (value == 'delete') {
                _confirmDelete(field);
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    Icon(
                      Icons.edit_rounded,
                      size: 18,
                      color: AppTheme.primaryBlue,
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
                    Text('Hapus'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPriceRow(String label, String value) {
    return Row(
      children: [
        SizedBox(
          width: 76,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: AppTheme.subtleText(context),
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w900,
            color: AppTheme.isDark(context)
                ? const Color(0xFF8FC2FF)
                : const Color(0xFF0B5ED7),
          ),
        ),
      ],
    );
  }
}

class _DeleteFieldDialog extends StatefulWidget {
  final FieldModel field;
  final Future<void> Function() onDelete;

  const _DeleteFieldDialog({required this.field, required this.onDelete});

  @override
  State<_DeleteFieldDialog> createState() => _DeleteFieldDialogState();
}

class _DeleteFieldDialogState extends State<_DeleteFieldDialog> {
  bool _isDeleting = false;

  Future<void> _handleDelete() async {
    if (_isDeleting) return;

    setState(() => _isDeleting = true);
    try {
      await Future.wait([
        widget.onDelete(),
        Future<void>.delayed(const Duration(milliseconds: 650)),
      ]);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isDeleting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menghapus lapangan: ${e.toString()}'),
          backgroundColor: AppTheme.statusDanger,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Container(
        width: 360,
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
        decoration: BoxDecoration(
          color: AppTheme.cardSurface(context),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: AppTheme.border(context)),
          boxShadow: [
            BoxShadow(
              color:
                  (Theme.of(context).brightness == Brightness.dark
                          ? Colors.black
                          : const Color(0xFF0A192F))
                      .withOpacity(0.18),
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
                color: AppTheme.statusDanger.withOpacity(0.1),
              ),
              child: const Icon(
                Icons.delete_forever_rounded,
                color: AppTheme.statusDanger,
                size: 30,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Hapus Lapangan?',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: AppTheme.titleText(context),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '"${widget.field.name}" akan dihapus permanen. Riwayat booking terkait bisa ikut terpengaruh.',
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
                      onPressed: _isDeleting
                          ? null
                          : () => Navigator.pop(context, false),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.subtleText(context),
                        side: BorderSide(color: AppTheme.mutedBorder(context)),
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
                      onPressed: _isDeleting ? null : _handleDelete,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.statusDanger,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: AppTheme.statusDanger
                            .withOpacity(0.65),
                        disabledForegroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: _isDeleting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2.4,
                              ),
                            )
                          : const Text(
                              'Ya, Hapus',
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
