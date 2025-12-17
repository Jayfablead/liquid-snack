import 'dart:ui';
import 'package:flutter/material.dart';

// import 'const.dart'; // Uncomment if you need your custom font

void showLiquidDockSnackBar(
    BuildContext context, {
      required String message,
      IconData? icon,
      Color? color,
    }) {
  final overlay = Overlay.of(context);
  final topPadding = MediaQuery.of(context).padding.top;

  late OverlayEntry overlayEntry;

  overlayEntry = OverlayEntry(
    builder: (context) => Positioned(
      top: topPadding + 10,
      left: 0,
      right: 0,
      child: Center(
        child: _DockMorphEntry(
          message: message,
          icon: icon,
          tintColor: color,
          onDismiss: () {
            overlayEntry.remove();
          },
        ),
      ),
    ),
  );

  overlay.insert(overlayEntry);
}

class _DockMorphEntry extends StatefulWidget {
  final String message;
  final IconData? icon;
  final Color? tintColor;
  final VoidCallback onDismiss;

  const _DockMorphEntry({
    required this.message,
    required this.onDismiss,
    this.icon,
    this.tintColor,
  });

  @override
  State<_DockMorphEntry> createState() => _DockMorphEntryState();
}

class _DockMorphEntryState extends State<_DockMorphEntry>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  late Animation<double> _widthAnimation;
  late Animation<double> _heightAnimation;
  late Animation<double> _contentFade;
  late Animation<BorderRadius?> _radiusAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _widthAnimation = Tween<double>(begin: 90.0, end: 320.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const ElasticOutCurve(0.85),
      ),
    );

    _heightAnimation = Tween<double>(begin: 35.0, end: 70.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const ElasticOutCurve(0.85),
      ),
    );

    _contentFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.25, 0.6, curve: Curves.easeOut),
      ),
    );

    _radiusAnimation = BorderRadiusTween(
      begin: BorderRadius.circular(50),
      end: BorderRadius.circular(24),
    ).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );

    _controller.forward();

    Future.delayed(const Duration(seconds: 4), () async {
      if (mounted) {
        await _controller.reverse().orCancel;
        widget.onDismiss();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool hasColor = widget.tintColor != null;
    final Color baseColor = widget.tintColor ?? Colors.black;
    const textColor = Colors.white;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          width: _widthAnimation.value,
          height: _heightAnimation.value,
          decoration: BoxDecoration(
            borderRadius: _radiusAnimation.value,
            // CHANGED: Shadow is now much softer
            boxShadow: [
              BoxShadow(
                // Reduced opacity from 0.4 to 0.15/0.2
                color: baseColor.withOpacity(hasColor ? 0.2 : 0.15),
                // Reduced blur from 30 to 20 for a cleaner look
                blurRadius: 20,
                spreadRadius: -4,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: _radiusAnimation.value ?? BorderRadius.zero,
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 25, sigmaY: 25),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: _radiusAnimation.value,
                  // Background Opacity
                  color: baseColor.withOpacity(hasColor ? 0.55 : 0.4),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.12),
                    width: 1.0,
                  ),
                  // Gradient Sheen
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      hasColor
                          ? Colors.white.withOpacity(0.3)
                          : Colors.white.withOpacity(0.15),
                      hasColor
                          ? baseColor.withOpacity(0.1)
                          : Colors.white.withOpacity(0.05),
                      baseColor.withOpacity(0.0),
                      baseColor.withOpacity(0.1),
                    ],
                    stops: const [0.0, 0.2, 0.5, 1.0],
                  ),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: FadeTransition(
                  opacity: _contentFade,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (widget.icon != null) ...[
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            widget.icon,
                            size: 20,
                            color: textColor.withOpacity(0.9),
                          ),
                        ),
                        const SizedBox(width: 15),
                      ],
                      Flexible(
                        child: Text(
                          widget.message,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: textColor,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 0.3,
                            decoration: TextDecoration.none,
                            // fontFamily: 'Manrope',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}