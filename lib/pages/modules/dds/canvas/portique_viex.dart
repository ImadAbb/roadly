
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/portique.dart';
import 'drawing_painter.dart';

class PortiqueView extends StatefulWidget {
  final Portique portique;

  const PortiqueView({
    super.key,
    required this.portique,
  });

  @override
  State<PortiqueView> createState() => _PortiqueViewState();
}

class _PortiqueViewState extends State<PortiqueView> {
  static const double _zoomMax = 4.0;
  static const double _hauteurParNiveau = 130.0;
  static const double _largeurDessin = 340.0;
  static const double _jeu = 30.0;

  final TransformationController _controller =
      TransformationController();

  double _zoomInitial = 1.0;
  double _translationX = 0.0;
  double _translationY = 0.0;

  String? _signature;

  bool _correctionEnCours = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Matrix4 _matriceInitiale() {
    return Matrix4.identity()
      ..setEntry(0, 0, _zoomInitial)
      ..setEntry(1, 1, _zoomInitial)
      ..setEntry(2, 2, 1.0)
      ..setEntry(0, 3, _translationX)
      ..setEntry(1, 3, _translationY);
  }

  void _recentrer() {
    _controller.value = _matriceInitiale();
  }

  void _verifierZoom() {
    if (_correctionEnCours) return;

    final zoomActuel =
        _controller.value.getMaxScaleOnAxis();

    if (zoomActuel < _zoomInitial - 0.0001) {
      _correctionEnCours = true;

      _controller.value = _matriceInitiale();

      _correctionEnCours = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final vueW = constraints.maxWidth;
        final vueH = constraints.maxHeight.isFinite
            ? constraints.maxHeight
            : 400.0;

        final nombreNiveaux =
            widget.portique.nombreNiveaux;

        final dessinW = _largeurDessin;
        final dessinH =
            nombreNiveaux * _hauteurParNiveau + 100.0;

        final largeurDisponible =
            math.max(1.0, vueW - 2 * _jeu);

        final hauteurDisponible =
            math.max(1.0, vueH - 2 * _jeu);

        final zoomMin = math.min(
          largeurDisponible / dessinW,
          hauteurDisponible / dessinH,
        ).clamp(0.001, 1.0).toDouble();

        final tx = (vueW - dessinW * zoomMin) / 2;
        final ty = (vueH - dessinH * zoomMin) / 2;

        final signature =
            '$nombreNiveaux|$vueW|$vueH';

        if (_signature != signature) {
          _zoomInitial = zoomMin;
          _translationX = tx;
          _translationY = ty;

          _signature = signature;

          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            _recentrer();
          });
        }

        return Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            Positioned.fill(
              child: InteractiveViewer(
                transformationController: _controller,
                minScale: _zoomInitial,
                maxScale: _zoomMax,
                boundaryMargin: const EdgeInsets.all(_jeu),
                constrained: false,
                onInteractionUpdate: (_) {
                  _verifierZoom();
                },
                onInteractionEnd: (_) {
                  _verifierZoom();
                },
                child: CustomPaint(
                  size: Size(dessinW, dessinH),
                  painter: PortiquePainter(
                    portique: widget.portique,
                  ),
                ),
              ),
            ),
            Positioned(
              right: 15,
              bottom: 15,
              child: Material(
                color: Colors.white,
                elevation: 3,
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
