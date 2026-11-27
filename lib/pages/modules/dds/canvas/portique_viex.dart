import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/portique.dart';
import 'drawing_painter.dart';

class PortiqueView extends StatefulWidget {
  final Portique portique;

  const PortiqueView({super.key, required this.portique});

  @override
  State<PortiqueView> createState() => _PortiqueViewState();
}

class _PortiqueViewState extends State<PortiqueView> {
  static const double _zoomMax = 4.0;
  static const double _hauteurParNiveau = 130.0;
  static const double _largeurDessin = 340.0;
  static const double _jeu = 30.0;

  final TransformationController _controller = TransformationController();

  String? _signature;

  double _zoomInitial = 1.0;
  double _translationX = 0.0;
  double _translationY = 0.0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // Retour au zoom initial et au centre.
  void _recentrer() {
    _controller.value = Matrix4.identity()
      ..translateByDouble(_translationX, _translationY, 0, 1)
      ..scaleByDouble(_zoomInitial, _zoomInitial, 1, 1);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final vueW = constraints.maxWidth;
        final vueH = constraints.maxHeight.isFinite
            ? constraints.maxHeight
            : 400.0;

        // Dimensions du dessin.
        final dessinW = _largeurDessin;

        final dessinH =
            widget.portique.nombreNiveaux * _hauteurParNiveau + 100.0;

        // Zoom minimum calculé pour faire tenir tout le dessin.
        final zoomMin = math
            .min(vueW / (dessinW + 2 * _jeu), vueH / (dessinH + 2 * _jeu))
            .clamp(0.01, 1.0)
            .toDouble();

        // Marges identiques autour du dessin.
        final margeX = math.max(_jeu, (vueW / zoomMin - dessinW) / 2);

        final margeY = math.max(_jeu, (vueH / zoomMin - dessinH) / 2);

        // Détection des changements de dimensions.
        final signature = '${widget.portique.nombreNiveaux}|$vueW|$vueH';

        if (_signature != signature) {
          _zoomInitial = zoomMin;

          _translationX = (vueW - dessinW * zoomMin) / 2;

          _translationY = (vueH - dessinH * zoomMin) / 2;

          _recentrer();

          _signature = signature;
        }

        return Stack(
          children: [
            Positioned.fill(
              child: Container(
                color: Colors.white,
                child: InteractiveViewer(
                  transformationController: _controller,

                  // Le zoom initial est la limite absolue.
                  minScale: _zoomInitial,
                  maxScale: _zoomMax,

                  boundaryMargin: EdgeInsets.symmetric(
                    horizontal: margeX,
                    vertical: margeY,
                  ),

                  constrained: false,

                  interactionEndFrictionCoefficient: 0.0000000001,

                  child: CustomPaint(
                    size: Size(dessinW, dessinH),
                    painter: PortiquePainter(portique: widget.portique),
                  ),
                ),
              ),
            ),

            // Bouton de recentrage.
            Positioned(
              right: 15,
              bottom: 15,
              child: Material(
                color: Colors.white,
                elevation: 0,
                shape: const CircleBorder(),
                child: IconButton(
                  tooltip: 'Recentrer le dessin',
                  onPressed: _recentrer,
                  icon: const Icon(
                    Icons.center_focus_strong,
                    color: Colors.black87,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
