import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const navy = Color(0xFF0F1E46);
const gold = Color(0xFFC9A24B);
const cream = Color(0xFFFAF7F0);

void main() => runApp(MaterialApp(
      title: 'TaskFlow Jewellery',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: navy, secondary: gold),
        scaffoldBackgroundColor: cream,
        appBarTheme: const AppBarTheme(backgroundColor: navy, foregroundColor: gold),
      ),
      home: const LoginPage(),
    ));

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _user = TextEditingController();
  final _pin = TextEditingController();
  String? _error;

  // Demo login only. This is not real security.
  void _login() {
    if (_user.text.trim().toLowerCase() == 'manager' && _pin.text == '1234') {
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const HomePage()));
    } else {
      setState(() => _error = 'Wrong name or PIN');
    }
  }

  @override
  void dispose() {
    _user.dispose();
    _pin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: navy,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
            child: Column(
              children: [
                const Icon(Icons.diamond_outlined, size: 72, color: gold),
                const SizedBox(height: 8),
                const Text('TaskFlow Jewellery',
                    style: TextStyle(color: gold, fontSize: 28, fontWeight: FontWeight.bold)),
                const SizedBox(height: 24),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        TextField(
                          controller: _user,
                          decoration: const InputDecoration(labelText: 'Name'),
                        ),
                        TextField(
                          controller: _pin,
                          obscureText: true,
                          onSubmitted: (_) => _login(),
                          decoration: InputDecoration(labelText: 'PIN', errorText: _error),
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(onPressed: _login, child: const Text('Login')),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Map<String, dynamic>> _tasks = [];
  String _filter = 'Today';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('tasks');
    if (raw == null || !mounted) return;
    setState(() => _tasks = List<Map<String, dynamic>>.from(jsonDecode(raw)));
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('tasks', jsonEncode(_tasks));
  }

  String _date(DateTime d) => d.toIso8601String().substring(0, 10);

  // Today also shows older tasks that are still pending.
  bool _isToday(Map<String, dynamic> t) {
    final today = _date(DateTime.now());
    final due = t['due'] as String;
    return due == today || (due.compareTo(today) < 0 && t['done'] == false);
  }

  Color _priorityColor(String p) =>
      p == 'High' ? Colors.red : (p == 'Medium' ? Colors.orange : Colors.green);

  Future<void> _addTask() async {
    final title = TextEditingController();
    final staff = TextEditingController();
    var priority = 'Medium';
    var due = DateTime.now();

    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialog) => AlertDialog(
          title: const Text('New task'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: title, decoration: const InputDecoration(labelText: 'Task')),
                TextField(controller: staff, decoration: const InputDecoration(labelText: 'Staff name')),
                DropdownButtonFormField<String>(
                  value: priority,
                  decoration: const InputDecoration(labelText: 'Priority'),
                  items: ['Low', 'Medium', 'High']
                      .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                      .toList(),
                  onChanged: (v) => priority = v!,
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  icon: const Icon(Icons.calendar_today),
                  label: Text(_date(due)),
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: due,
                      firstDate: DateTime(2025),
                      lastDate: DateTime(2035),
                    );
                    if (picked != null) setDialog(() => due = picked);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Add')),
          ],
        ),
      ),
    );

    if (ok != true || title.text.trim().isEmpty || !mounted) return;
    setState(() => _tasks.add({
          'title': title.text.trim(),
          'staff': staff.text.trim(),
          'priority': priority,
          'due': _date(due),
          'done': false,
        }));
    _save();
  }

  Widget _stat(String label, int value, IconData icon) => Expanded(
        child: Card(
          color: navy,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              children: [
                Icon(icon, color: gold),
                Text('$value',
                    style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold)),
                Text(label, style: const TextStyle(color: gold)),
              ],
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final done = _tasks.where((t) => t['done'] == true).length;
    final shown = _tasks.where((t) {
      if (_filter == 'Today') return _isToday(t);
      if (_filter == 'Pending') return t['done'] == false;
      if (_filter == 'Done') return t['done'] == true;
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
            onPressed: () => Navigator.of(context)
                .pushReplacement(MaterialPageRoute(builder: (_) => const LoginPage())),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: gold,
        foregroundColor: navy,
        onPressed: _addTask,
        icon: const Icon(Icons.add),
        label: const Text('Add task'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
            children: [
              Row(children: [
                _stat('Total', _tasks.length, Icons.list_alt),
                _stat('Pending', _tasks.length - done, Icons.schedule),
                _stat('Done', done, Icons.check_circle_outline),
              ]),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: ['Today', 'Pending', 'Done', 'All']
                    .map((f) => ChoiceChip(
                          label: Text(f),
                          selected: _filter == f,
                          onSelected: (_) => setState(() => _filter = f),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 12),
              if (shown.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(40),
                  child: Center(child: Text('No tasks here')),
                ),
              ...shown.map((t) => Card(
                    child: ListTile(
                      leading: Checkbox(
                        value: t['done'] as bool,
                        onChanged: (v) {
                          setState(() => t['done'] = v);
                          _save();
                        },
                      ),
                      title: Text(t['title'] as String),
                      subtitle: Text(
                        '${t['staff'] == '' ? 'No staff' : t['staff']} • ${t['due']} • ${t['priority']}',
                        style: TextStyle(color: _priorityColor(t['priority'] as String)),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () {
                          setState(() => _tasks.remove(t));
                          _save();
                        },
                      ),
                    ),
                  )),
            ],
          ),
        ),
      ),
    );
  }
}
