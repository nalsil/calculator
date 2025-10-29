import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';

class UnitConverter extends StatefulWidget {
  const UnitConverter({super.key});

  @override
  State<UnitConverter> createState() => _UnitConverterState();
}

class _UnitConverterState extends State<UnitConverter> {
  String _selectedCategory = '길이';
  String _fromUnit = 'm';
  String _toUnit = 'km';
  String _inputValue = '0';
  String _outputValue = '0';

  // Unit categories and their units with conversion factors to base unit
  final Map<String, Map<String, double>> _units = {
    '길이': {
      'm': 1.0,
      'km': 0.001,
      'cm': 100.0,
      'mm': 1000.0,
      'mile': 0.000621371,
      'yard': 1.09361,
      'foot': 3.28084,
      'inch': 39.3701,
    },
    '면적': {
      'm²': 1.0,
      'km²': 0.000001,
      'cm²': 10000.0,
      'mm²': 1000000.0,
      'ha': 0.0001,
      'acre': 0.000247105,
      'ft²': 10.7639,
    },
    '부피': {
      'L': 1.0,
      'mL': 1000.0,
      'm³': 0.001,
      'gallon': 0.264172,
      'quart': 1.05669,
      'pint': 2.11338,
      'cup': 4.22675,
      'fl oz': 33.814,
    },
    '무게': {
      'kg': 1.0,
      'g': 1000.0,
      'mg': 1000000.0,
      'ton': 0.001,
      'lb': 2.20462,
      'oz': 35.274,
    },
    '속도': {
      'm/s': 1.0,
      'km/h': 3.6,
      'mph': 2.23694,
      'knot': 1.94384,
      'ft/s': 3.28084,
    },
    '시간': {
      'sec': 1.0,
      'min': 0.0166667,
      'hour': 0.000277778,
      'day': 0.0000115741,
      'week': 0.00000165344,
      'month': 3.80517e-7,
      'year': 3.17098e-8,
    },
    '데이터': {
      'byte': 1.0,
      'KB': 0.001,
      'MB': 0.000001,
      'GB': 1e-9,
      'TB': 1e-12,
      'bit': 8.0,
    },
  };

  // Temperature conversion (special case - not linear)
  final Map<String, List<String>> _temperatureUnits = {
    '온도': ['°C', '°F', 'K'],
  };

  @override
  void initState() {
    super.initState();
    _updateUnits();
  }

  void _updateUnits() {
    final units = _getUnitsForCategory();
    if (!units.contains(_fromUnit)) {
      _fromUnit = units.first;
    }
    if (!units.contains(_toUnit)) {
      _toUnit = units.length > 1 ? units[1] : units.first;
    }
  }

  List<String> _getUnitsForCategory() {
    if (_selectedCategory == '온도') {
      return _temperatureUnits['온도']!;
    }
    return _units[_selectedCategory]!.keys.toList();
  }

  void _convert() {
    if (_inputValue.isEmpty || _inputValue == '.') {
      setState(() {
        _outputValue = '0';
      });
      return;
    }

    double input = double.tryParse(_inputValue) ?? 0;
    double result;

    if (_selectedCategory == '온도') {
      result = _convertTemperature(input, _fromUnit, _toUnit);
    } else {
      // Convert to base unit, then to target unit
      double baseValue = input / _units[_selectedCategory]![_fromUnit]!;
      result = baseValue * _units[_selectedCategory]![_toUnit]!;
    }

    setState(() {
      _outputValue = _formatResult(result);
    });
  }

  double _convertTemperature(double value, String from, String to) {
    // Convert to Celsius first
    double celsius;
    switch (from) {
      case '°C':
        celsius = value;
        break;
      case '°F':
        celsius = (value - 32) * 5 / 9;
        break;
      case 'K':
        celsius = value - 273.15;
        break;
      default:
        celsius = value;
    }

    // Convert from Celsius to target
    switch (to) {
      case '°C':
        return celsius;
      case '°F':
        return celsius * 9 / 5 + 32;
      case 'K':
        return celsius + 273.15;
      default:
        return celsius;
    }
  }

  String _formatResult(double result) {
    if (result.abs() < 0.0001 && result != 0) {
      return result.toStringAsExponential(6);
    }
    if (result == result.toInt()) {
      return result.toInt().toString();
    }
    return result.toStringAsFixed(6).replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
  }

  void _onNumberPressed(String number) {
    setState(() {
      if (_inputValue == '0') {
        _inputValue = number;
      } else {
        _inputValue += number;
      }
      _convert();
    });
  }

  void _onDecimalPressed() {
    setState(() {
      if (!_inputValue.contains('.')) {
        _inputValue += '.';
      }
    });
  }

  void _clear() {
    setState(() {
      _inputValue = '0';
      _outputValue = '0';
    });
  }

  void _onBackspacePressed() {
    setState(() {
      if (_inputValue.isNotEmpty && _inputValue != '0') {
        _inputValue = _inputValue.substring(0, _inputValue.length - 1);
        if (_inputValue.isEmpty) {
          _inputValue = '0';
        }
        _convert();
      }
    });
  }

  void _swapUnits() {
    setState(() {
      String temp = _fromUnit;
      _fromUnit = _toUnit;
      _toUnit = temp;

      // Swap values as well
      String tempValue = _inputValue;
      _inputValue = _outputValue;
      _outputValue = tempValue;
    });
  }

  @override
  Widget build(BuildContext context) {
    final units = _getUnitsForCategory();

    return Column(
      children: [
        // Category selector
        SizedBox(
          height: 70,
          child: ScrollConfiguration(
            behavior: ScrollConfiguration.of(context).copyWith(
              dragDevices: {
                PointerDeviceKind.touch,
                PointerDeviceKind.mouse,
              },
            ),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
              itemCount: 8,
              itemBuilder: (context, index) {
                final categories = ['길이', '면적', '부피', '온도', '무게', '속도', '시간', '데이터'];
                final category = categories[index];
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(category),
                    selected: _selectedCategory == category,
                    onSelected: (selected) {
                      setState(() {
                        _selectedCategory = category;
                        _updateUnits();
                        _inputValue = '0';
                        _outputValue = '0';
                      });
                    },
                    selectedColor: Colors.orange,
                    backgroundColor: Colors.grey.shade800,
                    labelStyle: TextStyle(
                      color: _selectedCategory == category ? Colors.white : Colors.grey.shade400,
                    ),
                  ),
                );
              },
            ),
          ),
        ),

        // Conversion area
        Expanded(
          flex: 2,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                // From unit
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.grey.shade900,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        // Dropdown
                        DropdownButton<String>(
                          value: _fromUnit,
                          dropdownColor: Colors.grey.shade800,
                          style: const TextStyle(color: Colors.white, fontSize: 14),
                          underline: Container(),
                          isExpanded: false,
                          isDense: true,
                          items: units.map((unit) {
                            return DropdownMenuItem(
                              value: unit,
                              child: Text(unit),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              _fromUnit = value!;
                              _convert();
                            });
                          },
                        ),
                        // Value
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                _inputValue,
                                style: const TextStyle(
                                  fontSize: 36,
                                  fontWeight: FontWeight.w300,
                                  color: Colors.white,
                                ),
                                maxLines: 1,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Swap button
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: IconButton(
                    icon: const Icon(Icons.swap_vert, size: 32),
                    color: Colors.orange,
                    onPressed: _swapUnits,
                  ),
                ),

                // To unit
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.grey.shade900,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        // Dropdown
                        DropdownButton<String>(
                          value: _toUnit,
                          dropdownColor: Colors.grey.shade800,
                          style: const TextStyle(color: Colors.white, fontSize: 14),
                          underline: Container(),
                          isExpanded: false,
                          isDense: true,
                          items: units.map((unit) {
                            return DropdownMenuItem(
                              value: unit,
                              child: Text(unit),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              _toUnit = value!;
                              _convert();
                            });
                          },
                        ),
                        // Value
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                _outputValue,
                                style: TextStyle(
                                  fontSize: 36,
                                  fontWeight: FontWeight.w300,
                                  color: Colors.orange.shade400,
                                ),
                                maxLines: 1,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Keypad
        Expanded(
          flex: 3,
          child: Container(
            padding: const EdgeInsets.all(4),
            child: Column(
              children: [
                // Row 1: C, ⌫
                Expanded(
                  child: Row(
                    children: [
                      _buildButton('C', Colors.grey.shade700, _clear, flex: 3),
                      _buildButton('⌫', Colors.grey.shade700, _onBackspacePressed),
                    ],
                  ),
                ),
                // Row 2: 7, 8, 9
                Expanded(
                  child: Row(
                    children: [
                      _buildButton('7', Colors.grey.shade800, () => _onNumberPressed('7')),
                      _buildButton('8', Colors.grey.shade800, () => _onNumberPressed('8')),
                      _buildButton('9', Colors.grey.shade800, () => _onNumberPressed('9')),
                    ],
                  ),
                ),
                // Row 3: 4, 5, 6
                Expanded(
                  child: Row(
                    children: [
                      _buildButton('4', Colors.grey.shade800, () => _onNumberPressed('4')),
                      _buildButton('5', Colors.grey.shade800, () => _onNumberPressed('5')),
                      _buildButton('6', Colors.grey.shade800, () => _onNumberPressed('6')),
                    ],
                  ),
                ),
                // Row 4: 1, 2, 3
                Expanded(
                  child: Row(
                    children: [
                      _buildButton('1', Colors.grey.shade800, () => _onNumberPressed('1')),
                      _buildButton('2', Colors.grey.shade800, () => _onNumberPressed('2')),
                      _buildButton('3', Colors.grey.shade800, () => _onNumberPressed('3')),
                    ],
                  ),
                ),
                // Row 5: 0, .
                Expanded(
                  child: Row(
                    children: [
                      _buildButton('0', Colors.grey.shade800, () => _onNumberPressed('0'), flex: 2),
                      _buildButton('.', Colors.grey.shade800, _onDecimalPressed),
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

  Widget _buildButton(String text, Color color, VoidCallback onPressed, {double flex = 1}) {
    return Expanded(
      flex: flex.toInt(),
      child: Padding(
        padding: const EdgeInsets.all(3.0),
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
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
}
