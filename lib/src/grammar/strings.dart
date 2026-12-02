import 'package:json_path/src/grammar/child_selector.dart';
import 'package:json_path/src/grammar/parser_ext.dart';
import 'package:petitparser/petitparser.dart';

final _escapedSlash = string(r'\/').value(r'/');
final _escapedBackSlash = string(r'\\').value(r'\');

final _escapedBackspace = string(r'\b').value('\b');
final _escapedFormFeed = string(r'\f').value('\f');

final _escapedNewLine = string(r'\n').value('\n');
final _escapedReturn = string(r'\r').value('\r');
final _escapedTab = string(r'\t').value('\t');
final _escapedControl = [
  _escapedSlash,
  _escapedBackSlash,
  _escapedBackspace,
  _escapedFormFeed,
  _escapedNewLine,
  _escapedReturn,
  _escapedTab,
].toChoiceParser();

// The highest unicode character
final _unicodeBoundary = String.fromCharCode(0xFFFF);

final _hexDigit = anyOf('0123456789ABCDEFabcdef');

final _unicodeEscape = _hexDigit
    .timesString(4)
    .skip(before: string(r'\u'))
    .map((hex) => int.parse(hex, radix: 16));

bool _isNonSurrogate(int unit) => unit < 0xD800 || unit > 0xDFFF;

final _nonSurrogateEscape = _unicodeEscape
    .where(_isNonSurrogate)
    .map(String.fromCharCode);

final _highSurrogateEscape = _unicodeEscape.where(
  (unit) => unit >= 0xD800 && unit <= 0xDBFF,
);

final _lowSurrogateEscape = _unicodeEscape.where(
  (unit) => unit >= 0xDC00 && unit <= 0xDFFF,
);

final _surrogatePairEscape = (_highSurrogateEscape & _lowSurrogateEscape).map(
  (units) => String.fromCharCodes(units.cast<int>()),
);

final _unicodeSymbol = <Parser<String>>[
  _nonSurrogateEscape,
  _surrogatePairEscape,
].toChoiceParser();

Parser<String> _quotedString(String delimiter) {
  final quote = char(delimiter);
  final unescaped = any(unicode: true).where((character) {
    final unit = character.codeUnitAt(0);
    return unit >= 0x20 &&
        (character.length == 2 || _isNonSurrogate(unit)) &&
        character != delimiter &&
        character != r'\';
  });
  final escapedQuote = quote.skip(before: char(r'\'));

  return [
    unescaped,
    escapedQuote,
    _escapedControl,
    _unicodeSymbol,
  ].toChoiceParser().star().join().skip(before: quote, after: quote);
}

final _nameFirst =
    (char('_') | letter() | range(String.fromCharCode(0x80), _unicodeBoundary))
        .plus()
        .flatten(message: 'a correct member name expected');

final _nameChar = digit() | _nameFirst;

final quotedString = [_quotedString("'"), _quotedString('"')].toChoiceParser();

final memberNameShorthand = (_nameFirst & _nameChar.star())
    .flatten(message: 'a member name shorthand expected')
    .map(childSelector);

/// Only 4 specific chars are considered whitespace
/// https://www.rfc-editor.org/rfc/rfc9535.html#section-2.1.1
/// Not using `whitespace()` as it's too wide (e.g. includes 0xA0).
final blank = anyOf(' \t\n\r');
