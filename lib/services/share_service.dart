import 'package:share_plus/share_plus.dart';

/// Opens the phone's share menu (WhatsApp, SMS, email, ...) with [text].
Future<void> shareText(String text) async {
  await SharePlus.instance.share(ShareParams(text: text));
}
