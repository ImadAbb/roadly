
import 'package:material_ui/material_ui.dart';

import '../../models/portique.dart';
import '../../models/barre.dart';
import '../../calcul/methodes/determinant_solver.dart';

class CalculPanel extends StatefulWidget {
  final Portique portique;
  final ValueChanged<List<DeterminantResult>> onResultats;
  final ValueChanged<DeterminantSolver?> onMatrices;
  final VoidCallback onCalculTermine;

  const CalculPanel({
    super.key,
    required this.portique,
    required this.onResultats,
    required this.onMatrices,
    required this.onCalculTermine,
  });

  @override
  State<CalculPanel> createState() => _CalculPanelState();
}

class _CalculPanelState extends State<CalculPanel> {
  static const Color _primaryColor = Color(0xFF1565C0);

  String? _erreur;

  void _calculer() {
    try {
      final niveaux = widget.portique.niveaux;

      final masses = niveaux
          .map((niveau) => niveau.masse.masse)
          .toList();

      final rigidites = niveaux.map((niveau) {
        if (niveau.barres.isEmpty) {
          throw StateError(
            'Aucune barre définie pour un étage.',
          );
        }

        final Barre barre = niveau.barres.first;

        return barre.K * barre.nombre;
      }).toList();

      final solver = DeterminantSolver(
        masses: masses,
        rigidites: rigidites,
      );

      // Calcul des valeurs propres.
      final resultats = solver.calculer();

      // Transmission des résultats.
      widget.onResultats(resultats);

      // Transmission des matrices K et M.
      widget.onMatrices(solver);

      setState(() {
        _erreur = null;
      });

      // Navigation automatique vers Résultats.
      widget.onCalculTermine();
    } catch (e) {
      widget.onResultats([]);
      widget.onMatrices(null);

      setState(() {
        _erreur = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Méthodes de calcul',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 20),

          const Text(
            'Méthode du déterminant',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: _primaryColor,
            ),
          ),

          const SizedBox(height: 10),

          const Text(
            'Détermination des pulsations propres à partir de :',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
          ),

          const SizedBox(height: 12),

          const Text(
            'det(K - λM) = 0',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 18),

          SizedBox(
            height: 36,
            child: ElevatedButton.icon(
              onPressed: _calculer,
              icon: const Icon(
                Icons.play_arrow,
                size: 17,
              ),
              label: const Text(
                'Calculer',
                style: TextStyle(fontSize: 12),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: _primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                ),
                elevation: 0,
              ),
            ),
          ),

          if (_erreur != null) ...[
            const SizedBox(height: 14),
            Text(
              'Erreur : $_erreur',
              style: const TextStyle(
                fontSize: 12,
                color: Colors.red,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
