
import 'dart:math' as math;

import 'package:matrices/matrices.dart';

/// Résultat d'un mode propre.
class DeterminantResult {
  final int mode;
  final double lambda;
  final double omega;

  const DeterminantResult({
    required this.mode,
    required this.lambda,
    required this.omega,
  });
}

/// Calcul modal par la méthode du déterminant.
///
/// Résolution de :
///
/// det(K - lambda * M) = 0
///
/// avec lambda = omega².
///
/// Les étages sont classés du bas vers le haut.
class DeterminantSolver {
  final List<double> masses;
  final List<double> rigidites;

  late final Matrix64 matriceK;
  late final Matrix64 matriceM;

  DeterminantSolver({
    required List<double> masses,
    required List<double> rigidites,
  })  : masses = List.unmodifiable(masses),
        rigidites = List.unmodifiable(rigidites) {
    _verifierDonnees();

    matriceK = _construireMatriceRigidite();
    matriceM = _construireMatriceMasse();
  }

  // ---------------------------------------------------------
  // 1. VERIFICATION DES DONNEES
  // ---------------------------------------------------------

  void _verifierDonnees() {
    if (masses.isEmpty) {
      throw ArgumentError('Le bâtiment ne contient aucun étage.');
    }

    if (masses.length != rigidites.length) {
      throw ArgumentError(
        'Le nombre de masses et de rigidités doit être identique.',
      );
    }

    for (int i = 0; i < masses.length; i++) {
      if (!masses[i].isFinite || masses[i] <= 0) {
        throw ArgumentError('Masse invalide à l’étage ${i + 1}.');
      }

      if (!rigidites[i].isFinite || rigidites[i] <= 0) {
        throw ArgumentError('Rigidité invalide à l’étage ${i + 1}.');
      }
    }
  }

  // ---------------------------------------------------------
  // 2. CONSTRUCTION DE LA MATRICE DE RIGIDITE K
  // ---------------------------------------------------------

  Matrix64 _construireMatriceRigidite() {
    final int n = masses.length;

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

  // ---------------------------------------------------------
  // 3. CONSTRUCTION DE LA MATRICE DE MASSE M
  // ---------------------------------------------------------

  Matrix64 _construireMatriceMasse() {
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

  // ---------------------------------------------------------
  // 4. CALCUL DU DETERMINANT
  // ---------------------------------------------------------

  /// Calcule det(K - lambda * M).
  double calculerDeterminant(double lambda) {
    final Matrix64 matriceA = matriceK - matriceM * lambda;

    return matriceA.determinant;
  }

  // ---------------------------------------------------------
  // 5. ESTIMATION DE LA BORNE SUPERIEURE
  // ---------------------------------------------------------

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

  // ---------------------------------------------------------
  // 6. RECHERCHE DES VALEURS PROPRES
  // ---------------------------------------------------------

  List<double> _chercherValeursPropres({
    int nombrePoints = 20000,
    int iterations = 100,
  }) {
    final double borne = _calculerBorneSuperieure();

    final List<double> valeursPropres = [];

    double lambdaGauche = 0;
    double determinantGauche = calculerDeterminant(0);

    for (int i = 1; i <= nombrePoints; i++) {
      final double lambdaDroite = borne * i / nombrePoints;

      final double determinantDroite =
          calculerDeterminant(lambdaDroite);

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
          final double fMilieu = calculerDeterminant(milieu);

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

  // ---------------------------------------------------------
  // 7. CALCUL DES PULSATIONS PROPRES
  // ---------------------------------------------------------

  List<DeterminantResult> calculer() {
    final List<double> valeursPropres =
        _chercherValeursPropres();

    if (valeursPropres.length != masses.length) {
      throw StateError(
        'Nombre de modes détectés : ${valeursPropres.length}. '
        'Nombre de modes attendus : ${masses.length}. '
        'La recherche numérique doit être affinée.',
      );
    }

    final List<DeterminantResult> resultats = [];

    for (int i = 0; i < valeursPropres.length; i++) {
      final double lambda = valeursPropres[i];

      if (lambda <= 0) {
        throw StateError('Valeur propre non positive détectée.');
      }

      final double omega = math.sqrt(lambda);

      resultats.add(
        DeterminantResult(
          mode: i + 1,
          lambda: lambda,
          omega: omega,
        ),
      );
    }

    return resultats;
  }
}
