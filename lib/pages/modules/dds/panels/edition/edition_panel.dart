
import 'package:material_ui/material_ui.dart';

import '../../models/portique.dart';
import '../../models/niveau.dart';
import '../../models/masse.dart';
import '../../models/barre.dart';
import 'niveau_editor.dart';

class EditionPanel extends StatefulWidget {
  final Portique portique;
  final ValueChanged<Portique> onChanged;

  const EditionPanel({
    super.key,
    required this.portique,
    required this.onChanged,
  });

  @override
  State<EditionPanel> createState() => _EditionPanelState();
}

class _EditionPanelState extends State<EditionPanel> {
  int _selectedIndex = 0;

  void _mettreAJour(List<Niveau> niveaux) {
    widget.onChanged(
      Portique(niveaux: niveaux),
    );
  }

  void _selectionnerNiveau(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _ajouterNiveau() {
    final niveaux = List<Niveau>.from(
      widget.portique.niveaux,
    );

    niveaux.add(
      Niveau(
        masse: Masse(masse: 100),
        barres: [
          Barre(K: 10.0, nombre: 1),
        ],
      ),
    );

    _mettreAJour(niveaux);

    setState(() {
      _selectedIndex = niveaux.length - 1;
    });
  }

  void _supprimerNiveau(int index) {
    if (widget.portique.niveaux.length <= 1) return;

    final niveaux = List<Niveau>.from(
      widget.portique.niveaux,
    );

    niveaux.removeAt(index);

    _mettreAJour(niveaux);

    setState(() {
      if (_selectedIndex >= niveaux.length) {
        _selectedIndex = niveaux.length - 1;
      } else if (_selectedIndex > index) {
        _selectedIndex--;
      }
    });
  }

  void _modifierNiveau(int index, Niveau nouveauNiveau) {
    final niveaux = List<Niveau>.from(
      widget.portique.niveaux,
    );

    niveaux[index] = nouveauNiveau;

    _mettreAJour(niveaux);
  }

  @override
  Widget build(BuildContext context) {
    final niveaux = widget.portique.niveaux;

    if (niveaux.isEmpty) {
      return Center(
        child: ElevatedButton.icon(
          onPressed: _ajouterNiveau,
          icon: const Icon(Icons.add),
          label: const Text('Créer un niveau'),
        ),
      );
    }

    final indexActuel = _selectedIndex.clamp(
      0,
      niveaux.length - 1,
    ).toInt();

    return Row(
      children: [
        // Liste des niveaux.
        Container(
          width: 205,
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            border: Border(
              right: BorderSide(
                color: Colors.grey.shade300,
              ),
            ),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  14,
                  18,
                  10,
                  12,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Niveaux',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${niveaux.length}',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                  ),
                  itemCount: niveaux.length,
                  itemBuilder: (context, index) {
                    final niveau = niveaux[index];
                    final selected = index == indexActuel;

                    final barre = niveau.barres.isNotEmpty
                        ? niveau.barres.first
                        : Barre(K: 10.0, nombre: 1);

                    return Padding(
                      padding: const EdgeInsets.only(
                        bottom: 8,
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(9),
                        onTap: () => _selectionnerNiveau(index),
                        child: AnimatedContainer(
                          duration: const Duration(
                            milliseconds: 160,
                          ),
                          padding: const EdgeInsets.all(11),
                          decoration: BoxDecoration(
                            color: selected
                                ? const Color(0xFFE3F2FD)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(9),
                            border: Border.all(
                              color: selected
                                  ? const Color(0xFF1565C0)
                                  : Colors.grey.shade300,
                              width: selected ? 1.4 : 1,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Niveau ${index + 1}',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13,
                                        color: selected
                                            ? const Color(0xFF1565C0)
                                            : Colors.black87,
                                      ),
                                    ),
                                  ),
                                  if (selected)
                                    const Icon(
                                      Icons.check_circle,
                                      size: 16,
                                      color: Color(0xFF1565C0),
                                    ),
                                ],
                              ),

                              const SizedBox(height: 7),

                              Text(
                                'Masse : ${niveau.masse.masse}',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey.shade700,
                                ),
                              ),

                              Text(
                                'K : ${barre.K}  |  Nombre : ${barre.nombre}',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(10),
                child: SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _ajouterNiveau,
                    icon: const Icon(Icons.add, size: 17),
                    label: const Text(
                      'Ajouter',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        // Éditeur du niveau sélectionné.
        Expanded(
          child: Column(
            children: [
              Expanded(
                child: NiveauEditor(
                  key: ValueKey(indexActuel),
                  numeroNiveau: indexActuel + 1,
                  niveau: niveaux[indexActuel],
                  onChanged: (nouveauNiveau) {
                    _modifierNiveau(
                      indexActuel,
                      nouveauNiveau,
                    );
                  },
                ),
              ),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      color: Colors.grey.shade300,
                    ),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton.icon(
                      onPressed: niveaux.length > 1
                          ? () => _supprimerNiveau(indexActuel)
                          : null,
                      icon: const Icon(
                        Icons.delete_outline,
                        color: Colors.red,
                        size: 18,
                      ),
                      label: const Text(
                        'Supprimer ce niveau',
                        style: TextStyle(
                          color: Colors.red,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
