import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The messages of an ARB file: every key that is not `@@locale` or `@key`
/// metadata.
Map<String, String> _messages(String path) {
  final json =
      jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;
  return {
    for (final MapEntry(:key, :value) in json.entries)
      if (!key.startsWith('@')) key: value as String,
  };
}

/// The `{name}` placeholders a message uses, ICU plural/select arguments
/// included.
Set<String> _placeholders(String message) => {
  for (final match in RegExp(r'\{\s*(\w+)\s*[,}]').allMatches(message))
    match.group(1)!,
};

void main() {
  final en = _messages('lib/l10n/app_en.arb');
  final tr = _messages('lib/l10n/app_tr.arb');

  test('the ARB files are found and not empty', () {
    expect(en, isNotEmpty);
    expect(tr, isNotEmpty);
  });

  test('English and Turkish have exactly the same keys', () {
    expect(
      en.keys.toSet().difference(tr.keys.toSet()),
      isEmpty,
      reason: 'keys missing in app_tr.arb',
    );
    expect(
      tr.keys.toSet().difference(en.keys.toSet()),
      isEmpty,
      reason: 'keys missing in app_en.arb',
    );
  });

  for (final MapEntry(:key, :value) in {'en': en, 'tr': tr}.entries) {
    test('no $key message is empty', () {
      final empty = [
        for (final MapEntry(key: name, value: text) in value.entries)
          if (text.trim().isEmpty) name,
      ];

      expect(empty, isEmpty);
    });
  }

  test('both languages use the same placeholders in every message', () {
    final different = [
      for (final key in en.keys.toSet().intersection(tr.keys.toSet()))
        if (!_placeholders(en[key]!).containsAll(_placeholders(tr[key]!)) ||
            !_placeholders(tr[key]!).containsAll(_placeholders(en[key]!)))
          '$key: ${_placeholders(en[key]!)} vs ${_placeholders(tr[key]!)}',
    ];

    expect(different, isEmpty);
  });
}
