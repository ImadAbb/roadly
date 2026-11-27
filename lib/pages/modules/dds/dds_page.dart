import 'package:material_ui/material_ui.dart';

import 'canvas/portique_viex.dart';
import 'models/portique.dart';
import 'models/niveau.dart';
import 'models/masse.dart';
import 'models/barre.dart';
import 'navigation/dds_sidebar.dart';
import 'panels/edition/edition_panel.dart';

class ModuleDds extends StatefulWidget {
  const ModuleDds({super.key});

  @override
  State<ModuleDds> createState() => _ModuleDdsState();
}

class _ModuleDdsState extends State<ModuleDds> {
  late Portique portique;

  @override
  void initState() {
    super.initState();

    portique = Portique(
      niveaux: [
        Niveau(masse: Masse(masse: 100), barres: [Barre(K: 10, nombre: 1)]),
        Niveau(masse: Masse(masse: 50), barres: [Barre(K: 20, nombre: 2)]),
        Niveau(masse: Masse(masse: 200), barres: [Barre(K: 30, nombre: 3)]),
        Niveau(masse: Masse(masse: 400), barres: [Barre(K: 30, nombre: 4)]),
        Niveau(masse: Masse(masse: 400), barres: [Barre(K: 30, nombre: 5)]),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "DDS",
          style: TextStyle(color: Colors.white, fontSize: 16),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF1565C0),
        toolbarHeight: 32,
        elevation: 0,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.close, color: Colors.white),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
        ],
      ),
      body: Row(
        children: [
          // Barre verticale
          const DdsSidebar(),

          // Container principal
          Expanded(
            flex: 5,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: Colors.black),
              ),
              child: EditionPanel(
                portique: portique,
                onChanged: (nouveauPortique) {
                  setState(() {
                    portique = nouveauPortique;
                  });
                },
              ),
            ),
          ),

          // Container du dessin
          Expanded(
            flex: 2,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: Colors.black),
              ),
              child: PortiqueView(portique: portique),
            ),
          ),
        ],
      ),
    );
  }
}
