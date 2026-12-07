import 'dart:math' as math;

/// Compares strings the way people expect: "2" comes before "10",
/// "Class 9" before "Class 10", and "001" sits next to "1".
int naturalCompare(String a, String b) {
  final pattern = RegExp(r'(\d+)|(\D+)');
  final partsA = pattern.allMatches(a.toLowerCase()).map((m) => m[0]!).toList();
  final partsB = pattern.allMatches(b.toLowerCase()).map((m) => m[0]!).toList();

  bool isNumber(String s) {
    final code = s.codeUnitAt(0);
    return code >= 48 && code <= 57;
  }

  final shared = math.min(partsA.length, partsB.length);
  for (var i = 0; i < shared; i++) {
    final x = partsA[i];
    final y = partsB[i];
    final result = (isNumber(x) && isNumber(y))
        ? BigInt.parse(x).compareTo(BigInt.parse(y))
        : x.compareTo(y);
    if (result != 0) return result;
  }
  final byLength = partsA.length.compareTo(partsB.length);
  if (byLength != 0) return byLength;
  return a.compareTo(b);
}
