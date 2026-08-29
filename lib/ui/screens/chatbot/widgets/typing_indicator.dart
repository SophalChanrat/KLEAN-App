import 'package:flutter/material.dart';
import 'package:klean_app/ui/theme/theme.dart';

class TypingIndicator extends StatelessWidget {
  final bool isStatic;

  const TypingIndicator({super.key, this.isStatic = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(KleanSpacings.s),
      decoration: BoxDecoration(
        color: KleanColors.backgroundAccent,
        borderRadius: BorderRadius.circular(KleanSpacings.radius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _TypingDot(index: 0, isStatic: isStatic),
          const SizedBox(width: 4),
          _TypingDot(index: 1, isStatic: isStatic),
          const SizedBox(width: 4),
          _TypingDot(index: 2, isStatic: isStatic),
        ],
      ),
    );
  }
}

class _TypingDot extends StatefulWidget {
  final int index;
  final bool isStatic;

  const _TypingDot({required this.index, this.isStatic = false});

  @override
  State<_TypingDot> createState() => _TypingDotState();
}

class _TypingDotState extends State<_TypingDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _animation = Tween<double>(
      begin: 0.4,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    if (!widget.isStatic) {
      Future.delayed(Duration(milliseconds: widget.index * 200), () {
        if (mounted) {
          _controller.repeat(reverse: true);
        }
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isStatic) {
      return Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(
          color: KleanColors.primary.withValues(alpha: 0.8),
          shape: BoxShape.circle,
        ),
      );
    }

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: KleanColors.textSecondary.withValues(
              alpha: _animation.value,
            ),
            shape: BoxShape.circle,
          ),
        );
      },
    );
  }
}
