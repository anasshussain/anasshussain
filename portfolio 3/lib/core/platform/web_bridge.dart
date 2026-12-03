import 'dart:js_interop';

@JS('window.open')
external JSAny? _windowOpen(String url, String target, String features);

@JS('fetch')
external JSPromise<_Response> _fetch(String url, _RequestInit init);

@JS('AbortSignal.timeout')
external JSObject _timeoutSignal(int milliseconds);

@JS('window.removeSplash')
external void _removeSplash();

extension type _Response(JSObject _) implements JSObject {
  external int get status;
  external JSPromise<JSString> text();
}

extension type _RequestInit._(JSObject _) implements JSObject {
  external factory _RequestInit({
    String method,
    JSObject headers,
    String body,
    JSObject signal,
  });
}

typedef HttpResult = ({int status, String body});

abstract final class WebBridge {
  static void open(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null ||
        !const {'https', 'http', 'mailto'}.contains(uri.scheme)) {
      return;
    }
    _windowOpen(uri.toString(), '_blank', 'noopener,noreferrer');
  }

  static Future<HttpResult> postJson(
    String url,
    String body,
    Map<String, String> headers,
  ) async {
    final response = await _fetch(
      url,
      _RequestInit(
        method: 'POST',
        headers:
            {'Content-Type': 'application/json', ...headers}.jsify()!
                as JSObject,
        body: body,
        signal: _timeoutSignal(15000),
      ),
    ).toDart;
    final text = await response.text().toDart;
    return (status: response.status, body: text.toDart);
  }

  static void removeSplash() => _removeSplash();
}
