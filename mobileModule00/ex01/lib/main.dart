import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ex01',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const String _initialText = 'A simple text';
  static const String _helloText = 'Hello World!';

  bool _isHello = false;

  void _onButtonPressed() {
    debugPrint('Button pressed');
    setState(() {
      _isHello = !_isHello;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          // Center gives the scroll view "loose" limits (0..height of the area),
          // so a short content stays in the middle and a long one scrolls
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _isHello ? _helloText : _initialText,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(
                  height: 24,
                ), //empty space between text and button
                ElevatedButton(
                  onPressed: _onButtonPressed, // w/o "()" - pointer on function
                  child: const Text('Click me'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
