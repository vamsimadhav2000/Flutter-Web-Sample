import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'web_push_result.dart';

/// Must be called from a user gesture (button tap), after Plotline.init has run.
Future<WebPushPermissionResult> requestWebPushPermission() async {
  final fn = globalContext['plotline'] as JSFunction?;
  final notification = globalContext['Notification'] as JSObject?;
  if (fn == null || notification == null) return WebPushPermissionResult.sdkNotReady;

  final current = (notification['permission'] as JSString?)?.toDart;
  if (current == 'denied') return WebPushPermissionResult.blocked;
  if (current == 'granted') {
    fn.callAsFunction(null, 'requestWebPushPermission'.toJS);
    return WebPushPermissionResult.granted;
  }

  // 'default' — request within the click gesture so the prompt actually appears.
  final res = notification.callMethod<JSAny?>('requestPermission'.toJS);
  var perm = 'default';
  if (res != null && res.isA<JSPromise<JSAny?>>()) {
    final v = await (res as JSPromise<JSAny?>).toDart;
    if (v != null && v.isA<JSString>()) perm = (v as JSString).toDart;
  }

  if (perm == 'granted') {
    fn.callAsFunction(null, 'requestWebPushPermission'.toJS);
    return WebPushPermissionResult.granted;
  }
  return perm == 'denied'
      ? WebPushPermissionResult.denied
      : WebPushPermissionResult.denied;
}
