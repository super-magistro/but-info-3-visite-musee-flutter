import 'package:flutter/material.dart';

class BlinkingOpacity extends StatefulWidget {
  const BlinkingOpacity({
    //Toujours assigner à super.key la valeur de UniqueKey()
    required super.key,
    required this.child,
    this.isEnabled = false,
  });

  final Widget child;

  final bool isEnabled;

  @override
  State<BlinkingOpacity> createState() => _BlinkingOpacityState();
}

class _BlinkingOpacityState extends State<BlinkingOpacity>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
      reverseDuration: const Duration(milliseconds: 500),
    );

    _animation = Tween<double>(begin: 1, end: 0).animate(_animationController);

    if (widget.isEnabled) {
      _animationController.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(final BuildContext context) => FadeTransition(
        opacity: _animation,
        child: widget.child,
      );
}
