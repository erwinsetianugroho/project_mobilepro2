import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Shares a PDF file directly to WhatsApp on Android.
///
/// WhatsApp does not provide a URL scheme for attaching files, so Android uses
/// a native `ACTION_SEND` intent instead of the generic system share sheet.
/// Other platforms return `false` so callers can fall back to their normal
/// sharing flow.
class WhatsAppShareService {
  static const MethodChannel _channel = MethodChannel(
    'ubsi_sport/whatsapp_share',
  );

  static Future<bool> sharePdf({
    required Uint8List bytes,
    required String fileName,
    String? text,
  }) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return false;
    }

    try {
      final result = await _channel.invokeMethod<bool>('sharePdfToWhatsApp', {
        'bytes': bytes,
        'fileName': fileName,
        'text': text,
      });
      debugPrint('[WhatsAppShare] direct share result: $result');
      return result ?? false;
    } on MissingPluginException catch (e) {
      debugPrint('[WhatsAppShare] channel missing: $e');
      return false;
    } on PlatformException catch (e) {
      debugPrint('[WhatsAppShare] platform error: ${e.code} ${e.message}');
      return false;
    }
  }
}
