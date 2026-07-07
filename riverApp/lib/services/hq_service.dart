import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/constants.dart';
import '../data/models/hq_comment.dart';

/// HQ comments inbox: list + unread count, and mark-read on open.
class HqService {
  HqService({http.Client? client, String? baseUrl})
      : _client = client ?? http.Client(),
        _baseUrl = baseUrl ?? apiBaseUrl;

  final http.Client _client;
  final String _baseUrl;

  /// Comments on the current user's reports, newest first, with the
  /// server's unread count. Throws on network/server failure.
  Future<(List<HqComment>, int)> fetch() async {
    final uri = Uri.parse('$_baseUrl/api/hq-comments')
        .replace(queryParameters: {'user_id': currentUserId});
    final response =
        await _client.get(uri).timeout(const Duration(seconds: 30));
    if (response.statusCode != 200) {
      throw http.ClientException('HTTP ${response.statusCode}');
    }
    final body = jsonDecode(response.body) as Map<String, Object?>;
    final comments = [
      for (final c in body['comments'] as List? ?? const [])
        HqComment.fromJson(c as Map<String, Object?>)
    ];
    return (comments, (body['unread'] as num?)?.toInt() ?? 0);
  }

  /// Unread count for the home badge; null when the server is unreachable
  /// (badge hides rather than lying with a stale number).
  Future<int?> unreadCount() async {
    try {
      final (_, unread) = await fetch();
      return unread;
    } on Exception {
      return null;
    }
  }

  Future<void> markAllRead() async {
    await _client.post(
      Uri.parse('$_baseUrl/api/hq-comments/mark-read'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'user_id': currentUserId}),
    ).timeout(const Duration(seconds: 30));
  }
}
