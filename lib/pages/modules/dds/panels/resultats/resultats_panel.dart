
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../calcul/methodes/determinant_solver.dart';

class ResultatsPanel extends StatelessWidget {
  final List<DeterminantResult> resultats;
  final List<List<double>>? matriceK;
  final List<List<double>>? matriceM;
  final VoidCallback onAllerAuCalcul;

  const ResultatsPanel({
    super.key,
    required this.resultats,
    required this.matriceK,
    required this.matriceM,
    required this.onAllerAuCalcul,
  });

  static const Color _primaryColor = Color(0xFF1565C0);

  // ---------------------------------------------------------
  // 1. CALCUL DU FACTEUR COMMUN
  // ---------------------------------------------------------

  double _calculerFacteur(List<List<double>> matrice) {
    double maximum = 0;

    for (final ligne in matrice) {
      for (final valeur in ligne) {
        maximum = math.max(maximum, valeur.abs());
      }
    }

    if (maximum == 0) return 1;

    final exposant =
        (math.log(maximum) / math.ln10).floor();

    return math.pow(10, exposant).toDouble();
  }

  // ---------------------------------------------------------
  // 2. FORMATAGE DES VALEURS
  // ---------------------------------------------------------

  String _formatValeur(double valeur) {
    if (valeur == valeur.roundToDouble()) {
      return valeur.toInt().toString();
    }

    // Trois décimales maximum, sans zéros inutiles.
    return valeur
        .toStringAsFixed(3)
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }

  // ---------------------------------------------------------
  // 3. AFFICHAGE DES MATRICES
  // ---------------------------------------------------------

  Widget _afficherMatrice(
    String titre,
    List<List<double>>? matrice,
  ) {
    if (matrice == null || matrice.isEmpty) {
      return const SizedBox.shrink();
    }

    final facteur = _calculerFacteur(matrice);

    final exposant =
        (math.log(facteur) / math.ln10).round();

    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titre,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: _primaryColor,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            'Facteur commun : 10^$exposant',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),

          const SizedBox(height: 8),

          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              horizontalMargin: 10,
              columnSpacing: 20,
              headingRowHeight: 0,
              dataRowMinHeight: 34,
              dataRowMaxHeight: 38,
              columns: List.generate(
                matrice.length,
                (index) => DataColumn(
                  label: Text('${index + 1}'),
                ),
              ),
              rows: List.generate(
                matrice.length,
                (i) => DataRow(
                  cells: List.generate(
                    matrice.length,
                    (j) => DataCell(
                      Text(
                        _formatValeur(
                          matrice[i][j] / facteur,
                        ),
                        style: const TextStyle(
                          fontSize: 12,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------
  // 4. INTERFACE PRINCIPALE
  // ---------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Résultats',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),

                  const SizedBox(height: 20),

                  if (resultats.isEmpty) ...[
                    const Text(
                      'Aucun résultat disponible.',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),

                    const SizedBox(height: 12),

                    SizedBox(
                      height: 36,
                      child: ElevatedButton.icon(
                        onPressed: onAllerAuCalcul,
                        icon: const Icon(Icons.calculate_outlined, size: 17),
                        label: const Text(
                          'Aller au calcul',
                          style: TextStyle(fontSize: 12),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _primaryColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          elevation: 0,
                        ),
                      ),
                    ),
                  ] else ...[
                    // MATRICE DE RIGIDITÉ
                    _afficherMatrice('Matrice de rigidité [K]', matriceK),

                    // MATRICE DE MASSE
                    _afficherMatrice('Matrice de masse [M]', matriceM),

                    // TABLEAU DES RÉSULTATS
                    const Text(
                      'Pulsations propres',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: _primaryColor,
                      ),
                    ),

                    const SizedBox(height: 10),

                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        horizontalMargin: 8,
                        columnSpacing: 14,
                        headingRowHeight: 38,
                        dataRowMinHeight: 38,
                        dataRowMaxHeight: 42,
                        headingTextStyle: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: _primaryColor,
                        ),
                        dataTextStyle: const TextStyle(
                          fontSize: 11,
                          color: Colors.black87,
                        ),
                        columns: const [
                          DataColumn(label: Text('Mode')),
                          DataColumn(label: Text('λ')),
                          DataColumn(label: Text('ω (rad/s)')),
                        ],
                        rows: resultats.map((resultat) {
                          return DataRow(
                            cells: [
                              DataCell(Text('${resultat.mode}')),
                              DataCell(Text(_formatValeur(resultat.lambda))),
                              DataCell(Text(_formatValeur(resultat.omega))),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
