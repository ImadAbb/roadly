import 'package:material_ui/material_ui.dart';

class DdsSidebar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int>? onTap;

  const DdsSidebar({super.key, this.selectedIndex = 0, this.onTap});

  static const Color _primaryColor = Color(0xFF1565C0);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 75,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.black, width: 1),
      ),
      child: Column(
        children: [
          const SizedBox(height: 20),

          _buildItem(index: 0, icon: Icons.edit_note, label: 'Édition'),

          const SizedBox(height: 12),

          _buildItem(index: 1, icon: Icons.calculate_outlined, label: 'Calcul'),

          const SizedBox(height: 12),

          _buildItem(
            index: 2,
            icon: Icons.analytics_outlined,
            label: 'Résultats',
          ),
        ],
      ),
    );
  }

  Widget _buildItem({
    required int index,
    required IconData icon,
    required String label,
  }) {
    final isSelected = selectedIndex == index;

    return InkWell(
      borderRadius: BorderRadius.circular(10),
       onTap: () => onTap?.call(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 62,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? _primaryColor.withValues(alpha: 0.10)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 25,
              color: isSelected ? _primaryColor : Colors.grey.shade600,
            ),
            const SizedBox(height: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                color: isSelected ? _primaryColor : Colors.grey.shade700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
