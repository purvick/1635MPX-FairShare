import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class Quote {
  final String text, author;
  final bool offline;
  const Quote(this.text, this.author, {this.offline = false});
}

// Top-level so compute() can run it in a background isolate.
Quote parseQuote(String body) {
  final first = (jsonDecode(body) as List).first as Map<String, dynamic>;
  return Quote(first['q'] as String, first['a'] as String);
}

class QuoteService {
  static const fallback =
      Quote('Small steps every day add up.', 'Fair Share', offline: true);

  Future<Quote> fetch() async {
    try {
      final res = await http
          .get(Uri.parse('https://zenquotes.io/api/random'))
          .timeout(const Duration(seconds: 5));
      if (res.statusCode != 200) return fallback;
      return await compute(parseQuote, res.body);
    } catch (_) {
      return fallback;
    }
  }
}