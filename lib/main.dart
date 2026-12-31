import 'package:flutter/material.dart';

void main() => runApp(const MaterialApp(
      title: 'TaskFlow',
      debugShowCheckedModeBanner: false,
      home: TaskPage(),
    ));

class TaskPage extends StatefulWidget {
  const TaskPage({super.key});

  @override
  State<TaskPage> createState() => _TaskPageState();
}

class _TaskPageState extends State<TaskPage> {
  final _input = TextEditingController();
  final List<String> _tasks = [];
  final Set<int> _done = {};

  void _add() {
    final text = _input.text.trim();
    if (text.isEmpty) return;
    setState(() => _tasks.add(text));
    _input.clear();
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('TaskFlow Jewellery')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _input,
              onSubmitted: (_) => _add(),
              decoration: InputDecoration(
                hintText: 'New task',
                suffixIcon: IconButton(icon: const Icon(Icons.add), onPressed: _add),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _tasks.length,
              itemBuilder: (context, i) => CheckboxListTile(
                title: Text(_tasks[i]),
                value: _done.contains(i),
                onChanged: (v) => setState(() => v! ? _done.add(i) : _done.remove(i)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
