import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

// 1. HARDCODED COLORS: Allows us to use 'const' everywhere below
const Color cBlue = Color(0xFF1E88E5);     // Matches Colors.blue.shade600
const Color cDarkBlue = Color(0xFF0D47A1); // Matches Colors.blue.shade900
const Color cBlack = Colors.black;

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  runApp(const MaterialApp(debugShowCheckedModeBanner: false, home: ToDoList()));
}

class ToDoList extends StatefulWidget {
  const ToDoList({super.key});
  @override
  State<ToDoList> createState() => _ToDoListState();
}

class _ToDoListState extends State<ToDoList> {
  // 2. SHORTENED VARIABLES: Saves a tiny bit of memory/compilation time
  final TextEditingController _c = TextEditingController();
  List<Map<String, dynamic>> _list = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _load() async {
    final prefs = await SharedPreferences.getInstance();
    // Use a single letter 'd' for the storage key to save bytes
    final data = prefs.getString('d');
    if (data != null) setState(() => _list = List.from(jsonDecode(data)));
  }

  void _save() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString('d', jsonEncode(_list));
  }

  void _add() {
    if (_c.text.isEmpty) return;
    setState(() {
      final now = DateTime.now().toString();
      _list.insert(0, {
        't': _c.text, // 't' for text
        'm': "${now.substring(11, 16)}, ${now.substring(0, 10)}" // 'm' for time
      });
    });
    _c.clear();
    _save();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        systemNavigationBarColor: Colors.transparent,
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: cBlue,
        extendBody: true,
        appBar: AppBar(
          backgroundColor: cBlack,
          title: const Text('To-Do', style: TextStyle(color: cBlue)), // Now const!
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.all(16), // Now const!
              child: Column(
                children: [
                  TextField(
                    controller: _c,
                    style: const TextStyle(color: cBlue), // Now const!
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: cBlack,
                      hintText: "Add task...",
                      hintStyle: const TextStyle(color: cDarkBlue), // Now const!
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                    ),
                    onSubmitted: (_) => _add(),
                  ),
                  const SizedBox(height: 20), // Now const!
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(), // Now const!
                    itemCount: _list.length,
                    itemBuilder: (context, i) => Card(
                      color: cBlack,
                      child: ListTile(
                        // Text styles are now const, drastically reducing rebuild cost
                        title: Text(_list[i]['t'], style: const TextStyle(color: cBlue, fontWeight: FontWeight.bold)),
                        subtitle: Text(_list[i]['m'], style: const TextStyle(color: cDarkBlue, fontSize: 12)),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: cBlue), // Now const!
                          onPressed: () {
                            setState(() => _list.removeAt(i));
                            _save();
                          },
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 100), // Now const!
                ],
              ),
            ),
          ),
        ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: cBlack,
          onPressed: _add,
          child: const Icon(Icons.add, color: cBlue), // Now const!
        ),
      ),
    );
  }
}