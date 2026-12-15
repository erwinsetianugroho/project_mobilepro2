import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ubsi_sport/core/theme/app_theme.dart';
import 'package:ubsi_sport/models/field_model.dart';
import 'package:ubsi_sport/services/field_service.dart';
import 'package:ubsi_sport/widgets/field_artwork.dart';

class FieldFormScreen extends StatefulWidget {
  final FieldModel? field;

  const FieldFormScreen({super.key, this.field});

  @override
  State<FieldFormScreen> createState() => _FieldFormScreenState();
}

class _FieldFormScreenState extends State<FieldFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fieldService = FieldService();

  final _nameController = TextEditingController();
  final _locationController = TextEditingController();
  final _ratingController = TextEditingController();
  final _hargaUmumController = TextEditingController();
  final _hargaMahasiswaController = TextEditingController();
  final _hargaMalamUmumController = TextEditingController();
  final _hargaMalamMahasiswaController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _imageUrlController = TextEditingController();

  String _type = 'futsal';
  bool _isIndoor = true;
  bool _isActive = true;
  bool _isLoading = false;

  bool get _isEdit => widget.field != null;

  static const _types = <String, String>{
    'futsal': 'Futsal',
    'badminton': 'Badminton',
    'basket': 'Basket',
    'voli': 'Voli',
    'padel': 'Padel',
  };

  @override
  void initState() {
    super.initState();
    final field = widget.field;

    _nameController.text = field?.name ?? '';
    _locationController.text = field?.location ?? 'UBSI Tegal';
    _ratingController.text = (field?.rating ?? 4.8).toString();
    _hargaUmumController.text = (field?.hargaUmum ?? 100000).toString();
    _hargaMahasiswaController.text = (field?.hargaMahasiswa ?? 30000)
        .toString();
    _hargaMalamUmumController.text = (field?.hargaMalamUmum ?? 0).toString();
    _hargaMalamMahasiswaController.text = (field?.hargaMalamMahasiswa ?? 0)
        .toString();
    _descriptionController.text = field?.description ?? '';
    _imageUrlController.text = field?.imageUrl ?? '';
    _type = _types.containsKey(field?.type) ? field!.type : 'futsal';
    _isIndoor = field?.isIndoor ?? true;
    _isActive = field?.isActive ?? true;

    for (final controller in [
      _nameController,
      _locationController,
      _ratingController,
      _hargaUmumController,
      _hargaMahasiswaController,
      _hargaMalamUmumController,
      _hargaMalamMahasiswaController,
      _descriptionController,
      _imageUrlController,
    ]) {
      controller.addListener(_onFormChanged);
    }
  }

  @override
  void dispose() {
    for (final controller in [
      _nameController,
      _locationController,
      _ratingController,
      _hargaUmumController,
      _hargaMahasiswaController,
      _hargaMalamUmumController,
      _hargaMalamMahasiswaController,
      _descriptionController,
      _imageUrlController,
    ]) {
      controller.removeListener(_onFormChanged);
      controller.dispose();
    }
    super.dispose();
  }

  void _onFormChanged() {
    if (mounted) setState(() {});
  }

  FieldModel get _previewField {
    return FieldModel(
      id: widget.field?.id ?? 'preview',
      name: _nameController.text.trim().isEmpty
          ? 'Lapangan Baru'
          : _nameController.text.trim(),
      type: _type,
      isIndoor: _isIndoor,
      rating:
          double.tryParse(_ratingController.text.replaceAll(',', '.')) ?? 4.8,
      location: _locationController.text.trim().isEmpty
          ? 'UBSI Tegal'
          : _locationController.text.trim(),
      description: _descriptionController.text.trim(),
      imageUrl: _imageUrlController.text.trim().isEmpty
          ? null
          : _imageUrlController.text.trim(),
      hargaUmum: int.tryParse(_hargaUmumController.text) ?? 0,
      hargaMahasiswa: int.tryParse(_hargaMahasiswaController.text) ?? 0,
      hargaMalamUmum: int.tryParse(_hargaMalamUmumController.text) ?? 0,
      hargaMalamMahasiswa:
          int.tryParse(_hargaMalamMahasiswaController.text) ?? 0,
      isActive: _isActive,
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      final imageUrl = _imageUrlController.text.trim();
      final description = _descriptionController.text.trim();

      if (_isEdit) {
        await _fieldService.updateField(
          id: widget.field!.id,
          name: _nameController.text.trim(),
          type: _type,
          isIndoor: _isIndoor,
          rating:
              double.tryParse(_ratingController.text.replaceAll(',', '.')) ??
              4.8,
          location: _locationController.text.trim(),
          description: description.isEmpty ? null : description,
          imageUrl: imageUrl.isEmpty ? null : imageUrl,
          hargaUmum: int.parse(_hargaUmumController.text),
          hargaMahasiswa: int.parse(_hargaMahasiswaController.text),
          hargaMalamUmum: int.tryParse(_hargaMalamUmumController.text) ?? 0,
          hargaMalamMahasiswa:
              int.tryParse(_hargaMalamMahasiswaController.text) ?? 0,
          isActive: _isActive,
        );
      } else {
        await _fieldService.createField(
          name: _nameController.text.trim(),
          type: _type,
          isIndoor: _isIndoor,
          rating:
              double.tryParse(_ratingController.text.replaceAll(',', '.')) ??
              4.8,
          location: _locationController.text.trim(),
          description: description.isEmpty ? null : description,
          imageUrl: imageUrl.isEmpty ? null : imageUrl,
          hargaUmum: int.parse(_hargaUmumController.text),
          hargaMahasiswa: int.parse(_hargaMahasiswaController.text),
          hargaMalamUmum: int.tryParse(_hargaMalamUmumController.text) ?? 0,
          hargaMalamMahasiswa:
              int.tryParse(_hargaMalamMahasiswaController.text) ?? 0,
          isActive: _isActive,
        );
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEdit
                ? 'Lapangan berhasil diperbarui'
                : 'Lapangan berhasil ditambahkan',
          ),
          backgroundColor: AppTheme.statusSuccess,
        ),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      final raw = e.toString();
      String message = 'Gagal menyimpan lapangan: $raw';
      if (raw.contains('row-level security')) {
        message = 'Akses ditolak. Pastikan policy RLS tabel fields mengizinkan admin untuk insert/update.';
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

  InputDecoration _inputDecoration({String? hint, String? prefixText}) {
    return InputDecoration(
      hintText: hint,
      prefixText: prefixText,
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

  Widget _section(String title, List<Widget> children) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardSurface(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.border(context)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(
              AppTheme.isDark(context) ? 0.18 : 0.03,
            ),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: AppTheme.titleText(context),
            ),
          ),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }

  Widget _buildTypeSelector() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: _types.entries.map((entry) {
        final selected = _type == entry.key;
        return GestureDetector(
          onTap: () => setState(() => _type = entry.key),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
            decoration: BoxDecoration(
              color: selected
                  ? AppTheme.primaryBlue
                  : AppTheme.inputFill(context),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selected
                    ? AppTheme.primaryBlue
                    : AppTheme.mutedBorder(context),
              ),
            ),
            child: Text(
              entry.value,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white : AppTheme.titleText(context),
              ),
            ),
          ),
        );
      }).toList(),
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
        color: AppTheme.inputFill(context),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.pageBg(context),
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Lapangan' : 'Tambah Lapangan'),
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
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: FieldArtwork(field: _previewField, height: 160),
            ),
            const SizedBox(height: 14),
            _section('Informasi Lapangan', [
              _labeled(
                'Nama Lapangan',
                TextFormField(
                  controller: _nameController,
                  style: TextStyle(
                    fontSize: 13,
                    color: AppTheme.titleText(context),
                  ),
                  textCapitalization: TextCapitalization.words,
                  decoration: _inputDecoration(
                    hint: 'Contoh: Lapangan Futsal A',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Nama lapangan wajib diisi';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(height: 12),
              _labeled('Jenis Lapangan', _buildTypeSelector()),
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
              const SizedBox(height: 12),
              _buildSwitchTile(
                title: 'Indoor',
                subtitle: _isIndoor
                    ? 'Lapangan di dalam ruangan'
                    : 'Lapangan di luar ruangan',
                value: _isIndoor,
                onChanged: (value) => setState(() => _isIndoor = value),
              ),
            ]),
            _section('Harga & Penilaian', [
              LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 480;
                  final hargaUmum = _labeled(
                    'Harga Siang Umum / Jam',
                    TextFormField(
                      controller: _hargaUmumController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      style: TextStyle(
                        fontSize: 13,
                        color: AppTheme.titleText(context),
                      ),
                      decoration: _inputDecoration(
                        hint: '100000',
                        prefixText: 'Rp ',
                      ),
                      validator: (value) {
                        final parsed = int.tryParse(value ?? '');
                        if (parsed == null || parsed <= 0) {
                          return 'Harga umum wajib diisi';
                        }
                        return null;
                      },
                    ),
                  );
                  final hargaMahasiswa = _labeled(
                    'Harga Siang Mahasiswa / Jam',
                    TextFormField(
                      controller: _hargaMahasiswaController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      style: TextStyle(
                        fontSize: 13,
                        color: AppTheme.titleText(context),
                      ),
                      decoration: _inputDecoration(
                        hint: '30000',
                        prefixText: 'Rp ',
                      ),
                      validator: (value) {
                        final parsed = int.tryParse(value ?? '');
                        if (parsed == null || parsed <= 0) {
                          return 'Harga mahasiswa wajib diisi';
                        }
                        return null;
                      },
                    ),
                  );

                  if (!isWide) {
                    return Column(
                      children: [
                        hargaUmum,
                        const SizedBox(height: 12),
                        hargaMahasiswa,
                      ],
                    );
                  }

                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: hargaUmum),
                      const SizedBox(width: 12),
                      Expanded(child: hargaMahasiswa),
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.isDark(context)
                      ? const Color(0xFF142C4A)
                      : const Color(0xFFF0F7FF),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppTheme.isDark(context)
                        ? const Color(0xFF2D4F75)
                        : const Color(0xFFD6E8FF),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.nightlight_round,
                      size: 18,
                      color: AppTheme.isDark(context)
                          ? const Color(0xFF8FC2FF)
                          : const Color(0xFF0D6EFD),
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Harga malam berlaku mulai pukul 18:00 sampai 22:00. Isi 0 jika ingin sama dengan harga siang.',
                        style: TextStyle(
                          fontSize: 11,
                          height: 1.4,
                          color: AppTheme.isDark(context)
                              ? const Color(0xFFBBD8FF)
                              : const Color(0xFF1D4ED8),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 480;
                  final hargaMalamUmum = _labeled(
                    'Harga Malam Umum / Jam',
                    TextFormField(
                      controller: _hargaMalamUmumController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      style: TextStyle(
                        fontSize: 13,
                        color: AppTheme.titleText(context),
                      ),
                      decoration: _inputDecoration(
                        hint: '0',
                        prefixText: 'Rp ',
                      ),
                      validator: (value) {
                        final raw = (value ?? '').trim();
                        if (raw.isEmpty) return null;
                        final parsed = int.tryParse(raw);
                        if (parsed == null || parsed < 0) {
                          return 'Harga malam tidak valid';
                        }
                        return null;
                      },
                    ),
                  );
                  final hargaMalamMahasiswa = _labeled(
                    'Harga Malam Mahasiswa / Jam',
                    TextFormField(
                      controller: _hargaMalamMahasiswaController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      style: TextStyle(
                        fontSize: 13,
                        color: AppTheme.titleText(context),
                      ),
                      decoration: _inputDecoration(
                        hint: '0',
                        prefixText: 'Rp ',
                      ),
                      validator: (value) {
                        final raw = (value ?? '').trim();
                        if (raw.isEmpty) return null;
                        final parsed = int.tryParse(raw);
                        if (parsed == null || parsed < 0) {
                          return 'Harga malam tidak valid';
                        }
                        return null;
                      },
                    ),
                  );

                  if (!isWide) {
                    return Column(
                      children: [
                        hargaMalamUmum,
                        const SizedBox(height: 12),
                        hargaMalamMahasiswa,
                      ],
                    );
                  }

                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: hargaMalamUmum),
                      const SizedBox(width: 12),
                      Expanded(child: hargaMalamMahasiswa),
                    ],
                  );
                },
              ),
              const SizedBox(height: 12),
              _labeled(
                'Rating',
                TextFormField(
                  controller: _ratingController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  style: TextStyle(
                    fontSize: 13,
                    color: AppTheme.titleText(context),
                  ),
                  decoration: _inputDecoration(hint: '4.8'),
                  validator: (value) {
                    final parsed = double.tryParse(
                      (value ?? '').replaceAll(',', '.'),
                    );
                    if (parsed == null || parsed < 0 || parsed > 5) {
                      return 'Rating harus antara 0 - 5';
                    }
                    return null;
                  },
                ),
              ),
            ]),
            _section('Tambahan', [
              _labeled(
                'Deskripsi (opsional)',
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 3,
                  style: TextStyle(
                    fontSize: 13,
                    color: AppTheme.titleText(context),
                  ),
                  decoration: _inputDecoration(
                    hint: 'Fasilitas, ukuran lapangan, dll.',
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _labeled(
                'URL Gambar (opsional)',
                TextFormField(
                  controller: _imageUrlController,
                  keyboardType: TextInputType.url,
                  style: TextStyle(
                    fontSize: 13,
                    color: AppTheme.titleText(context),
                  ),
                  decoration: _inputDecoration(hint: 'https://...'),
                ),
              ),
              const SizedBox(height: 12),
              _buildSwitchTile(
                title: 'Lapangan Aktif',
                subtitle: _isActive
                    ? 'Tampil di halaman pengguna'
                    : 'Disembunyikan dari pengguna',
                value: _isActive,
                onChanged: (value) => setState(() => _isActive = value),
              ),
            ]),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryBlue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(26),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.5,
                        ),
                      )
                    : Text(
                        _isEdit ? 'Simpan Perubahan' : 'Tambah Lapangan',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
