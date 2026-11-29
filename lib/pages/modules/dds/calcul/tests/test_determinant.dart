
// ignore_for_file: avoid_print

import '../methodes/determinant_solver.dart';

void main() {
  print('================================');
  print(' TEST DE LA METHODE DU DETERMINANT');
  print('================================');

  final solver = DeterminantSolver(
    masses: [200, 200],
    rigidites: [200000, 200000],
  );

  print('\nMatrice de rigidité K :');
  print(solver.matriceK);

  print('\nMatrice de masse M :');
  print(solver.matriceM);

  print('\nRésultats :');

  try {
    final resultats = solver.calculer();

    for (final resultat in resultats) {
      print('\nMode ${resultat.mode}');
      print('Lambda     : ${resultat.lambda}');
      print('Omega      : ${resultat.omega} rad/s');
    }

    print('\nTEST TERMINE.');
  } catch (e) {
    print('\nERREUR : $e');
  }
}
