import 'package:material_ui/material_ui.dart';
import 'package:sqflite/sqflite.dart';

import 'repositories/visits.dart';
import 'screens/today.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MaterialApp(
      title: 'Fieldnotes',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xff006653),
          primary: const Color(0xff006653),
          surface: Colors.white,
        ),
        scaffoldBackgroundColor: const Color(0xfff4f6f3),
        inputDecorationTheme: const InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(),
        ),
      ),
      home: const Startup(),
    ),
  );
}

class Startup extends StatefulWidget {
  const Startup({super.key});
  @override
  State<Startup> createState() => _StartupState();
}

class _StartupState extends State<Startup> {
  Future<Visits> open() async =>
      Visits.open(databaseFactory, '${await getDatabasesPath()}/fieldnotes.db');
  late Future<Visits> database = open();
  @override
  Widget build(BuildContext context) => FutureBuilder<Visits>(
    future: database,
    builder: (context, result) {
      if (result.hasData) return Today(result.requireData);
      return Scaffold(
        body: Center(
          child: result.hasError
              ? TextButton(
                  onPressed: () => setState(() => database = open()),
                  child: const Text('Cannot open local storage. Retry'),
                )
              : const CircularProgressIndicator(),
        ),
      );
    },
  );
}
