import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'api_service.dart';
import 'pixel_web_bridge_stub.dart'
if (dart.library.js_interop) 'pixel_web_bridge_web.dart';

class PixelTracker {
  static String _generateEventId() {
    final rand = Random().nextInt(999999);
    return "evt_${DateTime.now().millisecondsSinceEpoch}_$rand";
  }

  /// যেকোনো ইভেন্ট ট্র্যাক করার মেইন মেথড (Web Browser + Server CAPI একসাথে)
  static Future<void> trackEvent(
      String eventName, {
        Map<String, dynamic>? params,
      }) async {
    final String eventId = _generateEventId();
    final Map<String, dynamic> cleanParams = params ?? {};

    // ১. Web ব্রাউজারে সরাসরি Meta Pixel ফায়ার করা
    if (kIsWeb) {
      sendBrowserPixelEvent(eventName, cleanParams, eventId);
    }

    // ২. সার্ভার CAPI-তে পাঠানো (Android APK + Web Deduplication-এর জন্য)
    try {
      final prefs = await SharedPreferences.getInstance();
      final phone = prefs.getString('phone') ?? '';
      final email = prefs.getString('email') ?? '';

      await http.post(
        Uri.parse("${ApiService.baseUrl}/track_pixel.php"),
        headers: {"Content-Type": "text/plain; charset=UTF-8"},
        body: jsonEncode({
          "event_name": eventName,
          "event_id": eventId,
          "action_source": kIsWeb ? "website" : "app",
          "phone": phone,
          "email": email,
          "custom_data": cleanParams,
        }),
      );
    } catch (_) {
      // ব্যাকগ্রাউন্ড ট্র্যাকিং এররে ইউজারের অ্যাপ কাজে বাধা দেবে না
    }
  }

  /// নতুন অ্যাকাউন্ট তৈরি হলে কল করুন
  static Future<void> trackRegistration({String method = "AppSignUp"}) =>
      trackEvent("CompleteRegistration", params: {"status": method});

  /// কোনো টুল বা সার্ভিসে ক্লিক করলে কল করুন
  static Future<void> trackServiceView(String serviceName) =>
      trackEvent("ViewContent", params: {"content_name": serviceName});

  /// চেকআউট পেজে ঢুকলে কল করুন
  static Future<void> trackInitiateCheckout({
    required String planName,
    required double amount,
  }) =>
      trackEvent(
        "InitiateCheckout",
        params: {
          "content_name": planName,
          "value": amount,
          "currency": "BDT",
        },
      );

  /// পেমেন্ট সাবমিট সফল হলে কল করুন
  static Future<void> trackPurchase({
    required String planName,
    required double amount,
    required String paymentMethod,
  }) =>
      trackEvent(
        "Purchase",
        params: {
          "content_name": planName,
          "content_type": paymentMethod,
          "value": amount,
          "currency": "BDT",
        },
      );
}