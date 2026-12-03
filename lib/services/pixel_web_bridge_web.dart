import 'dart:js_interop';

@JS('fbq')
external void _fbq(
    JSString command,
    JSString eventName, [
      JSAny? parameters,
      JSAny? options,
    ]);

void sendBrowserPixelEvent(
    String eventName,
    Map<String, dynamic> params,
    String eventId,
    ) {
  try {
    _fbq(
      'track'.toJS,
      eventName.toJS,
      params.jsify(),
      {'eventID': eventId}.jsify(),
    );
  } catch (_) {}
}