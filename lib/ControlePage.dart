import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

enum Etat { desarme, arme, enVol }

enum Auto { aucun, decollage, retour, atterrissage }

/// Page Controle : manette virtuelle (SIMULATION pour le prototype).
/// Gauche : altitude + rotation. Droite : avant / arriere / gauche / droite.
/// Maintenir un bouton enfonce = le drone bouge.
class ControlePage extends StatefulWidget {
  const ControlePage({super.key});

  @override
  State<ControlePage> createState() => _ControlePageState();
}

class _ControlePageState extends State<ControlePage> {
  static const double altDecollage = 10; // m
  static const double altMax = 50; // m

  Timer? _timer;
  Etat etat = Etat.desarme;
  Auto auto = Auto.aucun;
  String mode = 'Stabilize';
  double altitude = 0; // m
  double cap = 0; // degres
  double x = 0; // m (est)
  double y = 0; // m (nord)
  final Set<String> pressed = {};
  final List<String> journal = [];

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 100), (_) => _tick());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _log(String message) {
    final n = DateTime.now();
    String d(int v) => v.toString().padLeft(2, '0');
    journal.insert(0, '${d(n.hour)}:${d(n.minute)}:${d(n.second)}  $message');
    if (journal.length > 4) journal.removeLast();
  }

  void _poser() {
    etat = Etat.desarme;
    auto = Auto.aucun;
    mode = 'Stabilize';
    altitude = 0;
    pressed.clear();
    _log('Atterri : moteurs désarmés');
  }

  void _tick() {
    if (!mounted || etat != Etat.enVol) return;
    setState(() {
      final rad = cap * pi / 180;
      switch (auto) {
        case Auto.decollage:
          altitude = min(altDecollage, altitude + 0.2);
          if (altitude >= altDecollage) {
            auto = Auto.aucun;
            mode = 'Loiter';
            _log('Altitude atteinte : Loiter');
          }
          break;
        case Auto.retour:
          final dist = sqrt(x * x + y * y);
          if (dist < 0.3) {
            x = 0;
            y = 0;
            auto = Auto.atterrissage;
            mode = 'Land';
            _log('Au dessus de la maison : atterrissage');
          } else {
            x -= x / dist * 0.3;
            y -= y / dist * 0.3;
          }
          break;
        case Auto.atterrissage:
          altitude = max(0, altitude - 0.2);
          if (altitude == 0) _poser();
          break;
        case Auto.aucun:
          mode = pressed.isEmpty ? 'Loiter' : 'Stabilize';
          if (pressed.contains('up')) altitude = min(altMax, altitude + 0.2);
          if (pressed.contains('down')) altitude = max(0, altitude - 0.2);
          if (pressed.contains('yawL')) cap = (cap - 3) % 360;
          if (pressed.contains('yawR')) cap = (cap + 3) % 360;
          if (pressed.contains('fwd')) {
            x += sin(rad) * 0.15;
            y += cos(rad) * 0.15;
          }
          if (pressed.contains('back')) {
            x -= sin(rad) * 0.15;
            y -= cos(rad) * 0.15;
          }
          if (pressed.contains('right')) {
            x += cos(rad) * 0.15;
            y -= sin(rad) * 0.15;
          }
          if (pressed.contains('left')) {
            x -= cos(rad) * 0.15;
            y += sin(rad) * 0.15;
          }
          if (altitude == 0) _poser();
          break;
      }
    });
  }

  Future<bool> _confirmer(String titre, String message) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(titre),
        content: Text(message),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Confirmer')),
        ],
      ),
    );
    return ok ?? false;
  }

  // ---- Commandes (en reel : messages MAVLink) ----

  Future<void> _armer() async {
    final ok = await _confirmer(
      'Armer les moteurs ?',
      'Vérifiez que la zone est dégagée et que personne n\'est près du drone.',
    );
    if (!ok || !mounted) return;
    setState(() {
      etat = Etat.arme;
      _log('Moteurs armés');
    });
  }

  void _desarmer() => setState(() {
    etat = Etat.desarme;
    _log('Moteurs désarmés');
  });

  void _decoller() => setState(() {
    etat = Etat.enVol;
    auto = Auto.decollage;
    mode = 'Guided';
    _log('Décollage vers ${altDecollage.toStringAsFixed(0)} m');
  });

  void _rtl() => setState(() {
    pressed.clear();
    auto = Auto.retour;
    mode = 'RTL';
    _log('Retour maison (RTL)');
  });

  void _atterrir() => setState(() {
    pressed.clear();
    auto = Auto.atterrissage;
    mode = 'Land';
    _log('Atterrissage en cours');
  });

  Future<void> _urgence() async {
    final ok = await _confirmer(
      'ARRÊT D\'URGENCE',
      'Les moteurs seront coupés immédiatement. En vol réel, le drone tombe. Continuer ?',
    );
    if (!ok || !mounted) return;
    setState(() {
      etat = Etat.desarme;
      auto = Auto.aucun;
      mode = 'Stabilize';
      altitude = 0;
      pressed.clear();
      _log('ARRÊT D\'URGENCE : moteurs coupés');
    });
  }

  void _hold(String key, bool down) {
    setState(() {
      if (down) {
        pressed.add(key);
      } else {
        pressed.remove(key);
      }
    });
  }

  String get etatTexte {
    if (etat == Etat.desarme) return 'Désarmé';
    if (etat == Etat.arme) return 'Armé (au sol)';
    switch (auto) {
      case Auto.decollage:
        return 'Décollage';
      case Auto.retour:
        return 'Retour maison';
      case Auto.atterrissage:
        return 'Atterrissage';
      case Auto.aucun:
        return 'En vol';
    }
  }

  Color get etatCouleur {
    if (etat == Etat.desarme) return Colors.grey;
    if (etat == Etat.arme) return Colors.orange;
    return auto == Auto.aucun ? Colors.green : Colors.blue;
  }

  bool get manuel => etat == Etat.enVol && auto == Auto.aucun;

  Widget _pad(String key, IconData icon, String label) {
    return _PadButton(
      icon: icon,
      label: label,
      enabled: manuel,
      active: pressed.contains(key),
      onHold: (down) => _hold(key, down),
    );
  }

  Widget _radar() {
    const taille = 160.0;
    const echelle = 4.0; // px par metre (zone +-20 m)
    final dx = (x * echelle).clamp(-taille / 2 + 12, taille / 2 - 12).toDouble();
    final dy = (y * echelle).clamp(-taille / 2 + 12, taille / 2 - 12).toDouble();
    return Container(
      width: taille,
      height: taille,
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        border: Border.all(color: Colors.green.shade200),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Stack(
        children: [
          const Center(child: Icon(Icons.home, size: 18, color: Colors.grey)),
          Positioned(
            left: taille / 2 + dx - 12,
            top: taille / 2 - dy - 12,
            child: Transform.rotate(
              angle: cap * pi / 180,
              child: Icon(Icons.navigation, size: 24, color: etatCouleur),
            ),
          ),
        ],
      ),
    );
  }

  Widget _donnee(String label, String valeur) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(valeur, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(width: 4, height: 4);
    const vide = SizedBox(width: 50, height: 50);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Contrôle', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),

        // Telemetrie + radar
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                _radar(),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Icon(Icons.circle, size: 12, color: etatCouleur),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              etatTexte,
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      _donnee('Mode', mode),
                      _donnee('Altitude', '${altitude.toStringAsFixed(1)} m'),
                      _donnee('Cap', '${cap.toStringAsFixed(0)}°'),
                      _donnee('Position', '${x.toStringAsFixed(0)}, ${y.toStringAsFixed(0)} m'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),

        // Boutons principaux
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            FilledButton.tonalIcon(
              onPressed: etat == Etat.desarme ? _armer : (etat == Etat.arme ? _desarmer : null),
              icon: Icon(etat == Etat.desarme ? Icons.lock_open : Icons.lock),
              label: Text(etat == Etat.desarme ? 'Armer' : 'Désarmer'),
            ),
            FilledButton.tonalIcon(
              onPressed: etat == Etat.arme ? _decoller : null,
              icon: const Icon(Icons.flight_takeoff),
              label: const Text('Décoller'),
            ),
            FilledButton.tonalIcon(
              onPressed: manuel ? _atterrir : null,
              icon: const Icon(Icons.flight_land),
              label: const Text('Atterrir'),
            ),
            FilledButton.tonalIcon(
              onPressed: manuel ? _rtl : null,
              icon: const Icon(Icons.home),
              label: const Text('Retour maison'),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Manette : 2 croix directionnelles
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Gauche : altitude + rotation
            Column(
              children: [
                const Text('Altitude / Cap', style: TextStyle(color: Colors.grey, fontSize: 12)),
                gap,
                _pad('up', Icons.keyboard_arrow_up, 'Monter'),
                gap,
                Row(
                  children: [
                    _pad('yawL', Icons.rotate_left, 'Gauche'),
                    vide,
                    _pad('yawR', Icons.rotate_right, 'Droite'),
                  ],
                ),
                gap,
                _pad('down', Icons.keyboard_arrow_down, 'Descendre'),
              ],
            ),
            // Droite : deplacement
            Column(
              children: [
                const Text('Déplacement', style: TextStyle(color: Colors.grey, fontSize: 12)),
                gap,
                _pad('fwd', Icons.arrow_upward, 'Avant'),
                gap,
                Row(
                  children: [
                    _pad('left', Icons.arrow_back, 'Gauche'),
                    vide,
                    _pad('right', Icons.arrow_forward, 'Droite'),
                  ],
                ),
                gap,
                _pad('back', Icons.arrow_downward, 'Arrière'),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),

        FilledButton.icon(
          style: FilledButton.styleFrom(backgroundColor: Colors.red),
          onPressed: etat == Etat.desarme ? null : _urgence,
          icon: const Icon(Icons.warning_amber),
          label: const Text('ARRÊT D\'URGENCE'),
        ),
        const SizedBox(height: 12),

        // Journal
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Journal', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                if (journal.isEmpty)
                  const Text('Aucune commande envoyée.', style: TextStyle(color: Colors.grey))
                else
                  ...journal.map((l) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Text(l, style: const TextStyle(fontSize: 13)),
                  )),
              ],
            ),
          ),
        ),

      ],
    );
  }
}

/// Bouton de manette : actif tant qu'on le maintient appuye.
class _PadButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool enabled;
  final bool active;
  final ValueChanged<bool> onHold;

  const _PadButton({
    required this.icon,
    required this.label,
    required this.enabled,
    required this.active,
    required this.onHold,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final Color fond = !enabled
        ? Colors.grey.shade200
        : active
        ? scheme.primary
        : scheme.primaryContainer;
    final Color texte = !enabled
        ? Colors.grey
        : active
        ? scheme.onPrimary
        : scheme.onPrimaryContainer;

    return Listener(
      onPointerDown: enabled ? (_) => onHold(true) : null,
      onPointerUp: (_) => onHold(false),
      onPointerCancel: (_) => onHold(false),
      child: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(color: fond, borderRadius: BorderRadius.circular(12)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 24, color: texte),
            Text(label, style: TextStyle(fontSize: 8, color: texte)),
          ],
        ),
      ),
    );
  }
}
