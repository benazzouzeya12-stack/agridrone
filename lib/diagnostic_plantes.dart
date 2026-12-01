import 'package:flutter/material.dart';

/// Resultat d'un diagnostic (donnees de demo)
class _Diagnostic {
  final bool saine;
  final String maladie;
  final int confiance;
  final String recommandation;
  final String produit;

  const _Diagnostic({
    required this.saine,
    required this.maladie,
    required this.confiance,
    required this.recommandation,
    required this.produit,
  });
}

/// Carte "Diagnostic des plantes" (SIMULATION pour le prototype).
/// En version reelle : photo de la camera du drone -> modele IA
/// (TensorFlow Lite) -> maladie + niveau de confiance.
class DiagnosticPlantesCard extends StatefulWidget {
  /// Appelee quand on appuie sur "Traiter cette parcelle" (optionnel).
  final void Function(String parcelle, String produit)? onTraiter;

  const DiagnosticPlantesCard({super.key, this.onTraiter});

  @override
  State<DiagnosticPlantesCard> createState() => _DiagnosticPlantesCardState();
}

class _DiagnosticPlantesCardState extends State<DiagnosticPlantesCard> {
  static const parcelles = <String, String>{
    'Parcelle A (blé)': 'A',
    'Parcelle B (oliviers)': 'B',
    'Parcelle C (tomates)': 'C',
  };

  // Donnees de demo (modifiables)
  static const resultats = <String, _Diagnostic>{
    'A': _Diagnostic(
      saine: false,
      maladie: 'Rouille jaune',
      confiance: 92,
      recommandation: 'Fongicide : 15 L/ha, à appliquer dans les 48 h.',
      produit: 'Pesticide (fongicide)',
    ),
    'B': _Diagnostic(
      saine: true,
      maladie: 'Aucune maladie détectée',
      confiance: 97,
      recommandation: 'Culture en bonne santé. Prochain contrôle dans 7 jours.',
      produit: '',
    ),
    'C': _Diagnostic(
      saine: false,
      maladie: 'Mildiou',
      confiance: 87,
      recommandation: 'Fongicide : 20 L/ha, puis réduire l\'humidité.',
      produit: 'Pesticide (fongicide)',
    ),
  };

  String parcelle = 'Parcelle A (blé)';
  bool analyse = false;
  _Diagnostic? resultat;

  String get cle => parcelles[parcelle]!;

  Future<void> _scanner() async {
    setState(() {
      analyse = true;
      resultat = null;
    });
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    setState(() {
      analyse = false;
      resultat = resultats[cle];
    });
  }

  void _traiter() {
    final r = resultat;
    if (r == null) return;
    if (widget.onTraiter != null) {
      widget.onTraiter!(parcelle, r.produit);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$parcelle : traitement prêt (${r.produit}).')),
      );
    }
  }

  /// Image simulee de la camera : rangees de plantes
  Widget _image() {
    final r = resultat;
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 160,
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.brown.shade300, Colors.green.shade700],
          ),
        ),
        child: Stack(
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(4, (i) {
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: List.generate(8, (j) {
                    final malade = r != null && !r.saine && (i * 3 + j) % 5 == 0;
                    return Icon(
                      Icons.grass,
                      size: 26,
                      color: malade ? Colors.orange.shade300 : Colors.lightGreen.shade200,
                    );
                  }),
                );
              }),
            ),
            const Positioned(
              left: 10,
              top: 8,
              child: Row(
                children: [
                  Icon(Icons.fiber_manual_record, color: Colors.red, size: 12),
                  SizedBox(width: 4),
                  Text('CAM', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            if (analyse)
              Container(
                color: Colors.black54,
                child: const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(color: Colors.white),
                      SizedBox(height: 10),
                      Text('Analyse en cours...', style: TextStyle(color: Colors.white)),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _resultat(_Diagnostic r) {
    final couleur = r.saine ? Colors.green : Colors.deepOrange;
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: couleur.withOpacity(0.1),
        border: Border.all(color: couleur),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(r.saine ? Icons.check_circle : Icons.warning_amber, color: couleur),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  r.saine ? 'Plantes saines' : 'Maladie détectée : ${r.maladie}',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: couleur),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text('Confiance : ${r.confiance} %'),
          const SizedBox(height: 4),
          LinearProgressIndicator(
            value: r.confiance / 100,
            color: couleur,
            backgroundColor: Colors.grey.shade300,
            minHeight: 6,
          ),
          const SizedBox(height: 10),
          Text(r.recommandation),
          if (!r.saine) ...[
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _traiter,
                icon: const Icon(Icons.water_drop),
                label: const Text('Traiter cette parcelle'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.camera_alt),
                SizedBox(width: 8),
                Text('Diagnostic des plantes', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              ],
            ),
            const SizedBox(height: 12),
            DropdownButton<String>(
              isExpanded: true,
              value: parcelle,
              items: parcelles.keys.map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
              onChanged: analyse
                  ? null
                  : (v) => setState(() {
                parcelle = v!;
                resultat = null;
              }),
            ),
            const SizedBox(height: 8),
            _image(),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.tonalIcon(
                onPressed: analyse ? null : _scanner,
                icon: const Icon(Icons.document_scanner),
                label: const Text('Scanner les plantes'),
              ),
            ),
            if (resultat != null) _resultat(resultat!),
            const SizedBox(height: 10),
            const Text(
              'Prototype : image et analyse simulées. En version réelle : photo du drone + modèle IA (TensorFlow Lite).',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
