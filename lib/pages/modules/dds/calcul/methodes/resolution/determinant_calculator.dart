
import 'package:matrices/matrices.dart';

class DeterminantCalculator {
  final Matrix64 matriceK;
  final Matrix64 matriceM;

  const DeterminantCalculator({
    required this.matriceK,
    required this.matriceM,
  });

  /// Calcule det(K - lambda * M).
  double calculer(double lambda) {
    final Matrix64 matriceA = matriceK - matriceM * lambda;

    return matriceA.determinant;
  }
}
