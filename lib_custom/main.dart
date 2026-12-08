import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const KabobchiOkaApp());
}

class KabobchiOkaApp extends StatelessWidget {
  const KabobchiOkaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Kabobchi Oka POS',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
        useMaterial3: true,
      ),
      home: const AsosiyOyna(),
    );
  }
}

class Taom {
  String id;
  String nomi;
  int narxi;

  Taom({required this.id, required this.nomi, required this.narxi});

  Map<String, dynamic> toJson() => {'id': id, 'nomi': nomi, 'narxi': narxi};
  factory Taom.fromJson(Map<String, dynamic> json) =>
      Taom(id: json['id'], nomi: json['nomi'], narxi: json['narxi']);
}

class SavdoTarixi {
  final String stol;
  final int summa;
  final String sana; // YYYY-MM-DD
  final String vaqt; // HH:MM
  final List<String> taomlar;

  SavdoTarixi({
    required this.stol,
    required this.summa,
    required this.sana,
    required this.vaqt,
    required this.taomlar,
  });

  Map<String, dynamic> toJson() => {
        'stol': stol,
        'summa': summa,
        'sana': sana,
        'vaqt': vaqt,
        'taomlar': taomlar,
      };

  factory SavdoTarixi.fromJson(Map<String, dynamic> json) => SavdoTarixi(
        stol: json['stol'],
        summa: json['summa'],
        sana: json['sana'],
        vaqt: json['vaqt'],
        taomlar: List<String>.from(json['taomlar']),
      );
}

class AsosiyOyna extends StatefulWidget {
  const AsosiyOyna({super.key});

  @override
  State<AsosiyOyna> createState() => _AsosiyOynaState();
}

class _AsosiyOynaState extends State<AsosiyOyna> {
  int _tanlanganBolim = 0;

  List<Taom> menyu = [];
  List<SavdoTarixi> savdolar = [];

  // Stollar ro'yxati va ularning savatchalari
  final List<String> stollar = [
    'Olib ketish',
    '1-stol',
    '2-stol',
    '3-stol',
    '4-stol',
    '5-stol',
    '6-stol',
    'VIP-1',
  ];
  String tanlanganStol = '1-stol';
  Map<String, List<Taom>> stolSavatchalari = {};

  @override
  void initState() {
    super.initState();
    for (var s in stollar) {
      stolSavatchalari[s] = [];
    }
    _malumotlarniYuklash();
  }

  Future<void> _malumotlarniYuklash() async {
    final prefs = await SharedPreferences.getInstance();

    // Menyuni yuklash
    final String? menyuJson = prefs.getString('menyu_data');
    if (menyuJson != null) {
      final List decoded = jsonDecode(menyuJson);
      setState(() {
        menyu = decoded.map((e) => Taom.fromJson(e)).toList();
      });
    } else {
      // Boshlang'ich standart menyu
      menyu = [
        Taom(id: '1', nomi: 'Shashlik (Qiyma)', narxi: 18000),
        Taom(id: '2', nomi: 'Shashlik (Jaz)', narxi: 22000),
        Taom(id: '3', nomi: 'Osh (1 porsiya)', narxi: 35000),
        Taom(id: '4', nomi: 'Lag‘mon', narxi: 30000),
        Taom(id: '5', nomi: 'Somsa', narxi: 10000),
        Taom(id: '6', nomi: 'Choy', narxi: 5000),
        Taom(id: '7', nomi: 'Non', narxi: 4000),
      ];
      _menyuniSaqlash();
    }

    // Savdolar tarixini yuklash
    final String? savdoJson = prefs.getString('savdo_data');
    if (savdoJson != null) {
      final List decoded = jsonDecode(savdoJson);
      setState(() {
        savdolar = decoded.map((e) => SavdoTarixi.fromJson(e)).toList();
      });
    }
  }

  Future<void> _menyuniSaqlash() async {
    final prefs = await SharedPreferences.getInstance();
    final String encoded = jsonEncode(menyu.map((e) => e.toJson()).toList());
    await prefs.setString('menyu_data', encoded);
  }

  Future<void> _savdolarniSaqlash() async {
    final prefs = await SharedPreferences.getInstance();
    final String encoded = jsonEncode(savdolar.map((e) => e.toJson()).toList());
    await prefs.setString('savdo_data', encoded);
  }

  // Buyurtmani yopish va hisobotga qo'shish
  void _buyurtmaniYopish() {
    final joriySavatcha = stolSavatchalari[tanlanganStol] ?? [];
    if (joriySavatcha.isEmpty) return;

    int jami = joriySavatcha.fold(0, (sum, item) => sum + item.narxi);
    final now = DateTime.now();
    String sana =
        "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
    String vaqt =
        "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}";

    setState(() {
      savdolar.insert(
        0,
        SavdoTarixi(
          stol: tanlanganStol,
          summa: jami,
          sana: sana,
          vaqt: vaqt,
          taomlar: joriySavatcha.map((e) => e.nomi).toList(),
        ),
      );
      stolSavatchalari[tanlanganStol] = [];
    });

    _savdolarniSaqlash();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.green,
        content: Text('$tanlanganStol yopildi! Summa: $jami so‘m'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bolimlar = [
      _kassaEkrani(),
      _menyuBoshqaruviEkrani(),
      _hisobotEkrani(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kabobchi Oka POS',
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.deepOrange.shade100,
      ),
      body: bolimlar[_tanlanganBolim],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tanlanganBolim,
        onDestinationSelected: (index) {
          setState(() {
            _tanlanganBolim = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.point_of_sale),
            label: 'Kassa & Stollar',
          ),
          NavigationDestination(
            icon: Icon(Icons.restaurant_menu),
            label: 'Menyu',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart),
            label: 'Hisobotlar',
          ),
        ],
      ),
    );
  }

  // 1-BO'LIM: KASSA VA STOLLAR
  Widget _kassaEkrani() {
    final joriySavatcha = stolSavatchalari[tanlanganStol] ?? [];
    int jamiSumma = joriySavatcha.fold(0, (sum, item) => sum + item.narxi);

    return Column(
      children: [
        // Stollar paneli (gorizontal)
        Container(
          height: 55,
          color: Colors.grey.shade200,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            itemCount: stollar.length,
            itemBuilder: (context, index) {
              final stol = stollar[index];
              final bandmi = (stolSavatchalari[stol] ?? []).isNotEmpty;
              final tanlanganmi = stol == tanlanganStol;

              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  label: Text(
                    bandmi ? '$stol ●' : stol,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: tanlanganmi
                          ? Colors.white
                          : (bandmi ? Colors.red : Colors.black),
                    ),
                  ),
                  selected: tanlanganmi,
                  selectedColor: Colors.deepOrange,
                  onSelected: (_) {
                    setState(() {
                      tanlanganStol = stol;
                    });
                  },
                ),
              );
            },
          ),
        ),

        // Asosiy Kassa qismi
        Expanded(
          child: Row(
            children: [
              // Chap: Taomlar
              Expanded(
                flex: 3,
                child: GridView.builder(
                  padding: const EdgeInsets.all(8),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 1.35,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                  ),
                  itemCount: menyu.length,
                  itemBuilder: (context, index) {
                    final taom = menyu[index];
                    return ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.all(6),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                      onPressed: () {
                        setState(() {
                          stolSavatchalari[tanlanganStol]!.add(taom);
                        });
                      },
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            taom.nomi,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 14, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Text('${taom.narxi} so‘m',
                              style: const TextStyle(fontSize: 12)),
                        ],
                      ),
                    );
                  },
                ),
              ),

              // O'ng: Tanlangan stol savatchasi
              Expanded(
                flex: 2,
                child: Container(
                  color: Colors.grey.shade100,
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    children: [
                      Text(
