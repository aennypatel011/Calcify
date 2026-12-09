import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'calc.dart';
import 'themes.dart';
import 'tools.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(NovaApp(prefs: prefs));
}

class NovaApp extends StatefulWidget {
  final SharedPreferences prefs;
  const NovaApp({super.key, required this.prefs});
  @override
  State<NovaApp> createState() => _NovaAppState();
}

class _NovaAppState extends State<NovaApp> {
  late int _t;

  @override
  void initState() {
    super.initState();
    final v = widget.prefs.getInt('theme') ?? 6;
    _t = (v >= 0 && v < pals.length) ? v : 6;
  }

  void _setTheme(int i) {
    setState(() => _t = i);
    widget.prefs.setInt('theme', i);
  }

  @override
  Widget build(BuildContext context) {
    final p = pals[_t];
    return MaterialApp(
      title: 'NovaCalc',
      debugShowCheckedModeBanner: false,
      theme: themeOf(p),
      themeAnimationDuration: const Duration(milliseconds: 350),
      home: CalcPage(
          pal: p, themeIndex: _t, onTheme: _setTheme, prefs: widget.prefs),
    );
  }
}

class CalcPage extends StatefulWidget {
  final Pal pal;
  final int themeIndex;
  final ValueChanged<int> onTheme;
  final SharedPreferences prefs;
  const CalcPage(
      {super.key,
      required this.pal,
      required this.themeIndex,
      required this.onTheme,
      required this.prefs});
  @override
  State<CalcPage> createState() => _CalcPageState();
}

class _CalcPageState extends State<CalcPage> {
  static const _ops = ['+', '−', '×', '÷', '^'];
  static const _fns = ['sin', 'cos', 'tan', 'ln', 'log', '√'];
  static const _sciRows = [
    ['sin', 'cos', 'tan', '√'],
    ['ln', 'log', '^', '!'],
    ['π', 'e', '(', ')'],
  ];
  static const _stdRows = [
    ['AC', '⌫', '%', '÷'],
    ['7', '8', '9', '×'],
    ['4', '5', '6', '−'],
    ['1', '2', '3', '+'],
    ['±', '0', '.', '='],
  ];

  String _expr = '', _result = '0';
  bool _rad = false, _sci = false, _done = false, _err = false;
  double _mem = 0;
  late final List<String> _hist =
      List<String>.of(widget.prefs.getStringList('hist') ?? <String>[]);

  Pal get p => widget.pal;

  // ---------- logic ----------

  void _press(String k) {
    HapticFeedback.selectionClick();
    setState(() {
      if (_err) {
        _err = false;
        _result = '0';
      }
      switch (k) {
        case 'AC':
          _expr = '';
          _done = false;
          break;
        case '⌫':
          if (_expr.isNotEmpty) {
            final m = RegExp(r'(sin\(|cos\(|tan\(|ln\(|log\(|√\()$')
                .firstMatch(_expr);
            _expr = _expr.substring(0, m != null ? m.start : _expr.length - 1);
          }
          _done = false;
          break;
        case '=':
          _equals();
          return;
        case '±':
          if (_expr.isEmpty) {
            _expr = '−';
          } else if (_expr.startsWith('−(') && _expr.endsWith(')')) {
            _expr = _expr.substring(2, _expr.length - 1);
          } else {
            _expr = '−($_expr)';
          }
          break;
        case 'MC':
          _mem = 0;
          return;
        case 'MR':
          _insert(fmt(_mem));
          break;
        case 'M+':
        case 'M−':
          try {
            final v = Calc.eval(_expr, _rad);
            _mem += k == 'M+' ? v : -v;
          } catch (_) {}
          return;
        default:
          _insert(k);
      }
      _live();
    });
  }

  void _insert(String k) {
    final isOp = _ops.contains(k);
    final isPost = k == '!' || k == '%';
    if (_done) {
      if (!isOp && !isPost) _expr = '';
      _done = false;
    }
    if (_fns.contains(k)) k = '$k(';
    if (isOp) {
      if (_expr.isEmpty) {
        if (k == '−') _expr = '−';
        return;
      }
      final last = _expr[_expr.length - 1];
      if (_ops.contains(last)) {
        _expr = _expr.substring(0, _expr.length - 1);
      } else if (last == '(' && k != '−') {
        return;
      }
    }
    if (isPost &&
        (_expr.isEmpty ||
            _ops.contains(_expr[_expr.length - 1]) ||
            _expr.endsWith('('))) {
      return;
    }
    if (k == '.') {
      final cur = RegExp(r'[0-9.]*$').firstMatch(_expr)!.group(0)!;
      if (cur.contains('.')) return;
      if (cur.isEmpty) k = '0.';
    }
    _expr += k;
  }

  void _live() {
    if (_expr.isEmpty) {
      _result = '0';
      return;
    }
    try {
      _result = fmt(Calc.eval(_expr, _rad));
    } catch (_) {
      // Adhoora expression: pichla result dikhta rehta hai.
    }
  }

  void _equals() {
    if (_expr.isEmpty) return;
    try {
      final r = fmt(Calc.eval(_expr, _rad));
      _hist.insert(0, '$_expr\t$r');
      if (_hist.length > 50) _hist.removeLast();
      widget.prefs.setStringList('hist', _hist);
      _expr = r;
      _result = r;
      _done = true;
    } catch (_) {
      _result = 'Error';
      _err = true;
    }
  }

  // ---------- UI ----------

  Widget _chip(String text, bool on, VoidCallback f) {
    return GestureDetector(
      onTap: f,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: on ? p.accent.withValues(alpha: 0.2) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border:
              Border.all(color: on ? p.accent : p.muted.withValues(alpha: 0.4)),
        ),
        child: Text(text,
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                letterSpacing: 1,
                color: on ? p.accent : p.muted)),
      ),
    );
  }

  Widget _btn(String k) {
    final kind = k == '='
        ? 'eq'
        : const ['÷', '×', '−', '+'].contains(k)
            ? 'op'
            : const ['AC', '⌫', '%'].contains(k)
                ? 'util'
                : RegExp(r'^[0-9.±]$').hasMatch(k)
                    ? 'num'
                    : 'fn';
    final (deco, fg) = keyStyle(p, kind);
    final size = kind == 'fn' ? 18.0 : (kind == 'op' ? 30.0 : 28.0);
    return Expanded(
      child: Padding(
        padding: EdgeInsets.all(keyGap(p)),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          decoration: deco,
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: BorderRadius.circular(22),
              onTap: () => _press(k),
              child: Center(
                child: k == '⌫'
                    ? Icon(Icons.backspace_outlined, color: fg, size: 24)
                    : Text(k,
                        style: TextStyle(
                            fontSize: size,
                            fontWeight: FontWeight.w600,
                            color: fg)),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _memKey(String k) => Expanded(
        child: TextButton(
          onPressed: () => _press(k),
          child: Text(k,
              style: TextStyle(
                  color: p.muted, fontWeight: FontWeight.w800, fontSize: 14)),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final rows = [if (_sci) ..._sciRows, ..._stdRows];
    final bar = p.dark ? Brightness.light : Brightness.dark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: bar,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: bar,
      ),
      child: Scaffold(
        body: ThemedBg(
          p: p,
          child: SafeArea(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                  p.style == St.neu ? 20 : 14, 8, p.style == St.neu ? 20 : 14, 10),
              child: Column(children: [
                Row(children: [
                  Container(
                    width: 38,
                    height: 38,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [p.accent, p.op]),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Text('N',
                        style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: p.on(p.accent))),
                  ),
                  const SizedBox(width: 10),
                  Text('NovaCalc',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1,
                          color: p.text)),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Smart tools',
                    icon: Icon(Icons.apps_rounded, color: p.text),
                    onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => ToolsPage(pal: p))),
                  ),
                  IconButton(
                    tooltip: 'History',
                    icon: Icon(Icons.history, color: p.text),
                    onPressed: _showHistory,
                  ),
                  IconButton(
                    tooltip: 'Themes',
                    icon: Icon(Icons.palette_outlined, color: p.text),
                    onPressed: _showThemes,
                  ),
                ]),
                SizedBox(height: p.style == St.neu ? 16 : 8),
                Expanded(
                  flex: 3,
                  child: SizedBox(
                    width: double.infinity,
                    child: Panel(
                      p: p,
                      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(children: [
                            _chip('SCI', _sci,
                                () => setState(() => _sci = !_sci)),
                            const SizedBox(width: 8),
                            _chip(_rad ? 'RAD' : 'DEG', true, () {
                              setState(() {
                                _rad = !_rad;
                                _live();
                              });
                            }),
                            const Spacer(),
                            if (_mem != 0)
                              Text('M',
                                  style: TextStyle(
                                      color: p.accent,
                                      fontWeight: FontWeight.w900)),
                          ]),
                          const Spacer(),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            reverse: true,
                            child: Text(_expr.isEmpty ? '0' : _expr,
                                style: TextStyle(
                                    fontSize: _sci ? 20 : 24, color: p.muted)),
                          ),
                          const SizedBox(height: 4),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
                            child: Text(_result,
                                style: TextStyle(
                                    fontSize: _sci ? 46 : 58,
                                    fontWeight: FontWeight.w700,
                                    color: _err ? Colors.redAccent : p.text)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  height: p.style == St.neu ? 46 : 38,
                  child: Row(children: [
                    _memKey('MC'),
                    _memKey('MR'),
                    _memKey('M+'),
                    _memKey('M−'),
                  ]),
                ),
                Expanded(
                  flex: _sci ? 10 : 6,
                  child: Column(children: [
                    for (var i = 0; i < rows.length; i++)
                      Expanded(
                        flex: (_sci && i < 3) ? 2 : 3,
                        child: Row(children: [for (final k in rows[i]) _btn(k)]),
                      ),
                  ]),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }

  // ---------- Sheets ----------

  Widget _sheet(String title, Widget child, {Widget? trailing}) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 20),
      decoration: BoxDecoration(
        color: p.sheet,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(top: BorderSide(color: p.text.withValues(alpha: 0.1))),
      ),
      child: SafeArea(
        top: false,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                  color: p.muted.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(
              child: Text(title,
                  style: TextStyle(
                      fontSize: 20, fontWeight: FontWeight.w800, color: p.text)),
            ),
            if (trailing != null) trailing,
          ]),
          const SizedBox(height: 12),
          child,
        ]),
      ),
    );
  }

  void _showThemes() {
    St? filter;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(builder: (ctx, setS) {
        final idx = [
          for (var i = 0; i < pals.length; i++)
            if (filter == null || pals[i].style == filter) i
        ];
        Widget fchip(String label, St? v) => Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(label),
                selected: filter == v,
                showCheckmark: false,
                labelStyle: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: filter == v ? p.on(p.accent) : p.text),
                onSelected: (_) => setS(() => filter = v),
              ),
            );
        return _sheet(
          'Themes (${pals.length})',
          Column(mainAxisSize: MainAxisSize.min, children: [
            SizedBox(
              height: 42,
              child: ListView(scrollDirection: Axis.horizontal, children: [
                fchipAll(fchip),
                for (final s in St.values) fchip(styleNames[s]!, s),
              ]),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: MediaQuery.of(ctx).size.height * 0.5,
              child: GridView.count(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.35,
                padding: const EdgeInsets.all(4),
                children: [for (final i in idx) _themeTile(i, ctx)],
              ),
            ),
          ]),
        );
      }),
    );
  }

  Widget fchipAll(Widget Function(String, St?) f) => f('All', null);

  Widget _themeTile(int i, BuildContext ctx) {
    final t = pals[i];
    final sel = i == widget.themeIndex;
    Widget mini(String kind, String label) {
      final (d, fg) = keyStyle(t, kind, k: 0.35);
      return Container(
        width: 34,
        height: 26,
        alignment: Alignment.center,
        decoration: d,
        child: Text(label,
            style: TextStyle(
                color: fg, fontSize: 12, fontWeight: FontWeight.w800)),
      );
    }

    return GestureDetector(
      onTap: () {
        widget.onTheme(i);
        Navigator.pop(ctx);
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: pageBg(t).copyWith(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: sel ? t.accent : t.text.withValues(alpha: 0.15),
              width: sel ? 2.5 : 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              mini('num', '7'),
              const SizedBox(width: 6),
              mini('op', '+'),
              const SizedBox(width: 6),
              mini('eq', '='),
            ]),
            const Spacer(),
            Row(children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontWeight: FontWeight.w800, color: t.text)),
                    Text('${styleNames[t.style]} · ${t.dark ? 'Dark' : 'Light'}',
                        style: TextStyle(fontSize: 11, color: t.muted)),
                  ],
                ),
              ),
              if (sel) Icon(Icons.check_circle, size: 20, color: t.accent),
            ]),
          ],
        ),
      ),
    );
  }

  void _showHistory() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _sheet(
        'History',
        ConstrainedBox(
          constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.55),
          child: _hist.isEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: 36),
                  child: Text('Your calculations will appear here.',
                      style: TextStyle(color: p.muted)),
                )
              : ListView(
                  shrinkWrap: true,
                  children: [
                    for (final h in _hist)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(h.split('\t').first,
                            style: TextStyle(color: p.muted)),
                        subtitle: Text('= ${h.split('\t').last}',
                            style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: p.text)),
                        onTap: () {
                          setState(() {
                            _expr = h.split('\t').first;
                            _done = false;
                            _live();
                          });
                          Navigator.pop(ctx);
                        },
                      ),
                  ],
                ),
        ),
        trailing: TextButton(
          onPressed: () {
            setState(() => _hist.clear());
            widget.prefs.setStringList('hist', _hist);
            Navigator.pop(ctx);
          },
          child: const Text('Clear all'),
        ),
      ),
    );
  }
}
