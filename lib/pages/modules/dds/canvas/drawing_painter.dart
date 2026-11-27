
import 'package:material_ui/material_ui.dart';

import '../models/portique.dart';

class PortiquePainter extends CustomPainter {
  final Portique portique;

  PortiquePainter({
    required this.portique,
  });

  // Styles du dessin.
  final Paint barrePaint = Paint()
    ..color = const Color(0xFF1565C0)
    ..strokeWidth = 4
    ..strokeCap = StrokeCap.butt;

  final Paint massePaint = Paint()
    ..color = const Color(0xFFE3F2FD)
    ..style = PaintingStyle.fill;

  final Paint masseBorderPaint = Paint()
    ..color = const Color(0xFF1565C0)
    ..strokeWidth = 1.5
    ..style = PaintingStyle.stroke;

  final Paint solPaint = Paint()
    ..color = Colors.black
    ..strokeWidth = 2
    ..style = PaintingStyle.stroke;

  final Paint hachurePaint = Paint()
    ..color = Colors.black
    ..strokeWidth = 1.2
    ..style = PaintingStyle.stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final nombreNiveaux = portique.nombreNiveaux;

    if (nombreNiveaux <= 0) return;

    canvas.save();

    // Empêche tout élément de sortir du canevas.
    canvas.clipRect(Offset.zero & size);

    const margeHorizontale = 65.0;
    const margeVerticale = 30.0;

    final xGauche = margeHorizontale;
    final xDroite = size.width - margeHorizontale;

    final hauteurNiveau =
        (size.height - 2 * margeVerticale) / nombreNiveaux;

    final baseY = size.height - margeVerticale;

    final masseHeight =
        (hauteurNiveau * 0.3).clamp(14.0, 26.0);

    final demi = masseHeight / 2;

    final demiBarre = barrePaint.strokeWidth / 2;

    final xMin = xGauche + demiBarre;
    final xMax = xDroite - demiBarre;

    for (int i = 0; i < nombreNiveaux; i++) {
      final niveau = portique.niveaux[i];

      final basY = baseY - i * hauteurNiveau;
      final hautY = baseY - (i + 1) * hauteurNiveau;

      // Position des poteaux.
      final yDepart = i == 0 ? basY : basY - demi;
      final yArrivee = hautY + demi;

      final totalBarres = niveau.barres.fold<int>(
        0,
        (total, barre) => total + barre.nombre,
      );

      if (totalBarres > 0) {
        double xPoteau(int index) {
          if (totalBarres == 1) {
            return (xMin + xMax) / 2;
          }

          return xMin +
              (xMax - xMin) * index / (totalBarres - 1);
        }

        int indexGlobal = 0;

        for (final groupe in niveau.barres) {
          double sommeX = 0;

          for (int j = 0; j < groupe.nombre; j++) {
            final x = xPoteau(indexGlobal);

            sommeX += x;
            indexGlobal++;

            canvas.drawLine(
              Offset(x, yDepart),
              Offset(x, yArrivee),
              barrePaint,
            );
          }

          if (groupe.nombre > 0) {
            _drawText(
              canvas,
              '${groupe.nombre} x K=${groupe.K}',
              Offset(
                sommeX / groupe.nombre,
                (yDepart + yArrivee) / 2,
              ),
              fontSize: 10,
              color: Colors.black87,
              fond: Colors.white,
            );
          }
        }
      }

      // Masse du niveau.
      final masseRect = Rect.fromLTRB(
        xGauche,
        hautY - demi,
        xDroite,
        hautY + demi,
      );

      canvas.drawRect(masseRect, massePaint);
      canvas.drawRect(masseRect, masseBorderPaint);

      _drawText(
        canvas,
        'M = ${niveau.masse.masse}',
        masseRect.center,
        fontSize: 11,
        color: const Color(0xFF1565C0),
      );

      // Numéro du niveau.
      _drawText(
        canvas,
        'Niv ${i + 1}',
        Offset(22, (basY + hautY) / 2),
        fontSize: 11,
        color: Colors.black87,
      );
    }

    // Encastrement.
    _drawEncastrement(
      canvas,
      xGauche - 10,
      xDroite + 10,
      baseY,
    );

    canvas.restore();
  }

  // Encastrement : ligne de sol et hachures.
  void _drawEncastrement(
    Canvas canvas,
    double xDebut,
    double xFin,
    double y,
  ) {
    canvas.drawLine(
      Offset(xDebut, y),
      Offset(xFin, y),
      solPaint,
    );

    const pas = 8.0;
    const longueur = 8.0;

    for (double x = xDebut + pas;
        x <= xFin + longueur;
        x += pas) {
      canvas.drawLine(
        Offset(x, y),
        Offset(x - longueur, y + longueur),
        hachurePaint,
      );
    }
  }

  // Affichage du texte.
  void _drawText(
    Canvas canvas,
    String text,
    Offset position, {
    double fontSize = 12,
    Color color = Colors.black,
    Color? fond,
  }) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: fontSize,
          color: color,
          backgroundColor: fond,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    textPainter.paint(
      canvas,
      Offset(
        position.dx - textPainter.width / 2,
        position.dy - textPainter.height / 2,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant PortiquePainter oldDelegate) {
    return true;
  }
}
