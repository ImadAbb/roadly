
import 'package:material_ui/material_ui.dart';

import '../../models/niveau.dart';
import '../../models/masse.dart';
import '../../models/barre.dart';

class NiveauEditor extends StatefulWidget {
  final int numeroNiveau;
  final Niveau niveau;
  final ValueChanged<Niveau> onChanged;

  const NiveauEditor({
    super.key,
    required this.numeroNiveau,
    required this.niveau,
    required this.onChanged,
  });

  @override
  State<NiveauEditor> createState() => _NiveauEditorState();
}

class _NiveauEditorState extends State<NiveauEditor> {
  static const Color _primaryColor = Color(0xFF1565C0);

  late TextEditingController _masseController;
  late TextEditingController _kController;
  late TextEditingController _nombreController;

  @override
  void initState() {
    super.initState();
    _initialiserControllers();
  }

  void _initialiserControllers() {
    _masseController = TextEditingController(
      text: widget.niveau.masse.masse.toString(),
    );

    final barre = widget.niveau.barres.isNotEmpty
        ? widget.niveau.barres.first
        : Barre(K: 10.0, nombre: 1);

    _kController = TextEditingController(
      text: barre.K.toString(),
    );

    _nombreController = TextEditingController(
      text: barre.nombre.toString(),
    );
  }

  @override
  void dispose() {
    _masseController.dispose();
    _kController.dispose();
    _nombreController.dispose();
    super.dispose();
  }

  // Modifier la masse du niveau.
  void _modifierMasse(String valeur) {
    final masse = double.tryParse(valeur);
    if (masse == null) return;

    widget.onChanged(
      Niveau(
        masse: Masse(masse: masse),
        barres: widget.niveau.barres,
      ),
    );
  }

  // Modifier la rigidité K.
  void _modifierK(String valeur) {
    final k = double.tryParse(valeur);
    if (k == null) return;

    _mettreAJourBarre(
      k: k,
      nombre: _nombreActuel,
    );
  }

  // Modifier le nombre de barres.
  void _modifierNombre(String valeur) {
    final nombre = int.tryParse(valeur);
    if (nombre == null || nombre < 0) return;

    _mettreAJourBarre(
      k: _kActuel,
      nombre: nombre,
    );
  }

  double get _kActuel =>
      double.tryParse(_kController.text) ?? 10.0;

  int get _nombreActuel =>
      int.tryParse(_nombreController.text) ?? 1;

  // Mettre à jour les caractéristiques des barres.
  void _mettreAJourBarre({
    required double k,
    required int nombre,
  }) {
    widget.onChanged(
      Niveau(
        masse: widget.niveau.masse,
        barres: [
          Barre(
            K: k,
            nombre: nombre,
          ),
        ],
      ),
    );
  }

  // Champ numérique réutilisable.
  Widget _champNumerique({
    required String label,
    required TextEditingController controller,
    required ValueChanged<String> onChanged,
    String? suffix,
    bool decimal = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade700,
          ),
        ),

        const SizedBox(height: 7),

        TextFormField(
          controller: controller,
          keyboardType: TextInputType.numberWithOptions(
            decimal: decimal,
          ),
          decoration: InputDecoration(
            isDense: true,
            suffixText: suffix,

            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: Colors.grey.shade400,
                width: 1,
              ),
            ),

            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(
                color: _primaryColor,
                width: 2,
              ),
            ),

            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),

            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 13,
            ),
          ),
          onChanged: onChanged,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,

      // Fermer le clavier lorsqu'on clique ailleurs.
      onTap: () {
        FocusScope.of(context).unfocus();
      },

      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Titre du niveau.
            Text(
              'Niveau ${widget.numeroNiveau}',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 5),

            Text(
              'Paramètres et caractéristiques du niveau',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            ),

            const SizedBox(height: 28),

            // Masse.
            const Text(
              'Caractéristiques du niveau',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 16),

            _champNumerique(
              label: 'Masse',
              controller: _masseController,
              suffix: 'Unité à préciser',
              onChanged: _modifierMasse,
            ),

            const SizedBox(height: 28),

            // Caractéristiques des barres.
            const Text(
              'Caractéristiques des barres',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: _champNumerique(
                    label: 'Rigidité K',
                    controller: _kController,
                    onChanged: _modifierK,
                  ),
                ),

                const SizedBox(width: 16),

                Expanded(
                  child: _champNumerique(
                    label: 'Nombre de barres',
                    controller: _nombreController,
                    decimal: false,
                    onChanged: _modifierNombre,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
