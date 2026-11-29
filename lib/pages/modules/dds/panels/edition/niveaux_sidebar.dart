import 'package:material_ui/material_ui.dart';

import '../../models/barre.dart';
import '../../models/niveau.dart';

class NiveauxSidebar extends StatelessWidget {
  final List<Niveau> niveaux;
  final int indexActuel;
  final ValueChanged<int> onSelected;
  final VoidCallback onAjouter;

  const NiveauxSidebar({
    super.key,
    required this.niveaux,
    required this.indexActuel,
    required this.onSelected,
    required this.onAjouter,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 205,
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        border: Border(right: BorderSide(color: Colors.grey.shade300)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 18, 10, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Niveaux',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Text(
                  '${niveaux.length}',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              itemCount: niveaux.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _NiveauCard(
                    niveau: niveaux[index],
                    numero: index + 1,
                    selected: index == indexActuel,
                    onTap: () => onSelected(index),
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
                onPressed: onAjouter,
                icon: const Icon(Icons.add, size: 17),
                label: const Text('Ajouter', style: TextStyle(fontSize: 12)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NiveauCard extends StatelessWidget {
  final Niveau niveau;
  final int numero;
  final bool selected;
  final VoidCallback onTap;

  const _NiveauCard({
    required this.niveau,
    required this.numero,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final barre = niveau.barres.isNotEmpty
        ? niveau.barres.first
        : Barre(K: 10.0, nombre: 1);

    return InkWell(
      borderRadius: BorderRadius.circular(9),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFE3F2FD) : Colors.white,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(
            color: selected ? const Color(0xFF1565C0) : Colors.grey.shade300,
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
                    'Niveau $numero',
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
              style: TextStyle(fontSize: 11, color: Colors.grey.shade700),
            ),
            Text(
              'K : ${barre.K}  |  Nombre : ${barre.nombre}',
              style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }
}
