import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

/// The brand's signature atmospheric backdrop (see `zeno-design.md` → Overview).
///
/// A soft *horizontal* wash — cream → sherbet orange → lavender → indigo → ruby
/// — kept pale and low-opacity so it reads as atmosphere, not a saturated blob.
/// Two gentle radial blooms add organic depth.
///
/// - Default (band): a fixed-height strip that fades to transparent at the
///   bottom, for screens where content sits on white canvas below.
/// - [cover]: fills the available space and keeps a faint wash all the way down,
///   for full-screen backdrops (e.g. login). Use inside a `Positioned.fill`.
///
/// Purely decorative → excluded from semantics. GPU gradients only (no blur).
class GradientMesh extends StatelessWidget {
  const GradientMesh({super.key, this.height = 300, this.cover = false});

  /// Height of the band (ignored when [cover] is true / inside Positioned.fill).
  final double height;

  /// Fill the parent and keep a faint wash across the whole surface.
  final bool cover;

  @override
  Widget build(BuildContext context) {
    final mesh = ShaderMask(
      shaderCallback:
          (rect) => LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors:
                cover
                    // Keep a faint wash to the bottom for full-screen use.
                    ? [
                      Colors.white,
                      Colors.white,
                      Colors.white.withValues(alpha: 0.35),
                    ]
                    // Fade fully out for the band variant.
                    : [Colors.white, Colors.white, Colors.transparent],
            stops: cover ? const [0.0, 0.45, 1.0] : const [0.0, 0.35, 1.0],
          ).createShader(rect),
      blendMode: BlendMode.dstIn,
      child: Stack(
        fit: StackFit.expand,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.canvasCream.withValues(alpha: 0.55),
                  AppColors.warning.withValues(alpha: 0.16),
                  AppColors.primarySoft.withValues(alpha: 0.18),
                  AppColors.primary.withValues(alpha: 0.16),
                  AppColors.ruby.withValues(alpha: 0.12),
                ],
                stops: const [0.0, 0.30, 0.55, 0.80, 1.0],
              ),
            ),
          ),
          _bloom(
            alignment: const Alignment(-0.9, -1.0),
            radius: 1.0,
            color: AppColors.canvasCream,
            opacity: 0.5,
          ),
          _bloom(
            alignment: const Alignment(1.0, -0.7),
            radius: 0.9,
            color: AppColors.primarySoft,
            opacity: 0.22,
          ),
        ],
      ),
    );

    return ExcludeSemantics(
      child:
          cover
              ? mesh
              : SizedBox(height: height, width: double.infinity, child: mesh),
    );
  }

  Widget _bloom({
    required Alignment alignment,
    required double radius,
    required Color color,
    required double opacity,
  }) {
    return Align(
      alignment: alignment,
      child: FractionallySizedBox(
        widthFactor: 1.0,
        heightFactor: 1.2,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              radius: radius,
              colors: [
                color.withValues(alpha: opacity),
                color.withValues(alpha: 0),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
