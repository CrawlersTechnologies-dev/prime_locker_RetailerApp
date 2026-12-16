import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'api_config.dart';
import 'errors.dart';

/// Thin client for the Prime Locker backend (Django REST + SimpleJWT).
///
/// * Every call sends `Authorization: Bearer <access>`.
/// * On 401 it refreshes the access token once (POST /auth/refresh/) and retries.
/// * Errors become [AppError] with the server's message, so screens can show it as-is.
class ApiClient {
  ApiClient._();
  static final ApiClient instance = ApiClient._();

  static const _accessKey = 'pl.access';
  static const _refreshKey = 'pl.refresh';
  static const _mobileKey = 'pl.mobile';
  static const _hasMpinKey = 'pl.hasMpin'; // legacy flag (no longer read); cleared on sign-out
  static const _mpinKey = 'pl.mpin'; // the on-device MPIN (app-lock gate; JWT is the real credential)
  static const _timeout = Duration(seconds: 25);

  String? _access;
  String? _refresh;
  Completer<bool>? _refreshing;

  String get base => ApiConfig.baseUrl.endsWith('/') ? ApiConfig.baseUrl.substring(0, ApiConfig.baseUrl.length - 1) : ApiConfig.baseUrl;

  /// Header for protected media (customer photo, signature): Image.network(url, headers: api.authHeader).
  Map<String, String> get authHeader => _access == null ? const {} : {'Authorization': 'Bearer $_access'};

  bool get hasSession => _refresh != null || _access != null;

  /// Media links from the server may be relative (/media/…): make them absolute.
  String? mediaUrl(String? url) {
    if (url == null || url.trim().isEmpty) return null;
    if (url.startsWith('http')) return url;
    final host = base.replaceFirst(RegExp(r'/api$'), '');
    return '$host${url.startsWith('/') ? '' : '/'}$url';
  }

  // ---------------- Session ----------------

  Future<void> restore() async {
    final p = await SharedPreferences.getInstance();
    _access = p.getString(_accessKey);
    _refresh = p.getString(_refreshKey);
  }

  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    if (_access != null) await p.setString(_accessKey, _access!);
    if (_refresh != null) await p.setString(_refreshKey, _refresh!);
  }

  Future<void> clear() async {
    _access = null;
    _refresh = null;
    final p = await SharedPreferences.getInstance();
    await p.remove(_accessKey);
    await p.remove(_refreshKey);
  }

  /// POST /auth/login/ → {access, refresh, user}. Returns the user map.
  Future<Map<String, dynamic>> login(String username, String password) async {
    final r = await _send('POST', '/auth/login/', body: {'username': username.trim(), 'password': password, 'keep_me_signed_in': true}, auth: false);
    // A wrong password is also a 401: show the server's words, not "session ended".
    final data = _decode(r, signedIn: false) as Map<String, dynamic>;
    _access = data['access'] as String?;
    _refresh = data['refresh'] as String?;
    if (_access == null) throw AppError('Sign-in failed. Try again.');
    await _save();
    return (data['user'] as Map?)?.cast<String, dynamic>() ?? const {};
  }

  /// POST /auth/mpin/login/ → {access, refresh, user, has_mpin}. Returns the user map.
  /// Uses auth:false + signedIn:false so a wrong MPIN (401) shows the server's words,
  /// not "your session has ended".
  Future<Map<String, dynamic>> loginMpin(String mobile, String mpin) async {
    final r = await _send('POST', '/auth/mpin/login/',
        body: {'mobile_number': mobile.trim(), 'mpin': mpin, 'keep_me_signed_in': true}, auth: false);
    final data = _decode(r, signedIn: false) as Map<String, dynamic>;
    _access = data['access'] as String?;
    _refresh = data['refresh'] as String?;
    if (_access == null) throw AppError('Sign-in failed. Try again.');
    await _save();
    return (data['user'] as Map?)?.cast<String, dynamic>() ?? const {};
  }

  /// POST /auth/login-otp/send/ — sends a 6-digit OTP to the registered mobile.
  /// auth:false + signedIn:false so a bad number / rate-limit shows the server's words.
  Future<void> loginOtpSend(String mobile) async {
    final r = await _send('POST', '/auth/login-otp/send/', body: {'mobile_number': mobile.trim()}, auth: false);
    _decode(r, signedIn: false); // throws AppError with the server's message on failure
  }

  /// POST /auth/login-otp/verify/ → {access, refresh, user}. Returns the user map.
  Future<Map<String, dynamic>> loginOtpVerify(String mobile, String otp) async {
    final r = await _send('POST', '/auth/login-otp/verify/',
        body: {'mobile_number': mobile.trim(), 'otp': otp.trim(), 'keep_me_signed_in': true}, auth: false);
    final data = _decode(r, signedIn: false) as Map<String, dynamic>;
    _access = data['access'] as String?;
    _refresh = data['refresh'] as String?;
    if (_access == null) throw AppError('Sign-in failed. Try again.');
    await _save();
    return (data['user'] as Map?)?.cast<String, dynamic>() ?? const {};
  }

  /// Remember the signed-in mobile + whether an MPIN exists, so return visits can
  /// offer MPIN quick-login. Survives sign-out on purpose (that's the point of MPIN).
  Future<void> saveLoginHint({String? mobile, bool? hasMpin}) async {
    final p = await SharedPreferences.getInstance();
    if (mobile != null && mobile.trim().isNotEmpty) await p.setString(_mobileKey, mobile.trim());
    // `hasMpin` is derived from whether a real MPIN is stored on-device (see setMpinLocal),
    // so there is no separate flag to persist here. The param is kept for callers.
  }

  /// (savedMobile, hasMpin) for the MPIN-login screen. hasMpin is true only when an actual
  /// MPIN is stored on this device — never from the backend or a stale flag.
  Future<(String?, bool)> loginHint() async {
    final p = await SharedPreferences.getInstance();
    return (p.getString(_mobileKey), (p.getString(_mpinKey) ?? '').isNotEmpty);
  }

  /// Forget the remembered mobile + MPIN (used by "Sign in as someone else").
  Future<void> clearLoginHint() async {
    final p = await SharedPreferences.getInstance();
    await p.remove(_mobileKey);
    await p.remove(_mpinKey);
    await p.remove(_hasMpinKey);
  }

  // --------------- On-device MPIN (app-lock gate) ---------------
  // The MPIN never leaves the phone. The real credential is the saved JWT session;
  // the MPIN just gates reopening the app without re-typing the password.
  String _mpinBlob(String mpin) => base64.encode(utf8.encode('plp.v1::${mpin.trim()}'));

  Future<void> setMpinLocal(String mpin) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_mpinKey, _mpinBlob(mpin));
  }

  Future<bool> verifyMpinLocal(String mpin) async {
    final p = await SharedPreferences.getInstance();
    final saved = p.getString(_mpinKey) ?? '';
    return saved.isNotEmpty && saved == _mpinBlob(mpin);
  }

  Future<bool> hasMpinLocal() async {
    final p = await SharedPreferences.getInstance();
    return (p.getString(_mpinKey) ?? '').isNotEmpty;
  }

  Future<void> clearMpinLocal() async {
    final p = await SharedPreferences.getInstance();
    await p.remove(_mpinKey);
  }

  /// POST /auth/logout/ (blacklists the refresh token), then forgets both tokens.
  Future<void> logout() async {
    final refresh = _refresh;
    if (refresh != null) {
      try {
        await post('/auth/logout/', {'refresh': refresh});
      } catch (_) {/* signing out locally is enough */}
    }
    await clear();
  }

  Future<bool> _refreshAccess() async {
    if (_refresh == null) return false;
    if (_refreshing != null) return _refreshing!.future;
    final c = Completer<bool>();
    _refreshing = c;
    try {
      final r = await http
          .post(Uri.parse('$base/auth/refresh/'), headers: const {'Content-Type': 'application/json'}, body: jsonEncode({'refresh': _refresh}))
          .timeout(_timeout);
      if (r.statusCode == 200) {
        final d = jsonDecode(r.body) as Map<String, dynamic>;
        _access = d['access'] as String?;
        if (d['refresh'] is String) _refresh = d['refresh'] as String;
        await _save();
        c.complete(_access != null);
      } else {
        await clear();
        c.complete(false);
      }
    } catch (_) {
      c.complete(false);
    } finally {
      _refreshing = null;
    }
    return c.future;
  }

  // ---------------- Requests ----------------

  Future<dynamic> get(String path, [Map<String, dynamic>? query]) async => _decode(await _send('GET', path, query: query));
  Future<dynamic> post(String path, [Object? body]) async => _decode(await _send('POST', path, body: body ?? const {}));
  Future<dynamic> patch(String path, Object body) async => _decode(await _send('PATCH', path, body: body));
  Future<dynamic> delete(String path) async => _decode(await _send('DELETE', path));

  /// Every page of a DRF list (`{count, next, results}`), or a plain list.
  Future<List<Map<String, dynamic>>> all(String path, [Map<String, dynamic>? query]) async {
    final out = <Map<String, dynamic>>[];
    var page = 1;
    while (true) {
      final d = await get(path, {...?query, 'page': page});
      if (d is List) return [...out, ...d.whereType<Map>().map((m) => m.cast<String, dynamic>())];
      final m = (d as Map).cast<String, dynamic>();
      out.addAll(((m['results'] as List?) ?? const []).whereType<Map>().map((x) => x.cast<String, dynamic>()));
      if (m['next'] == null || page > 40) return out;
      page += 1;
    }
  }

  /// Multipart POST/PATCH: text [fields] + [files] (field name → local file path).
  Future<dynamic> multipart(String method, String path, {Map<String, String> fields = const {}, Map<String, String> files = const {}}) async {
    Future<http.StreamedResponse> send() async {
      final req = http.MultipartRequest(method, _uri(path))..headers.addAll(authHeader);
      req.fields.addAll(fields);
      for (final e in files.entries) {
        req.files.add(await http.MultipartFile.fromPath(e.key, e.value));
      }
      return req.send().timeout(const Duration(seconds: 60));
    }

    try {
      var s = await send();
      if (s.statusCode == 401 && await _refreshAccess()) s = await send();
      return _decode(await http.Response.fromStream(s));
    } on SocketException {
      throw AppError('No internet connection. Check your data or Wi-Fi and try again.');
    } on TimeoutException {
      throw AppError('The server took too long to answer. Try again.');
    }
  }

  Uri _uri(String path, [Map<String, dynamic>? query]) {
    final q = <String, String>{};
    query?.forEach((k, v) {
      if (v != null && '$v'.isNotEmpty) q[k] = '$v';
    });
    final u = Uri.parse('$base$path');
    return q.isEmpty ? u : u.replace(queryParameters: q);
  }

  Future<http.Response> _send(String method, String path, {Map<String, dynamic>? query, Object? body, bool auth = true}) async {
    Future<http.Response> once() {
      final headers = {'Content-Type': 'application/json', 'Accept': 'application/json', if (auth) ...authHeader};
      final uri = _uri(path, query);
      final b = body == null ? null : jsonEncode(body);
      final f = switch (method) {
        'GET' => http.get(uri, headers: headers),
        'POST' => http.post(uri, headers: headers, body: b),
        'PATCH' => http.patch(uri, headers: headers, body: b),
        'DELETE' => http.delete(uri, headers: headers),
        _ => throw ArgumentError(method),
      };
      return f.timeout(_timeout);
    }

    try {
      var r = await once();
      if (auth && r.statusCode == 401 && await _refreshAccess()) r = await once();
      return r;
    } on SocketException {
      throw AppError('No internet connection. Check your data or Wi-Fi and try again.');
    } on TimeoutException {
      throw AppError('The server took too long to answer. Try again.');
    }
  }

  /// JSON body for 2xx; otherwise an [AppError] with the server's own words.
  dynamic _decode(http.Response r, {bool signedIn = true}) {
    dynamic data;
    try {
      data = r.body.isEmpty ? null : jsonDecode(utf8.decode(r.bodyBytes));
    } catch (_) {
      data = null;
    }
    if (r.statusCode >= 200 && r.statusCode < 300) return data;
    if (r.statusCode == 401 && signedIn) throw SessionExpired();
    throw AppError(_message(data, r.statusCode));
  }

  static String _message(dynamic data, int status) {
    if (data is Map) {
      for (final k in ['detail', 'error', 'message', 'non_field_errors']) {
        final v = data[k];
        if (v is String && v.isNotEmpty) return v;
        if (v is List && v.isNotEmpty) return '${v.first}';
      }
      // Field errors: {"imei": ["This field is required."]}
      for (final e in data.entries) {
        final v = e.value;
        final text = v is List && v.isNotEmpty ? '${v.first}' : v is String ? v : null;
        if (text != null) return '${_label(e.key.toString())}: $text';
      }
    }
    if (status == 403) return 'You don’t have permission to do that.';
    if (status == 404) return 'Not found on the server. Ask your admin to update the server.';
    if (status >= 500) return 'The server had a problem ($status). Try again in a minute.';
    return 'Something went wrong ($status). Try again.';
  }

  static String _label(String key) {
    final s = key.replaceAll('_', ' ');
    return s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
  }
}

/// The refresh token expired or was revoked: the user has to sign in again.
class SessionExpired extends AppError {
  SessionExpired() : super('Your session has ended. Sign in again.');
}

ApiClient get api => ApiClient.instance;
