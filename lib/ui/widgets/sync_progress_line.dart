import 'package:flutter/material.dart';

class SyncProgressLine extends StatefulWidget {
  final Color color;
  final Color backgroundColor;
  final double height;

  const SyncProgressLine({
    super.key,
    this.color = const Color(0xFF2E7D32),
    this.backgroundColor = const Color(0x332E7D32),
    this.height = 3,
  });

  @override
  State<SyncProgressLine> createState() => _SyncProgressLineState();
}

class _SyncProgressLineState extends State<SyncProgressLine>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.height,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final segmentWidth = constraints.maxWidth * .24;
          return ClipRect(
            child: ColoredBox(
              color: widget.backgroundColor,
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  final left =
                      (constraints.maxWidth + segmentWidth) *
                          _controller.value -
                      segmentWidth;
                  return Stack(
                    children: [
                      Positioned(
                        left: left,
                        top: 0,
                        bottom: 0,
                        width: segmentWidth,
                        child: child!,
                      ),
                    ],
                  );
                },
                child: ColoredBox(color: widget.color),
              ),
            ),
          );
        },
      ),
    );
  }
}
