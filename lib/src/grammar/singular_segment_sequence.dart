import 'package:json_path/src/expression/expression.dart';
import 'package:json_path/src/grammar/array_index.dart';
import 'package:json_path/src/grammar/child_selector.dart';
import 'package:json_path/src/grammar/dot_name.dart';
import 'package:json_path/src/grammar/parser_ext.dart';
import 'package:json_path/src/grammar/sequence_selector.dart';
import 'package:json_path/src/grammar/strings.dart';
import 'package:petitparser/petitparser.dart';

final _singularBracketSegment = [
  arrayIndex,
  quotedString.map(childSelector),
].toChoiceParser().skip(before: char('['), after: char(']'));

final _singularSegment = [
  dotName,
  _singularBracketSegment,
].toChoiceParser().trimBlank();

final singularSegmentSequence = _singularSegment
    .star()
    .map(singularSequenceSelector)
    .map(Expression.new);
