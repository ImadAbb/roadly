
import 'dart:math' as math;

import 'package:matrices/matrices.dart';

import 'determinant_calculator.dart';

class EigenvalueSolver {
  final List<double> masses;
  final Matrix64 matriceK;
  final Matrix64 matriceM;

  late final DeterminantCalculator _calculator;

  EigenvalueSolver({
    required this.masses,
    required this.matriceK,
    required this.matriceM,
  }) {
    _calculator = DeterminantCalculator(
      matriceK: matriceK,
      matriceM: matriceM,
    );
  }

  /// Estimation de la borne supérieure des valeurs propres.
  double _calculerBorneSuperieure() {
    final int n = masses.length;

    double borne = 0;

    for (int i = 0; i < n; i++) {
      double somme = 0;

      for (int j = 0; j < n; j++) {
        somme += matriceK[i][j].abs() /
            math.sqrt(masses[i] * masses[j]);
      }

      if (somme > borne) {
        borne = somme;
      }
    }

    return borne * 1.1;
  }

  /// Recherche les valeurs propres par balayage et dichotomie.
  List<double> chercher({
    int nombrePoints = 20000,
    int iterations = 100,
  }) {
    final double borne = _calculerBorneSuperieure();

    if (!borne.isFinite || borne <= 0) {
      throw StateError('Impossible de déterminer une borne valide.');
    }

    final List<double> valeursPropres = [];

    double lambdaGauche = 0;
    double determinantGauche = _calculator.calculer(0);

    for (int i = 1; i <= nombrePoints; i++) {
      final double lambdaDroite = borne * i / nombrePoints;

      final double determinantDroite =
          _calculator.calculer(lambdaDroite);

      if (determinantGauche.isFinite &&
          determinantDroite.isFinite &&
          determinantGauche != 0 &&
          determinantDroite != 0 &&
          (determinantGauche < 0) !=
              (determinantDroite < 0)) {
        double gauche = lambdaGauche;
        double droite = lambdaDroite;
        double fGauche = determinantGauche;

        for (int j = 0; j < iterations; j++) {
          final double milieu = (gauche + droite) / 2;
          final double fMilieu = _calculator.calculer(milieu);

          if (!fMilieu.isFinite) {
            throw StateError(
              'Erreur numérique pendant la recherche des racines.',
            );
          }

          if (fMilieu == 0) {
            gauche = milieu;
            droite = milieu;
            break;
          }

          if ((fGauche < 0) != (fMilieu < 0)) {
            droite = milieu;
          } else {
            gauche = milieu;
            fGauche = fMilieu;
          }
        }

        valeursPropres.add((gauche + droite) / 2);
      }

      lambdaGauche = lambdaDroite;
      determinantGauche = determinantDroite;
    }

    valeursPropres.sort();

    return valeursPropres;
  }
}
