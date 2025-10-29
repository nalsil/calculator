import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'models/calculation_history.dart';
import 'services/history_service.dart';
import 'screens/history_screen.dart';
import 'screens/unit_converter_screen.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculator',
      theme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Colors.black,
      ),
      home: const CalculatorScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('계산기'),
        backgroundColor: Colors.black,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.orange,
          tabs: const [
            Tab(text: '일반 계산기'),
            Tab(text: '공학용 계산기'),
            Tab(text: '단위 변환'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          BasicCalculator(),
          ScientificCalculator(),
          UnitConverter(),
        ],
      ),
    );
  }
}

// Basic Calculator Widget
class BasicCalculator extends StatefulWidget {
  const BasicCalculator({super.key});

  @override
  State<BasicCalculator> createState() => _BasicCalculatorState();
}

class _BasicCalculatorState extends State<BasicCalculator> {
  String _display = '0';
  String _currentNumber = '';
  String _operator = '';
  double _firstOperand = 0;
  bool _shouldResetDisplay = false;
  final HistoryService _historyService = HistoryService();
  String _expression = ''; // To track the full expression

  void _onNumberPressed(String number) {
    setState(() {
      if (_shouldResetDisplay) {
        _display = number;
        _currentNumber = number;
        _shouldResetDisplay = false;
      } else {
        if (_display == '0') {
          _display = number;
          _currentNumber = number;
        } else {
          _display += number;
          _currentNumber += number;
        }
      }
    });
  }

  void _onOperatorPressed(String operator) {
    setState(() {
      if (_currentNumber.isNotEmpty) {
        if (_operator.isNotEmpty) {
          _calculate();
        } else {
          _firstOperand = double.parse(_currentNumber);
          _expression = _currentNumber;
        }
      }
      _operator = operator;
      _expression += ' $operator ';
      _currentNumber = '';
      _shouldResetDisplay = true;
    });
  }

  void _calculate() {
    if (_currentNumber.isEmpty || _operator.isEmpty) return;

    double secondOperand = double.parse(_currentNumber);
    double result = 0;

    // Complete the expression
    _expression += _currentNumber;

    switch (_operator) {
      case '+':
        result = _firstOperand + secondOperand;
        break;
      case '-':
        result = _firstOperand - secondOperand;
        break;
      case '×':
        result = _firstOperand * secondOperand;
        break;
      case '÷':
        if (secondOperand != 0) {
          result = _firstOperand / secondOperand;
        } else {
          _display = 'Error';
          _clear();
          return;
        }
        break;
    }

    _display = result.toString();
    // Remove unnecessary decimal zeros
    if (result == result.toInt()) {
      _display = result.toInt().toString();
    }

    // Save to history
    _saveToHistory(_expression, _display);

    _firstOperand = result;
    _currentNumber = _display;
  }

  void _saveToHistory(String expression, String result) {
    final history = CalculationHistory(
      expression: expression,
      result: result,
      timestamp: DateTime.now(),
      calculatorType: 'basic',
    );
    _historyService.saveCalculation(history);
  }

  void _onEqualsPressed() {
    setState(() {
      _calculate();
      _operator = '';
      _expression = '';
      _shouldResetDisplay = true;
    });
  }

  void _clear() {
    setState(() {
      _display = '0';
      _currentNumber = '';
      _operator = '';
      _firstOperand = 0;
      _shouldResetDisplay = false;
      _expression = '';
    });
  }

  void _openHistory() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const HistoryScreen()),
    );

    // If user selected a result from history, use it
    if (result != null && result is String) {
      setState(() {
        _display = result;
        _currentNumber = result;
        _shouldResetDisplay = true;
      });
    }
  }

  void _onDecimalPressed() {
    setState(() {
      if (_shouldResetDisplay) {
        _display = '0.';
        _currentNumber = '0.';
        _shouldResetDisplay = false;
      } else if (!_currentNumber.contains('.')) {
        if (_currentNumber.isEmpty) {
          _display += '0.';
          _currentNumber = '0.';
        } else {
          _display += '.';
          _currentNumber += '.';
        }
      }
    });
  }

  void _onBackspacePressed() {
    setState(() {
      if (_display.isNotEmpty && _display != '0') {
        _display = _display.substring(0, _display.length - 1);
        _currentNumber = _currentNumber.substring(0, _currentNumber.length - 1);
        if (_display.isEmpty) {
          _display = '0';
          _currentNumber = '';
        }
      }
    });
  }

  Widget _buildButton(String text, Color color, VoidCallback onPressed,
      {double flex = 1}) {
    return Expanded(
      flex: flex.toInt(),
      child: Padding(
        padding: const EdgeInsets.all(4.0),
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            padding: const EdgeInsets.all(24),
          ),
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Display
        Expanded(
          flex: 2,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // History button positioned at top
                SizedBox(
                  height: 40,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.history),
                        color: Colors.orange,
                        onPressed: _openHistory,
                        tooltip: '계산 기록',
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                ),
                // Flexible space for expression and display
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      // Expression display (calculation in progress)
                      if (_expression.isNotEmpty)
                        Flexible(
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Text(
                              _expression,
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w300,
                                color: Colors.grey.shade400,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.right,
                            ),
                          ),
                        ),
                      // Display (current number or result)
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerRight,
                          child: Text(
                            _display,
                            style: const TextStyle(
                              fontSize: 56,
                              fontWeight: FontWeight.w300,
                              color: Colors.white,
                            ),
                            maxLines: 1,
                            textAlign: TextAlign.right,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        // Buttons
        Expanded(
          flex: 5,
          child: Container(
            padding: const EdgeInsets.all(8),
            child: Column(
              children: [
                // Row 1: C, ⌫, ÷
                Expanded(
                  child: Row(
                    children: [
                      _buildButton('C', Colors.grey.shade700, _clear, flex: 2),
                      _buildButton('⌫', Colors.grey.shade700, _onBackspacePressed),
                      _buildButton('÷', Colors.orange, () => _onOperatorPressed('÷')),
                    ],
                  ),
                ),
                // Row 2: 7, 8, 9, ×
                Expanded(
                  child: Row(
                    children: [
                      _buildButton('7', Colors.grey.shade800, () => _onNumberPressed('7')),
                      _buildButton('8', Colors.grey.shade800, () => _onNumberPressed('8')),
                      _buildButton('9', Colors.grey.shade800, () => _onNumberPressed('9')),
                      _buildButton('×', Colors.orange, () => _onOperatorPressed('×')),
                    ],
                  ),
                ),
                // Row 3: 4, 5, 6, -
                Expanded(
                  child: Row(
                    children: [
                      _buildButton('4', Colors.grey.shade800, () => _onNumberPressed('4')),
                      _buildButton('5', Colors.grey.shade800, () => _onNumberPressed('5')),
                      _buildButton('6', Colors.grey.shade800, () => _onNumberPressed('6')),
                      _buildButton('-', Colors.orange, () => _onOperatorPressed('-')),
                    ],
                  ),
                ),
                // Row 4: 1, 2, 3, +
                Expanded(
                  child: Row(
                    children: [
                      _buildButton('1', Colors.grey.shade800, () => _onNumberPressed('1')),
                      _buildButton('2', Colors.grey.shade800, () => _onNumberPressed('2')),
                      _buildButton('3', Colors.grey.shade800, () => _onNumberPressed('3')),
                      _buildButton('+', Colors.orange, () => _onOperatorPressed('+')),
                    ],
                  ),
                ),
                // Row 5: 0, ., =
                Expanded(
                  child: Row(
                    children: [
                      _buildButton('0', Colors.grey.shade800, () => _onNumberPressed('0'), flex: 2),
                      _buildButton('.', Colors.grey.shade800, _onDecimalPressed),
                      _buildButton('=', Colors.orange, _onEqualsPressed),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// Scientific Calculator Widget
class ScientificCalculator extends StatefulWidget {
  const ScientificCalculator({super.key});

  @override
  State<ScientificCalculator> createState() => _ScientificCalculatorState();
}

class _ScientificCalculatorState extends State<ScientificCalculator> {
  String _display = '0';
  String _currentNumber = '';
  String _operator = '';
  double _firstOperand = 0;
  bool _shouldResetDisplay = false;
  bool _isRadianMode = true;
  bool _isShiftMode = false;
  final HistoryService _historyService = HistoryService();
  String _expression = ''; // To track the full expression

  void _onNumberPressed(String number) {
    setState(() {
      if (_shouldResetDisplay) {
        _display = number;
        _currentNumber = number;
        _shouldResetDisplay = false;
        // Clear expression when starting a new number after a function result
        if (_operator.isEmpty) {
          _expression = '';
        }
      } else {
        if (_display == '0') {
          _display = number;
          _currentNumber = number;
        } else {
          _display += number;
          _currentNumber += number;
        }
      }
    });
  }

  void _onOperatorPressed(String operator) {
    setState(() {
      if (_currentNumber.isNotEmpty) {
        if (_operator.isNotEmpty) {
          _calculate();
        } else {
          _firstOperand = double.parse(_currentNumber);
          _expression = _currentNumber;
        }
      }
      _operator = operator;
      _expression += ' $operator ';
      _currentNumber = '';
      _shouldResetDisplay = true;
    });
  }

  void _calculate() {
    if (_currentNumber.isEmpty || _operator.isEmpty) return;

    double secondOperand = double.parse(_currentNumber);
    double result = 0;

    // Complete the expression
    _expression += _currentNumber;

    switch (_operator) {
      case '+':
        result = _firstOperand + secondOperand;
        break;
      case '-':
        result = _firstOperand - secondOperand;
        break;
      case '×':
        result = _firstOperand * secondOperand;
        break;
      case '÷':
        if (secondOperand != 0) {
          result = _firstOperand / secondOperand;
        } else {
          _display = 'Error';
          _clear();
          return;
        }
        break;
      case '^':
        result = math.pow(_firstOperand, secondOperand).toDouble();
        break;
      case 'mod':
        result = _firstOperand % secondOperand;
        break;
    }

    _display = _formatResult(result);

    // Save to history
    _saveToHistory(_expression, _display);

    _firstOperand = result;
    _currentNumber = _display;
  }

  void _saveToHistory(String expression, String result) {
    final history = CalculationHistory(
      expression: expression,
      result: result,
      timestamp: DateTime.now(),
      calculatorType: 'scientific',
    );
    _historyService.saveCalculation(history);
  }

  String _formatResult(double result) {
    if (result.isInfinite || result.isNaN) {
      return 'Error';
    }
    if (result == result.toInt()) {
      return result.toInt().toString();
    }
    // Limit to 10 decimal places
    return result.toStringAsFixed(10).replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
  }

  void _onEqualsPressed() {
    setState(() {
      _calculate();
      _operator = '';
      _expression = '';
      _shouldResetDisplay = true;
    });
  }

  void _clear() {
    setState(() {
      _display = '0';
      _currentNumber = '';
      _operator = '';
      _firstOperand = 0;
      _shouldResetDisplay = false;
      _expression = '';
    });
  }

  void _openHistory() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const HistoryScreen()),
    );

    // If user selected a result from history, use it
    if (result != null && result is String) {
      setState(() {
        _display = result;
        _currentNumber = result;
        _shouldResetDisplay = true;
      });
    }
  }

  void _onDecimalPressed() {
    setState(() {
      if (_shouldResetDisplay) {
        _display = '0.';
        _currentNumber = '0.';
        _shouldResetDisplay = false;
      } else if (!_currentNumber.contains('.')) {
        if (_currentNumber.isEmpty) {
          _display += '0.';
          _currentNumber = '0.';
        } else {
          _display += '.';
          _currentNumber += '.';
        }
      }
    });
  }

  void _onBackspacePressed() {
    setState(() {
      if (_display.isNotEmpty && _display != '0') {
        _display = _display.substring(0, _display.length - 1);
        _currentNumber = _currentNumber.substring(0, _currentNumber.length - 1);
        if (_display.isEmpty) {
          _display = '0';
          _currentNumber = '';
        }
      }
    });
  }

  void _onScientificFunction(String function) {
    if (_currentNumber.isEmpty && _display == '0') return;

    double value = _currentNumber.isNotEmpty
        ? double.parse(_currentNumber)
        : double.parse(_display);
    double result = 0;
    String functionExpression = '';

    setState(() {
      // Clear any existing expression for single-operand functions
      _expression = '';

      switch (function) {
        case 'sin':
          if (_isShiftMode) {
            functionExpression = 'asin($value)';
            result = math.asin(value);
          } else {
            functionExpression = 'sin($value)';
            result = math.sin(_isRadianMode ? value : _degreesToRadians(value));
          }
          break;
        case 'cos':
          if (_isShiftMode) {
            functionExpression = 'acos($value)';
            result = math.acos(value);
          } else {
            functionExpression = 'cos($value)';
            result = math.cos(_isRadianMode ? value : _degreesToRadians(value));
          }
          break;
        case 'tan':
          if (_isShiftMode) {
            functionExpression = 'atan($value)';
            result = math.atan(value);
          } else {
            functionExpression = 'tan($value)';
            result = math.tan(_isRadianMode ? value : _degreesToRadians(value));
          }
          break;
        case 'ln':
          if (_isShiftMode) {
            functionExpression = 'e^$value';
            result = math.exp(value);
          } else {
            functionExpression = 'ln($value)';
            result = math.log(value);
          }
          break;
        case 'log':
          if (_isShiftMode) {
            functionExpression = '10^$value';
            result = math.pow(10, value).toDouble();
          } else {
            functionExpression = 'log($value)';
            result = math.log(value) / math.log(10);
          }
          break;
        case '√':
          if (_isShiftMode) {
            functionExpression = '$value²';
            result = value * value;
          } else {
            functionExpression = '√$value';
            result = math.sqrt(value);
          }
          break;
        case 'x²':
          functionExpression = '$value²';
          result = value * value;
          break;
        case '1/x':
          if (value != 0) {
            functionExpression = '1/$value';
            result = 1 / value;
          } else {
            _display = 'Error';
            _clear();
            return;
          }
          break;
        case 'x!':
          if (value >= 0 && value == value.toInt() && value <= 170) {
            functionExpression = '${value.toInt()}!';
            result = _factorial(value.toInt()).toDouble();
          } else {
            _display = 'Error';
            _clear();
            return;
          }
          break;
        case '±':
          functionExpression = '-($value)';
          result = -value;
          break;
        case 'π':
          _expression = 'π';
          _display = math.pi.toString();
          _currentNumber = _display;
          _shouldResetDisplay = true;
          return;
        case 'e':
          _expression = 'e';
          _display = math.e.toString();
          _currentNumber = _display;
          _shouldResetDisplay = true;
          return;
      }

      if (_isShiftMode && (function == 'sin' || function == 'cos' || function == 'tan')) {
        result = _isRadianMode ? result : _radiansToDegrees(result);
      }

      _display = _formatResult(result);
      _currentNumber = _display;

      // Display the expression on screen and save to history
      if (functionExpression.isNotEmpty) {
        _expression = functionExpression;
        _saveToHistory(functionExpression, _display);
      }

      _shouldResetDisplay = true;
      _isShiftMode = false;
    });
  }

  double _degreesToRadians(double degrees) {
    return degrees * math.pi / 180;
  }

  double _radiansToDegrees(double radians) {
    return radians * 180 / math.pi;
  }

  int _factorial(int n) {
    if (n <= 1) return 1;
    return n * _factorial(n - 1);
  }

  Widget _buildButton(String text, Color color, VoidCallback onPressed,
      {double flex = 1, double fontSize = 18}) {
    return Expanded(
      flex: flex.toInt(),
      child: Padding(
        padding: const EdgeInsets.all(2.0),
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.all(16),
          ),
          child: Text(
            text,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Display
        Expanded(
          flex: 2,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // Top row with history button and mode indicators
                SizedBox(
                  height: 40,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Text(
                            _isRadianMode ? 'RAD' : 'DEG',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade400,
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (_isShiftMode)
                            Text(
                              'SHIFT',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.orange.shade400,
                              ),
                            ),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.history, size: 18),
                        color: Colors.orange,
                        onPressed: _openHistory,
                        tooltip: '계산 기록',
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                ),
                // Flexible space for expression and display
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      // Expression display (calculation in progress)
                      if (_expression.isNotEmpty)
                        Flexible(
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Text(
                              _expression,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w300,
                                color: Colors.grey.shade400,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.right,
                            ),
                          ),
                        ),
                      // Display (current number or result)
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerRight,
                          child: Text(
                            _display,
                            style: const TextStyle(
                              fontSize: 42,
                              fontWeight: FontWeight.w300,
                              color: Colors.white,
                            ),
                            maxLines: 1,
                            textAlign: TextAlign.right,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        // Buttons
        Expanded(
          flex: 5,
          child: Container(
            padding: const EdgeInsets.all(4),
            child: Column(
              children: [
                // Row 1: Mode toggles and clear
                Expanded(
                  child: Row(
                    children: [
                      _buildButton(
                        _isRadianMode ? 'RAD' : 'DEG',
                        Colors.blue.shade700,
                        () => setState(() => _isRadianMode = !_isRadianMode),
                        fontSize: 14,
                      ),
                      _buildButton(
                        'SHIFT',
                        _isShiftMode ? Colors.orange : Colors.blue.shade700,
                        () => setState(() => _isShiftMode = !_isShiftMode),
                        fontSize: 14,
                      ),
                      _buildButton('C', Colors.red.shade700, _clear),
                      _buildButton('⌫', Colors.grey.shade700, _onBackspacePressed),
                    ],
                  ),
                ),
                // Row 2: Scientific functions
                Expanded(
                  child: Row(
                    children: [
                      _buildButton('sin', Colors.blue.shade800, () => _onScientificFunction('sin'), fontSize: 16),
                      _buildButton('cos', Colors.blue.shade800, () => _onScientificFunction('cos'), fontSize: 16),
                      _buildButton('tan', Colors.blue.shade800, () => _onScientificFunction('tan'), fontSize: 16),
                      _buildButton('÷', Colors.orange, () => _onOperatorPressed('÷')),
                    ],
                  ),
                ),
                // Row 3: More functions
                Expanded(
                  child: Row(
                    children: [
                      _buildButton('ln', Colors.blue.shade800, () => _onScientificFunction('ln'), fontSize: 16),
                      _buildButton('log', Colors.blue.shade800, () => _onScientificFunction('log'), fontSize: 16),
                      _buildButton('√', Colors.blue.shade800, () => _onScientificFunction('√')),
                      _buildButton('×', Colors.orange, () => _onOperatorPressed('×')),
                    ],
                  ),
                ),
                // Row 4: Power, factorial
                Expanded(
                  child: Row(
                    children: [
                      _buildButton('^', Colors.blue.shade800, () => _onOperatorPressed('^')),
                      _buildButton('x!', Colors.blue.shade800, () => _onScientificFunction('x!'), fontSize: 16),
                      _buildButton('x²', Colors.blue.shade800, () => _onScientificFunction('x²'), fontSize: 16),
                      _buildButton('-', Colors.orange, () => _onOperatorPressed('-')),
                    ],
                  ),
                ),
                // Row 5: Constants
                Expanded(
                  child: Row(
                    children: [
                      _buildButton('π', Colors.blue.shade800, () => _onScientificFunction('π')),
                      _buildButton('e', Colors.blue.shade800, () => _onScientificFunction('e')),
                      _buildButton('1/x', Colors.blue.shade800, () => _onScientificFunction('1/x'), fontSize: 14),
                      _buildButton('+', Colors.orange, () => _onOperatorPressed('+')),
                    ],
                  ),
                ),
                // Row 6-9: Number pad
                Expanded(
                  child: Row(
                    children: [
                      _buildButton('7', Colors.grey.shade800, () => _onNumberPressed('7')),
                      _buildButton('8', Colors.grey.shade800, () => _onNumberPressed('8')),
                      _buildButton('9', Colors.grey.shade800, () => _onNumberPressed('9')),
                      _buildButton('mod', Colors.orange, () => _onOperatorPressed('mod'), fontSize: 14),
                    ],
                  ),
                ),
                Expanded(
                  child: Row(
                    children: [
                      _buildButton('4', Colors.grey.shade800, () => _onNumberPressed('4')),
                      _buildButton('5', Colors.grey.shade800, () => _onNumberPressed('5')),
                      _buildButton('6', Colors.grey.shade800, () => _onNumberPressed('6')),
                      _buildButton('±', Colors.grey.shade700, () => _onScientificFunction('±')),
                    ],
                  ),
                ),
                Expanded(
                  child: Row(
                    children: [
                      _buildButton('1', Colors.grey.shade800, () => _onNumberPressed('1')),
                      _buildButton('2', Colors.grey.shade800, () => _onNumberPressed('2')),
                      _buildButton('3', Colors.grey.shade800, () => _onNumberPressed('3')),
                      _buildButton('.', Colors.grey.shade800, _onDecimalPressed),
                    ],
                  ),
                ),
                Expanded(
                  child: Row(
                    children: [
                      _buildButton('0', Colors.grey.shade800, () => _onNumberPressed('0'), flex: 2),
                      _buildButton('00', Colors.grey.shade800, () => _onNumberPressed('00')),
                      _buildButton('=', Colors.orange, _onEqualsPressed),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
