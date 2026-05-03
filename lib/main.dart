import 'package:flutter/material.dart';
import 'package:math_expressions/math_expressions.dart';

void main() {
  runApp(const ScientificCalculatorApp());
}

class ScientificCalculatorApp extends StatelessWidget {
  const ScientificCalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Scientific Calculator',
      theme: ThemeData.dark(),
      home: const CalculatorPage(),
    );
  }
}

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  String input = '';
  String result = '0';

  final List<String> buttons = const [
    'sin(', 'cos(', 'tan(', 'log(',
    'sqrt(', '^', '(', ')',
    '7', '8', '9', '÷',
    '4', '5', '6', '×',
    '1', '2', '3', '-',
    '0', '.', '⌫', '+',
    'C', '=',
  ];

  void buttonPressed(String value) {
    setState(() {
      if (value == 'C') {
        input = '';
        result = '0';
      } else if (value == '⌫') {
        if (input.isNotEmpty) {
          input = input.substring(0, input.length - 1);
        }
      } else if (value == '=') {
        calculateResult();
      } else {
        input += value;
      }
    });
  }

  void calculateResult() {
    try {
      if (input.isEmpty) {
        result = '0';
        return;
      }

      String expressionText = input;

      expressionText = expressionText.replaceAll('×', '*');
      expressionText = expressionText.replaceAll('÷', '/');

      Parser parser = Parser();
      Expression expression = parser.parse(expressionText);

      ContextModel contextModel = ContextModel();
      double answer = expression.evaluate(EvaluationType.REAL, contextModel);

      result = formatResult(answer);
    } catch (e) {
      result = 'Error';
    }
  }

  String formatResult(double value) {
    if (value.isNaN || value.isInfinite) {
      return 'Error';
    }

    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }

    return value
        .toStringAsFixed(8)
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }

  Color getButtonColor(String value) {
    if (value == '=') {
      return Colors.green;
    } else if (value == 'C' || value == '⌫') {
      return Colors.redAccent;
    } else if (['+', '-', '×', '÷'].contains(value)) {
      return Colors.orange;
    } else if ([
      'sin(',
      'cos(',
      'tan(',
      'log(',
      'sqrt(',
      '^',
      '(',
      ')'
    ].contains(value)) {
      return const Color(0xff6f8791);
    } else {
      return const Color(0xff303030);
    }
  }

  Widget buildButton(String value) {
    final bool isWideButton = value == 'C' || value == '=';

    return Expanded(
      flex: isWideButton ? 2 : 1,
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: SizedBox.expand(
          child: ElevatedButton(
            onPressed: () {
              buttonPressed(value);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: getButtonColor(value),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> buildButtonRows() {
    List<Widget> rows = [];

    for (int i = 0; i < buttons.length; i += 4) {
      if (i == 24) {
        rows.add(
          Expanded(
            child: Row(
              children: [
                buildButton('C'),
                buildButton('='),
              ],
            ),
          ),
        );
      } else {
        rows.add(
          Expanded(
            child: Row(
              children: [
                buildButton(buttons[i]),
                buildButton(buttons[i + 1]),
                buildButton(buttons[i + 2]),
                buildButton(buttons[i + 3]),
              ],
            ),
          ),
        );
      }
    }

    return rows;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Scientific Calculator'),
        backgroundColor: Colors.black,
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            flex: 3,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              alignment: Alignment.bottomRight,
              color: Colors.black,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  SingleChildScrollView(
                    reverse: true,
                    scrollDirection: Axis.horizontal,
                    child: Text(
                      input.isEmpty ? '0' : input,
                      style: const TextStyle(
                        fontSize: 28,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SingleChildScrollView(
                    reverse: true,
                    scrollDirection: Axis.horizontal,
                    child: Text(
                      result,
                      style: const TextStyle(
                        fontSize: 52,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            flex: 5,
            child: Column(
              children: buildButtonRows(),
            ),
          ),
        ],
      ),
    );
  }
}