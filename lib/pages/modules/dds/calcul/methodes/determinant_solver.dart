import 'dart:math' as math;

import 'package:matrices/matrices.dart';

import 'models/determinant_result.dart';
import 'matrices/matrice_builder.dart';
import 'resolution/eigenvalue_solver.dart';

export 'models/determinant_result.dart';

class DeterminantSolver {
  final List<double> masses;
  final List<double> rigidites;

  late final Matrix64 matriceK;
  late final Matrix64 matriceM;

  DeterminantSolver({
    required List<double> masses,
    required List<double> rigidites,
  }) : masses = List.unmodifiable(masses),
       rigidites = List.unmodifiable(rigidites) {
    _verifierDonnees();

    matriceK = MatriceBuilder.construireRigidite(this.rigidites);
    matriceM = MatriceBuilder.construireMasse(this.masses);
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
  // 2. MATRICES POUR L'AFFICHAGE
  // ---------------------------------------------------------

  List<List<double>> get matriceKValeurs {
    return MatriceBuilder.extraireValeurs(matriceK, masses.length);
  }

  List<List<double>> get matriceMValeurs {
    return MatriceBuilder.extraireValeurs(matriceM, masses.length);
  }

  // ---------------------------------------------------------
  // 3. CALCUL DU DETERMINANT
  // ---------------------------------------------------------

  double calculerDeterminant(double lambda) {
  final matriceA = matriceK - matriceM * lambda;

  return matriceA.determinant;
}

  // ---------------------------------------------------------
  // 4. CALCUL DES PULSATIONS PROPRES
  // ---------------------------------------------------------

  List<DeterminantResult> calculer() {
    final solver = EigenvalueSolver(
      masses: masses,
      matriceK: matriceK,
      matriceM: matriceM,
    );

    final List<double> valeursPropres = solver.chercher();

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
        DeterminantResult(mode: i + 1, lambda: lambda, omega: omega),
      );
    }

    return resultats;
  }
}
