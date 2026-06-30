import 'package:flutter/material.dart';
import 'package:math_expressions/math_expressions.dart';
import 'package:ml_linalg/matrix.dart';
import 'package:ml_linalg/decomposition.dart';
import 'dart:math' as math;

void main() {
  runApp(const CalculatorApp());
}

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Pro Calculator',
      theme: ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blueAccent,
          brightness: Brightness.dark,
        ),
      ),
      home: const MainNavigation(),
    );
  }
}

class MainNavigation extends StatelessWidget {
  const MainNavigation({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Pro Calculator'),
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'Standard', icon: Icon(Icons.calculate)),
              Tab(text: 'Scientific', icon: Icon(Icons.science)),
              Tab(text: 'Matrix', icon: Icon(Icons.grid_4x4)),
              Tab(text: 'Stats', icon: Icon(Icons.bar_chart)),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            StandardCalculator(),
            ScientificCalculator(),
            MatrixCalculator(),
            StatsCalculator(),
          ],
        ),
      ),
    );
  }
}

// --- SHARED COMPONENTS ---

class CalcButton extends StatelessWidget {
  final String text;
  final Color color;
  final Color textColor;
  final VoidCallback onTap;
  final double fontSize;

  const CalcButton({
    super.key,
    required this.text,
    required this.color,
    required this.textColor,
    required this.onTap,
    this.fontSize = 20,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Center(
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: textColor,
              fontSize: fontSize,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}

// --- STANDARD CALCULATOR ---

class StandardCalculator extends StatefulWidget {
  const StandardCalculator({super.key});

  @override
  State<StandardCalculator> createState() => _StandardCalculatorState();
}

class _StandardCalculatorState extends State<StandardCalculator> {
  String userInput = '';
  String result = '0';

  final List<String> buttons = [
    'AC', 'DEL', '%', '÷',
    '7', '8', '9', '×',
    '4', '5', '6', '-',
    '1', '2', '3', '+',
    '0', '.', 'Ans', '=',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          flex: 2,
          child: _buildDisplay(),
        ),
        Expanded(
          flex: 5,
          child: Container(
            padding: const EdgeInsets.all(12),
            color: const Color(0xFF1E1E1E),
            child: GridView.builder(
              itemCount: buttons.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
              ),
              itemBuilder: (context, index) {
                final btn = buttons[index];
                return CalcButton(
                  text: btn,
                  color: _getBtnColor(btn),
                  textColor: _getTextColor(btn),
                  onTap: () => _onTapped(btn),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDisplay() {
    return Container(
      padding: const EdgeInsets.all(24),
      alignment: Alignment.bottomRight,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(userInput, style: const TextStyle(fontSize: 24, color: Colors.white70)),
          Text(result, style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  void _calculate({bool isFinal = false}) {
    if (userInput.isEmpty) {
      result = '0';
      return;
    }
    try {
      String finalInput = userInput.replaceAll('×', '*').replaceAll('÷', '/');
      final p = GrammarParser();
      Expression exp = p.parse(finalInput);
      double eval = exp.evaluate(EvaluationType.REAL, ContextModel());
      result = eval.toStringAsFixed(eval == eval.toInt() ? 0 : 4);
      // Remove trailing zeros if not an integer but ends in .0
      if (result.contains('.') && result.endsWith('0')) {
        result = result.replaceAll(RegExp(r'0*$'), '').replaceAll(RegExp(r'\.$'), '');
      }
    } catch (e) {
      if (isFinal) result = 'Error';
    }
  }

  void _onTapped(String btn) {
    setState(() {
      if (btn == 'AC') {
        userInput = '';
        result = '0';
      } else if (btn == 'DEL') {
        if (userInput.isNotEmpty) userInput = userInput.substring(0, userInput.length - 1);
        _calculate();
      } else if (btn == '=') {
        _calculate(isFinal: true);
        if (result != 'Error') {
          userInput = result;
          result = '';
        }
      } else if (btn == 'Ans') {
        // Use a temp variable for result because _calculate might change it
        String lastResult = result == '' || result == '0' ? userInput : result;
        userInput += lastResult;
        _calculate();
      } else {
        userInput += btn;
        _calculate();
      }
    });
  }

  Color _getBtnColor(String t) {
    if (t == 'AC' || t == 'DEL' || t == '%') return Colors.grey[400]!;
    if (['÷', '×', '-', '+', '='].contains(t)) return Colors.blueAccent;
    return Colors.grey[850]!;
  }

  Color _getTextColor(String t) {
    return (['AC', 'DEL', '%'].contains(t)) ? Colors.black : Colors.white;
  }
}

// --- SCIENTIFIC CALCULATOR ---

class ScientificCalculator extends StatefulWidget {
  const ScientificCalculator({super.key});

  @override
  State<ScientificCalculator> createState() => _ScientificCalculatorState();
}

class _ScientificCalculatorState extends State<ScientificCalculator> {
  String userInput = '';
  String result = '0';
  bool isRadian = true;

  final List<String> buttons = [
    'sin', 'cos', 'tan', 'log', 'AC',
    'sinh', 'cosh', 'tanh', 'ln', 'DEL',
    'nCr', 'nPr', '^', 'sqrt', 'π',
    '7', '8', '9', '/', '(',
    '4', '5', '6', '*', ')',
    '1', '2', '3', '-', '=',
    '0', '.', 'Ans', '+', 'e',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Deg'),
            Switch(
                value: isRadian,
                onChanged: (v) => setState(() => isRadian = v),
                activeThumbColor: Colors.blueAccent),
            const Text('Rad'),
          ],
        ),
        Expanded(flex: 2, child: _buildDisplay()),
        Expanded(
          flex: 8,
          child: Container(
            padding: const EdgeInsets.all(4),
            color: const Color(0xFF121212),
            child: GridView.builder(
              itemCount: buttons.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 5,
                childAspectRatio: 1.2,
                mainAxisSpacing: 4,
                crossAxisSpacing: 4,
              ),
              itemBuilder: (context, index) {
                final btn = buttons[index];
                return CalcButton(
                  text: btn,
                  fontSize: 14,
                  color: _getBtnColor(btn),
                  textColor: Colors.white,
                  onTap: () => _onTapped(btn),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDisplay() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      alignment: Alignment.centerRight,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Text(userInput, style: const TextStyle(fontSize: 20, color: Colors.white70))),
          Text(result, style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  void _onTapped(String btn) {
    setState(() {
      if (btn == 'AC') {
        userInput = '';
        result = '0';
      } else if (btn == 'DEL') {
        if (userInput.isNotEmpty) userInput = userInput.substring(0, userInput.length - 1);
      } else if (btn == '=') {
        _calculate();
      } else if (btn == 'π') {
        userInput += '3.14159';
      } else if (btn == 'e') {
        userInput += '2.71828';
      } else if (btn == 'Ans') {
        userInput += result;
      } else if (['sin', 'cos', 'tan', 'sinh', 'cosh', 'tanh', 'log', 'ln', 'sqrt', 'nCr', 'nPr'].contains(btn)) {
        userInput += '$btn(';
      } else {
        userInput += btn;
      }
    });
  }

  double _factorial(double n) {
    if (n < 0) return double.nan;
    if (n == 0) return 1;
    double res = 1;
    for (int i = 1; i <= n.toInt(); i++) {
      res *= i;
    }
    return res;
  }

  double _nCr(double n, double r) {
    if (r > n) return 0;
    return _factorial(n) / (_factorial(r) * _factorial(n - r));
  }

  double _nPr(double n, double r) {
    if (r > n) return 0;
    return _factorial(n) / _factorial(n - r);
  }

  void _calculate() {
    try {
      String finalInput = userInput;
      
      // Basic replacements
      finalInput = finalInput.replaceAll('×', '*').replaceAll('÷', '/');
      
      // Handle nCr: nCr(10,3)
      finalInput = finalInput.replaceAllMapped(RegExp(r'nCr\((\d+),(\d+)\)'), (m) => _nCr(double.parse(m[1]!), double.parse(m[2]!)).toString());
      // Handle nPr: nPr(10,3)
      finalInput = finalInput.replaceAllMapped(RegExp(r'nPr\((\d+),(\d+)\)'), (m) => _nPr(double.parse(m[1]!), double.parse(m[2]!)).toString());

      // Handle hyperbolic functions
      finalInput = finalInput.replaceAllMapped(RegExp(r'sinh\(([^)]+)\)'), (m) => '( (e^(${m[1]}) - e^(-(${m[1]}))) / 2 )');
      finalInput = finalInput.replaceAllMapped(RegExp(r'cosh\(([^)]+)\)'), (m) => '( (e^(${m[1]}) + e^(-(${m[1]}))) / 2 )');
      finalInput = finalInput.replaceAllMapped(RegExp(r'tanh\(([^)]+)\)'), (m) => '( (e^(${m[1]}) - e^(-(${m[1]}))) / (e^(${m[1]}) + e^(-(${m[1]}))) )');

      // Degree to Radian conversion if selected
      if (!isRadian) {
        finalInput = finalInput.replaceAllMapped(RegExp(r'(sin|cos|tan)\(([^)]+)\)'), (m) {
          double val = double.parse(m[2]!) * (math.pi / 180);
          return '${m[1]}($val)';
        });
      }

      final p = GrammarParser();
      Expression exp = p.parse(finalInput);
      ContextModel cm = ContextModel();
      
      double eval = exp.evaluate(EvaluationType.REAL, cm);
      result = eval.toStringAsFixed(4).replaceAll(RegExp(r'\.0+$'), '').replaceAll(RegExp(r'\.$'), '');
    } catch (e) {
      result = 'Error';
    }
  }

  Color _getBtnColor(String t) {
    if (['sin', 'cos', 'tan', 'sinh', 'cosh', 'tanh', 'log', 'ln', 'nCr', 'nPr', '^', 'sqrt', 'π', 'e'].contains(t)) {
      return Colors.indigo;
    }
    if (t == '=') return Colors.blueAccent;
    if (t == 'AC' || t == 'DEL') return Colors.redAccent;
    if (['0', '1', '2', '3', '4', '5', '6', '7', '8', '9', '.'].contains(t)) return Colors.grey[850]!;
    return Colors.blueGrey[700]!;
  }
}

// --- MATRIX CALCULATOR ---

class MatrixCalculator extends StatefulWidget {
  const MatrixCalculator({super.key});

  @override
  State<MatrixCalculator> createState() => _MatrixCalculatorState();
}

class _MatrixCalculatorState extends State<MatrixCalculator> {
  int size = 2;
  late List<List<TextEditingController>> matrixA;
  late List<List<TextEditingController>> matrixB;
  String matrixResult = '';

  @override
  void initState() {
    super.initState();
    _initMatrices();
  }

  void _initMatrices() {
    matrixA = List.generate(size, (_) => List.generate(size, (_) => TextEditingController(text: '0')));
    matrixB = List.generate(size, (_) => List.generate(size, (_) => TextEditingController(text: '0')));
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Card(
            elevation: 4,
            margin: const EdgeInsets.only(bottom: 20),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.terminal, size: 18, color: Colors.blueAccent),
                      SizedBox(width: 8),
                      Text('Result', style: TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const Divider(),
                  SizedBox(
                    width: double.infinity,
                    child: Text(
                      matrixResult.isEmpty ? 'Perform an operation to see results' : matrixResult,
                      style: const TextStyle(fontFamily: 'monospace', fontSize: 14),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Size: '),
              DropdownButton<int>(
                value: size,
                items: [2, 3, 4].map((e) => DropdownMenuItem(value: e, child: Text('${e}x$e'))).toList(),
                onChanged: (v) {
                  setState(() {
                    size = v!;
                    _initMatrices();
                  });
                },
              ),
            ],
          ),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 10,
            children: [
              ElevatedButton(onPressed: () => _computeMatrix('add'), child: const Text('A + B')),
              ElevatedButton(onPressed: () => _computeMatrix('sub'), child: const Text('A - B')),
              ElevatedButton(onPressed: () => _computeMatrix('mul'), child: const Text('A * B')),
              ElevatedButton(onPressed: () => _computeMatrix('det'), child: const Text('Det(A)')),
            ],
          ),
          const SizedBox(height: 20),
          const Text('Matrix A', style: TextStyle(fontWeight: FontWeight.bold)),
          _buildMatrixGrid(matrixA),
          const SizedBox(height: 20),
          const Text('Matrix B', style: TextStyle(fontWeight: FontWeight.bold)),
          _buildMatrixGrid(matrixB),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildMatrixGrid(List<List<TextEditingController>> matrix) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: size * size,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: size, childAspectRatio: 2),
      itemBuilder: (context, index) {
        int r = index ~/ size;
        int c = index % size;
        return Padding(
          padding: const EdgeInsets.all(4.0),
          child: TextField(
            controller: matrix[r][c],
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            decoration: const InputDecoration(border: OutlineInputBorder(), contentPadding: EdgeInsets.zero),
          ),
        );
      },
    );
  }

  double _calculateDeterminant(Matrix matrix) {
    if (matrix.rowCount != matrix.columnCount) return 0;
    try {
      final decomposed = matrix.decompose(Decomposition.LU);
      final uMatrix = decomposed.last;
      double det = 1.0;
      for (int i = 0; i < uMatrix.rowCount; i++) {
        det *= uMatrix.elementAt(i).elementAt(i);
      }
      return det;
    } catch (e) {
      return 0;
    }
  }

  void _computeMatrix(String op) {
    try {
      var mA = Matrix.fromList(matrixA.map((r) => r.map((c) => double.parse(c.text)).toList()).toList());
      var mB = Matrix.fromList(matrixB.map((r) => r.map((c) => double.parse(c.text)).toList()).toList());

      setState(() {
        if (op == 'add') matrixResult = (mA + mB).toString();
        if (op == 'sub') matrixResult = (mA - mB).toString();
        if (op == 'mul') matrixResult = (mA * mB).toString();
        if (op == 'det') matrixResult = _calculateDeterminant(mA).toStringAsFixed(2);
      });
    } catch (e) {
      setState(() => matrixResult = 'Error: $e');
    }
  }
}

// --- STATS CALCULATOR ---

class StatsCalculator extends StatefulWidget {
  const StatsCalculator({super.key});

  @override
  State<StatsCalculator> createState() => _StatsCalculatorState();
}

class _StatsCalculatorState extends State<StatsCalculator> {
  final TextEditingController _dataController = TextEditingController();
  String _statsResult = '';

  void _calculateStats() {
    try {
      List<double> data = _dataController.text
          .split(RegExp(r'[,\s]+'))
          .where((s) => s.isNotEmpty)
          .map((s) => double.parse(s))
          .toList();

      if (data.isEmpty) return;

      double mean = data.reduce((a, b) => a + b) / data.length;
      data.sort();
      double median = data.length % 2 == 0
          ? (data[data.length ~/ 2 - 1] + data[data.length ~/ 2]) / 2
          : data[data.length ~/ 2];

      double sumSqDiff = data.map((x) => math.pow(x - mean, 2)).reduce((a, b) => a + b).toDouble();
      double stdDev = math.sqrt(sumSqDiff / data.length);

      setState(() {
        _statsResult = 'Count: ${data.length}\n'
            'Mean: ${mean.toStringAsFixed(4)}\n'
            'Median: ${median.toStringAsFixed(4)}\n'
            'Std Dev: ${stdDev.toStringAsFixed(4)}\n'
            'Min: ${data.first}\n'
            'Max: ${data.last}';
      });
    } catch (e) {
      setState(() => _statsResult = 'Error parsing data. Use commas or spaces.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          TextField(
            controller: _dataController,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: 'Enter Data (comma or space separated)',
              hintText: 'e.g. 10, 20, 30, 40',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(onPressed: _calculateStats, child: const Text('Calculate Statistics')),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(12),
            width: double.infinity,
            decoration: BoxDecoration(color: Colors.grey[900], borderRadius: BorderRadius.circular(8)),
            child: Text(_statsResult, style: const TextStyle(fontSize: 18)),
          ),
        ],
      ),
    );
  }
}
