import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'diagnostic_plantes.dart';

class Parcelle {
  final String nom;
  final String culture;
  final double surfaceHa;
  const Parcelle(this.nom, this.culture, this.surfaceHa);
}

/// Page 3 : Agriculture (arrosage / pulverisation + diagnostic) - donnees simulees
class AgriculturePage extends StatefulWidget {
  const AgriculturePage({super.key});

  @override
  State<AgriculturePage> createState() => _AgriculturePageState();
}

class _AgriculturePageState extends State<AgriculturePage> {
  static const List<Parcelle> parcelles = [
    Parcelle('Parcelle A', 'Blé', 3.0),
    Parcelle('Parcelle B', 'Oliviers', 2.0),
    Parcelle('Parcelle C', 'Tomates', 1.5),
  ];
  static const List<String> produits = [
    'Eau (irrigation)',
    'Engrais liquide',
    'Pesticide',
  ];

  final ScrollController _scroll = ScrollController();
  Timer? _timer;
  int parcelleIdx = 0;
  int produitIdx = 0;
  double dose = 10; // L/ha
  bool spraying = false;
  double tank = 100; // % du reservoir
  double traitee = 0; // hectares traites

  Parcelle get parcelle => parcelles[parcelleIdx];
  bool get terminee => traitee >= parcelle.surfaceHa;

  @override
  void initState() {
    super.initState();
    // Simulation : le drone traite 0.05 ha par seconde
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!spraying || !mounted) return;
      setState(() {
        traitee = min(parcelle.surfaceHa, traitee + 0.05);
        tank = max(0, tank - dose / 20);
        if (tank == 0 || terminee) spraying = false;
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  String get statut {
    if (tank == 0) return 'Réservoir vide : arrêt automatique';
    if (spraying) return 'En cours...';
    if (terminee) return 'Traitement terminé';
    return 'Arrêtée';
  }

  /// Appelee par le Diagnostic : prepare le traitement de la parcelle malade
  void _preparerTraitement(String parcelleLabel, String produit) {
    if (spraying) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Arrêtez d\'abord l\'arrosage en cours.')),
      );
      return;
    }
    final i = parcelles.indexWhere((p) => parcelleLabel.startsWith(p.nom));
    if (i < 0) return;
    setState(() {
      parcelleIdx = i;
      produitIdx = 2; // Pesticide
      traitee = 0;
    });
    _scroll.animateTo(
      0,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOut,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
            '${parcelles[i].nom} et ${produits[2]} sélectionnés : appuyez sur Démarrer.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final progress = parcelle.surfaceHa == 0 ? 0.0 : traitee / parcelle.surfaceHa;

    return ListView(
      controller: _scroll,
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Agriculture',
          style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),

        // Choix de la parcelle, du produit et de la dose
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Parcelle', style: TextStyle(fontWeight: FontWeight.w600)),
                DropdownButton<int>(
                  isExpanded: true,
                  value: parcelleIdx,
                  items: [
                    for (int i = 0; i < parcelles.length; i++)
                      DropdownMenuItem(
                        value: i,
                        child: Text(
                          '${parcelles[i].nom} · ${parcelles[i].culture} · ${parcelles[i].surfaceHa} ha',
                        ),
                      ),
                  ],
                  onChanged: spraying
                      ? null
                      : (v) => setState(() {
                    parcelleIdx = v!;
                    traitee = 0;
                  }),
                ),
                const SizedBox(height: 8),
                const Text('Produit', style: TextStyle(fontWeight: FontWeight.w600)),
                DropdownButton<int>(
                  isExpanded: true,
                  value: produitIdx,
                  items: [
                    for (int i = 0; i < produits.length; i++)
                      DropdownMenuItem(value: i, child: Text(produits[i])),
                  ],
                  onChanged: spraying ? null : (v) => setState(() => produitIdx = v!),
                ),
                const SizedBox(height: 8),
                Text(
                  'Dose : ${dose.toStringAsFixed(0)} L/ha',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Slider(
                  value: dose,
                  min: 5,
                  max: 30,
                  divisions: 25,
                  label: '${dose.toStringAsFixed(0)} L/ha',
                  onChanged: spraying ? null : (v) => setState(() => dose = v),
                ),
              ],
            ),
          ),
        ),

        // Controle de l'arrosage
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.water_drop, color: spraying ? Colors.blue : Colors.grey),
                    const SizedBox(width: 8),
                    Text(
                      statut,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: spraying ? Colors.blue : Colors.grey.shade800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Surface traitée : ${traitee.toStringAsFixed(2)} / ${parcelle.surfaceHa} ha',
                ),
                const SizedBox(height: 6),
                LinearProgressIndicator(
                  value: progress,
                  color: Colors.green,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                ),
                const SizedBox(height: 14),
                Text('Réservoir : ${tank.toStringAsFixed(0)} %'),
                const SizedBox(height: 6),
                LinearProgressIndicator(
                  value: tank / 100,
                  color: tank < 15 ? Colors.red : Colors.blue,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: tank == 0
                            ? null
                            : () => setState(() {
                          if (!spraying && terminee) traitee = 0;
                          spraying = !spraying;
                        }),
                        icon: Icon(spraying ? Icons.stop : Icons.play_arrow),
                        label: Text(
                          spraying
                              ? 'Arrêter'
                              : terminee
                              ? 'Recommencer'
                              : 'Démarrer',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton.icon(
                      onPressed: () => setState(() => tank = 100),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Remplir'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),

        // Diagnostic des plantes (camera + detection de maladies)
        DiagnosticPlantesCard(onTraiter: _preparerTraitement),

        // Fonctionnement
        const Card(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Comment ça marche ?',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                SizedBox(height: 8),
                Text('1. Choisir la parcelle à traiter.'),
                Text('2. Choisir le produit (eau, engrais, pesticide) et la dose par hectare.'),
                Text('3. Appuyer sur Démarrer : le drone survole la parcelle et active la pompe.'),
                Text('4. La surface traitée et le niveau du réservoir se mettent à jour en temps réel.'),
                Text('5. Arrêt automatique à la fin de la parcelle ou si le réservoir est vide.'),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
