import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'calc.dart';
import 'themes.dart';

/// Smart tools: GST, EMI, Discount, Unit converter.
class ToolsPage extends StatefulWidget {
  final Pal pal;
  const ToolsPage({super.key, required this.pal});
  @override
  State<ToolsPage> createState() => _ToolsPageState();
}

class _ToolsPageState extends State<ToolsPage> {
  final _gst = TextEditingController();
  final _loan = TextEditingController();
  final _rate = TextEditingController(text: '9');
  final _months = TextEditingController(text: '60');
  final _price = TextEditingController();
  final _disc = TextEditingController();
  final _unit = TextEditingController(text: '1');
  int _gstRate = 18, _unitIdx = 0;
  bool _addGst = true;

  static final _units = <(String, double Function(double))>[
    ('Kilometres → Miles', (v) => v * 0.621371),
    ('Miles → Kilometres', (v) => v / 0.621371),
    ('Kilograms → Pounds', (v) => v * 2.20462),
    ('Pounds → Kilograms', (v) => v / 2.20462),
    ('Centimetres → Inches', (v) => v / 2.54),
    ('Inches → Centimetres', (v) => v * 2.54),
    ('Metres → Feet', (v) => v * 3.28084),
    ('Feet → Metres', (v) => v / 3.28084),
    ('Celsius → Fahrenheit', (v) => v * 9 / 5 + 32),
    ('Fahrenheit → Celsius', (v) => (v - 32) * 5 / 9),
    ('Litres → Gallons (US)', (v) => v * 0.264172),
  ];

  Pal get p => widget.pal;
  double? _n(TextEditingController c) => double.tryParse(c.text.trim());

  @override
  void dispose() {
    for (final c in [_gst, _loan, _rate, _months, _price, _disc, _unit]) {
      c.dispose();
    }
    super.dispose();
  }

  InputBorder _border(Color c, [double w = 0]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: w == 0 ? BorderSide.none : BorderSide(color: c, width: w),
      );

  Widget _field(String label, TextEditingController c, {String? prefix}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: c,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        onChanged: (_) => setState(() {}),
        style: TextStyle(
            color: p.text, fontSize: 18, fontWeight: FontWeight.w600),
        decoration: InputDecoration(
          labelText: label,
          prefixText: prefix,
          prefixStyle: TextStyle(color: p.text, fontSize: 18),
          labelStyle: TextStyle(color: p.muted),
          filled: true,
          fillColor: p.text.withValues(alpha: 0.07),
          border: _border(Colors.transparent),
          enabledBorder: _border(Colors.transparent),
          focusedBorder: _border(p.accent, 1.6),
        ),
      ),
    );
  }

  Widget _row(String label, String value, {bool big = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(children: [
        Expanded(
            child: Text(label,
                style: TextStyle(color: p.muted, fontSize: big ? 15 : 14))),
        Text(value,
            style: TextStyle(
                color: big ? p.accent : p.text,
                fontSize: big ? 24 : 16,
                fontWeight: big ? FontWeight.w800 : FontWeight.w600)),
      ]),
    );
  }

  Widget _result(List<Widget> rows) => Panel(
      p: p,
      radius: 22,
      child: Column(children: rows));

  Widget _chipRow(List<String> labels, int sel, ValueChanged<int> onSel) {
    return Wrap(spacing: 12, runSpacing: 12, children: [
      for (var i = 0; i < labels.length; i++)
        GestureDetector(
          onTap: () => onSel(i),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            decoration: BoxDecoration(
              color: i == sel
                  ? p.accent
                  : (p.style == St.neu ? p.bg1 : p.text.withValues(alpha: 0.07)),
              borderRadius: BorderRadius.circular(20),
              boxShadow: p.style == St.neu && i != sel
                  ? neuShadow(p, 3, 6)
                  : null,
            ),
            child: Text(labels[i],
                style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: i == sel ? p.on(p.accent) : p.text)),
          ),
        ),
    ]);
  }

  Widget _page(List<Widget> children) => ListView(
      clipBehavior: Clip.none,
      padding: const EdgeInsets.fromLTRB(26, 18, 26, 40),
      children: children);

  // ---------- tabs ----------

  Widget _gstTab() {
    final a = _n(_gst);
    final r = _gstRate.toDouble();
    Widget res = _result([
      Text('Enter an amount', style: TextStyle(color: p.muted)),
    ]);
    if (a != null) {
      final base = _addGst ? a : a / (1 + r / 100);
      final tax = _addGst ? a * r / 100 : a - base;
      final total = _addGst ? a + tax : a;
      res = _result([
        _row('Base amount', inr(base)),
        _row('CGST (${fmt(r / 2)}%)', inr(tax / 2)),
        _row('SGST (${fmt(r / 2)}%)', inr(tax / 2)),
        const Divider(),
        _row('Total', inr(total), big: true),
      ]);
    }
    return _page([
      _field('Amount (₹)', _gst, prefix: '₹ '),
      _chipRow(['Add GST', 'Remove GST'], _addGst ? 0 : 1,
          (i) => setState(() => _addGst = i == 0)),
      const SizedBox(height: 10),
      _chipRow(['5%', '12%', '18%', '28%'], [5, 12, 18, 28].indexOf(_gstRate),
          (i) => setState(() => _gstRate = [5, 12, 18, 28][i])),
      const SizedBox(height: 16),
      res,
    ]);
  }

  Widget _emiTab() {
    final pr = _n(_loan), ann = _n(_rate), n = _n(_months);
    Widget res = _result([
      Text('Enter loan details', style: TextStyle(color: p.muted)),
    ]);
    if (pr != null && ann != null && n != null && pr > 0 && n >= 1) {
      final r = ann / 12 / 100;
      final emi = r == 0
          ? pr / n
          : pr * r * math.pow(1 + r, n) / (math.pow(1 + r, n) - 1);
      final total = emi * n;
      res = _result([
        _row('Total interest', inr(total - pr)),
        _row('Total payable', inr(total)),
        const Divider(),
        _row('Monthly EMI', inr(emi), big: true),
      ]);
    }
    return _page([
      _field('Loan amount (₹)', _loan, prefix: '₹ '),
      _field('Annual interest (%)', _rate),
      _field('Tenure (months)', _months),
      const SizedBox(height: 4),
      res,
    ]);
  }

  Widget _discountTab() {
    final pr = _n(_price), d = _n(_disc);
    Widget res = _result([
      Text('Enter price and discount', style: TextStyle(color: p.muted)),
    ]);
    if (pr != null && d != null) {
      final save = pr * d / 100;
      res = _result([
        _row('You save', inr(save)),
        const Divider(),
        _row('Final price', inr(pr - save), big: true),
      ]);
    }
    return _page([
      _field('Original price (₹)', _price, prefix: '₹ '),
      _field('Discount (%)', _disc),
      const SizedBox(height: 4),
      res,
    ]);
  }

  Widget _unitTab() {
    final v = _n(_unit);
    final u = _units[_unitIdx];
    return _page([
      _field('Value', _unit),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: p.text.withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(16),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<int>(
            value: _unitIdx,
            isExpanded: true,
            dropdownColor: p.sheet,
            iconEnabledColor: p.accent,
            style: TextStyle(
                color: p.text, fontSize: 16, fontWeight: FontWeight.w600),
            items: [
              for (var i = 0; i < _units.length; i++)
                DropdownMenuItem(value: i, child: Text(_units[i].$1)),
            ],
            onChanged: (i) => setState(() => _unitIdx = i ?? 0),
          ),
        ),
      ),
      _result([
        v == null
            ? Text('Enter a value', style: TextStyle(color: p.muted))
            : _row(u.$1.split(' → ').last,
                double.parse(u.$2(v).toStringAsFixed(4)).toString(),
                big: true),
      ]),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final bar = p.dark ? Brightness.light : Brightness.dark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: bar,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: bar,
      ),
      child: DefaultTabController(
      length: 4,
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        body: ThemedBg(
          p: p,
          child: SafeArea(
            child: Column(children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(6, 6, 16, 0),
                child: Row(children: [
                  IconButton(
                    icon: Icon(Icons.arrow_back_rounded, color: p.text),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Text('Smart tools',
                      style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: p.text)),
                ]),
              ),
              TabBar(
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                dividerColor: Colors.transparent,
                indicatorColor: p.accent,
                labelColor: p.accent,
                unselectedLabelColor: p.muted,
                labelStyle: const TextStyle(fontWeight: FontWeight.w800),
                tabs: const [
                  Tab(text: 'GST'),
                  Tab(text: 'EMI'),
                  Tab(text: 'Discount'),
                  Tab(text: 'Units'),
                ],
              ),
              Expanded(
                child: TabBarView(
                    clipBehavior: Clip.none,
                    children: [_gstTab(), _emiTab(), _discountTab(), _unitTab()]),
              ),
            ]),
          ),
        ),
      ),
    ));
  }
}
