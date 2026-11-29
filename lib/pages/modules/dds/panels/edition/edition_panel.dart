import 'package:material_ui/material_ui.dart';

import '../../models/portique.dart';
import '../../models/niveau.dart';
import '../../models/masse.dart';
import '../../models/barre.dart';
import 'niveau_actions.dart';
import 'niveau_editor.dart';
import 'niveaux_sidebar.dart';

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
    widget.onChanged(Portique(niveaux: niveaux));
  }

  void _selectionnerNiveau(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _ajouterNiveau() {
    final niveaux = List<Niveau>.from(widget.portique.niveaux);

    niveaux.add(
      Niveau(masse: Masse(masse: 100), barres: [Barre(K: 10.0, nombre: 1)]),
    );

    _mettreAJour(niveaux);

    setState(() {
      _selectedIndex = niveaux.length - 1;
    });
  }

  void _supprimerNiveau(int index) {
    if (widget.portique.niveaux.length <= 1) return;

    final niveaux = List<Niveau>.from(widget.portique.niveaux);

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
    final niveaux = List<Niveau>.from(widget.portique.niveaux);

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

    final indexActuel = _selectedIndex.clamp(0, niveaux.length - 1).toInt();

    return Row(
      children: [
        NiveauxSidebar(
          niveaux: niveaux,
          indexActuel: indexActuel,
          onSelected: _selectionnerNiveau,
          onAjouter: _ajouterNiveau,
        ),
        Expanded(
          child: Column(
            children: [
              Expanded(
                child: NiveauEditor(
                  key: ValueKey(indexActuel),
                  numeroNiveau: indexActuel + 1,
                  niveau: niveaux[indexActuel],
                  onChanged: (nouveauNiveau) {
                    _modifierNiveau(indexActuel, nouveauNiveau);
                  },
                ),
              ),
              NiveauActions(
                peutSupprimer: niveaux.length > 1,
                onSupprimer: () => _supprimerNiveau(indexActuel),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
