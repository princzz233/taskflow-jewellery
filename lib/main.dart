import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

const blush = Color(0xFFF8E8E8);
const ink = Color(0xFF111111);
const rose = Color(0xFFB9878C);

// Demo data: saved only on this device, passwords are not protected.
Map<String, dynamic> db = {'staff': [], 'tasks': [], 'notes': []};
List get staff => db['staff'];
List get tasks => db['tasks'];
List get notes => db['notes'];
Future<void> save() async =>
    (await SharedPreferences.getInstance()).setString('charu', jsonEncode(db));

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final raw = (await SharedPreferences.getInstance()).getString('charu');
  if (raw != null) db = jsonDecode(raw);
  runApp(MaterialApp(
    title: 'Charu Jewels',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: rose).copyWith(primary: ink),
      scaffoldBackgroundColor: blush,
      appBarTheme: const AppBarTheme(backgroundColor: blush, foregroundColor: ink),
      inputDecorationTheme: const InputDecorationTheme(filled: true, fillColor: Colors.white),
    ),
    home: const Login(),
  ));
}

Widget brand() => const Column(mainAxisSize: MainAxisSize.min, children: [
      Icon(Icons.diamond_outlined, size: 40, color: ink),
      Text('CHARU', style: TextStyle(fontSize: 34, letterSpacing: 12, fontWeight: FontWeight.w300)),
      Text('JEWELS', style: TextStyle(fontSize: 12, letterSpacing: 8)),
    ]);

Widget avatar(String? photo, String name) => CircleAvatar(
      backgroundColor: rose,
      foregroundColor: Colors.white,
      backgroundImage: photo == null ? null : MemoryImage(base64Decode(photo)),
      child: photo == null ? Text(name.isEmpty ? '?' : name[0].toUpperCase()) : null,
    );

Widget field(TextEditingController c, String label, {bool hide = false}) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(controller: c, obscureText: hide, decoration: InputDecoration(labelText: label)),
    );

void open(BuildContext context, Widget page) => Navigator.pushReplacement(
    context, MaterialPageRoute(builder: (_) => page));

void say(BuildContext context, String text) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

class Login extends StatefulWidget {
  const Login({super.key});
  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final id = TextEditingController(), pass = TextEditingController();
  final name = TextEditingController(), role = TextEditingController();
  bool signup = false;
  String? photo;

  Future<void> pick() async {
    final x = await ImagePicker()
        .pickImage(source: ImageSource.gallery, maxWidth: 300, imageQuality: 70);
    if (x == null) return;
    final bytes = await x.readAsBytes();
    if (mounted) setState(() => photo = base64Encode(bytes));
  }

  Future<void> submit() async {
    final user = id.text.trim().toLowerCase();
    if (signup) {
      if (user.isEmpty || pass.text.length < 4 || name.text.trim().isEmpty) {
        return say(context, 'Enter name, ID and a password of 4 or more characters');
      }
      if (user == 'manager' || staff.any((s) => s['id'] == user)) {
        return say(context, 'This ID is already taken');
      }
      final me = {
        'id': user, 'pass': pass.text, 'name': name.text.trim(),
        'role': role.text.trim(), 'photo': photo,
      };
      staff.add(me);
      notes.insert(0, '${me['name']} joined the team');
      await save();
      if (mounted) open(context, Home(me: me));
    } else if (user == 'manager' && pass.text == '1234') {
      open(context, const Home());
    } else {
      final found = staff.where((s) => s['id'] == user && s['pass'] == pass.text);
      if (found.isEmpty) return say(context, 'Wrong ID or password');
      open(context, Home(me: found.first));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: SizedBox(
              width: 340,
              child: Column(children: [
                brand(),
                const SizedBox(height: 32),
                if (signup) ...[
                  GestureDetector(onTap: pick, child: avatar(photo, '+')),
                  TextButton(onPressed: pick, child: const Text('Add profile photo')),
                  field(name, 'Your name'),
                  field(role, 'Your role in the team'),
                ],
                field(id, 'ID'),
                field(pass, 'Password', hide: true),
                const SizedBox(height: 8),
                FilledButton(onPressed: submit, child: Text(signup ? 'Create account' : 'Sign in')),
                TextButton(
                  onPressed: () => setState(() => signup = !signup),
                  child: Text(signup ? 'I already have an account' : 'New staff? Create account'),
                ),
              ]),
            ),
          ),
        ),
      );
}

class Home extends StatefulWidget {
  final dynamic me; // null means manager
  const Home({super.key, this.me});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int tab = 0;
  bool get boss => widget.me == null;

  Future<void> addTask() async {
    if (staff.isEmpty) return say(context, 'First ask a staff member to create an account');
    final title = TextEditingController();
    String to = staff.first['id'];
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Assign task'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          field(title, 'Task'),
          DropdownButtonFormField<String>(
            value: to,
            items: [
              for (final s in staff)
                DropdownMenuItem<String>(value: s['id'], child: Text(s['name']))
            ],
            onChanged: (v) => to = v!,
          ),
        ]),
        actions: [FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Assign'))],
      ),
    );
    if (ok != true || title.text.trim().isEmpty || !mounted) return;
    setState(() => tasks.insert(0, {'title': title.text.trim(), 'to': to, 'done': false}));
    save();
  }

  Map person(String id) => staff.firstWhere((s) => s['id'] == id);

  Widget card(Widget child) =>
      Card(color: Colors.white, margin: const EdgeInsets.only(bottom: 10), child: child);

  Widget taskTile(dynamic t) {
    final p = person(t['to']);
    return card(CheckboxListTile(
      value: t['done'],
      secondary: avatar(p['photo'], p['name']),
      title: Text(t['title']),
      subtitle: Text('${p['name']} · ${t['done'] ? 'Done' : 'Pending'}'),
      onChanged: (v) {
        setState(() {
          t['done'] = v;
          if (!boss && v == true) notes.insert(0, '${p['name']} completed: ${t['title']}');
        });
        save();
      },
    ));
  }

  @override
  Widget build(BuildContext context) {
    final mine = [for (final t in tasks) if (boss || t['to'] == widget.me['id']) t];
    final pages = <List<Widget>>[
      [for (final t in mine) taskTile(t)],
      [
        for (final s in boss ? staff : [widget.me])
          card(ListTile(
            leading: avatar(s['photo'], s['name']),
            title: Text(s['name']),
            subtitle: Text('${s['role']}'),
          ))
      ],
      if (boss) [for (final n in notes) card(ListTile(leading: const Icon(Icons.notifications_none), title: Text(n)))],
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(boss ? 'CHARU · Manager' : 'Hello, ${widget.me['name']}'),
        actions: [IconButton(icon: const Icon(Icons.logout), onPressed: () => open(context, const Login()))],
      ),
      body: Center(
        child: SizedBox(
          width: 640,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
            children: pages[tab].isEmpty
                ? [const Padding(padding: EdgeInsets.all(48), child: Center(child: Text('Nothing here yet')))]
                : pages[tab],
          ),
        ),
      ),
      floatingActionButton: boss && tab == 0
          ? FloatingActionButton.extended(
              backgroundColor: ink, foregroundColor: Colors.white,
              onPressed: addTask, label: const Text('Assign task'), icon: const Icon(Icons.add))
          : null,
      bottomNavigationBar: NavigationBar(
        backgroundColor: Colors.white,
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        destinations: [
          const NavigationDestination(icon: Icon(Icons.checklist), label: 'Tasks'),
          NavigationDestination(icon: const Icon(Icons.people_outline), label: boss ? 'Team' : 'Profile'),
          if (boss)
            NavigationDestination(
              icon: Badge(isLabelVisible: notes.isNotEmpty, label: Text('${notes.length}'), child: const Icon(Icons.notifications_none)),
              label: 'Alerts'),
        ],
      ),
    );
  }
}
