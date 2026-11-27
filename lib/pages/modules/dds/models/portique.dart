import 'niveau.dart';

class Portique {
  final List<Niveau> niveaux;

  Portique({
    required this.niveaux,
  });

  int get nombreNiveaux => niveaux.length;
}