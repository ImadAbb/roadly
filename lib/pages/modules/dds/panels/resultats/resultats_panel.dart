
import 'package:material_ui/material_ui.dart';

import '../../calcul/methodes/determinant_solver.dart';

class ResultatsPanel extends StatelessWidget {
  final List<DeterminantResult> resultats;
  final VoidCallback onAllerAuCalcul;

  const ResultatsPanel({
    super.key,
    required this.resultats,
    required this.onAllerAuCalcul,
  });

  static const Color _primaryColor = Color(0xFF1565C0);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Résultats',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 20),

          const Text(
            'Pulsations propres',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: _primaryColor,
            ),
          ),

          const SizedBox(height: 14),

          if (resultats.isEmpty) ...[
            const Text(
              'Aucun résultat disponible.',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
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
            SizedBox(
              width: double.infinity,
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
                      DataCell(
                        Text(resultat.lambda.toStringAsFixed(4)),
                      ),
                      DataCell(
                        Text(resultat.omega.toStringAsFixed(4)),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
