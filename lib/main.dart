import 'package:flutter/material.dart';
import 'surveillance_page.dart';
import 'Agriculture page.dart';
import 'ControlePage.dart';
import 'historique_page.dart';

void main() => runApp(const AgriDroneApp());

class AgriDroneApp extends StatelessWidget {
  const AgriDroneApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AgriDrone',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.green, useMaterial3: true),
      home: const HomeShell(),
    );
  }
}

/// Structure principale : 5 pages + barre de navigation en bas.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;
  bool _connected = false;
  bool _connecting = false;

  // Connexion simulee (prototype) : 2 secondes puis "Connecte".
  Future<void> _toggleConnection() async {
    if (_connected) {
      setState(() => _connected = false);
      return;
    }
    setState(() => _connecting = true);
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    setState(() {
      _connected = true;
      _connecting = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Ordre : 0 Accueil, 1 Surveillance, 2 Agriculture, 3 Controle, 4 Historique
    final pages = <Widget>[
      AccueilPage(
        connected: _connected,
        connecting: _connecting,
        onToggleConnection: _toggleConnection,
        onGoTo: (i) => setState(() => _index = i),
      ),
      SurveillancePage(connected: _connected),
      const AgriculturePage(),
      const ControlePage(),
      const HistoriquePage(),
    ];

    return Scaffold(
      body: SafeArea(child: IndexedStack(index: _index, children: pages)),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Accueil'),
          NavigationDestination(icon: Icon(Icons.radar_outlined), selectedIcon: Icon(Icons.radar), label: 'Surveillance'),
          NavigationDestination(icon: Icon(Icons.agriculture_outlined), selectedIcon: Icon(Icons.agriculture), label: 'Agriculture'),
          NavigationDestination(icon: Icon(Icons.gamepad_outlined), selectedIcon: Icon(Icons.gamepad), label: 'Contrôle'),
          NavigationDestination(icon: Icon(Icons.history), selectedIcon: Icon(Icons.history), label: 'Historique'),
        ],
      ),
    );
  }
}

/// Page 1 : Accueil
class AccueilPage extends StatelessWidget {
  final bool connected;
  final bool connecting;
  final VoidCallback onToggleConnection;
  final ValueChanged<int> onGoTo;

  const AccueilPage({
    super.key,
    required this.connected,
    required this.connecting,
    required this.onToggleConnection,
    required this.onGoTo,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final statusColor = connected ? Colors.green : Colors.red;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const SizedBox(height: 16),
        Icon(Icons.flight, size: 72, color: scheme.primary),
        const SizedBox(height: 8),
        const Text(
          'AgriDrone',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
        ),
        const Text(
          'Supervision de drone agricole',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
        const SizedBox(height: 28),

        // Carte : etat de connexion
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.circle, size: 14, color: statusColor),
                    const SizedBox(width: 8),
                    Text(
                      connected ? 'Drone connecté' : 'Drone non connecté',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: connecting ? null : onToggleConnection,
                    icon: connecting
                        ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                        : Icon(connected ? Icons.link_off : Icons.bluetooth),
                    label: Text(
                      connecting
                          ? 'Connexion...'
                          : connected
                          ? 'Se déconnecter'
                          : 'Se connecter',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),

        // Raccourcis
        Row(
          children: [
            Expanded(
              child: _Raccourci(
                icon: Icons.radar,
                label: 'Surveillance',
                onTap: () => onGoTo(1),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _Raccourci(
                icon: Icons.agriculture,
                label: 'Agriculture',
                onTap: () => onGoTo(2),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _Raccourci(
                icon: Icons.gamepad,
                label: 'Contrôle',
                onTap: () => onGoTo(3),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _Raccourci(
                icon: Icons.history,
                label: 'Historique',
                onTap: () => onGoTo(4),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Raccourci extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _Raccourci({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Column(
            children: [
              Icon(icon, size: 36, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 8),
              Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }
}
