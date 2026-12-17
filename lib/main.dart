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
          seedColor: const Color(0xff315945),
          primary: const Color(0xff315945),
          surface: Colors.white,
        ),
        scaffoldBackgroundColor: const Color(0xfffaf9f5),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xfffaf9f5),
          surfaceTintColor: Colors.transparent,
          centerTitle: false,
          titleTextStyle: TextStyle(
            color: Color(0xff222c25),
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        dividerColor: const Color(0xffdedfd7),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
        inputDecorationTheme: const InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(10)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(10)),
            borderSide: BorderSide(color: Color(0xffc9cdc5)),
          ),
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
