import 'dart:math' as math;

class AppSearch {
  const AppSearch._();

  static String normalize(String value) {
    return value
        .toLowerCase()
        .replaceAll('ي', 'ی')
        .replaceAll('ى', 'ی')
        .replaceAll('ك', 'ک')
        .replaceAll('\u200c', '')
        .replaceAll(RegExp(r'[\u064B-\u065F\u0670]'), '')
        .replaceAll(RegExp(r'[^a-z0-9\u0600-\u06FF]'), '');
  }

  static List<String> words(String value) {
    return value
        .replaceAll('\u200c', ' ')
        .split(RegExp(r'\s+'))
        .map(normalize)
        .where((word) => word.isNotEmpty)
        .toList();
  }

  static bool matches(String text, String query) {
    final normalizedQuery = normalize(query);
    if (normalizedQuery.isEmpty) return true;

    final normalizedText = normalize(text);
    if (normalizedText.contains(normalizedQuery)) return true;

    final queryWords = words(query);
    final textWords = words(text);
    if (queryWords.isEmpty || textWords.isEmpty) return false;

    return queryWords.every(
      (queryWord) => textWords.any((textWord) {
        if (textWord.contains(queryWord) || queryWord.contains(textWord)) {
          return true;
        }
        final allowedDistance = queryWord.length <= 3
            ? 1
            : (queryWord.length <= 6 ? 2 : 3);
        return _editDistance(queryWord, textWord) <= allowedDistance;
      }),
    );
  }

  /// نتایج کاملاً برابر با متن جست‌وجو را قبل از نتایج مشابه قرار می‌دهد.
  /// ترتیب قبلی موارد هم‌گروه حفظ می‌شود.
  static List<T> exactMatchesFirst<T>(
    Iterable<T> items,
    String query,
    String Function(T item) text,
  ) {
    final normalizedQuery = normalize(query);
    final values = items.toList();
    if (normalizedQuery.isEmpty) return values;

    final exact = <T>[];
    final similar = <T>[];
    for (final item in values) {
      if (normalize(text(item)) == normalizedQuery) {
        exact.add(item);
      } else {
        similar.add(item);
      }
    }
    return [...exact, ...similar];
  }

  static int _editDistance(String first, String second) {
    if (first.isEmpty) return second.length;
    if (second.isEmpty) return first.length;
    var previous = List<int>.generate(second.length + 1, (index) => index);
    for (var i = 0; i < first.length; i++) {
      final current = List<int>.filled(second.length + 1, 0);
      current[0] = i + 1;
      for (var j = 0; j < second.length; j++) {
        final substitution = first[i] == second[j] ? 0 : 1;
        current[j + 1] = math.min(
          math.min(current[j] + 1, previous[j + 1] + 1),
          previous[j] + substitution,
        );
      }
      previous = current;
    }
    return previous.last;
  }
}
