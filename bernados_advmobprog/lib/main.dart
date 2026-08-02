import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// The main entry point of my app that sets up the provider for theme management.
void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => ThemeModel(),
      child: const MyApp(),
    ),
  );
}

// The main root widget of my app that sets up the theme and home screen.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeModel = Provider.of<ThemeModel>(context);

    return MaterialApp(
      title: 'Emphemeral State Example',
      theme: themeModel.isDark ? ThemeData.dark() : ThemeData.light(),
      home: const MyHomePage(),
    );
  }
}

// My app state that keeps track if the dark mode is on or off.
class ThemeModel with ChangeNotifier {
  bool _isDark = false;

  bool get isDark => _isDark;

  // Change the theme mode to dark or light.
  void toggleTheme() {
    _isDark = !_isDark;
    notifyListeners();
  }
}

// The main screen widget that sets up the stateful part of my page.
class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

// Handles my button clicks, keeps track of the counter, and builds the UI.
class _MyHomePageState extends State<MyHomePage> {
  int _counter = 0;

  // Adds one to my counter and reloads the screen to show the new number.
  void _incrementCounter() {
    setState(() {
      _counter++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Emphemeral State Example'),
        actions: [
          IconButton( // This button takes me to the themescreen where I can toggle the theme.
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const MyHome()),
              );
            },
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Text('You have pushed the button this many times:'),
            Text(
              '$_counter',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _incrementCounter,
        tooltip: 'Increment',
        child: const Icon(Icons.add),
      ),
    );
  }
}

// The settings screen widget that allows me to toggle the theme of my app.
class MyHome extends StatelessWidget {
  const MyHome({super.key});

  @override
  Widget build(BuildContext context) {
    final themeModel = Provider.of<ThemeModel>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('App State Example'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Text('Toggle the theme using the switch below:'),
            const SizedBox(height: 20),
            Switch(
              value: themeModel.isDark,
              onChanged: (_) => themeModel.toggleTheme(),
            ),
            const SizedBox(height: 10),
            Text(themeModel.isDark ? 'Dark Mode is ON' : 'Light Mode is ON'), 
          ],
        ),
      ),
    );
  }
}