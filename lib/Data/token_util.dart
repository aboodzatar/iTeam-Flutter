import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';

class TokenUtil {
  /// Decodes a JWT token into its JSON claims
  static Map<String, dynamic>? decodeJwtToken(String token) {
    try {
      final parts = token.split(".");
      if (parts.length != 3) {
        debugPrint("Invalid token format");
        return null;
      }

      final payload = parts[1];
      final normalizedPayload = base64Url.decode(
        payload + '=' * ((4 - payload.length % 4) % 4),
      );
      final jsonPayload = utf8.decode(normalizedPayload);
      final claims = jsonDecode(jsonPayload) as Map<String, dynamic>;
      return claims;
    } catch (e) {
      debugPrint("Error decoding token: $e");
      return null;
    }
  }

  /// Gets a specific claim from the token
  static String? getClaim(String token, String claimKey) {
    final claims = decodeJwtToken(token);
    return claims?[claimKey]?.toString();
  }

  /// Gets the expiration date of the token
  static DateTime? getTokenExpiry(String token) {
    final claims = decodeJwtToken(token);
    final exp = claims?['exp'] as int?;
    if (exp == null) return null;
    return DateTime.fromMillisecondsSinceEpoch(exp * 1000);
  }

  /// Checks if the token is expired
  static bool isTokenExpired(String token) {
    final expiry = getTokenExpiry(token);
    if (expiry == null) return true;
    return expiry.isBefore(DateTime.now());
  }

  /// Gets the full name from the token
  static String? getFullName(String token) {
    return getClaim(token, 'FullName');
  }

  /// Gets the username from the token
  static String? getUsername(String token) {
    return getClaim(token, 'Username');
  }

  /// Gets the user's role(s) — may be string or list
  static List<String> getRoles(String token) {
    final claims = decodeJwtToken(token);
    final roleClaim =
        claims?['role'] ??
        claims?['http://schemas.microsoft.com/ws/2008/06/identity/claims/role'];

    if (roleClaim is String) {
      return [roleClaim];
    } else if (roleClaim is List) {
      return roleClaim.map((r) => r.toString()).toList();
    }

    return [];
  }

  static String? getRole(String token) {
    final roles = getRoles(token);
    return roles.isNotEmpty ? roles.first : null;
  }

  /// Gets the user ID from the token
  static String? getUserId(String token) {
    return getClaim(token, 'sub');
  }

  /// Gets the issued-at time
  static DateTime? getIssuedAt(String token) {
    final claims = decodeJwtToken(token);
    final iat = claims?['iat'] as int?;
    if (iat == null) return null;
    return DateTime.fromMillisecondsSinceEpoch(iat * 1000);
  }

  /// Gets the issuer (iss)
  static String? getIssuer(String token) {
    return getClaim(token, 'iss');
  }

  /// Gets the audience (aud)
  static String? getAudience(String token) {
    return getClaim(token, 'aud');
  }

  /// Returns all available claims
  static Map<String, dynamic>? getAllClaims(String token) {
    return decodeJwtToken(token);
  }

  /// Returns whether the token contains a given claim
  static bool hasClaim(String token, String claimKey) {
    final claims = decodeJwtToken(token);
    return claims?.containsKey(claimKey) ?? false;
  }

  /// Example: Show how long until token expires
  static String getTimeLeftToExpire(String token) {
    final expiry = getTokenExpiry(token);
    if (expiry == null || isTokenExpired(token)) {
      return "Token is expired";
    }

    final diff = expiry.difference(DateTime.now());

    if (diff.inMinutes <= 0) {
      return "Expires soon";
    } else if (diff.inHours > 24) {
      return "${diff.inDays} day(s) left";
    } else if (diff.inHours > 0) {
      return "${diff.inHours} hour(s) left";
    } else {
      return "${diff.inMinutes} minute(s) left";
    }
  }
}
