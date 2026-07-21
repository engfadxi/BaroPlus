import 'package:flutter/material.dart';
import 'package:math_expressions/math_expressions.dart';

class CalculatorSheet extends StatefulWidget {
  const CalculatorSheet({super.key});

  @override
  State<CalculatorSheet> createState() => _CalculatorSheetState();
}

class _CalculatorSheetState extends State<CalculatorSheet> {
  String _expression = '';
  String _result = '';

  void _onPressed(String text) {
    setState(() {
      if (text == 'AC') {
        _expression = '';
        _result = '';
      } else if (text == '⌫') {
        if (_expression.isNotEmpty) {
          _expression = _expression.substring(0, _expression.length - 1);
          _calculateResult(live: true);
        }
      } else if (text == '=') {
        _calculateResult(live: false);
      } else {
        _expression += text;
        _calculateResult(live: true);
      }
    });
  }

  void _calculateResult({required bool live}) {
    if (_expression.isEmpty) {
      _result = '';
      return;
    }

    try {
      String evalExpr = _expression
          .replaceAll('×', '*')
          .replaceAll('÷', '/')
          .replaceAll('π', 'pi')
          .replaceAll('√(', 'sqrt(');

      int openParen = evalExpr.split('(').length - 1;
      int closeParen = evalExpr.split(')').length - 1;
      if (live) {
        for (int i = 0; i < openParen - closeParen; i++) {
          evalExpr += ')';
        }
      }

      GrammarParser p = GrammarParser();
      Expression exp = p.parse(evalExpr);
      ContextModel cm = ContextModel();
      double eval = exp.evaluate(EvaluationType.REAL, cm);
      
      String res = eval.toStringAsFixed(4);
      if (res.contains('.')) {
        // remove trailing zeros and dot using dart regex
        res = res.replaceAll(RegExp(r'0*$'), '').replaceAll(RegExp(r'\.$'), '');
      }
      _result = res;
    } catch (e) {
      if (!live) _result = 'Error';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(16),
      child: Container(
        width: 360,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildHeader(),
              _buildDisplay(),
              _buildKeypad(),
              _buildInsertButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 16, 16),
      child: Row(
        children: [
          const Icon(Icons.calculate_outlined, color: Color(0xFF00205B)),
          const SizedBox(width: 12),
          const Expanded(child: Text('Calculator', style: TextStyle(color: Color(0xFF00205B), fontSize: 18, fontWeight: FontWeight.w900))),
          IconButton(icon: const Icon(Icons.close, color: Color(0xFF6B7280)), onPressed: () => Navigator.pop(context)),
        ],
      ),
    );
  }

  Widget _buildDisplay() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            _expression.isEmpty ? ' ' : _expression, 
            style: const TextStyle(color: Color(0xFF6B7280), fontSize: 13, fontWeight: FontWeight.w500), 
            maxLines: 2, 
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            _expression.isEmpty ? '0' : _result, 
            style: const TextStyle(color: Color(0xFF00205B), fontSize: 24, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }

  Widget _buildKeypad() {
    return Column(
      children: [
        // Scientific Row (grey band)
        Container(
          color: const Color(0xFFF9FAFB),
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildBtn('sin(', text: 'sin', isScientific: true),
              _buildBtn('cos(', text: 'cos', isScientific: true),
              _buildBtn('tan(', text: 'tan', isScientific: true),
              _buildBtn('log(', text: 'log', isScientific: true),
              _buildBtn('ln(', text: 'ln', isScientific: true),
              _buildBtn('√(', text: '√', isScientific: true),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Main Keypad (white background)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildBtn('AC', color: const Color(0xFFDC2626)),
                  _buildBtn('('),
                  _buildBtn(')'),
                  _buildBtn('÷'),
                ],
              ),
              const SizedBox(height: 12),
              Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [_buildBtn('7'), _buildBtn('8'), _buildBtn('9'), _buildBtn('×')]),
              const SizedBox(height: 12),
              Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [_buildBtn('4'), _buildBtn('5'), _buildBtn('6'), _buildBtn('-')]),
              const SizedBox(height: 12),
              Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [_buildBtn('1'), _buildBtn('2'), _buildBtn('3'), _buildBtn('+')]),
              const SizedBox(height: 12),
              Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [_buildBtn('0'), _buildBtn('.'), _buildBtn('⌫', icon: Icons.backspace_outlined), _buildBtn('=')]),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBtn(String value, {String? text, IconData? icon, Color color = const Color(0xFF111827), bool isScientific = false}) {
    return GestureDetector(
      onTap: () => _onPressed(value),
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: isScientific ? 44 : 56, height: isScientific ? 36 : 48,
        alignment: Alignment.center,
        child: icon != null ? Icon(icon, color: color, size: 20) : Text(text ?? value, style: TextStyle(color: color, fontSize: isScientific ? 13 : 18, fontWeight: isScientific ? FontWeight.w600 : FontWeight.w500)),
      ),
    );
  }

  Widget _buildInsertButton() {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(bottomLeft: Radius.circular(24), bottomRight: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
      child: SizedBox(
        width: double.infinity, height: 56,
        child: ElevatedButton.icon(
          onPressed: () => Navigator.pop(context, _result),
          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00205B), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), elevation: 0),
          icon: const Icon(Icons.input_rounded, size: 20),
          label: const Text('Insert Result', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        ),
      ),
    );
  }
}
