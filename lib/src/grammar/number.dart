import 'package:json_path/src/grammar/parser_ext.dart';
import 'package:petitparser/petitparser.dart';

const _intMin = -9007199254740991;
const _intMax = 9007199254740991;

final _digit1 = range('1', '9');

final _integer = (char('0') | (char('-').optional() & _digit1 & digit().star()))
    .flatten(message: 'integer expected');

final _numberBase = [string('-0'), _integer].toChoiceParser();
final _fraction = (char('.') & digit().plus()).flatten();
final _exponent =
    (char('e', ignoreCase: true) & anyOf('-+').optional() & digit().plus())
        .flatten();

int _parseExactInteger(String text) {
  final value = int.parse(text);
  if (value < _intMin || value > _intMax) {
    throw FormatException('Integer outside the exact range', text);
  }
  return value;
}

final integer = _integer.tryMap(_parseExactInteger);

final number = seq3(_numberBase, _fraction.optional(), _exponent.optional())
    .tryMap<num>((parts) {
      final (base, fraction, exponent) = parts;
      if (fraction == null && exponent == null) return _parseExactInteger(base);
      return double.parse('$base${fraction ?? ''}${exponent ?? ''}');
    });
