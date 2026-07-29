import 'package:url_launcher/url_launcher.dart';

/// Handles "communicate with guests via SMS and email" using the device's
/// native SMS/mail apps through url_launcher. This needs no extra backend
/// or paid API keys — it opens the pre-filled message and the user hits send.
///
/// If you later want fully automated (no user tap) sending, swap this for:
///   - SMS: a Cloud Function calling Twilio
///   - Email: a Cloud Function calling SendGrid, or the `mailer` package
///     from a server-side context (not directly from the Flutter app).
class ContactService {
  Future<bool> sendSms(String phone, String message) async {
    final uri = Uri(
      scheme: 'sms',
      path: phone,
      queryParameters: {'body': message},
    );
    if (await canLaunchUrl(uri)) {
      return launchUrl(uri);
    }
    return false;
  }

  Future<bool> sendEmail(String email, String subject, String body) async {
    final uri = Uri(
      scheme: 'mailto',
      path: email,
      queryParameters: {'subject': subject, 'body': body},
    );
    if (await canLaunchUrl(uri)) {
      return launchUrl(uri);
    }
    return false;
  }
}
