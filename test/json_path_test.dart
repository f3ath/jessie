import 'package:json_path/json_path.dart';
import 'package:test/test.dart';

void main() {
  group('JSONPath', () {
    test('toString()', () {
      const expr = r'$.foo.bar';
      expect('${JsonPath(expr)}', equals(expr));
    });
  });
  test('filter literals accept a raw supplementary character', () {
    final path = JsonPath(r"$[?@ == '😀']");
    expect(path.readValues(['😀']), ['😀']);
  });

  group('Invalid expressions', () {
    test('filter literals reject raw unpaired surrogates', () {
      for (final unit in [0xD800, 0xDC00]) {
        final surrogate = String.fromCharCode(unit);
        expect(() => JsonPath("\$[?@ == '$surrogate']"), throwsFormatException);
        expect(() => JsonPath('\$[?@ == "$surrogate"]'), throwsFormatException);
      }
    });

    for (final expr in [
      r"$(key,more)",
      r"$.",
      r"$.[key]",
      r"$['foo'bar']",
      r"$['two'.'some']",
      r"$[two.some]",
      r'$$',
      r'$....',
      r'$...foo',
      r'$["""]',
      r'$["\"]',
      r'$["\z"]',
      r'$["]',
      r'$["foo"bar"]',
      r'$[1 1]',
      r'$[1+2]',
      r'$[1874509822062987436598726432519879857164397163046130756769274369]',
      r'$[:::]',
      r'$[]',
      r'',
      r'.foo',
    ]) {
      test(expr, () {
        try {
          JsonPath(expr);
          fail('Expected FormatException');
        } on FormatException catch (e) {
          expect(e.message, isNotEmpty);
        }
      });
    }
  });
}
