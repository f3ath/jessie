import 'package:json_path/src/expression/expression.dart';
import 'package:json_path/src/grammar/parser_ext.dart';
import 'package:petitparser/parser.dart';

Parser<Expression<bool>> negation(Parser<Expression<bool>> p) =>
    p.skip(before: char('!').trimBlank()).map((expr) => expr.map((v) => !v));
