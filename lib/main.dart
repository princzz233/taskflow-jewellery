import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/foundation.dart' show ValueListenable;
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

const blush = Color(0xFF0A0A0A);
const ink = Color(0xFFEDEDED);
const black = Color(0xFF0A0A0A);
const silver = Color(0xFFCFCFCF);
const rose = Color(0xFF7A7A7A);
const champagne = Color(0xFFBFC3C8);
const paper = Color(0xFF151515);
final edge = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(20), side: const BorderSide(color: Color(0x33FFFFFF)));
OutlineInputBorder ring(Color c) =>
    OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: c));

// Demo data: saved only on this device, passwords are not protected.
Map<String, dynamic> db = {'staff': [], 'tasks': [], 'notes': []};
List get staff => db['staff'];
List get tasks => db['tasks'];
List get notes => db['notes'];
const supaUrl = 'https://jklolorvlvcpmmuievck.supabase.co';
const supaKey = 'sb_publishable_8NJlG4HB8Q9et4NYzrtQNg_wJx8HyRr';
String teamCode = '';
int pending = 0; // how many sends are still running

Map<String, String> get cloudHeaders => {
      'apikey': supaKey,
      'Authorization': 'Bearer $supaKey',
      'x-team': teamCode,
      'Content-Type': 'application/json',
    };

// Loads the shared data. Returns false if offline or the team code is wrong.
Future<bool> pullCloud() async {
  try {
    final r = await http
        .get(Uri.parse('$supaUrl/rest/v1/app?id=eq.1&select=data'), headers: cloudHeaders)
        .timeout(const Duration(seconds: 8));
    if (r.statusCode != 200) return false;
    final rows = jsonDecode(r.body) as List;
    if (rows.isEmpty) return false;
    db = Map<String, dynamic>.from(rows.first['data'] as Map);
    return true;
  } catch (_) {
    return false;
  }
}

// Sends the shared data to everyone. Fails quietly when offline; local copy is kept.
Future<void> pushCloud() async {
  pending++;
  try {
    await http
        .patch(
          Uri.parse('$supaUrl/rest/v1/app?id=eq.1'),
          headers: {...cloudHeaders, 'Prefer': 'return=minimal'},
          body: jsonEncode({'data': db}),
        )
        .timeout(const Duration(seconds: 8));
  } catch (_) {} finally {
    pending--;
  }
}

Future<void> save() async {
  (await SharedPreferences.getInstance()).setString('charu', jsonEncode(db));
  pushCloud();
}

const stages = ['Design', 'CAD', 'Casting', 'Stone setting', 'Polish', 'Ready'];
String day(DateTime d) => d.toIso8601String().substring(0, 10);

Future<String?> pickPhoto() async {
  final x = await ImagePicker()
      .pickImage(source: ImageSource.gallery, maxWidth: 600, imageQuality: 60);
  return x == null ? null : base64Encode(await x.readAsBytes());
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  teamCode = prefs.getString('team') ?? '';
  final raw = prefs.getString('charu');
  if (raw != null) db = jsonDecode(raw);
  if (teamCode.isNotEmpty) await pullCloud();
  runApp(MaterialApp(
    title: 'Charu Jewels',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: rose, brightness: Brightness.dark).copyWith(primary: ink),
      scaffoldBackgroundColor: paper,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent, foregroundColor: ink, elevation: 0, scrolledUnderElevation: 0, centerTitle: true,
        titleTextStyle: TextStyle(color: ink, fontSize: 16, letterSpacing: 3, fontWeight: FontWeight.w400),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true, fillColor: const Color(0x1AFFFFFF),
        enabledBorder: ring(const Color(0x33FFFFFF)), focusedBorder: ring(rose),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: silver, foregroundColor: black,
          minimumSize: const Size(220, 50), textStyle: const TextStyle(letterSpacing: 1.5),
        ),
      ),
    ),
    home: teamCode.isEmpty ? const TeamSetup() : const Intro(),
  ));
}

final logo = base64Decode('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');

Widget brand() => ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Container(
        color: const Color(0xFFF7E9EA),
        padding: const EdgeInsets.all(12),
        child: Image.memory(logo, width: 220, fit: BoxFit.contain, filterQuality: FilterQuality.high),
      ),
    );

// Slowly floating diamonds behind the login form.
class Sparkles extends StatefulWidget {
  final Widget child;
  const Sparkles({super.key, required this.child});
  @override
  State<Sparkles> createState() => _SparklesState();
}

class _SparklesState extends State<Sparkles> {
  @override
  Widget build(BuildContext context) => ColoredBox(
        color: black,
        child: Stack(children: [
          const Positioned.fill(child: OrbBackground()),
          widget.child,
        ]),
      );
}

Widget avatar(String? photo, String name) => CircleAvatar(
      backgroundColor: rose,
      foregroundColor: black,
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

// A slowly rotating black-and-white dot sphere that leans toward the pointer.
class OrbPainter extends CustomPainter {
  final Animation<double> t;
  final ValueListenable<Offset> pointer;
  OrbPainter(this.t, this.pointer) : super(repaint: Listenable.merge([t, pointer]));

  static const palette = [Colors.white, Color(0xFFDADADA), Color(0xFF9E9E9E), Color(0xFF6B6B6B)];

  static final List<List<double>> pts = _make();
  static List<List<double>> _make() {
    final r = <List<double>>[];
    const n = 1100;
    for (var i = 0; i < n; i++) {
      final y = 1 - 2 * (i + 0.5) / n;
      final rad = math.sqrt(1 - y * y);
      final th = math.pi * (1 + math.sqrt(5)) * i;
      r.add([math.cos(th) * rad, y, math.sin(th) * rad]);
    }
    return r;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final px = pointer.value.dx, py = pointer.value.dy;
    final cx = size.width / 2 + px * size.width * 0.03;
    final cy = size.height / 2 + py * size.height * 0.03;
    final r = size.shortestSide * 0.45;
    final a = t.value * 2 * math.pi + px * 0.6;
    final ca = math.cos(a), sa = math.sin(a);
    final tilt = 0.35 + py * 0.35;
    final ct = math.cos(tilt), st = math.sin(tilt);
    for (var i = 0; i < pts.length; i++) {
      final p = pts[i];
      final x1 = p[0] * ca + p[2] * sa;
      final z1 = -p[0] * sa + p[2] * ca;
      final y2 = p[1] * ct - z1 * st;
      final z2 = p[1] * st + z1 * ct;
      final depth = (z2 + 1) / 2;
      canvas.drawCircle(
        Offset(cx + x1 * r, cy + y2 * r),
        1.0 + 1.8 * depth,
        Paint()..color = palette[i % palette.length].withOpacity(0.15 + 0.85 * depth),
      );
    }
  }

  @override
  bool shouldRepaint(OrbPainter old) => false;
}

class OrbBackground extends StatefulWidget {
  const OrbBackground({super.key});
  @override
  State<OrbBackground> createState() => _OrbBackgroundState();
}

class _OrbBackgroundState extends State<OrbBackground> with SingleTickerProviderStateMixin {
  late final AnimationController c =
      AnimationController(vsync: this, duration: const Duration(seconds: 30))..repeat();
  final p = ValueNotifier(Offset.zero);

  @override
  void dispose() {
    c.dispose();
    p.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (_, box) {
        void track(Offset o) =>
            p.value = Offset(o.dx / box.maxWidth * 2 - 1, o.dy / box.maxHeight * 2 - 1);
        return MouseRegion(
          onHover: (e) => track(e.localPosition),
          child: GestureDetector(
            onPanUpdate: (e) => track(e.localPosition),
            child: CustomPaint(size: Size.infinite, painter: OrbPainter(c, p)),
          ),
        );
      });
}

class Orb extends StatefulWidget {
  final double size;
  const Orb({super.key, this.size = 200});
  @override
  State<Orb> createState() => _OrbState();
}

class _OrbState extends State<Orb> with SingleTickerProviderStateMixin {
  late final AnimationController c =
      AnimationController(vsync: this, duration: const Duration(seconds: 24))..repeat();
  final p = ValueNotifier(Offset.zero);

  @override
  void dispose() {
    c.dispose();
    p.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
        width: widget.size,
        height: widget.size,
        child: CustomPaint(painter: OrbPainter(c, p)),
      );
}

class FlipDigit extends StatelessWidget {
  final String d;
  const FlipDigit(this.d, {super.key});
  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
        duration: const Duration(milliseconds: 450),
        transitionBuilder: (child, anim) => RotationTransition(
          turns: Tween<double>(begin: 0.5, end: 0.0).animate(anim),
          child: FadeTransition(opacity: anim, child: child),
        ),
        child: Container(
          key: ValueKey(d),
          width: 56,
          height: 80,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xFF111111),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0x33FFFFFF)),
          ),
          child: Text(d, style: const TextStyle(fontSize: 52, fontWeight: FontWeight.w300, color: Colors.white)),
        ),
      );
}

class FlipClock extends StatefulWidget {
  const FlipClock({super.key});
  @override
  State<FlipClock> createState() => _FlipClockState();
}

class _FlipClockState extends State<FlipClock> {
  late Timer timer;
  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final n = DateTime.now();
    final h = n.hour.toString().padLeft(2, '0');
    final m = n.minute.toString().padLeft(2, '0');
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        FlipDigit(h[0]),
        const SizedBox(width: 4),
        FlipDigit(h[1]),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 10),
          child: Text(':', style: TextStyle(color: Color(0xFFBFC3C8), fontSize: 36)),
        ),
        FlipDigit(m[0]),
        const SizedBox(width: 4),
        FlipDigit(m[1]),
      ]),
    );
  }
}

// Opening motion: glowing blobs, rings and sparks behind the words.
class GlowPainter extends CustomPainter {
  final double t;
  GlowPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height, m = size.shortestSide;
    final blobs = [
      [0.2 + 0.05 * math.sin(t * 6.28), 0.3, 0.45, const Color(0x55D9B978)],
      [0.8, 0.75 - 0.05 * math.cos(t * 6.28), 0.5, const Color(0x33FFFFFF)],
      [0.5 + 0.2 * math.sin(t * 6.28 * 0.5), 0.5, 0.35, const Color(0x33BFC3C8)],
    ];
    for (final b in blobs) {
      canvas.drawCircle(
        Offset((b[0] as double) * w, (b[1] as double) * h),
        (b[2] as double) * m,
        Paint()
          ..color = b[3] as Color
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 70),
      );
    }
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = const Color(0x44FFFFFF);
    for (var k = 0; k < 2; k++) {
      final rr = m * (0.3 + 0.2 * k) + t * 60;
      canvas.drawCircle(Offset(w / 2, h / 2), rr, ring..color = Color.fromRGBO(255, 255, 255, 0.25 * (1 - t)));
    }
    for (var i = 0; i < 12; i++) {
      final ang = i * 0.9 + t * 6.28 * 0.3;
      final rad = m * (0.15 + 0.05 * (i % 4));
      final pos = Offset(w / 2 + math.cos(ang) * rad, h / 2 + math.sin(ang) * rad * 0.6);
      canvas.drawCircle(
        pos,
        2.5,
        Paint()
          ..color = champagne.withOpacity(0.8)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );
    }
  }

  @override
  bool shouldRepaint(GlowPainter old) => true;
}

class Intro extends StatefulWidget {
  const Intro({super.key});
  @override
  State<Intro> createState() => _IntroState();
}

class _IntroState extends State<Intro> with SingleTickerProviderStateMixin {
  late final AnimationController c =
      AnimationController(vsync: this, duration: const Duration(seconds: 9))..forward();
  bool left = false;

  @override
  void initState() {
    super.initState();
    c.addStatusListener((st) {
      if (st == AnimationStatus.completed) go();
    });
  }

  void go() {
    if (left || !mounted) return;
    left = true;
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 700),
        pageBuilder: (_, __, ___) => const Login(),
        transitionsBuilder: (_, a, __, child) => FadeTransition(opacity: a, child: child),
      ),
    );
  }

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  Widget word(String w, double start, {bool hi = false}) {
    final f = Curves.easeOut.transform(((c.value - start) / 0.12).clamp(0.0, 1.0));
    return Opacity(
      opacity: f,
      child: Transform.translate(
        offset: Offset(0, 18 * (1 - f)),
        child: Text(
          w,
          style: TextStyle(
            fontSize: 34,
            fontWeight: hi ? FontWeight.w700 : FontWeight.w300,
            color: hi ? champagne : Colors.white,
            letterSpacing: 1,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: go,
        child: Scaffold(
          backgroundColor: black,
          body: Stack(children: [
            AnimatedBuilder(
              animation: c,
              builder: (_, __) => CustomPaint(size: Size.infinite, painter: GlowPainter(c.value)),
            ),
            Center(
              child: AnimatedBuilder(
                animation: c,
                builder: (_, __) => Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 12,
                  runSpacing: 6,
                  children: [
                    word('Everything', 0.05),
                    word('starts', 0.2),
                    word('with', 0.33),
                    word('an', 0.45),
                    word('idea.', 0.55, hi: true),
                  ],
                ),
              ),
            ),
            Positioned(
              bottom: 30,
              right: 24,
              child: TextButton(
                onPressed: go,
                child: const Text('Skip', style: TextStyle(color: Colors.white54)),
              ),
            ),
          ]),
        ),
      );
}

class TeamSetup extends StatefulWidget {
  const TeamSetup({super.key});
  @override
  State<TeamSetup> createState() => _TeamSetupState();
}

class _TeamSetupState extends State<TeamSetup> {
  final code = TextEditingController();
  bool busy = false;

  Future<void> enter() async {
    final c = code.text.trim();
    if (c.isEmpty) return;
    setState(() => busy = true);
    teamCode = c;
    final ok = await pullCloud();
    if (!mounted) return;
    if (!ok) {
      teamCode = '';
      setState(() => busy = false);
      return say(context, 'Team code galat hai, ya internet nahi hai');
    }
    (await SharedPreferences.getInstance()).setString('team', c);
    if (mounted) open(context, const Intro());
  }

  @override
  void dispose() {
    code.dispose();
    super.dispose();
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
                field(code, 'Team code'),
                const SizedBox(height: 8),
                FilledButton(
                  onPressed: busy ? null : enter,
                  child: Text(busy ? 'Connecting...' : 'Continue'),
                ),
              ]),
            ),
          ),
        ),
      );
}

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
  String honorific = 'Mr';

  Future<void> pick() async {
    final p = await pickPhoto();
    if (p != null && mounted) setState(() => photo = p);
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
        'role': role.text.trim(), 'photo': photo, 'title': honorific,
      };
      staff.add(me);
      notes.insert(0, '${me['name']} joined the team');
      await save();
      if (mounted) open(context, Welcome(line: '${me['title']} ${me['name']}', next: Home(me: me)));
    } else if (user == 'manager' && pass.text == (db['boss'] ?? '1234')) {
      open(context, const Welcome(line: 'Welcome, Manager', next: Home()));
    } else {
      final found = staff.where((s) => s['id'] == user && s['pass'] == pass.text);
      if (found.isEmpty) return say(context, 'Wrong ID or password');
      open(context, Welcome(line: '${found.first['title'] ?? ''} ${found.first['name']}'.trim(), next: Home(me: found.first)));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: blush,
        body: Sparkles(child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: Container(
              width: 380,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(color: const Color(0xCC111111), borderRadius: BorderRadius.circular(28)),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                brand(),
                const SizedBox(height: 32),
                if (signup) ...[
                  GestureDetector(onTap: pick, child: avatar(photo, '+')),
                  TextButton(onPressed: pick, child: const Text('Add profile photo')),
                  field(name, 'Your name'),
                  field(role, 'Your role in the team'),
                  DropdownButtonFormField<String>(
                    value: honorific,
                    decoration: const InputDecoration(labelText: 'Title'),
                    items: [for (final h in ['Mr', 'Mrs', 'Ms']) DropdownMenuItem(value: h, child: Text(h))],
                    onChanged: (v) => setState(() => honorific = v!),
                  ),
                  const SizedBox(height: 10),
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
        )),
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
  String filter = 'All';
  String query = '';
  Timer? poll;

  @override
  void initState() {
    super.initState();
    poll = Timer.periodic(const Duration(seconds: 5), (_) => refresh());
  }

  @override
  void dispose() {
    poll?.cancel();
    super.dispose();
  }

  String taskKey(dynamic t) => '${t['title']}|${t['to']}|${t['due']}';

  void popup(String msg) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
        content: Text(msg),
      ));

  // Pulls the latest shared data and shows a popup for anything new.
  Future<void> refresh() async {
    if (!mounted || teamCode.isEmpty || pending > 0) return;
    final oldKeys = {for (final t in tasks) taskKey(t)};
    final oldNotes = notes.length;
    final ok = await pullCloud();
    if (!ok || !mounted || pending > 0) return;
    String? msg;
    if (boss) {
      if (notes.length > oldNotes) msg = '${notes.first}';
    } else {
      final fresh = [for (final t in tasks) if (t['to'] == widget.me['id'] && !oldKeys.contains(taskKey(t))) t];
      if (fresh.isNotEmpty) msg = 'New task: ${fresh.first['title']}';
    }
    setState(() {});
    if (msg != null) popup(msg);
  }

  Future<void> addTask() async {
    if (staff.isEmpty) return say(context, 'First ask a staff member to create an account');
    final title = TextEditingController();
    String to = staff.first['id'], priority = 'Medium';
    String? design;
    var due = DateTime.now();
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, set) => AlertDialog(
          title: const Text('Assign task'),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              field(title, 'Task or order'),
              DropdownButtonFormField<String>(
                value: to,
                decoration: const InputDecoration(labelText: 'Staff'),
                items: [
                  for (final s in staff)
                    DropdownMenuItem<String>(value: s['id'], child: Text(s['name']))
                ],
                onChanged: (v) => to = v!,
              ),
              DropdownButtonFormField<String>(
                value: priority,
                decoration: const InputDecoration(labelText: 'Priority'),
                items: [
                  for (final p in ['Low', 'Medium', 'High'])
                    DropdownMenuItem(value: p, child: Text(p))
                ],
                onChanged: (v) => priority = v!,
              ),
              TextButton.icon(
                icon: const Icon(Icons.calendar_today),
                label: Text('Due ${day(due)}'),
                onPressed: () async {
                  final d = await showDatePicker(
                      context: c, initialDate: due, firstDate: DateTime(2026), lastDate: DateTime(2035));
                  if (d != null) set(() => due = d);
                },
              ),
              TextButton.icon(
                icon: const Icon(Icons.image_outlined),
                label: Text(design == null ? 'Add design photo' : 'Photo added'),
                onPressed: () async {
                  final p = await pickPhoto();
                  if (p != null) set(() => design = p);
                },
              ),
            ]),
          ),
          actions: [FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Assign'))],
        ),
      ),
    );
    if (ok != true || title.text.trim().isEmpty || !mounted) return;
    setState(() => tasks.insert(0, {
          'title': title.text.trim(), 'to': to, 'done': false,
          'priority': priority, 'due': day(due), 'design': design, 'stage': stages.first,
        }));
    save();
  }

  // Changes the manager password (target null) or one staff member's password.
  Future<void> setPassword(dynamic target) async {
    final next = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('New password for ${target == null ? 'Manager' : target['name']}'),
        content: field(next, 'New password', hide: true),
        actions: [FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Save'))],
      ),
    );
    if (ok != true || !mounted) return;
    if (next.text.length < 4) return say(context, 'Use 4 or more characters');
    if (target == null) {
      db['boss'] = next.text;
    } else {
      target['pass'] = next.text;
    }
    await save();
    if (mounted) say(context, 'Password changed');
  }

  void attend(String word) {
    final now = DateTime.now();
    final time = '${now.hour}:${now.minute.toString().padLeft(2, '0')}';
    setState(() {
      widget.me['status'] = '$word $time, ${day(now)}';
      notes.insert(0, '${widget.me['name']} ${widget.me['status']}');
    });
    save();
  }

  Future<void> editTask(dynamic t) async {
    final title = TextEditingController(text: t['title']);
    String to = t['to'], priority = t['priority'] ?? 'Medium';
    var due = DateTime.tryParse(t['due'] ?? '') ?? DateTime.now();
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, set) => AlertDialog(
          title: const Text('Edit task'),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              field(title, 'Task or order'),
              DropdownButtonFormField<String>(
                value: to,
                decoration: const InputDecoration(labelText: 'Staff'),
                items: [
                  for (final s in staff)
                    DropdownMenuItem<String>(value: s['id'], child: Text(s['name']))
                ],
                onChanged: (v) => to = v!,
              ),
              DropdownButtonFormField<String>(
                value: priority,
                decoration: const InputDecoration(labelText: 'Priority'),
                items: [
                  for (final p in ['Low', 'Medium', 'High'])
                    DropdownMenuItem(value: p, child: Text(p))
                ],
                onChanged: (v) => priority = v!,
              ),
              TextButton.icon(
                icon: const Icon(Icons.calendar_today),
                label: Text('Due ${day(due)}'),
                onPressed: () async {
                  final d = await showDatePicker(
                      context: c, initialDate: due, firstDate: DateTime(2026), lastDate: DateTime(2035));
                  if (d != null) set(() => due = d);
                },
              ),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Save')),
          ],
        ),
      ),
    );
    if (ok != true || title.text.trim().isEmpty || !mounted) return;
    setState(() {
      t['title'] = title.text.trim();
      t['to'] = to;
      t['priority'] = priority;
      t['due'] = day(due);
    });
    save();
  }

  Map person(String id) => staff.firstWhere((s) => s['id'] == id);

  Widget card(Widget child) =>
      Card(elevation: 0, shape: edge, color: const Color(0x331A1A1A), margin: const EdgeInsets.only(bottom: 10), child: child);

  Widget count(String label, int n) => Expanded(
        child: Column(children: [
          Text('$n', style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w300)),
          Text(label, style: const TextStyle(color: champagne, fontSize: 11, letterSpacing: 2)),
        ]),
      );

  Widget banner(List mine) {
    final today = day(DateTime.now());
    final done = mine.where((t) => t['done'] == true).length;
    final late = mine.where((t) => t['done'] != true && '${t['due'] ?? today}'.compareTo(today) < 0).length;
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(colors: [Color(0xFF1C1C1C), Color(0xFF2E2E2E)], begin: Alignment.topLeft, end: Alignment.bottomRight),
      ),
      child: Column(children: [
        const Icon(Icons.diamond_outlined, color: champagne),
        const SizedBox(height: 8),
        const Text('Crafted with care', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w300, letterSpacing: 2)),
        const SizedBox(height: 20),
        Row(children: [count('PENDING', mine.length - done), count('DONE', done), count('LATE', late)]),
      ]),
    );
  }

  Widget taskTile(dynamic t) {
    final p = person(t['to']);
    final String due = t['due'] ?? day(DateTime.now());
    final late = t['done'] != true && due.compareTo(day(DateTime.now())) < 0;
    return card(Column(children: [
      CheckboxListTile(
        value: t['done'],
        secondary: avatar(p['photo'], p['name']),
        title: Text(t['title']),
        subtitle: Text(
          '${p['name']} · ${t['priority'] ?? 'Medium'} · ${late ? 'LATE ' : 'Due '}$due',
          style: TextStyle(color: late ? Colors.redAccent : Colors.white70),
        ),
        onChanged: (v) {
          setState(() {
            t['done'] = v;
            if (!boss && v == true) notes.insert(0, '${p['name']} completed: ${t['title']}');
          });
          save();
        },
      ),
      Wrap(spacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
        DropdownButton<String>(
          value: t['stage'] ?? stages.first,
          items: [for (final x in stages) DropdownMenuItem(value: x, child: Text(x))],
          onChanged: (v) {
            setState(() {
              t['stage'] = v;
              if (!boss) notes.insert(0, '${p['name']}: ${t['title']} is now at $v');
            });
            save();
          },
        ),
        ActionChip(
          avatar: const Icon(Icons.event, size: 16),
          label: Text(due),
          onPressed: () async {
            final d = await showDatePicker(
                context: context,
                initialDate: DateTime.tryParse(due) ?? DateTime.now(),
                firstDate: DateTime(2026),
                lastDate: DateTime(2035));
            if (d == null) return;
            setState(() => t['due'] = day(d));
            save();
          },
        ),
        ActionChip(
          label: Text(t['priority'] ?? 'Medium'),
          onPressed: () {
            const order = ['Low', 'Medium', 'High'];
            final i = order.indexOf(t['priority'] ?? 'Medium');
            setState(() => t['priority'] = order[(i + 1) % 3]);
            save();
          },
        ),
        if (t['design'] != null)
          IconButton(
            icon: const Icon(Icons.image_outlined),
            onPressed: () => showDialog(
                context: context,
                builder: (_) => Dialog(child: Image.memory(base64Decode(t['design'])))),
          ),
        if (boss)
          IconButton(
            tooltip: 'Edit',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => editTask(t),
          ),
          if (boss)
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () {
              setState(() => tasks.remove(t));
              save();
            },
          ),
      ]),
    ]));
  }

  @override
  Widget build(BuildContext context) {
    final mine = [for (final t in tasks) if (boss || t['to'] == widget.me['id']) t];
    final todayStr = day(DateTime.now());
    final shown = mine.where((t) {
      final isDone = t['done'] == true;
      final isLate = !isDone && '${t['due'] ?? todayStr}'.compareTo(todayStr) < 0;
      if (!'${t['title']} ${t['priority']} ${t['staff'] ?? ''}'.toLowerCase().contains(query.toLowerCase())) return false;
      if (filter == 'Pending') return !isDone;
      if (filter == 'Done') return isDone;
      if (filter == 'Late') return isLate;
      return true;
    }).toList();
    final pages = <List<Widget>>[
      [
        const FlipClock(),
        banner(mine),
        TextField(
          onChanged: (v) => setState(() => query = v),
          decoration: const InputDecoration(hintText: 'Search task or priority', prefixIcon: Icon(Icons.search)),
        ),
        const SizedBox(height: 10),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final f in ['All', 'Pending', 'Done', 'Late'])
            ChoiceChip(
              label: Text(f),
              selected: filter == f,
              showCheckmark: false,
              onSelected: (_) => setState(() => filter = f),
            ),
        ]),
        const SizedBox(height: 12),
        for (final t in shown) taskTile(t),
        if (shown.isEmpty) const Padding(padding: EdgeInsets.all(32), child: Center(child: Text('No tasks yet', style: TextStyle(color: Colors.white)))),
      ],
      [
        for (final s in boss ? staff : [widget.me])
          card(ListTile(
            leading: avatar(s['photo'], s['name']),
            title: Text(s['name']),
            subtitle: Text('${s['role']}\n${s['status'] ?? 'Not checked in'}'),
            trailing: boss
                ? IconButton(icon: const Icon(Icons.lock_reset), onPressed: () => setPassword(s))
                : null,
          )),
        if (!boss) ...[
          FilledButton(onPressed: () => attend('Checked in'), child: const Text('Check in')),
          TextButton(style: TextButton.styleFrom(backgroundColor: Colors.transparent), onPressed: () => attend('Checked out'), child: const Text('Check out')),
        ]
      ],
      if (boss) [for (final n in notes) card(ListTile(leading: const Icon(Icons.notifications_none), title: Text(n)))],
      [GoldPage(boss: boss)],
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(boss ? 'CHARU · Manager' : 'Hello, ${widget.me['name']}'),
        actions: [IconButton(icon: const Icon(Icons.key), onPressed: () => setPassword(widget.me)), IconButton(icon: const Icon(Icons.logout), onPressed: () => open(context, const Login()))],
      ),
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(colors: [blush, paper, blush], begin: Alignment.topLeft, end: Alignment.bottomRight),
        ),
        child: Sparkles(child: Center(
        child: SizedBox(
          width: 640,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
            children: pages[tab].isEmpty
                ? [const Padding(padding: EdgeInsets.all(48), child: Center(child: Text('Nothing here yet', style: TextStyle(color: Colors.white))))]
                : pages[tab],
          ),
        ),
      ),
      )),
      floatingActionButton: boss && tab == 0
          ? FloatingActionButton.extended(
              backgroundColor: silver, foregroundColor: black,
              onPressed: addTask, label: const Text('Assign task'), icon: const Icon(Icons.add))
          : null,
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF111111),
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        destinations: [
          const NavigationDestination(icon: Icon(Icons.checklist), label: 'Tasks'),
          NavigationDestination(icon: const Icon(Icons.people_outline), label: boss ? 'Team' : 'Profile'),
          if (boss)
            NavigationDestination(
              icon: Badge(isLabelVisible: notes.isNotEmpty, label: Text('${notes.length}'), child: const Icon(Icons.notifications_none)),
              label: 'Alerts'),
          const NavigationDestination(icon: Icon(Icons.currency_rupee), label: 'Gold'),
        ],
      ),
    );
  }
}

// Indian digit grouping: 1,23,456
String inr(double v) {
  final n = v.round().toString();
  if (n.length <= 3) return n;
  var rest = n.substring(0, n.length - 3);
  final last = n.substring(n.length - 3);
  final parts = <String>[];
  while (rest.length > 2) {
    parts.insert(0, rest.substring(rest.length - 2));
    rest = rest.substring(0, rest.length - 2);
  }
  if (rest.isNotEmpty) parts.insert(0, rest);
  return '${parts.join(',')},$last';
}

// Big rupee number that counts up on open and rolls to the new value on change.
class RollingRupee extends StatefulWidget {
  final double value;
  const RollingRupee({super.key, required this.value});
  @override
  State<RollingRupee> createState() => _RollingRupeeState();
}

class _RollingRupeeState extends State<RollingRupee> with SingleTickerProviderStateMixin {
  late final AnimationController c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1800))..forward();
  double from = 0;

  @override
  void didUpdateWidget(RollingRupee old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value) {
      from = old.value;
      c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final up = widget.value >= from;
    final col = up ? const Color(0xFF4CAF50) : const Color(0xFFE53935);
    return AnimatedBuilder(
      animation: c,
      builder: (_, __) {
        final t = Curves.easeOutCubic.transform(c.value);
        final v = from + (widget.value - from) * t;
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: const LinearGradient(colors: [Color(0xFF111111), Color(0xFF262626)]),
          ),
          child: Column(children: [
            const Text('24K GOLD · PER 10 G · WITH DUTY + GST',
                style: TextStyle(color: champagne, fontSize: 11, letterSpacing: 2)),
            const SizedBox(height: 10),
            Text(
              'Rs ${inr(v)}',
              style: TextStyle(
                color: Colors.white,
                fontSize: 44,
                fontWeight: FontWeight.w300,
                shadows: [Shadow(color: col.withOpacity(0.9 * (1 - t) + 0.1), blurRadius: 24)],
              ),
            ),
            const SizedBox(height: 6),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(up ? Icons.arrow_drop_up : Icons.arrow_drop_down, color: col),
              Text(up ? 'Up' : 'Down', style: TextStyle(color: col)),
            ]),
          ]),
        );
      },
    );
  }
}

class GoldPage extends StatefulWidget {
  final bool boss;
  const GoldPage({super.key, required this.boss});
  @override
  State<GoldPage> createState() => _GoldPageState();
}

class _GoldPageState extends State<GoldPage> {
  double? world; // 24K international rate, rupees per gram
  String status = 'Loading...';
  final weight = TextEditingController();
  final making = TextEditingController(text: '12');
  final shop = TextEditingController(text: '${db['rate'] ?? ''}');
  final duty = TextEditingController(text: '${db['duty'] ?? 6}');
  double get dutyPct => (db['duty'] as num?)?.toDouble() ?? 6;
  String get dutyText => '${dutyPct.toStringAsFixed(dutyPct % 1 == 0 ? 0 : 1)}%';

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final g = await http.get(Uri.parse('https://api.gold-api.com/price/XAU'));
      final f = await http.get(Uri.parse('https://open.er-api.com/v6/latest/USD'));
      final usd = (jsonDecode(g.body)['price'] as num).toDouble();
      final inr = (jsonDecode(f.body)['rates']['INR'] as num).toDouble();
      final now = DateTime.now();
      if (!mounted) return;
      setState(() {
        world = usd * inr / 31.1035;
        status = 'Updated ${now.hour}:${now.minute.toString().padLeft(2, '0')}';
      });
    } catch (_) {
      if (mounted) setState(() => status = 'Rate not available. Check internet and refresh.');
    }
  }

  String money(double v) => 'Rs ${inr(v)}';

  Widget line(String a, String b) => ListTile(title: Text(a), trailing: Text(b, style: const TextStyle(fontSize: 16)));

  Widget number(TextEditingController c, String label) => Padding(
        padding: const EdgeInsets.all(8),
        child: TextField(
          controller: c,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(labelText: label),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final rate = (db['rate'] as num?)?.toDouble();
    final used = rate ?? (world == null ? null : world! * 22 / 24 * (1 + dutyPct / 100));
    final gold = (double.tryParse(weight.text) ?? 0) * (used ?? 0);
    final charge = gold * (double.tryParse(making.text) ?? 0) / 100;
    final gst = (gold + charge) * 0.03;
    return Column(children: [
      if (world != null)
        RollingRupee(value: world! * 10 * (1 + dutyPct / 100) * 1.03),
      Card(elevation: 0, shape: edge, color: const Color(0x331A1A1A), child: Column(children: [
        ListTile(
          title: const Text('International gold rate (10 g)'),
          subtitle: Text('$status\nWithout import duty and GST. Not the shop rate.'),
          trailing: IconButton(icon: const Icon(Icons.refresh), onPressed: load),
        ),
        if (world != null) line('24K per 10 g, with $dutyText duty + 3% GST', money(world! * 10 * (1 + dutyPct / 100) * 1.03)),
        if (world != null) line('22K per 10 g, with $dutyText duty + 3% GST', money(world! * 10 * 22 / 24 * (1 + dutyPct / 100) * 1.03)),
      ])),
      Card(elevation: 0, shape: edge, color: const Color(0x331A1A1A), child: Column(children: [
        line("Today's shop rate (1 g)", rate == null ? 'Not set' : money(rate)),
        if (widget.boss) number(shop, 'Set shop rate per gram'),
        if (widget.boss) number(duty, 'Import duty % (default 6)'),
        if (widget.boss)
          TextButton(
            onPressed: () {
              final v = double.tryParse(shop.text);
              if (v == null) return;
              setState(() {
                db['rate'] = v;
                db['duty'] = double.tryParse(duty.text) ?? 6;
              });
              save();
            },
            child: const Text('Save rate'),
          ),
      ])),
      Card(elevation: 0, shape: edge, color: const Color(0x331A1A1A), child: Column(children: [
        ListTile(title: const Text('Price estimate'), subtitle: Text(rate == null ? 'Shop rate not set, so using international 22K. Actual price will be higher.' : 'Uses the shop rate. Stones not included.')),
        number(weight, 'Gold weight in grams'),
        number(making, 'Making charge %'),
        line('Gold', money(gold)),
        line('Making', money(charge)),
        line('GST 3%', money(gst)),
        line('Total', money(gold + charge + gst)),
      ])),
    ]);
  }
}

class Welcome extends StatefulWidget {
  final String line;
  final Widget next;
  const Welcome({super.key, required this.line, required this.next});
  @override
  State<Welcome> createState() => _WelcomeState();
}

class _WelcomeState extends State<Welcome> with SingleTickerProviderStateMixin {
  late final AnimationController c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 3000))..forward();

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 3400), () {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 600),
          pageBuilder: (_, __, ___) => widget.next,
          transitionsBuilder: (_, a, __, child) => FadeTransition(opacity: a, child: child),
        ),
      );
    });
  }

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: black,
        body: Center(
          child: AnimatedBuilder(
            animation: c,
            builder: (_, __) {
              final a = Curves.easeOutCubic.transform(c.value.clamp(0.0, 1.0));
              final n = Curves.easeOutCubic.transform(((c.value - 0.45) / 0.55).clamp(0.0, 1.0));
              return Column(mainAxisSize: MainAxisSize.min, children: [
                Opacity(
                  opacity: a,
                  child: Transform.scale(
                    scale: 0.8 + 0.2 * a,
                    child: const Orb(size: 120),
                  ),
                ),
                const SizedBox(height: 24),
                Opacity(
                  opacity: a,
                  child: const Text('WELCOME',
                      style: TextStyle(color: champagne, fontSize: 14, letterSpacing: 10)),
                ),
                const SizedBox(height: 14),
                Opacity(
                  opacity: n,
                  child: Transform.translate(
                    offset: Offset(0, 24 * (1 - n)),
                    child: Text(
                      widget.line,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          color: Colors.white, fontSize: 32, fontWeight: FontWeight.w300, letterSpacing: 2),
                    ),
                  ),
                ),
              ]);
            },
          ),
        ),
      );
}
