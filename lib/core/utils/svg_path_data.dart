import 'dart:ui';

/// Turns the `d` attribute of an SVG `<path>` into a Flutter [Path].
///
/// It reads only the commands the app's brand logos use: `M m L l H h V v C c
/// S s Z z`, with implicit repeats (extra number groups after a command) and
/// numbers written without separators (`.5.5`, `1-2`). An arc or a quadratic
/// command throws a [FormatException], so a logo that needs one fails loudly
/// instead of drawing wrong. There is no SVG package in the app (CLAUDE.md
/// §3), and the logos are vectors that must stay sharp at every density.
Path parseSvgPathData(String data) {
  final tokens = _tokenize(data);
  final path = Path();
  var index = 0;
  var x = 0.0;
  var y = 0.0;
  var startX = 0.0;
  var startY = 0.0;
  // The last cubic's second control point, for `S`'s reflection.
  Offset? lastControl;
  String? command;

  double number() {
    if (index >= tokens.length || tokens[index].isCommand) {
      throw FormatException('Missing number in path data', data, index);
    }
    return tokens[index++].number;
  }

  while (index < tokens.length) {
    if (tokens[index].isCommand) {
      command = tokens[index++].command;
    } else if (command == null) {
      throw FormatException('Path data starts with a number', data);
    } else if (command == 'M') {
      // Extra pairs after a moveto are lines.
      command = 'L';
    } else if (command == 'm') {
      command = 'l';
    } else if (command == 'Z' || command == 'z') {
      throw FormatException('Number after a close command', data, index);
    }
    final relative = command == command.toLowerCase();
    final dx = relative ? x : 0.0;
    final dy = relative ? y : 0.0;
    final control = lastControl;
    lastControl = null;

    switch (command.toUpperCase()) {
      case 'M':
        x = dx + number();
        y = dy + number();
        startX = x;
        startY = y;
        path.moveTo(x, y);
      case 'L':
        x = dx + number();
        y = dy + number();
        path.lineTo(x, y);
      case 'H':
        x = dx + number();
        path.lineTo(x, y);
      case 'V':
        y = dy + number();
        path.lineTo(x, y);
      case 'C':
        final x1 = dx + number();
        final y1 = dy + number();
        final x2 = dx + number();
        final y2 = dy + number();
        x = dx + number();
        y = dy + number();
        path.cubicTo(x1, y1, x2, y2, x, y);
        lastControl = Offset(x2, y2);
      case 'S':
        // The first control point mirrors the last one about the current
        // point, or is the current point when the last command wasn't a
        // cubic.
        final first = control == null
            ? Offset(x, y)
            : Offset(2 * x - control.dx, 2 * y - control.dy);
        final x2 = dx + number();
        final y2 = dy + number();
        x = dx + number();
        y = dy + number();
        path.cubicTo(first.dx, first.dy, x2, y2, x, y);
        lastControl = Offset(x2, y2);
      case 'Z':
        path.close();
        x = startX;
        y = startY;
      default:
        throw FormatException('Unsupported path command "$command"', data);
    }
  }
  return path;
}

// A command letter or a number.
final RegExp _token = RegExp(
  r'([MmLlHhVvCcSsZzAaQqTt])|([-+]?(?:\d+\.?\d*|\.\d+)(?:[eE][-+]?\d+)?)',
);

class _Token {
  _Token.command(String this._command) : _number = null;
  _Token.number(double this._number) : _command = null;

  final String? _command;
  final double? _number;

  bool get isCommand => _command != null;

  // Callers check [isCommand] first.
  String get command => _command!;
  double get number => _number!;
}

List<_Token> _tokenize(String data) => [
  for (final match in _token.allMatches(data))
    if (match[1] != null)
      _Token.command(match[1]!) // Group 1 matched.
    else
      _Token.number(double.parse(match[2]!)), // Group 2 matched.
];
