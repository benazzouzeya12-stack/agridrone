import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

/// Page 2 : Surveillance (donnees simulees pour le prototype)
class SurveillancePage extends StatefulWidget {
  final bool connected;
  const SurveillancePage({super.key, required this.connected});

  @override
  State<SurveillancePage> createState() => _SurveillancePageState();
}

class _SurveillancePageState extends State<SurveillancePage> {
  Timer? _timer;
  final _rand = Random();

  double battery = 100; // %
  double altitude = 25; // m
  double speed = 5; // m/s
  int satellites = 12;
  String mode = 'Auto';

  @override
  void initState() {
    super.initState();
    // Mise a jour toutes les secondes (simulation de la telemetrie MAVLink)
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        battery = max(0, battery - 0.5);
        altitude = 25 + _rand.nextDouble() * 3;
        speed = 5 + _rand.nextDouble() * 2;
        satellites = 10 + _rand.nextInt(4);
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  double get voltage => 10.5 + battery * 0.021;

  Color get batteryColor {
    if (battery > 50) return Colors.green;
    if (battery > 20) return Colors.orange;
    return Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Surveillance',
          style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),

        // Alerte batterie faible
        if (battery < 20)
          Card(
            color: Colors.red.shade50,
            child: const ListTile(
              leading: Icon(Icons.warning_amber, color: Colors.red),
              title: Text(
                'Batterie faible : retour maison conseillé (RTL)',
                style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600),
              ),
            ),
          ),

        // Batterie
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.battery_full, color: batteryColor),
                    const SizedBox(width: 8),
                    Text(
                      'Batterie LiPo : ${battery.toStringAsFixed(0)} %',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                    ),
                    const Spacer(),
                    Text('${voltage.toStringAsFixed(1)} V'),
                  ],
                ),
                const SizedBox(height: 10),
                LinearProgressIndicator(
                  value: battery / 100,
                  color: batteryColor,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
            ),
          ),
        ),

        // Mesures
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 1.0,
          mainAxisSpacing: 4,
          crossAxisSpacing: 4,
          children: [
            _Mesure(icon: Icons.height, label: 'Altitude', valeur: '${altitude.toStringAsFixed(1)} m'),
            _Mesure(icon: Icons.speed, label: 'Vitesse', valeur: '${speed.toStringAsFixed(1)} m/s'),
            _Mesure(icon: Icons.satellite_alt, label: 'Satellites', valeur: '$satellites'),
          ],
        ),

        // Mode de vol
        Card(
          child: ListTile(
            leading: const Icon(Icons.flight),
            title: const Text('Mode de vol'),
            trailing: Chip(label: Text(mode)),
          ),
        ),

        const SizedBox(height: 8),

        // Carte (placeholder : a remplacer par une vraie carte plus tard)
        Container(
          height: 220,
          decoration: BoxDecoration(
            color: Colors.green.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.green.shade200),
          ),
          child: Stack(
            children: [
              const Center(
                child: Icon(Icons.flight, size: 48, color: Colors.green),
              ),
              Positioned(
                left: 12,
                bottom: 10,
                child: Text(
                  'Position : 37.2744 N, 9.8739 E',
                  style: TextStyle(color: Colors.green.shade900),
                ),
              ),
              Positioned(
                left: 12,
                top: 10,
                child: Text(
                  'Carte GPS (simulation)',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Colors.green.shade900,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Mesure extends StatelessWidget {
  final IconData icon;
  final String label;
  final String valeur;

  const _Mesure({required this.icon, required this.label, required this.valeur});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 6),
          Text(valeur, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      ),
    );
  }
}