
import 'package:matrices/matrices.dart';

class MatriceBuilder {
  /// Construction de la matrice de rigidité K.
  ///
  /// Les étages sont classés du bas vers le haut.
  static Matrix64 construireRigidite(List<double> rigidites) {
    final int n = rigidites.length;

    final lignes = List.generate(
      n,
      (_) => List<double>.filled(n, 0),
    );

    for (int i = 0; i < n; i++) {
      lignes[i][i] = rigidites[i];

      if (i < n - 1) {
        lignes[i][i] += rigidites[i + 1];

        lignes[i][i + 1] = -rigidites[i + 1];
        lignes[i + 1][i] = -rigidites[i + 1];
      }
    }

    return Matrix64(lignes);
  }

  /// Construction de la matrice diagonale de masse M.
  static Matrix64 construireMasse(List<double> masses) {
    final int n = masses.length;

    final lignes = List.generate(
      n,
      (_) => List<double>.filled(n, 0),
    );

    for (int i = 0; i < n; i++) {
      lignes[i][i] = masses[i];
    }

    return Matrix64(lignes);
  }

  /// Conversion d'une Matrix64 en List List double>>.
  static List<List<double>> extraireValeurs(
    Matrix64 matrice,
    int dimension,
  ) {
    return List.generate(
      dimension,
      (i) => List.generate(
        dimension,
        (j) => matrice[i][j],
      ),
    );
  }
}
