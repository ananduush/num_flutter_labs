import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Basic Calculator',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const CalculatorScreen(),
    );
  }
}

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  _CalculatorScreenState createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String output = '0'; // Display text
  String _output = ''; // Hidden buffer for building numbers
  double num1 = 0.0;
  double num2 = 0.0;
  String operand = '';

  void buttonPressed(String buttonText) {
    if (buttonText == 'C') {
      // Clear all values
      _output = '';
      num1 = 0.0;
      num2 = 0.0;
      operand = '';
    } else if (buttonText == '+' || buttonText == '-' || buttonText == '*' || buttonText == '/') {
      // Handle operator input
      num1 = double.parse(output);
      operand = buttonText;
      _output = '';
    } else if (buttonText == '.') {
      // Handle decimal point
      if (_output.contains('.')) return; // Prevent multiple decimals
      _output += buttonText;
    } else if (buttonText == '=') {
      // Handle equals button - perform calculation
      num2 = double.parse(output);
      if (operand == '+') _output = (num1 + num2).toString();
      if (operand == '-') _output = (num1 - num2).toString();
      if (operand == '*') _output = (num1 * num2).toString();
      if (operand == '/') {
        if (num2 == 0) {
          _output = 'Error'; // Handle division by zero
        } else {
          _output = (num1 / num2).toString();
        }
      }
      operand = '';
      num1 = 0.0;
      num2 = 0.0;
    } else {
      // Handle digits 0-9
      if (output == 'Error') {
        _output = buttonText; // Clear error on new input
      } else {
        _output += buttonText;
      }
    }

    setState(() {
      if (_output.isEmpty) {
        output = '0';
      } else if (_output == 'Error') {
        output = 'Error';
      } else {
        // Try to parse and format the output
        try {
          double value = double.parse(_output);
          // Format to remove unnecessary decimals
          if (value == value.toInt()) {
            output = value.toInt().toString();
          } else {
            output = value.toStringAsFixed(2);
          }
        } catch (e) {
          output = _output; // Show raw string if parsing fails
        }
      }
    });
  }

  Widget buildButton(String buttonText) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: ElevatedButton(
          onPressed: () => buttonPressed(buttonText),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.all(20),
            textStyle: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          child: Text(buttonText),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Calculator'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Display screen
          Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 12),
            child: Text(
              output,
              style: const TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const Expanded(child: Divider()),
          // Button grid
          Column(
            children: [
              Row(children: [
                buildButton('7'),
                buildButton('8'),
                buildButton('9'),
                buildButton('/'),
              ]),
              Row(children: [
                buildButton('4'),
                buildButton('5'),
                buildButton('6'),
                buildButton('*'),
              ]),
              Row(children: [
                buildButton('1'),
                buildButton('2'),
                buildButton('3'),
                buildButton('-'),
              ]),
              Row(children: [
                buildButton('0'),
                buildButton('.'),
                buildButton('='),
                buildButton('+'),
              ]),
              Row(children: [
                buildButton('C'),
              ]),
            ],
          ),
        ],
      ),
    );
  }
}
