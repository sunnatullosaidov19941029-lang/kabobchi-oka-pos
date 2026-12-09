import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const KabobchiOkaApp());

class KabobchiOkaApp extends StatelessWidget {
  const KabobchiOkaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Kabobchi Oka POS',
      theme: ThemeData(colorSchemeSeed: Colors.deepOrange, useMaterial3: true),
      home: const AsosiyOyna(),
    );
  }
}

class Taom {
  String id, nomi;
  int narxi;
  Taom({required this.id, required this.nomi, required this.narxi});
  Map<String, dynamic> toJson() => {'id': id, 'nomi': nomi, 'narxi': narxi};
  factory Taom.fromJson(Map<String, dynamic> j) => Taom(id: j['id'], nomi: j['nomi'], narxi: j['narxi']);
}

class Savdo {
  final String stol, sana, vaqt;
  final int summa;
  final List<String> taomlar;
  Savdo({required this.stol, required this.summa, required this.sana, required this.vaqt, required this.taomlar});
  Map<String, dynamic> toJson() => {'stol': stol, 'summa': summa, 'sana': sana, 'vaqt': vaqt, 'taomlar': taomlar};
  factory Savdo.fromJson(Map<String, dynamic> j) => Savdo(stol: j['stol'], summa: j['summa'], sana: j['sana'], vaqt: j['vaqt'], taomlar: List<String>.from(j['taomlar']));
}

class AsosiyOyna extends StatefulWidget {
  const AsosiyOyna({super.key});
  @override
  State<AsosiyOyna> createState() => _AsosiyOynaState();
}

class _AsosiyOynaState extends State<AsosiyOyna> {
  int _index = 0;
  List<Taom> menyu = [];
  List<Savdo> savdolar = [];
  final stollar = ['Olib ketish', '1-stol', '2-stol', '3-stol', '4-stol', '5-stol', 'VIP-1'];
  String tanlanganStol = '1-stol';
  Map<String, List<Taom>> savatchalar = {};

  @override
  void initState() {
    super.initState();
    for (var s in stollar) {
      savatchalar[s] = [];
    }
    _yuklash();
  }

  Future<void> _yuklash() async {
    final p = await SharedPreferences.getInstance();
    final m = p.getString('menyu');
    if (m != null) {
      menyu = (jsonDecode(m) as List).map((e) => Taom.fromJson(e)).toList();
    } else {
      menyu = [
        Taom(id: '1', nomi: 'Shashlik (Qiyma)', narxi: 18000),
        Taom(id: '2', nomi: 'Shashlik (Jaz)', narxi: 22000),
        Taom(id: '3', nomi: 'Osh (1 porsiya)', narxi: 35000),
        Taom(id: '4', nomi: 'Lag‘mon', narxi: 30000),
        Taom(id: '5', nomi: 'Somsa', narxi: 10000),
        Taom(id: '6', nomi: 'Choy', narxi: 5000),
        Taom(id: '7', nomi: 'Non', narxi: 4000),
      ];
      _saqlashMenyu();
    }
    final s = p.getString('savdolar');
    if (s != null) {
      savdolar = (jsonDecode(s) as List).map((e) => Savdo.fromJson(e)).toList();
    }
    setState(() {});
  }

  Future<void> _saqlashMenyu() async {
    final p = await SharedPreferences.getInstance();
    await p.setString('menyu', jsonEncode(menyu.map((e) => e.toJson()).toList()));
  }

  Future<void> _saqlashSavdo() async {
    final p = await SharedPreferences.getInstance();
    await p.setString('savdolar', jsonEncode(savdolar.map((e) => e.toJson()).toList()));
  }

  void _yopish() {
    final list = savatchalar[tanlanganStol] ?? [];
    if (list.isEmpty) return;
    int jami = list.fold(0, (sum, item) => sum + item.narxi);
    final now = DateTime.now();
    String sana = "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
    String vaqt = "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}";

    setState(() {
      savdolar.insert(0, Savdo(stol: tanlanganStol, summa: jami, sana: sana, vaqt: vaqt, taomlar: list.map((e) => e.nomi).toList()));
      savatchalar[tanlanganStol] = [];
    });
    _saqlashSavdo();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: Colors.green, content: Text('$tanlanganStol yopildi: $jami so‘m')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kabobchi Oka POS', style: TextStyle(fontWeight: FontWeight.bold)), backgroundColor: Colors.deepOrange.shade100),
      body: [_kassa(), _menyuOyna(), _hisobotOyna()][_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.point_of_sale), label: 'Kassa'),
          NavigationDestination(icon: Icon(Icons.restaurant_menu), label: 'Menyu'),
          NavigationDestination(icon: Icon(Icons.bar_chart), label: 'Hisobot'),
        ],
      ),
    );
  }

  Widget _kassa() {
    final list = savatchalar[tanlanganStol] ?? [];
    int jami = list.fold(0, (sum, i) => sum + i.narxi);
    return Column(
      children: [
        SizedBox(
          height: 52,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            children: stollar.map((s) {
              final band = (savatchalar[s] ?? []).isNotEmpty;
              final sel = s == tanlanganStol;
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  label: Text(band ? '$s ●' : s, style: TextStyle(color: sel ? Colors.white : (band ? Colors.red : Colors.black), fontWeight: FontWeight.bold)),
                  selected: sel,
                  selectedColor: Colors.deepOrange,
                  onSelected: (_) => setState(() => tanlanganStol = s),
                ),
              );
            }).toList(),
          ),
        ),
        Expanded(
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: GridView.builder(
                  padding: const EdgeInsets.all(8),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 1.4, crossAxisSpacing: 8, mainAxisSpacing: 8),
                  itemCount: menyu.length,
                  itemBuilder: (_, i) {
                    final t = menyu[i];
                    return ElevatedButton(
                      onPressed: () => setState(() => savatchalar[tanlanganStol]!.add(t)),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(t.nomi, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          Text('${t.narxi} so‘m', style: const TextStyle(fontSize: 12)),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Expanded(
                flex: 2,
                child: Container(
                  color: Colors.grey.shade100,
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    children: [
                      Text(tanlanganStol, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.deepOrange)),
                      const Divider(),
                      Expanded(
                        child: ListView.builder(
                          itemCount: list.length,
                          itemBuilder: (_, i) => Row(
                            children: [
                              Expanded(child: Text(list[i].nomi, style: const TextStyle(fontSize: 12), overflow: TextOverflow.ellipsis)),
                              IconButton(
                                icon: const Icon(Icons.remove_circle, size: 18, color: Colors.red),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                onPressed: () => setState(() => savatchalar[tanlanganStol]!.removeAt(i)),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const Divider(),
                      Text('Jami:\n$jami so‘m', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
                      const SizedBox(height: 6),
                      SizedBox(width: double.infinity, child: FilledButton(onPressed: list.isEmpty ? null : _yopish, child: const Text('YOPISH'))),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _menyuOyna() {
    return Scaffold(
      body: ListView.builder(
        itemCount: menyu.length,
        itemBuilder: (_, i) {
          final t = menyu[i];
          return ListTile(
            title: Text(t.nomi, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('${t.narxi} so‘m'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () => _dialog(taom: t, idx: i)),
                IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () { setState(() => menyu.removeAt(i)); _saqlashMenyu(); }),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(onPressed: () => _dialog(), icon: const Icon(Icons.add), label: const Text('Qo‘shish')),
    );
  }

  void _dialog({Taom? taom, int? idx}) {
    final nomC = TextEditingController(text: taom?.nomi ?? '');
    final narxC = TextEditingController(text: taom?.narxi.toString() ?? '');
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(taom == null ? 'Yangi taom' : 'Tahrirlash'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
