import 'dart:convert';
import 'dart:math';
import 'package:facebook_app_events/facebook_app_events.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'api_service.dart';
import 'pixel_web_bridge_stub.dart'
if (dart.library.js_interop) 'pixel_web_bridge_web.dart';

class PixelTracker {
  static final FacebookAppEvents _fbEvents = FacebookAppEvents();

  static String _generateEventId(String prefix) {
    final rand = Random().nextInt(999999);
    return "${prefix}_${DateTime.now().millisecondsSinceEpoch}_$rand";
  }

  /// মেইন CAPI ইভেন্ট পাঠানোর মেথড
  static Future<bool> trackEvent(
      String eventName, {
        Map<String, dynamic>? params,
        String? phone,
        String? email,
        String? externalId,
        String? customEventId,
      }) async {
    final String eventId =
    (customEventId != null && customEventId.trim().isNotEmpty)
        ? customEventId.trim()
        : _generateEventId(eventName.toLowerCase());
    final Map<String, dynamic> cleanParams = params ?? {};

    if (kIsWeb) {
      sendBrowserPixelEvent(eventName, cleanParams, eventId);
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      final finalPhone = (phone != null && phone.isNotEmpty)
          ? phone
          : (prefs.getString('phone') ?? '');
      final finalEmail = (email != null && email.isNotEmpty)
          ? email
          : (prefs.getString('email') ?? '');
      final finalExternalId = (externalId != null && externalId.isNotEmpty)
          ? externalId
          : (prefs.getString('user_id') ?? finalPhone);

      final response = await http.post(
        Uri.parse("${ApiService.baseUrl}/track_pixel.php"),
        headers: {"Content-Type": "text/plain; charset=UTF-8"},
        body: jsonEncode({
          "event_name": eventName,
          "event_id": eventId,
          "platform": kIsWeb ? "web" : "android",
          "phone": finalPhone,
          "email": finalEmail,
          "external_id": finalExternalId,
          "custom_data": cleanParams,
        }),
      );

      debugPrint("Pixel [$eventName] -> ${response.body}");

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        return decoded is Map && decoded['success'] == true;
      }
      return false;
    } catch (e) {
      debugPrint("Pixel Error [$eventName]: $e");
      return false;
    }
  }

  /// ১. Install ট্র্যাকিং (Meta App SDK অটোমেটিক Play Store Install ট্র্যাক করবে)
  static Future<void> trackFirstInstall() async {
    if (!kIsWeb) {
      try {
        await _fbEvents.setAutoLogAppEventsEnabled(true);
        await _fbEvents.setAdvertiserTracking(enabled: true);
      } catch (e) {
        debugPrint("Meta SDK Init Error: $e");
      }
    }

    final prefs = await SharedPreferences.getInstance();
    final bool alreadyTracked =
        prefs.getBool('pixel_first_install_sent') ?? false;
    if (alreadyTracked) return;

    final bool sent = await trackEvent(
      "AppInstall",
      params: {"source": "Android_First_Install"},
    );

    if (sent) {
      await prefs.setBool('pixel_first_install_sent', true);
    }
  }

  /// ২. Account Registration ট্র্যাকিং (Meta SDK + CAPI)
  static Future<void> trackRegistration({
    String? phone,
    String? email,
    String? userId,
    String method = "AppSignUp",
  }) async {
    if (!kIsWeb) {
      try {
        await _fbEvents.logCompletedRegistration(registrationMethod: method);
        debugPrint("Meta SDK [CompleteRegistration] sent");
      } catch (e) {
        debugPrint("Meta SDK Registration Error: $e");
      }
    }

    await trackEvent(
      "CompleteRegistration",
      phone: phone,
      email: email,
      externalId: userId ?? phone,
      params: {"status": method},
    );
  }

  /// চেকআউট পেজে ঢুকলে (Meta SDK + CAPI)
  static Future<void> trackInitiateCheckout({
    required String planName,
    required double amount,
    String? phone,
  }) async {
    if (!kIsWeb) {
      try {
        await _fbEvents.logInitiatedCheckout(
          totalPrice: amount,
          currency: 'BDT',
          contentType: planName,
        );
        debugPrint("Meta SDK [InitiateCheckout] sent");
      } catch (e) {
        debugPrint("Meta SDK Checkout Error: $e");
      }
    }

    await trackEvent(
      "InitiateCheckout",
      phone: phone,
      params: {
        "content_name": planName,
        "value": amount,
        "currency": "BDT",
      },
    );
  }

  /// ৩. Purchase ট্র্যাকিং (Meta SDK + CAPI)
  static Future<void> trackPurchase({
    required String planName,
    required double amount,
    required String paymentMethod,
    String? trxId,
    String? phone,
    String? email,
  }) async {
    if (!kIsWeb) {
      try {
        await _fbEvents.logPurchase(
          amount: amount,
          currency: 'BDT',
          parameters: {
            'plan_name': planName,
            'payment_method': paymentMethod,
          },
        );
        debugPrint("Meta SDK [Purchase] sent");
      } catch (e) {
        debugPrint("Meta SDK Purchase Error: $e");
      }
    }

    await trackEvent(
      "Purchase",
      phone: phone,
      email: email,
      customEventId: (trxId != null && trxId.trim().isNotEmpty)
          ? "purchase_${trxId.trim()}"
          : null,
      params: {
        "content_name": planName,
        "content_type": paymentMethod,
        "value": amount,
        "currency": "BDT",
      },
    );
  }
}