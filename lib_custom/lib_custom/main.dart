import 'package:flutter/material.dart';

void main() {
  runApp(const RestoranPOSApp());
}

class RestoranPOSApp extends StatelessWidget {
  const RestoranPOSApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Kabobchi Oka POS',
      theme: ThemeData(primarySwatch: Colors.orange, useMaterial3: true),
      home: const KassaEkrani(),
    );
  }
}

class Taom {
  final String nomi;
  final int narxi;
  Taom(this.nomi, this.narxi);
}

class KassaEkrani extends StatefulWidget {
  const KassaEkrani({super.key});

  @override
  State<KassaEkrani> createState() => _KassaEkraniState();
}

class _KassaEkraniState extends State<KassaEkrani> {
  final List<Taom> menyu = [
    Taom('Osh (1 porsiya)', 35000),
    Taom('Shashlik (Qiyma)', 18000),
    Taom('Shashlik (Jaz)', 22000),
    Taom('Lag‘mon', 30000),
    Taom('Somsa (Go‘shtli)', 10000),
    Taom('Choy (Ko‘k/Qora)', 5000),
    Taom('Coca-Cola 1L', 12000),
    Taom('Non', 4000),
  ];

  final List<Taom> savatcha = [];

  int get jamiSumma => savatcha.fold(0, (sum, item) => sum + item.narxi);

  void taomQoshish(Taom taom) {
    setState(() {
      savatcha.add(taom);
    });
  }

  void savatchaniTozalash() {
    setState(() {
      savatcha.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kabobchi Oka POS'),
        backgroundColor: Colors.orange.shade100,
      ),
      body: Row(
        children: [
          Expanded(
            flex: 2,
            child: GridView.builder(
              padding: const EdgeInsets.all(10),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 1.4,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: menyu.length,
              itemBuilder: (context, index) {
                final taom = menyu[index];
                return ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () => taomQoshish(taom),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        taom.nomi,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 6),
                      Text('${taom.narxi} so‘m'),
                    ],
                  ),
                );
              },
            ),
          ),
          Expanded(
            flex: 1,
            child: Container(
              color: Colors.grey.shade100,
              padding: const EdgeInsets.all(10),
              child: Column(
                children: [
                  const Text(
                    'Buyurtma',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                  ),
                  const Divider(),
                  Expanded(
                    child: ListView.builder(
                      itemCount: savatcha.length,
                      itemBuilder: (context, index) {
                        final item = savatcha[index];
                        return ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          title: Text(item.nomi, style: const TextStyle(fontSize: 13)),
                          trailing: Text('${item.narxi}', style: const TextStyle(fontSize: 13)),
                        );
                      },
                    ),
                  ),
                  const Divider(),
                  Text(
                    'Jami:\n$jamiSumma so‘m',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.green),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: FilledButton(
                      onPressed: savatcha.isEmpty
                          ? null
                          : () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                      'Buyurtma yopildi! Jami: $jamiSumma so‘m'),
                                ),
                              );
                              savatchaniTozalash();
                            },
                      child: const Text('YOPISH'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
