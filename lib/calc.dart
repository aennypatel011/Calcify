import 'dart:math' as math;

/// Calculator engine (koi eval nahi). Phone-calculator jaisa %:
/// 200+10% = 220, 200−10% = 180, 50×10% = 5.
class Calc {
  final String s;
  final bool rad;
  int i = 0;
  Calc(this.s, this.rad);

  static double eval(String src, bool rad) {
    var t = src.replaceAll('−', '-').replaceAll(' ', '');
    final open = '('.allMatches(t).length - ')'.allMatches(t).length;
    if (open > 0) t += ')' * open;
    final c = Calc(t, rad);
    final v = c._expr();
    if (c.i != t.length) throw const FormatException('syntax');
    if (v.isNaN || v.isInfinite) throw const FormatException('math');
    return v.abs() < 1e-12 ? 0 : v;
  }

  bool _eat(String ch) {
    if (i < s.length && s[i] == ch) {
      i++;
      return true;
    }
    return false;
  }

  // a + b%  ->  a + (a*b/100)
  double _addend(double base) {
    final st = i;
    final t = _term();
    return RegExp(r'^[0-9.]+%$').hasMatch(s.substring(st, i)) ? base * t : t;
  }

  double _expr() {
    var v = _term();
    while (true) {
      if (_eat('+')) {
        v += _addend(v);
      } else if (_eat('-')) {
        v -= _addend(v);
      } else {
        return v;
      }
    }
  }

  double _term() {
    var v = _unary();
    while (true) {
      if (_eat('×')) {
        v *= _unary();
      } else if (_eat('÷')) {
        final d = _unary();
        if (d == 0) throw const FormatException('div0');
        v /= d;
      } else {
        return v;
      }
    }
  }

  double _unary() {
    if (_eat('-')) return -_unary();
    if (_eat('+')) return _unary();
    return _pow();
  }

  double _pow() {
    final b = _post();
    if (_eat('^')) return math.pow(b, _unary()).toDouble();
    return b;
  }

  double _post() {
    var v = _prim();
    while (true) {
      if (_eat('%')) {
        v /= 100;
      } else if (_eat('!')) {
        if (v < 0 || v != v.floorToDouble() || v > 170) {
          throw const FormatException('fact');
        }
        var r = 1.0;
        for (var k = 2; k <= v; k++) {
          r *= k;
        }
        v = r;
      } else {
        return v;
      }
    }
  }

  double _prim() {
    if (_eat('(')) {
      final v = _expr();
      if (!_eat(')')) throw const FormatException('paren');
      return v;
    }
    if (_eat('π')) return math.pi;
    if (_eat('e')) return math.e;
    for (final f in const ['sin', 'cos', 'tan', 'ln', 'log', '√']) {
      if (s.startsWith(f, i)) {
        i += f.length;
        if (!_eat('(')) throw const FormatException('syntax');
        final a = _expr();
        if (!_eat(')')) throw const FormatException('paren');
        final x = rad ? a : a * math.pi / 180;
        switch (f) {
          case 'sin':
            return math.sin(x);
          case 'cos':
            return math.cos(x);
          case 'tan':
            return math.tan(x);
          case 'ln':
            if (a <= 0) throw const FormatException('math');
            return math.log(a);
          case 'log':
            if (a <= 0) throw const FormatException('math');
            return math.log(a) / math.ln10;
          default:
            if (a < 0) throw const FormatException('math');
            return math.sqrt(a);
        }
      }
    }
    final st = i;
    while (i < s.length && '0123456789.'.contains(s[i])) {
      i++;
    }
    if (st == i) throw const FormatException('syntax');
    return double.parse(s.substring(st, i));
  }
}

String fmt(double v) {
  if (v.abs() < 1e-12) v = 0;
  if (v == v.roundToDouble() && v.abs() < 1e15) return v.toInt().toString();
  return double.parse(v.toStringAsPrecision(12)).toString();
}

/// ₹ me Indian grouping: 12,34,567.89
String inr(double v) {
  final neg = v < 0;
  final parts = v.abs().toStringAsFixed(2).split('.');
  var whole = parts[0];
  if (whole.length > 3) {
    final last3 = whole.substring(whole.length - 3);
    final rest = whole
        .substring(0, whole.length - 3)
        .replaceAllMapped(RegExp(r'(\d)(?=(\d\d)+$)'), (m) => '${m[1]},');
    whole = '$rest,$last3';
  }
  return '${neg ? '-' : ''}₹$whole.${parts[1]}';
}
