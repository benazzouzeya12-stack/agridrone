import 'package:flutter/material.dart';

/// Modele d'un vol enregistre
class Vol {
  final String date;
  final int dureeMin; // minutes
  final double surfaceHa; // hectares
  final int batterie; // % consommee

  const Vol({
    required this.date,
    required this.dureeMin,
    required this.surfaceHa,
    required this.batterie,
  });
}

/// Page 3 : Historique (donnees simulees pour le prototype)
class HistoriquePage extends StatelessWidget {
  const HistoriquePage({super.key});

  static const List<Vol> vols = [
    Vol(date: '14/11/2026', dureeMin: 18, surfaceHa: 2.4, batterie: 72),
    Vol(date: '12/11/2026', dureeMin: 22, surfaceHa: 3.1, batterie: 85),
    Vol(date: '09/11/2026', dureeMin: 15, surfaceHa: 1.8, batterie: 60),
    Vol(date: '05/11/2026', dureeMin: 20, surfaceHa: 2.7, batterie: 78),
    Vol(date: '02/11/2026', dureeMin: 12, surfaceHa: 1.2, batterie: 45),
  ];

  @override
  Widget build(BuildContext context) {
    final totalSurface = vols.fold<double>(0, (s, v) => s + v.surfaceHa);
    final totalMin = vols.fold<int>(0, (s, v) => s + v.dureeMin);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Historique',
          style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),

        // Resume
        Row(
          children: [
            Expanded(
              child: _Resume(
                icon: Icons.flight_takeoff,
                valeur: '${vols.length}',
                label: 'Vols',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _Resume(
                icon: Icons.timer,
                valeur: '$totalMin min',
                label: 'Durée totale',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _Resume(
                icon: Icons.grass,
                valeur: '${totalSurface.toStringAsFixed(1)} ha',
                label: 'Surface traitée',
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Liste des vols
        ...vols.map((v) => _VolCard(vol: v)),
      ],
    );
  }
}

class _Resume extends StatelessWidget {
  final IconData icon;
  final String valeur;
  final String label;

  const _Resume({required this.icon, required this.valeur, required this.label});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Column(
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 6),
            Text(valeur, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}

class _VolCard extends StatelessWidget {
  final Vol vol;
  const _VolCard({required this.vol});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.calendar_today, size: 18),
                const SizedBox(width: 8),
                Text(
                  vol.date,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _Info(icon: Icons.timer_outlined, texte: '${vol.dureeMin} min'),
                _Info(icon: Icons.grass, texte: '${vol.surfaceHa} ha'),
                _Info(icon: Icons.battery_5_bar, texte: '${vol.batterie} %'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Info extends StatelessWidget {
  final IconData icon;
  final String texte;
  const _Info({required this.icon, required this.texte});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.grey.shade700),
        const SizedBox(width: 4),
        Text(texte),
      ],
    );
  }
}