import 'package:flutter/material.dart';
import 'package:khesht/utils/platform_image.dart';

class StatementPreviewPage extends StatefulWidget {
  final String path;
  final double width;
  final double height;

  const StatementPreviewPage({
    super.key,
    required this.path,
    required this.width,
    required this.height,
  });

  @override
  State<StatementPreviewPage> createState() => _StatementPreviewPageState();
}

class _StatementPreviewPageState extends State<StatementPreviewPage> {
  final TransformationController _controller = TransformationController();
  bool _zoomed = false;
  double _scale = 1.0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggleZoom() {
    _zoomed = !_zoomed;
    _scale = _zoomed ? 2.0 : 1.0;
    _controller.value = Matrix4.identity()..scale(_scale);
    setState(() {});
  }

  void _updateScale() {
    final scale = _controller.value
        .getMaxScaleOnAxis()
        .clamp(1.0, 4.0)
        .toDouble();
    final zoomed = scale > 1.01;
    if ((scale - _scale).abs() > 0.01 || zoomed != _zoomed) {
      setState(() {
        _scale = scale;
        _zoomed = zoomed;
      });
    }
  }

  void _updateZoomState() {
    if (mounted) _updateScale();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.width,
      height: widget.height * _scale,
      child: Align(
        alignment: Alignment.topCenter,
        child: GestureDetector(
          onDoubleTap: _toggleZoom,
          child: InteractiveViewer(
            transformationController: _controller,
            constrained: false,
            alignment: Alignment.topCenter,
            panEnabled: _zoomed,
            scaleEnabled: true,
            minScale: 1,
            maxScale: 4,
            boundaryMargin: EdgeInsets.zero,
            clipBehavior: Clip.none,
            onInteractionUpdate: (_) => _updateScale(),
            onInteractionEnd: (_) => _updateZoomState(),
            child: SizedBox(
              width: widget.width,
              height: widget.height,
              child: platformImage(widget.path, fit: BoxFit.fill),
            ),
          ),
        ),
      ),
    );
  }
}
