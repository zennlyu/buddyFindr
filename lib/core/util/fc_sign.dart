// ============================================================================
// fc_sign.dart — FC-Sign request signature (HMAC-MD5)
// ============================================================================
// Computes the FC-Sign header value expected by the Go backend:
//   HMAC-MD5(key = AppSecrets.signSecret, message = json.encode(params))
//
// The signing secret comes from AppSecrets (injected via --dart-define at build
// time), NOT from source code. See core/config/app_secrets.dart.
// ============================================================================

import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:followcat/core/config/app_secrets.dart';

/// Returns the FC-Sign header value for the given request parameters.
String fcSign(Map params) {
  final text = utf8.encode(json.encode(params));
  final key = utf8.encode(AppSecrets.signSecret);
  return Hmac(md5, key).convert(text).toString();
}
