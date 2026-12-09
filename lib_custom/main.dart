import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.deepOrange, useMaterial3: true),
      home: const AsosiyOyna(),
    ));

class AsosiyOyna extends StatefulWidget {
  const AsosiyOyna({super.key});
  @override
  State<AsosiyOyna> createState() => _AsosiyOynaState();
}

class _AsosiyOynaState extends State<AsosiyOyna> {
  int _tab = 0;
  List<Map<String, dynamic>> menyu = [], savdolar = [];
  final stollar = ['Olib ketish', '1-stol', '2-stol', '3-stol', '4-stol', '5-stol', 'VIP-1'];
  String stol = '1-stol';
  Map<String, List<Map<String, dynamic>>> savat = {};

  @override
  void initState() {
    super.initState();
    for (var s in stollar) {
      savat[s] = [];
    }
    _yuklash();
  }

  Future<void> _yuklash() async {
    final p = await SharedPreferences.getInstance();
    final m = p.getString('menyu');
    menyu = m != null
        ? List<Map<String, dynamic>>.from(jsonDecode(m))
        : [
            {'nomi': 'Shashlik (Qiyma)', 'narxi': 18000},
            {'nomi': 'Shashlik (Jaz)', 'narxi': 22000},
            {'nomi': 'Osh (1 porsiya)', 'narxi': 35000},
            {'nomi': 'Lag‘mon', 'narxi': 30000},
            {'nomi': 'Somsa', 'narxi': 10000},
            {'nomi': 'Choy', 'narxi': 5000},
            {'nomi': 'Non', 'narxi': 4000},
          ];
    final s = p.getString('savdolar');
    if (s != null) savdolar = List<Map<String, dynamic>>.from(jsonDecode(s));
    setState(() {});
  }

  Future<void> _saqlash() async {
    final p = await SharedPreferences.getInstance();
    await p.setString('menyu', jsonEncode(menyu));
    await p.setString('savdolar', jsonEncode(savdolar));
  }

  void _yopish() {
    final list = savat[stol]!;
    if (list.isEmpty) return;
    int jami = list.fold(0, (a, b) => a + (b['narxi'] as int));
    final n = DateTime.now();
    String sana = "${n.year}-${n.month.toString().padLeft(2, '0')}-${n.day.toString().padLeft(2, '0')}";
    String vaqt = "${n.hour.toString().padLeft(2, '0')}:${n.minute.toString().padLeft(2, '0')}";
    setState(() {
      savdolar.insert(0, {'stol': stol, 'summa': jami, 'sana': sana, 'vaqt': vaqt, 'taomlar': list.map((e) => e['nomi']).join(', ')});
      savat[stol] = [];
    });
    _saqlash();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: Colors.green, content: Text('$stol yopildi: $jami so‘m')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kabobchi Oka POS', style: TextStyle(fontWeight: FontWeight.bold)), backgroundColor: Colors.deepOrange.shade100),
      body: [_kassa(), _menyuOyna(), _hisobotOyna()][_tab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.point_of_sale), label: 'Kassa'),
          NavigationDestination(icon: Icon(Icons.restaurant_menu), label: 'Menyu'),
          NavigationDestination(icon: Icon(Icons.bar_chart), label: 'Hisobot'),
        ],
      ),
    );
  }

  Widget _kassa() {
    final list = savat[stol]!;
    int jami = list.fold(0, (a, b) => a + (b['narxi'] as int));
    return Column(children: [
      SizedBox(
        height: 50,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          children: stollar.map((s) {
            final band = savat[s]!.isNotEmpty;
            return Padding(
              padding: const EdgeInsets.only(right: 6),
              child: ChoiceChip(
                label: Text(band ? '$s ●' : s, style: TextStyle(color: s == stol ? Colors.white : (band ? Colors.red : Colors.black), fontWeight: FontWeight.bold)),
                selected: s == stol,
                selectedColor: Colors.deepOrange,
                onSelected: (_) => setState(() => stol = s),
              ),
            );
          }).toList(),
        ),
      ),
      Expanded(
        child: Row(children: [
          Expanded(
            flex: 3,
            child: GridView.builder(
              padding: const EdgeInsets.all(8),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 1.4, crossAxisSpacing: 8, mainAxisSpacing: 8),
              itemCount: menyu.length,
              itemBuilder: (_, i) => ElevatedButton(
                onPressed: () => setState(() => savat[stol]!.add(menyu[i])),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text(menyu[i]['nomi'], textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  Text('${menyu[i]['narxi']} so‘m', style: const TextStyle(fontSize: 12)),
                ]),
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Container(
              color: Colors.grey.shade100,
              padding: const EdgeInsets.all(8),
              child: Column(children: [
                Text(stol, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.deepOrange)),
                const Divider(),
                Expanded(
                  child: ListView.builder(
                    itemCount: list.length,
                    itemBuilder: (_, i) => Row(children: [
                      Expanded(child: Text(list[i]['nomi'], style: const TextStyle(fontSize: 12), overflow: TextOverflow.ellipsis)),
                      IconButton(icon: const Icon(Icons.remove_circle, size: 18, color: Colors.red), padding: EdgeInsets.zero, constraints: const BoxConstraints(), onPressed: () => setState(() => savat[stol]!.removeAt(i))),
                    ]),
                  ),
                ),
                const Divider(),
                Text('Jami:\n$jami so‘m', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
                const SizedBox(height: 6),
                SizedBox(width: double.infinity, child: FilledButton(onPressed: list.isEmpty ? null : _yopish, child: const Text('YOPISH'))),
              ]),
            ),
          ),
        ]),
      ),
    ]);
  }

  Widget _menyuOyna() {
    return Scaffold(
      body: ListView.builder(
        itemCount: menyu.length,
        itemBuilder: (_, i) => ListTile(
          title: Text(menyu[i]['nomi'], style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text('${menyu[i]['narxi']} so‘m'),
          trailing: Row(mainAxisSize: MainAxisSize.min, children: [
            IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () => _dialog(idx: i)),
            IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () { setState(() => menyu.removeAt(i)); _saqlash(); }),
          ]),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(onPressed: () => _dialog(), icon: const Icon(Icons.add), label: const Text('Qo‘shish')),
    );
  }

  void _dialog({int? idx}) {
    final nomC = TextEditingController(text: idx != null ? menyu[idx]['nomi'] : '');
    final narxC = TextEditingController(text: idx != null ? menyu[idx]['narxi'].toString() : '');
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(idx == null ? 'Yangi taom' : 'Tahrirlash'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: nomC, decoration: const InputDecoration(labelText: 'Nomi')),
          TextField(controller: narxC, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Narxi')),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Bekor')),
          FilledButton(
            onPressed: () {
              final n = nomC.text.trim();
              final p = int.tryParse(narxC.text.trim()) ?? 0;
              if (n.isNotEmpty && p > 0) {
                setState(() {
                  if (idx == null) {
                    menyu.add({'nomi': n, 'narxi': p});
                  } else {
                    menyu[idx] = {'nomi': n, 'narxi': p};
                  }
                });
                _saqlash();
                Navigator.pop(context);
              }
            },
            child: const Text('Saqlash'),
          ),
        ],
      ),
    );
  }

  Widget _hisobotOyna() {
    final n = DateTime.now();
    String bugun = "${n.year}-${n.month.toString().padLeft(2, '0')}-${n.day.toString().padLeft(2, '0')}";
    String oy = "${n.year}-${n.month.toString().padLeft(2, '0')}";
    int kunSum = savdolar.where((s) => s['sana'] == bugun).fold(0, (a, b) => a + (b['summa'] as int));
    int oySum = savdolar.where((s) => (s['sana'] as String).startsWith(oy)).fold(0, (a, b) => a + (b['summa'] as int));

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(children: [
        Row(children: [
          Expanded(child: Card(color: Colors.green.shade50, child: Padding(padding: const EdgeInsets.all(12), child: Column(children: [const Text('Bugungi'), Text('$kunSum so‘m', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green, fontSize: 16))])))),
          Expanded(child: Card(color: Colors.blue.shade50, child: Padding(padding: const EdgeInsets.all(12), child: Column(children: [const Text('Shu oylik'), Text('$oySum so‘m', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue, fontSize: 16))])))),
        ]),
        const Divider(),
        Expanded(
          child: ListView.builder(
            itemCount: savdolar.length,
            itemBuilder: (_, i) => ListTile(
