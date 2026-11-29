import 'package:material_ui/material_ui.dart';

class NiveauActions extends StatelessWidget {
  final bool peutSupprimer;
  final VoidCallback onSupprimer;

  const NiveauActions({
    super.key,
    required this.peutSupprimer,
    required this.onSupprimer,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: Colors.grey.shade300)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          TextButton.icon(
            onPressed: peutSupprimer ? onSupprimer : null,
            icon: const Icon(Icons.delete_outline, color: Colors.red, size: 18),
            label: const Text(
              'Supprimer ce niveau',
              style: TextStyle(color: Colors.red, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
