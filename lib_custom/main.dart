import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

const String _id = "kabobci-oka-1e2c5-default-rtdb";
const String _host = "firebaseio.com";
final String dbUrl = "https://$_id.$_host";

void main() => runApp(MaterialApp(debugShowCheckedModeBanner: false, theme: ThemeData(colorSchemeSeed: Colors.deepOrange, useMaterial3: true), home: const App()));

class App extends StatefulWidget {
  const App({super.key});
  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  int _tab = 0;
  List menyu = [], savdolar = [];
  final stollar = ['Olib ketish', '1-stol', '2-stol', '3-stol', '4-stol', '5-stol', 'VIP-1'];
  String stol = '1-stol';
  Map<String, List> savat = {};
  Timer? _t;

  @override
  void initState() {
    super.initState();
    for (var s in stollar) { savat[s] = []; }
    _sync();
    _t = Timer.periodic(const Duration(seconds: 3), (_) => _sync());
  }

  @override
  void dispose() { _t?.cancel(); super.dispose(); }

  Future<void> _sync() async {
    try {
      final r = await http.get(Uri.parse('$dbUrl/pos.json'));
      if (r.statusCode == 200 && r.body != 'null') {
        final d = jsonDecode(r.body);
        setState(() {
          if (d['m'] != null) menyu = List.from(d['m']);
          if (d['s'] != null) savdolar = List.from(d['s']);
          if (d['v'] != null) {
            for (var s in stollar) { savat[s] = d['v'][s] != null ? List.from(d['v'][s]) : []; }
          }
        });
      } else if (menyu.isEmpty) {
        menyu = [
          {'n': 'Shashlik (Qiyma)', 'p': 18000}, {'n': 'Shashlik (Jaz)', 'p': 22000},
          {'n': 'Osh', 'p': 35000}, {'n': 'Lag‘mon', 'p': 30000},
          {'n': 'Somsa', 'p': 10000}, {'n': 'Choy', 'p': 5000}, {'n': 'Non', 'p': 4000}
        ];
        _push();
      }
    } catch (_) {}
  }

  Future<void> _push() async {
    setState(() {});
    await http.put(Uri.parse('$dbUrl/pos.json'), body: jsonEncode({'m': menyu, 's': savdolar, 'v': savat}));
  }

  void _yopish() {
    final l = savat[stol]!;
    if (l.isEmpty) return;
    int jami = l.fold(0, (a, b) => a + (b['p'] as int));
    final d = DateTime.now();
    String sana = "${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}";
    String vaqt = "${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}";
    savdolar.insert(0, {'st': stol, 'sum': jami, 'd': sana, 't': vaqt, 'items': l.map((e) => e['n']).join(', ')});
    savat[stol] = [];
    _push();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: Colors.green, content: Text('$stol yopildi: $jami so‘m')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kabobchi Oka Online', style: TextStyle(fontWeight: FontWeight.bold)), backgroundColor: Colors.deepOrange.shade100),
      body: [_kassa(), _menyu(), _hisobot()][_tab],
      bottomNavigationBar: NavigationBar(selectedIndex: _tab, onDestinationSelected: (i) => setState(() => _tab = i), destinations: const [
        NavigationDestination(icon: Icon(Icons.point_of_sale), label: 'Kassa'),
        NavigationDestination(icon: Icon(Icons.restaurant_menu), label: 'Menyu'),
        NavigationDestination(icon: Icon(Icons.bar_chart), label: 'Hisobot'),
      ]),
    );
  }

  Widget _kassa() {
    final l = savat[stol]!;
    int jami = l.fold(0, (a, b) => a + (b['p'] as int));
    return Column(children: [
      SizedBox(height: 50, child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.all(6), children: stollar.map((s) {
        bool band = savat[s]!.isNotEmpty;
        return Padding(padding: const EdgeInsets.only(right: 6), child: ChoiceChip(
          label: Text(band ? '$s ●' : s, style: TextStyle(color: s == stol ? Colors.white : (band ? Colors.red : Colors.black), fontWeight: FontWeight.bold)),
          selected: s == stol, selectedColor: Colors.deepOrange, onSelected: (_) => setState(() => stol = s),
        ));
      }).toList())),
      Expanded(child: Row(children: [
        Expanded(flex: 3, child: GridView.builder(
          padding: const EdgeInsets.all(8), itemCount: menyu.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 1.4, crossAxisSpacing: 8, mainAxisSpacing: 8),
          itemBuilder: (_, i) => ElevatedButton(onPressed: () { savat[stol]!.add(menyu[i]); _push(); }, child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text(menyu[i]['n'], textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            Text('${menyu[i]['p']} so‘m', style: const TextStyle(fontSize: 12)),
          ])),
        )),
        Expanded(flex: 2, child: Container(color: Colors.grey.shade100, padding: const EdgeInsets.all(8), child: Column(children: [
          Text(stol, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.deepOrange)), const Divider(),
          Expanded(child: ListView.builder(itemCount: l.length, itemBuilder: (_, i) => Row(children: [
            Expanded(child: Text(l[i]['n'], style: const TextStyle(fontSize: 12), overflow: TextOverflow.ellipsis)),
            IconButton(icon: const Icon(Icons.remove_circle, size: 18, color: Colors.red), padding: EdgeInsets.zero, constraints: const BoxConstraints(), onPressed: () { savat[stol]!.removeAt(i); _push(); }),
          ]))),
          const Divider(), Text('Jami:\n$jami so‘m', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
          const SizedBox(height: 6), SizedBox(width: double.infinity, child: FilledButton(onPressed: l.isEmpty ? null : _yopish, child: const Text('YOPISH'))),
        ]))),
      ])),
    ]);
  }

  Widget _menyu() => Scaffold(
    body: ListView.builder(itemCount: menyu.length, itemBuilder: (_, i) => ListTile(
      title: Text(menyu[i]['n'], style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: Text('${menyu[i]['p']} so‘m'),
      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
        IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () => _dlg(idx: i)),
        IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () { menyu.removeAt(i); _push(); }),
      ]),
    )),
    floatingActionButton: FloatingActionButton.extended(onPressed: () => _dlg(), icon: const Icon(Icons.add), label: const Text('Qo‘shish')),
  );

  void _dlg({int? idx}) {
    final nC = TextEditingController(text: idx != null ? menyu[idx]['n'] : '');
    final pC = TextEditingController(text: idx != null ? menyu[idx]['p'].toString() : '');
    showDialog(context: context, builder: (_) => AlertDialog(
      title: Text(idx == null ? 'Yangi taom' : 'Tahrirlash'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: nC, decoration: const InputDecoration(labelText: 'Nomi')),
        TextField(controller: pC, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Narxi')),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Bekor')),
        FilledButton(onPressed: () {
          final n = nC.text.trim(); final p = int.tryParse(pC.text.trim()) ?? 0;
          if (n.isNotEmpty && p > 0) {
            idx == null ? menyu.add({'n': n, 'p': p}) : menyu[idx] = {'n': n, 'p': p};
            _push(); Navigator.pop(context);
          }
        }, child: const Text('Saqlash')),
      ],
    ));
  }

  Widget _hisobot() {
    final d = DateTime.now();
    String bugun = "${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}";
    String oy = "${d.year}-${d.month.toString().padLeft(2, '0')}";
    int kSum = savdolar.where((s) => s['d'] == bugun).fold(0, (a, b) => a + (b['sum'] as int));
    int oSum = savdolar.where((s) => (s['d'] as String).startsWith(oy)).fold(0, (a, b) => a + (b['sum'] as int));
    return Padding(padding: const EdgeInsets.all(12), child: Column(children: [
      Row(children: [
        Expanded(child: Card(color: Colors.green.shade50, child: Padding(padding: const EdgeInsets.all(12), child: Column(children: [const Text('Bugungi'), Text('$kSum so‘m', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green, fontSize: 16))])))),
        Expanded(child: Card(color: Colors.blue.shade50, child: Padding(padding: const EdgeInsets.all(12), child: Column(children: [const Text('Shu oylik'), Text('$oSum so‘m', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue, fontSize: 16))])))),
      ]),
      const Divider(),
      Expanded(child: ListView.builder(itemCount: savdolar.length, itemBuilder: (_, i) => ListTile(
        title: Text('${savdolar[i]['st']} — ${savdolar[i]['sum']} so‘m'), subtitle: Text('${savdolar[i]['d']} ${savdolar[i]['t']} | ${savdolar[i]['items']}'),
      ))),
    ]));
  }
}
