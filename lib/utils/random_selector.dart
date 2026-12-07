import 'dart:math';

/// Unbiased random selection used by the Random Student Selection feature.
///
/// Every call is a completely fresh, independent draw:
///  * no item appears twice in one result (Rule 1), and
///  * nothing from earlier draws is remembered or excluded (Rule 2).
class RandomSelector {
  RandomSelector._();

  static final Random _random = Random();

  /// Picks [count] distinct items from [source] using a partial Fisher-Yates
  /// shuffle. Each of the n!/(n-k)! ordered outcomes is equally likely, so
  /// every item has the same chance of being chosen no matter where it sits
  /// in [source]. [source] is never modified.
  ///
  /// Pass a seeded [random] in tests to get repeatable results.
  static List<T> pick<T>(List<T> source, int count, {Random? random}) {
    if (count < 1) {
      throw ArgumentError.value(count, 'count', 'Must be at least 1.');
    }
    if (count > source.length) {
      throw ArgumentError.value(
        count,
        'count',
        'Cannot pick more than the ${source.length} available items.',
      );
    }

    final rng = random ?? _random;
    final pool = List<T>.of(source);

    // Fix one position at a time: choose uniformly among the items that have
    // not been placed yet and swap the choice into position i.
    for (var i = 0; i < count; i++) {
      final j = i + rng.nextInt(pool.length - i);
      final chosen = pool[j];
      pool[j] = pool[i];
      pool[i] = chosen;
    }
    return pool.sublist(0, count);
  }
}
