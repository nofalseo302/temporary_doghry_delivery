import 'package:url_launcher/url_launcher.dart';

/// Make a phone call to the given phone number
///
/// Uses tel: scheme to launch the phone dialer
/// Requires CALL_PHONE permission in AndroidManifest.xml
/// and <queries> declaration for Android 11+
Future<void> makePhoneCallWidget(String phoneNumber) async {
  try {
    // Remove any whitespace or special characters except +
    final cleanNumber = phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');
    if (cleanNumber.isEmpty) {
      throw 'رقم الهاتف غير صحيح';
    }
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: cleanNumber,
    );
    final bool launched = await launchUrl(
      launchUri,
      mode: LaunchMode.externalApplication,
    );
  } catch (e) {
    rethrow;
  }
}

Future<void> urlLuncher(String url) async {
  if (url.isEmpty) return;

  try {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch $url');
    }
  } catch (e) {}
}

Future<void> launchGmail({
  required String email,
}) async {
  final String gmailUrl =
      'https://mail.google.com/mail/?view=cm&fs=1&to=$email';

  final Uri gmailAppUri = Uri.parse('googlegmail://co?to=$email');

  if (await canLaunchUrl(gmailAppUri)) {
    await launchUrl(gmailAppUri);
  } else if (await canLaunchUrl(Uri.parse(gmailUrl))) {
    await launchUrl(Uri.parse(gmailUrl), mode: LaunchMode.externalApplication);
  } else {
    throw Exception('Could not launch Gmail');
  }
}
