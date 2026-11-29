
import 'package:material_ui/material_ui.dart';

import 'canvas/portique_viex.dart';
import 'models/portique.dart';
import 'models/niveau.dart';
import 'models/masse.dart';
import 'models/barre.dart';
import 'calcul/methodes/determinant_solver.dart';
import 'navigation/dds_sidebar.dart';
import 'panels/edition/edition_panel.dart';
import 'panels/calcul/calcul_panel.dart';
import 'panels/resultats/resultats_panel.dart';

class ModuleDds extends StatefulWidget {
  const ModuleDds({super.key});

  @override
  State<ModuleDds> createState() => _ModuleDdsState();
}

class _ModuleDdsState extends State<ModuleDds> {
  late Portique portique;

  int _selectedIndex = 0;

  List<DeterminantResult> _resultats = [];

  List<List<double>>? _matriceK;
  List<List<double>>? _matriceM;

  @override
  void initState() {
    super.initState();

    portique = Portique(
      niveaux: [
        Niveau(
          masse: Masse(masse: 200),
          barres: [
            Barre(K: 100000, nombre: 2),
          ],
        ),
        Niveau(
          masse: Masse(masse: 200),
          barres: [
            Barre(K: 100000, nombre: 2),
          ],
        ),
      ],
    );
  }

  Widget _construirePanneau() {
    switch (_selectedIndex) {
      // PANNEAU ÉDITION
      case 0:
        return EditionPanel(
          portique: portique,
          onChanged: (nouveauPortique) {
            setState(() {
              portique = nouveauPortique;

              _resultats = [];
              _matriceK = null;
              _matriceM = null;
            });
          },
        );

      // PANNEAU CALCUL
      case 1:
        return CalculPanel(
          portique: portique,

          onResultats: (resultats) {
            setState(() {
              _resultats = resultats;
            });
          },

          onMatrices: (solver) {
            setState(() {
              _matriceK = solver?.matriceKValeurs;
              _matriceM = solver?.matriceMValeurs;
            });
          },

          onCalculTermine: () {
            setState(() {
              _selectedIndex = 2;
            });
          },
        );

      // PANNEAU RÉSULTATS
      case 2:
        return ResultatsPanel(
          resultats: _resultats,
          matriceK: _matriceK,
          matriceM: _matriceM,
          onAllerAuCalcul: () {
            setState(() {
              _selectedIndex = 1;
            });
          },
        );

      default:
        return const SizedBox.shrink();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'DDS',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF1565C0),
        toolbarHeight: 32,
        elevation: 0,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(
              Icons.close,
              color: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
        ],
      ),

      body: Row(
        children: [
          // BARRE DE NAVIGATION
          DdsSidebar(
            selectedIndex: _selectedIndex,
            onTap: (index) {
              setState(() {
                _selectedIndex = index;
              });
            },
          ),

          // PANNEAU PRINCIPAL
          Expanded(
            flex: 5,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: Colors.black),
              ),
              child: _construirePanneau(),
            ),
          ),

          // DESSIN DU PORTIQUE
          Expanded(
            flex: 2,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: Colors.black),
              ),
              child: PortiqueView(
                portique: portique,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
