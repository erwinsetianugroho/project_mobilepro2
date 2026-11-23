import 'package:archive/archive.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:image/image.dart' as img;
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:ubsi_sport/models/booking_model.dart';
import 'package:ubsi_sport/services/whatsapp_share_service.dart';
import 'package:url_launcher/url_launcher.dart';

class ReportPdfService {
  static final _currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  static int _calculateBookingHours(String start, String end) {
    try {
      final sParts = start.split(':');
      final eParts = end.split(':');
      final sHour = int.parse(sParts[0]);
      final eHour = int.parse(eParts[0]);
      final diff = eHour - sHour;
      return diff > 0 ? diff : 1;
    } catch (_) {
      return 1;
    }
  }

  static String _formatPaymentMethod(String method) {
    switch (method.toLowerCase()) {
      case 'transfer_bank':
        return 'Transfer Bank';
      case 'kasir_tunai':
        return 'Tunai di Kasir';
      case 'qris':
        return 'QRIS';
      default:
        return method.replaceAll('_', ' ').toUpperCase();
    }
  }

  /// Fetch the uploaded payment proof from its public URL and downscale it so
  /// the generated PDF stays reasonably small even when a report contains many
  /// transactions.
  static Future<pw.MemoryImage?> _fetchProofImage(String url) async {
    try {
      final response = await http
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 15));

      if (response.statusCode < 200 || response.statusCode >= 300) {
        return null;
      }

      final decoded = img.decodeImage(response.bodyBytes);
      if (decoded == null) return null;

      const maxWidth = 1000;
      final resized = decoded.width > maxWidth
          ? img.copyResize(decoded, width: maxWidth)
          : decoded;
      final jpeg = img.encodeJpg(resized, quality: 75);

      return pw.MemoryImage(Uint8List.fromList(jpeg));
    } catch (_) {
      return null;
    }
  }

  static Future<Map<String, pw.MemoryImage>> _loadProofImages(
    List<BookingModel> bookings,
  ) async {
    final images = <String, pw.MemoryImage>{};

    // Load in small batches to avoid opening too many connections at once.
    const batchSize = 4;
    for (var start = 0; start < bookings.length; start += batchSize) {
      final batch = bookings.skip(start).take(batchSize);
      await Future.wait(
        batch.map((booking) async {
          final url = booking.paymentProofUrl;
          if (url == null || url.isEmpty) return;

          final image = await _fetchProofImage(url);
          if (image != null) images[booking.id] = image;
        }),
      );
    }

    return images;
  }

  /// Build a descriptive file name that follows the active report filters,
  /// e.g. `Riwayat_Laporan_Pemasukan_November_2026_Semua_Status_Semua_Lapangan.pdf`.
  static String buildReportFileName({
    required String extension,
    required String periodLabel,
    required String filterStatusLabel,
    required String fieldFilterLabel,
  }) {
    String sanitize(String value) {
      final cleaned = value
          .replaceAll(RegExp(r'[\\/:*?"<>|]'), '')
          .replaceAll(RegExp(r'\s+'), '_')
          .trim();
      return cleaned.isEmpty ? 'Semua' : cleaned;
    }

    return 'Riwayat_Laporan_Pemasukan_'
        '${sanitize(periodLabel)}_'
        '${sanitize(filterStatusLabel)}_'
        '${sanitize(fieldFilterLabel)}'
        '.$extension';
  }

  static Future<Uint8List> generateIncomeReportPdf({
    required List<BookingModel> bookings,
    required String periodLabel,
    required String filterStatusLabel,
    required String fieldFilterLabel,
    required String adminName,
  }) async {
    final pdf = pw.Document();

    final totalRevenue = bookings
        .where((b) => b.status == 'lunas')
        .fold<int>(0, (sum, b) => sum + b.totalPrice);

    final totalBookings = bookings.length;
    final totalPaidBookings = bookings.where((b) => b.status == 'lunas').length;
    final totalHours = bookings.fold<int>(
      0,
      (sum, b) => sum + _calculateBookingHours(b.startTime, b.endTime),
    );

    final avgRevenue = totalPaidBookings > 0
        ? (totalRevenue / totalPaidBookings).round()
        : 0;

    final bookingsWithProof = bookings
        .where((b) => (b.paymentProofUrl ?? '').isNotEmpty)
        .toList();
    final proofImages = await _loadProofImages(bookingsWithProof);

    const brandDarkBlue = PdfColor.fromInt(0xFF0A192F);
    const brandPrimary = PdfColor.fromInt(0xFF0D6EFD);
    const brandCyan = PdfColor.fromInt(0xFF00D2FF);
    const textDark = PdfColor.fromInt(0xFF1E293B);
    const textMuted = PdfColor.fromInt(0xFF64748B);
    const lightGray = PdfColor.fromInt(0xFFF1F5F9);
    const borderGray = PdfColor.fromInt(0xFFE2E8F0);
    const successGreen = PdfColor.fromInt(0xFF10B981);
    const pendingOrange = PdfColor.fromInt(0xFFF59E0B);

    final regularFont = pw.Font.helvetica();
    final boldFont = pw.Font.helveticaBold();
    final italicFont = pw.Font.helveticaOblique();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        theme: pw.ThemeData.withFont(
          base: regularFont,
          bold: boldFont,
          italic: italicFont,
        ),
        header: (pw.Context context) {
          return pw.Container(
            padding: const pw.EdgeInsets.only(bottom: 12),
            margin: const pw.EdgeInsets.only(bottom: 14),
            decoration: const pw.BoxDecoration(
              border: pw.Border(
                bottom: pw.BorderSide(color: brandPrimary, width: 2),
              ),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'UBSI SPORT CENTER',
                      style: pw.TextStyle(
                        font: boldFont,
                        fontSize: 16,
                        color: brandDarkBlue,
                        letterSpacing: 1.2,
                      ),
                    ),
                    pw.SizedBox(height: 2),
                    pw.Text(
                      'Laporan Riwayat Booking & Pemasukan Keuangan',
                      style: pw.TextStyle(
                        font: regularFont,
                        fontSize: 10,
                        color: textMuted,
                      ),
                    ),
                  ],
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text(
                      'Tgl Cetak: ${DateFormat('dd MMMM yyyy, HH:mm', 'id_ID').format(DateTime.now())}',
                      style: pw.TextStyle(
                        font: regularFont,
                        fontSize: 8,
                        color: textMuted,
                      ),
                    ),
                    pw.SizedBox(height: 2),
                    pw.Text(
                      'Admin: $adminName',
                      style: pw.TextStyle(
                        font: regularFont,
                        fontSize: 8,
                        color: textDark,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
        footer: (pw.Context context) {
          return pw.Container(
            padding: const pw.EdgeInsets.only(top: 8),
            margin: const pw.EdgeInsets.only(top: 14),
            decoration: const pw.BoxDecoration(
              border: pw.Border(
                top: pw.BorderSide(color: borderGray, width: 0.8),
              ),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  'UBSI Sport Center Management System',
                  style: pw.TextStyle(
                    font: italicFont,
                    fontSize: 8,
                    color: textMuted,
                  ),
                ),
                pw.Text(
                  'Halaman ${context.pageNumber} dari ${context.pagesCount}',
                  style: pw.TextStyle(
                    font: regularFont,
                    fontSize: 8,
                    color: textMuted,
                  ),
                ),
              ],
            ),
          );
        },
        build: (pw.Context context) => [
          // Filter Meta Info Box
          pw.Container(
            padding: const pw.EdgeInsets.all(10),
            decoration: pw.BoxDecoration(
              color: lightGray,
              borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6)),
              border: pw.Border.all(color: borderGray, width: 0.8),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Row(
                  children: [
                    pw.Text(
                      'Periode: ',
                      style: pw.TextStyle(
                        font: boldFont,
                        fontSize: 10,
                        color: brandDarkBlue,
                      ),
                    ),
                    pw.Text(
                      periodLabel,
                      style: pw.TextStyle(
                        font: boldFont,
                        fontSize: 10,
                        color: brandPrimary,
                      ),
                    ),
                  ],
                ),
                pw.Row(
                  children: [
                    pw.Text(
                      'Status: ',
                      style: pw.TextStyle(
                        font: regularFont,
                        fontSize: 9,
                        color: textMuted,
                      ),
                    ),
                    pw.Text(
                      filterStatusLabel,
                      style: pw.TextStyle(
                        font: boldFont,
                        fontSize: 9,
                        color: textDark,
                      ),
                    ),
                    pw.SizedBox(width: 14),
                    pw.Text(
                      'Lapangan: ',
                      style: pw.TextStyle(
                        font: regularFont,
                        fontSize: 9,
                        color: textMuted,
                      ),
                    ),
                    pw.Text(
                      fieldFilterLabel,
                      style: pw.TextStyle(
                        font: boldFont,
                        fontSize: 9,
                        color: textDark,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 14),

          // KPI Cards
          pw.Row(
            children: [
              pw.Expanded(
                child: _buildMetricCard(
                  title: 'TOTAL PEMASUKAN',
                  value: _currencyFormat.format(totalRevenue),
                  subtitle: 'Dari $totalPaidBookings transaksi lunas',
                  bgColor: brandDarkBlue,
                  textColor: PdfColors.white,
                  accentColor: brandCyan,
                  subtitleColor:
                      PdfColors.white, // Putih berlawanan dengan card gelap
                  boldFont: boldFont,
                  regularFont: regularFont,
                ),
              ),
              pw.SizedBox(width: 8),
              pw.Expanded(
                child: _buildMetricCard(
                  title: 'TOTAL TRANSAKSI',
                  value: '$totalBookings Pesanan',
                  subtitle:
                      '$totalPaidBookings Lunas | ${totalBookings - totalPaidBookings} Pending/Batal',
                  bgColor: lightGray,
                  textColor: textDark,
                  accentColor: brandPrimary,
                  subtitleColor: PdfColors
                      .black, // Hitam pekat berlawanan dengan card terang
                  boldFont: boldFont,
                  regularFont: regularFont,
                ),
              ),
              pw.SizedBox(width: 8),
              pw.Expanded(
                child: _buildMetricCard(
                  title: 'DURASI SEWA',
                  value: '$totalHours Jam',
                  subtitle: 'Total jam lapangan terpakai',
                  bgColor: lightGray,
                  textColor: textDark,
                  accentColor: successGreen,
                  subtitleColor: PdfColors
                      .black, // Hitam pekat berlawanan dengan card terang
                  boldFont: boldFont,
                  regularFont: regularFont,
                ),
              ),
              pw.SizedBox(width: 8),
              pw.Expanded(
                child: _buildMetricCard(
                  title: 'RATA-RATA / SEWA',
                  value: _currencyFormat.format(avgRevenue),
                  subtitle: 'Nilai per transaksi lunas',
                  bgColor: lightGray,
                  textColor: textDark,
                  accentColor: pendingOrange,
                  subtitleColor: PdfColors
                      .black, // Hitam pekat berlawanan dengan card terang
                  boldFont: boldFont,
                  regularFont: regularFont,
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 16),

          // Section Title
          pw.Text(
            'Rincian Riwayat Transaksi',
            style: pw.TextStyle(
              font: boldFont,
              fontSize: 12,
              color: brandDarkBlue,
            ),
          ),
          pw.SizedBox(height: 6),

          // Transactions Table
          if (bookings.isEmpty)
            pw.Container(
              alignment: pw.Alignment.center,
              padding: const pw.EdgeInsets.all(24),
              child: pw.Text(
                'Tidak ada data transaksi pada periode filter ini.',
                style: pw.TextStyle(
                  font: italicFont,
                  fontSize: 10,
                  color: textMuted,
                ),
              ),
            )
          else
            pw.TableHelper.fromTextArray(
              border: pw.TableBorder.all(color: borderGray, width: 0.5),
              headerStyle: pw.TextStyle(
                font: boldFont,
                fontSize: 8.5,
                color: PdfColors.white,
              ),
              headerDecoration: const pw.BoxDecoration(color: brandDarkBlue),
              headerPadding: const pw.EdgeInsets.symmetric(
                horizontal: 4,
                vertical: 6,
              ),
              cellPadding: const pw.EdgeInsets.symmetric(
                horizontal: 4,
                vertical: 5,
              ),
              cellStyle: pw.TextStyle(
                font: regularFont,
                fontSize: 8,
                color: textDark,
              ),
              headerAlignments: {
                0: pw.Alignment.center,
                1: pw.Alignment.centerLeft,
                2: pw.Alignment.centerLeft,
                3: pw.Alignment.centerLeft,
                4: pw.Alignment.centerLeft,
                5: pw.Alignment.center,
                6: pw.Alignment.centerRight,
                7: pw.Alignment.center,
              },
              cellAlignments: {
                0: pw.Alignment.center,
                1: pw.Alignment.centerLeft,
                2: pw.Alignment.centerLeft,
                3: pw.Alignment.centerLeft,
                4: pw.Alignment.centerLeft,
                5: pw.Alignment.center,
                6: pw.Alignment.centerRight,
                7: pw.Alignment.center,
              },
              columnWidths: {
                0: const pw.FixedColumnWidth(
                  34,
                ), // No - dilebarkan agar teks No tidak bertindihan
                1: const pw.FixedColumnWidth(66), // Tgl & Jam
                2: const pw.FlexColumnWidth(2.0), // Lapangan
                3: const pw.FlexColumnWidth(2.5), // Pemesan
                4: const pw.FixedColumnWidth(68), // Metode
                5: const pw.FixedColumnWidth(55), // Status
                6: const pw.FixedColumnWidth(65), // Total
                7: const pw.FixedColumnWidth(58), // Bukti bayar
              },
              headers: [
                'No',
                'Tgl & Jam',
                'Lapangan',
                'Nama Pemesan',
                'Metode',
                'Status',
                'Nominal',
                'Bukti',
              ],
              data: List.generate(bookings.length, (index) {
                final b = bookings[index];
                final dateStr = DateFormat('dd/MM/yy').format(b.bookingDate);
                final timeStr = '${b.startTime}-${b.endTime}';
                final fieldName = b.field?.name ?? 'Lapangan';
                final customerName = b.profile?.fullName ?? 'Pengguna';
                final isMahasiswa = b.kategoriPemesan == 'mahasiswa_ubsi';
                final customerCategory = isMahasiswa
                    ? (b.profile?.nim != null
                          ? 'Mhs (${b.profile!.nim})'
                          : 'Mahasiswa')
                    : 'Umum';

                final statusText = b.status == 'lunas'
                    ? 'LUNAS'
                    : b.status == 'dibatalkan'
                    ? 'BATAL'
                    : 'PENDING';

                final hasProof = (b.paymentProofUrl ?? '').isNotEmpty;
                final proof = proofImages[b.id];

                final proofCell = proof != null
                    ? pw.Container(
                        width: 48,
                        height: 48,
                        decoration: pw.BoxDecoration(
                          border: pw.Border.all(color: borderGray, width: 0.5),
                          borderRadius: const pw.BorderRadius.all(
                            pw.Radius.circular(3),
                          ),
                        ),
                        child: pw.Image(proof, fit: pw.BoxFit.contain),
                      )
                    : pw.Text(
                        hasProof ? 'Gagal' : '-',
                        style: pw.TextStyle(
                          font: regularFont,
                          fontSize: 7,
                          color: textMuted,
                        ),
                      );

                return [
                  '${index + 1}',
                  '$dateStr\n$timeStr',
                  fieldName,
                  '$customerName\n($customerCategory)',
                  _formatPaymentMethod(b.paymentMethod),
                  statusText,
                  _currencyFormat.format(b.totalPrice),
                  proofCell,
                ];
              }),
            ),

          pw.SizedBox(height: 12),

          // Total Revenue Row in bottom of table
          pw.Container(
            padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: pw.BoxDecoration(
              color: lightGray,
              borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6)),
              border: pw.Border.all(color: borderGray, width: 0.8),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  'TOTAL PEMASUKAN BERSIH (Hanya Status Lunas):',
                  style: pw.TextStyle(
                    font: boldFont,
                    fontSize: 9.5,
                    color: brandDarkBlue,
                  ),
                ),
                pw.Text(
                  _currencyFormat.format(totalRevenue),
                  style: pw.TextStyle(
                    font: boldFont,
                    fontSize: 11,
                    color: brandPrimary,
                  ),
                ),
              ],
            ),
          ),

          pw.SizedBox(height: 24),

          // Signatures & Notes Block
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Container(
                width: 250,
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'Catatan:',
                      style: pw.TextStyle(
                        font: boldFont,
                        fontSize: 8.5,
                        color: textDark,
                      ),
                    ),
                    pw.SizedBox(height: 2),
                    pw.Text(
                      '1. Laporan ini merupakan rekaman transaksi resmi sistem UBSI Sport.\n'
                      '2. Hanya transaksi berstatus LUNAS yang dihitung ke dalam total pemasukan kasir.\n'
                      '3. Jika terdapat selisih, mohon lakukan verifikasi bukti transfer per nomor booking.',
                      style: pw.TextStyle(
                        font: regularFont,
                        fontSize: 7.5,
                        color: textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              pw.Container(
                width: 170,
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.center,
                  children: [
                    pw.Text(
                      'Tegal, ${DateFormat('dd MMMM yyyy', 'id_ID').format(DateTime.now())}',
                      style: pw.TextStyle(
                        font: regularFont,
                        fontSize: 8.5,
                        color: textDark,
                      ),
                    ),
                    pw.SizedBox(height: 3),
                    pw.Text(
                      'Pengelola Fasilitas Olahraga',
                      style: pw.TextStyle(
                        font: regularFont,
                        fontSize: 8.5,
                        color: textDark,
                      ),
                    ),
                    pw.SizedBox(height: 40),
                    pw.Container(
                      width: 140,
                      decoration: const pw.BoxDecoration(
                        border: pw.Border(
                          bottom: pw.BorderSide(color: textDark, width: 0.8),
                        ),
                      ),
                    ),
                    pw.SizedBox(height: 3),
                    pw.Text(
                      adminName,
                      style: pw.TextStyle(
                        font: boldFont,
                        fontSize: 8.5,
                        color: brandDarkBlue,
                      ),
                    ),
                    pw.Text(
                      'Admin / Penanggung Jawab',
                      style: pw.TextStyle(
                        font: regularFont,
                        fontSize: 7.5,
                        color: textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );

    return pdf.save();
  }

  static pw.Widget _buildMetricCard({
    required String title,
    required String value,
    required String subtitle,
    required PdfColor bgColor,
    required PdfColor textColor,
    required PdfColor accentColor,
    required pw.Font boldFont,
    required pw.Font regularFont,
    PdfColor? subtitleColor,
  }) {
    // Warna subtitle berlawanan 100% dengan warna cardnya:
    // - Card berlatar gelap (Total Pemasukan): Teks Putih bersih (PdfColors.white)
    // - Card berlatar terang (Total Transaksi, Durasi, dsb): Teks Hitam pekat (PdfColors.black)
    final effectiveSubtitleColor =
        subtitleColor ?? (bgColor.isLight ? PdfColors.black : PdfColors.white);

    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 7),
      decoration: pw.BoxDecoration(
        color: bgColor,
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            title,
            style: pw.TextStyle(
              font: boldFont,
              fontSize: 7.5,
              color: accentColor,
            ),
          ),
          pw.SizedBox(height: 3),
          pw.Text(
            value,
            style: pw.TextStyle(
              font: boldFont,
              fontSize: 10.5,
              color: textColor,
            ),
          ),
          pw.SizedBox(height: 3),
          pw.Text(
            subtitle,
            style: pw.TextStyle(
              font: regularFont, // Teks TIDAK ditebalkan (menggunakan regular font)
              fontSize: 7.5,
              color: effectiveSubtitleColor, // Warna kontras berlawanan dengan card
            ),
            maxLines: 2,
          ),
        ],
      ),
    );
  }

  /// Print directly or open system Print/Save as PDF Dialog
  static Future<void> printOrDownloadPdf({
    required List<BookingModel> bookings,
    required String periodLabel,
    required String filterStatusLabel,
    required String fieldFilterLabel,
    required String adminName,
  }) async {
    final pdfBytes = await generateIncomeReportPdf(
      bookings: bookings,
      periodLabel: periodLabel,
      filterStatusLabel: filterStatusLabel,
      fieldFilterLabel: fieldFilterLabel,
      adminName: adminName,
    );

    final fileName = buildReportFileName(
      extension: 'pdf',
      periodLabel: periodLabel,
      filterStatusLabel: filterStatusLabel,
      fieldFilterLabel: fieldFilterLabel,
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdfBytes,
      name: fileName,
    );
  }

  /// Generate the report and send the PDF directly to WhatsApp.
  ///
  /// On Android this uses a native share intent that targets WhatsApp with the
  /// PDF attached. Other platforms fall back to the regular system share sheet.
  static Future<void> sharePdfToWhatsApp({
    required List<BookingModel> bookings,
    required String periodLabel,
    required String filterStatusLabel,
    required String fieldFilterLabel,
    required String adminName,
  }) async {
    final pdfBytes = await generateIncomeReportPdf(
      bookings: bookings,
      periodLabel: periodLabel,
      filterStatusLabel: filterStatusLabel,
      fieldFilterLabel: fieldFilterLabel,
      adminName: adminName,
    );

    final fileName = buildReportFileName(
      extension: 'pdf',
      periodLabel: periodLabel,
      filterStatusLabel: filterStatusLabel,
      fieldFilterLabel: fieldFilterLabel,
    );

    final subject = 'Laporan Pemasukan UBSI Sport - $periodLabel';
    final text = 'Laporan Pemasukan UBSI Sport ($periodLabel)';

    // Android can attach the PDF straight to WhatsApp through a native intent.
    final sentToWhatsApp = await WhatsAppShareService.sharePdf(
      bytes: pdfBytes,
      fileName: fileName,
      text: text,
    );
    if (sentToWhatsApp) return;

    // Desktop browsers cannot attach local files to WhatsApp. Try the Web
    // Share API first; if it is unsupported, upload the PDF and send a link
    // instead of downloading it.
    if (kIsWeb) {
      try {
        await _sharePdfBytes(
          pdfBytes: pdfBytes,
          fileName: fileName,
          subject: subject,
          text: text,
        );
        return;
      } on ReportShareException {
        final link = await _uploadReportAndGetLink(pdfBytes, fileName);
        if (link == null) {
          throw const ReportShareException(
            'Gagal mengunggah PDF untuk dibagikan. '
            'Gunakan menu Unduh lalu kirim manual, atau gunakan aplikasi Android.',
          );
        }

        final opened = await _openWhatsAppLink(
          '$text\n\nUnduh laporan PDF: $link',
        );
        if (!opened) {
          throw const ReportShareException('Tidak dapat membuka WhatsApp.');
        }
        return;
      }
    }

    await _sharePdfBytes(
      pdfBytes: pdfBytes,
      fileName: fileName,
      subject: subject,
      text: text,
    );
  }

  static Future<String?> _uploadReportAndGetLink(
    Uint8List pdfBytes,
    String fileName,
  ) async {
    try {
      final client = Supabase.instance.client;
      final userId = client.auth.currentUser?.id ?? 'admin';
      final path =
          'receipts/${userId}_report_${DateTime.now().millisecondsSinceEpoch}_$fileName';

      await client.storage
          .from('payment-proofs')
          .uploadBinary(
            path,
            pdfBytes,
            fileOptions: FileOptions(
              contentType: 'application/pdf',
              upsert: true,
            ),
          );

      return client.storage.from('payment-proofs').getPublicUrl(path);
    } catch (e) {
      debugPrint('[ReportShare] failed to upload report: $e');
      return null;
    }
  }

  static Future<bool> _openWhatsAppLink(String text) async {
    final encoded = Uri.encodeComponent(text);
    final appUri = Uri.parse('whatsapp://send?text=$encoded');
    final webUri = Uri.parse('https://wa.me/?text=$encoded');

    // On web, try the installed WhatsApp app first instead of WhatsApp Web.
    if (kIsWeb) {
      try {
        final opened = await launchUrl(
          appUri,
          mode: LaunchMode.platformDefault,
          webOnlyWindowName: '_self',
        );
        if (opened) return true;
      } catch (e) {
        debugPrint('[ReportShare] WhatsApp app scheme failed: $e');
      }
    }

    try {
      return await launchUrl(
        webUri,
        mode: kIsWeb
            ? LaunchMode.platformDefault
            : LaunchMode.externalApplication,
        webOnlyWindowName: kIsWeb ? '_self' : null,
      );
    } catch (e) {
      debugPrint('[ReportShare] failed to open WhatsApp: $e');
      return false;
    }
  }

  /// Share PDF via the system share sheet.
  ///
  /// The printing fallback is only used when the share plugin is unavailable.
  /// Platforms such as Windows still show the native share UI while reporting
  /// [ShareResultStatus.unavailable], so falling back on that status would
  /// produce a second PDF.
  static Future<void> sharePdf({
    required List<BookingModel> bookings,
    required String periodLabel,
    required String filterStatusLabel,
    required String fieldFilterLabel,
    required String adminName,
  }) async {
    final pdfBytes = await generateIncomeReportPdf(
      bookings: bookings,
      periodLabel: periodLabel,
      filterStatusLabel: filterStatusLabel,
      fieldFilterLabel: fieldFilterLabel,
      adminName: adminName,
    );

    final fileName = buildReportFileName(
      extension: 'pdf',
      periodLabel: periodLabel,
      filterStatusLabel: filterStatusLabel,
      fieldFilterLabel: fieldFilterLabel,
    );

    await _sharePdfBytes(
      pdfBytes: pdfBytes,
      fileName: fileName,
      subject: 'Laporan Pemasukan UBSI Sport - $periodLabel',
      text: 'Laporan Pemasukan UBSI Sport ($periodLabel)',
    );
  }

  static Future<void> _sharePdfBytes({
    required Uint8List pdfBytes,
    required String fileName,
    required String subject,
    required String text,
  }) async {
    final xFile = XFile.fromData(
      pdfBytes,
      name: fileName,
      mimeType: 'application/pdf',
    );

    try {
      await SharePlus.instance.share(
        ShareParams(
          files: [xFile],
          fileNameOverrides: [fileName],
          text: text,
          subject: subject,
          title: subject,
          downloadFallbackEnabled: false,
        ),
      );
    } catch (_) {
      throw const ReportShareException(
        'Perangkat/browser ini tidak mendukung pengiriman file PDF langsung. '
        'Gunakan aplikasi Android untuk mengirim PDF ke WhatsApp.',
      );
    }
  }

  static const List<String> _excelHeaders = [
    'No',
    'ID Booking',
    'Tanggal',
    'Jam Mulai',
    'Jam Selesai',
    'Durasi (Jam)',
    'Lapangan',
    'Nama Pemesan',
    'Kategori',
    'NIM',
    'No Telepon',
    'Metode Pembayaran',
    'Status',
    'Total Harga (Rp)',
    'Link Bukti Bayar',
  ];

  static const List<double> _excelColumnWidths = [
    6,
    36,
    13,
    11,
    12,
    12,
    24,
    28,
    16,
    14,
    16,
    22,
    12,
    18,
    48,
  ];

  static String _escapeXml(String value) {
    return value
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;')
        .replaceAll("'", '&apos;');
  }

  static String _excelColumnName(int index) {
    var name = '';
    var n = index;
    while (n >= 0) {
      name = String.fromCharCode(65 + (n % 26)) + name;
      n = (n ~/ 26) - 1;
    }
    return name;
  }

  static String _excelCell(
    String reference,
    String value,
    int styleId, {
    bool numeric = false,
  }) {
    if (numeric) {
      final number = num.tryParse(value) ?? 0;
      return '<c r="$reference" s="$styleId"><v>$number</v></c>';
    }
    return '<c r="$reference" s="$styleId" t="inlineStr"><is>'
        '<t xml:space="preserve">${_escapeXml(value)}</t>'
        '</is></c>';
  }

  /// Build a neatly formatted Excel (.xlsx) workbook.
  ///
  /// Columns use explicit widths, the header is styled, borders are applied
  /// to every cell and the header row is frozen so data never looks cramped
  /// when opened in Microsoft Excel, WPS or Google Sheets.
  static Uint8List generateExcelBytes(List<BookingModel> bookings) {
    final rows = <List<_ExcelCell>>[];

    for (int i = 0; i < bookings.length; i++) {
      final b = bookings[i];
      final isMahasiswa = b.kategoriPemesan == 'mahasiswa_ubsi';

      rows.add([
        _ExcelCell('${i + 1}', style: 3),
        _ExcelCell(b.id, style: 2),
        _ExcelCell(DateFormat('dd/MM/yyyy').format(b.bookingDate), style: 3),
        _ExcelCell(b.startTime, style: 3),
        _ExcelCell(b.endTime, style: 3),
        _ExcelCell(
          '${_calculateBookingHours(b.startTime, b.endTime)}',
          style: 3,
        ),
        _ExcelCell(b.field?.name ?? 'Lapangan', style: 2),
        _ExcelCell(b.profile?.fullName ?? 'Pengguna', style: 2),
        _ExcelCell(isMahasiswa ? 'Mahasiswa UBSI' : 'Umum', style: 2),
        _ExcelCell(b.profile?.nim ?? '-', style: 3),
        _ExcelCell(b.profile?.phone ?? '-', style: 2),
        _ExcelCell(_formatPaymentMethod(b.paymentMethod), style: 2),
        _ExcelCell(b.statusDisplay, style: 3),
        _ExcelCell('${b.totalPrice}', style: 5, numeric: true),
        _ExcelCell(
          (b.paymentProofUrl ?? '').isEmpty ? '-' : b.paymentProofUrl!,
          style: 2,
        ),
      ]);
    }

    const lastColumn = 14;
    final lastRow = rows.length + 1;

    final sheet = StringBuffer()
      ..write('<?xml version="1.0" encoding="UTF-8" standalone="yes"?>')
      ..write(
        '<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">',
      )
      ..write('<dimension ref="A1:${_excelColumnName(lastColumn)}$lastRow"/>')
      ..write(
        '<sheetViews><sheetView tabSelected="1" workbookViewId="0">'
        '<pane ySplit="1" topLeftCell="A2" activePane="bottomLeft" state="frozen"/>'
        '<selection pane="bottomLeft" activeCell="A2" sqref="A2"/>'
        '</sheetView></sheetViews>',
      )
      ..write('<sheetFormatPr defaultRowHeight="18"/>')
      ..write('<cols>');

    for (int i = 0; i < _excelColumnWidths.length; i++) {
      sheet.write(
        '<col min="${i + 1}" max="${i + 1}" width="${_excelColumnWidths[i]}" '
        'customWidth="1"/>',
      );
    }

    sheet
      ..write('</cols><sheetData>')
      ..write('<row r="1" ht="30" customHeight="1">');

    for (int i = 0; i < _excelHeaders.length; i++) {
      sheet.write(_excelCell('${_excelColumnName(i)}1', _excelHeaders[i], 1));
    }

    sheet.write('</row>');

    for (int r = 0; r < rows.length; r++) {
      final rowNumber = r + 2;
      sheet.write('<row r="$rowNumber" ht="20" customHeight="1">');
      for (int c = 0; c < rows[r].length; c++) {
        final cell = rows[r][c];
        sheet.write(
          _excelCell(
            '${_excelColumnName(c)}$rowNumber',
            cell.value,
            cell.style,
            numeric: cell.numeric,
          ),
        );
      }
      sheet.write('</row>');
    }

    sheet
      ..write('</sheetData>')
      ..write('<autoFilter ref="A1:${_excelColumnName(lastColumn)}$lastRow"/>')
      ..write(
        '<pageMargins left="0.3" right="0.3" top="0.5" bottom="0.5" '
        'header="0.3" footer="0.3"/>',
      )
      ..write(
        '<pageSetup orientation="landscape" paperSize="9" fitToWidth="1" '
        'fitToHeight="0"/>',
      )
      ..write('</worksheet>');

    final styles =
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<styleSheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">'
        '<numFmts count="1">'
        '<numFmt numFmtId="164" formatCode="&quot;Rp&quot;\\ #,##0"/>'
        '</numFmts>'
        '<fonts count="2">'
        '<font><sz val="10"/><name val="Calibri"/><family val="2"/></font>'
        '<font><b/><sz val="10"/><color rgb="FFFFFFFF"/><name val="Calibri"/><family val="2"/></font>'
        '</fonts>'
        '<fills count="3">'
        '<fill><patternFill patternType="none"/></fill>'
        '<fill><patternFill patternType="gray125"/></fill>'
        '<fill><patternFill patternType="solid"><fgColor rgb="FF0D6EFD"/>'
        '<bgColor indexed="64"/></patternFill></fill>'
        '</fills>'
        '<borders count="2">'
        '<border><left/><right/><top/><bottom/><diagonal/></border>'
        '<border>'
        '<left style="thin"><color rgb="FFCBD5E1"/></left>'
        '<right style="thin"><color rgb="FFCBD5E1"/></right>'
        '<top style="thin"><color rgb="FFCBD5E1"/></top>'
        '<bottom style="thin"><color rgb="FFCBD5E1"/></bottom>'
        '<diagonal/>'
        '</border>'
        '</borders>'
        '<cellStyleXfs count="1">'
        '<xf numFmtId="0" fontId="0" fillId="0" borderId="0"/>'
        '</cellStyleXfs>'
        '<cellXfs count="6">'
        '<xf numFmtId="0" fontId="0" fillId="0" borderId="0" xfId="0"/>'
        '<xf numFmtId="0" fontId="1" fillId="2" borderId="1" xfId="0" '
        'applyFont="1" applyFill="1" applyBorder="1" applyAlignment="1">'
        '<alignment horizontal="center" vertical="center" wrapText="1"/>'
        '</xf>'
        '<xf numFmtId="0" fontId="0" fillId="0" borderId="1" xfId="0" '
        'applyBorder="1" applyAlignment="1">'
        '<alignment horizontal="left" vertical="center"/>'
        '</xf>'
        '<xf numFmtId="0" fontId="0" fillId="0" borderId="1" xfId="0" '
        'applyBorder="1" applyAlignment="1">'
        '<alignment horizontal="center" vertical="center"/>'
        '</xf>'
        '<xf numFmtId="0" fontId="0" fillId="0" borderId="1" xfId="0" '
        'applyBorder="1" applyAlignment="1">'
        '<alignment horizontal="right" vertical="center"/>'
        '</xf>'
        '<xf numFmtId="164" fontId="0" fillId="0" borderId="1" xfId="0" '
        'applyNumberFormat="1" applyBorder="1" applyAlignment="1">'
        '<alignment horizontal="right" vertical="center"/>'
        '</xf>'
        '</cellXfs>'
        '<cellStyles count="1">'
        '<cellStyle name="Normal" xfId="0" builtinId="0"/>'
        '</cellStyles>'
        '</styleSheet>';

    final now = DateTime.now().toUtc().toIso8601String();

    final archive = Archive()
      ..addFile(
        ArchiveFile.string(
          '[Content_Types].xml',
          '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
              '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
              '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
              '<Default Extension="xml" ContentType="application/xml"/>'
              '<Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>'
              '<Override PartName="/xl/worksheets/sheet1.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>'
              '<Override PartName="/xl/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml"/>'
              '<Override PartName="/docProps/core.xml" ContentType="application/vnd.openxmlformats-package.core-properties+xml"/>'
              '<Override PartName="/docProps/app.xml" ContentType="application/vnd.openxmlformats-officedocument.extended-properties+xml"/>'
              '</Types>',
        ),
      )
      ..addFile(
        ArchiveFile.string(
          '_rels/.rels',
          '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
              '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
              '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/>'
              '<Relationship Id="rId2" Type="http://schemas.openxmlformats.org/package/2006/relationships/metadata/core-properties" Target="docProps/core.xml"/>'
              '<Relationship Id="rId3" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/extended-properties" Target="docProps/app.xml"/>'
              '</Relationships>',
        ),
      )
      ..addFile(
        ArchiveFile.string(
          'docProps/app.xml',
          '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
              '<Properties xmlns="http://schemas.openxmlformats.org/officeDocument/2006/extended-properties">'
              '<Application>UBSI Sport</Application>'
              '</Properties>',
        ),
      )
      ..addFile(
        ArchiveFile.string(
          'docProps/core.xml',
          '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
              '<cp:coreProperties xmlns:cp="http://schemas.openxmlformats.org/package/2006/metadata/core-properties" '
              'xmlns:dc="http://purl.org/dc/elements/1.1/" '
              'xmlns:dcterms="http://purl.org/dc/terms/" '
              'xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance">'
              '<dc:title>Laporan Pemasukan UBSI Sport</dc:title>'
              '<dc:creator>UBSI Sport</dc:creator>'
              '<cp:lastModifiedBy>UBSI Sport</cp:lastModifiedBy>'
              '<dcterms:created xsi:type="dcterms:W3CDTF">$now</dcterms:created>'
              '<dcterms:modified xsi:type="dcterms:W3CDTF">$now</dcterms:modified>'
              '</cp:coreProperties>',
        ),
      )
      ..addFile(
        ArchiveFile.string(
          'xl/workbook.xml',
          '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
              '<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" '
              'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">'
              '<sheets>'
              '<sheet name="Laporan Pemasukan" sheetId="1" r:id="rId1"/>'
              '</sheets>'
              '</workbook>',
        ),
      )
      ..addFile(
        ArchiveFile.string(
          'xl/_rels/workbook.xml.rels',
          '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
              '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
              '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet1.xml"/>'
              '<Relationship Id="rId2" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>'
              '</Relationships>',
        ),
      )
      ..addFile(ArchiveFile.string('xl/styles.xml', styles))
      ..addFile(
        ArchiveFile.string('xl/worksheets/sheet1.xml', sheet.toString()),
      );

    return ZipEncoder().encodeBytes(archive);
  }

  /// Export as a formatted Excel (.xlsx) file.
  static Future<void> exportExcel({
    required List<BookingModel> bookings,
    required String periodLabel,
    required String filterStatusLabel,
    required String fieldFilterLabel,
  }) async {
    final bytes = generateExcelBytes(bookings);

    final fileName = buildReportFileName(
      extension: 'xlsx',
      periodLabel: periodLabel,
      filterStatusLabel: filterStatusLabel,
      fieldFilterLabel: fieldFilterLabel,
    );

    try {
      final xFile = XFile.fromData(
        bytes,
        name: fileName,
        mimeType:
            'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      );
      await SharePlus.instance.share(
        ShareParams(
          files: [xFile],
          fileNameOverrides: [fileName],
          text: 'Laporan Pemasukan UBSI Sport ($periodLabel)',
          subject: 'Laporan Pemasukan UBSI Sport - $periodLabel',
          title: 'Laporan Pemasukan UBSI Sport - $periodLabel',
        ),
      );
    } catch (_) {
      await Printing.sharePdf(bytes: bytes, filename: fileName);
    }
  }
}

class ReportShareException implements Exception {
  final String message;

  const ReportShareException(this.message);

  @override
  String toString() => message;
}

class _ExcelCell {
  final String value;
  final int style;
  final bool numeric;

  const _ExcelCell(this.value, {required this.style, this.numeric = false});
}
