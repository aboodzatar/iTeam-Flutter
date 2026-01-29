class TokenResponse {
  final String token;
  final String? refreshToken;
  final DateTime? expiry;

  TokenResponse({required this.token, this.refreshToken, this.expiry});

  factory TokenResponse.fromJson(Map<String, dynamic> json) {
    final tokenMap = json['token'] as Map<String, dynamic>? ?? {};
    final result = tokenMap['result'] as String?;

    return TokenResponse(token: result ?? '');
  }
}
