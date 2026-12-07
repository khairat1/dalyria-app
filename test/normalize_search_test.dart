import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:dalyria/core/search/normalize_search.dart';

/// Runs the cases shared with the SQL function (one source of truth).
void main() {
  final lines = File('supabase/normalize_search_cases.txt')
      .readAsLinesSync()
      .where((l) => l.trim().isNotEmpty && !l.startsWith('#'));

  for (final line in lines) {
    final parts = line.split('\t');
    if (parts.length < 2) continue;
    final input = parts[0];
    final expected = parts[1].replaceAll('\r', '');
    test('normalizeSearch("$input") == "$expected"', () {
      expect(normalizeSearch(input), expected);
    });
  }
}
