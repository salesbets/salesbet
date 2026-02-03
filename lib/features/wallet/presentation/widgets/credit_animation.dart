import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sales_bets/core/theme/app_colors.dart';

/// Animates a credit change by floating a "+amount" or "-amount" label
/// upward and fading it out.
///
/// Trigger the animation by providing a new [changeAmount] value.
/// Positive values show green "+X" and negative values show orange "-X".
///
/// Usage:
/// ```dart
/// CreditAnimation(
///   changeAmount: 250,
///   onComplete: () => print('Animation done'),
/// )
/// ```
class CreditAnimation extends StatefulWidget {
  const CreditAnimation({
    super.key,
    required this.changeAmount,
    this.onComplete,
  });

  /// The credit change to animate. Positive = credit, negative = debit.
  /// When 0, nothing is displayed.
  final int changeAmount;

  /// Called when the animation completes.
  final VoidCallback? onComplete;

  @override
  State<CreditAnimation> createState() => _CreditAnimationState();
}

class _CreditAnimationState extends State<CreditAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _slideAnimation;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;

  static final _numberFormat = NumberFormat('#,###');

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _slideAnimation = Tween<double>(begin: 0, end: -60).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutCubic,
      ),
    );

    _fadeAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.5, 1.0, curve: Curves.easeIn),
      ),
    );

    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.5, end: 1.2)
            .chain(CurveTween(curve: Curves.easeOutBack)),
        weight: 30,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.2, end: 1.0)
            .chain(CurveTween(curve: Curves.easeInOut)),
        weight: 20,
      ),
      TweenSequenceItem(
        tween: ConstantTween<double>(1.0),
        weight: 50,
      ),
    ]).animate(_controller);

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        widget.onComplete?.call();
      }
    });

    if (widget.changeAmount != 0) {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(covariant CreditAnimation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.changeAmount != oldWidget.changeAmount &&
        widget.changeAmount != 0) {
      _controller.reset();
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.changeAmount == 0) {
      return const SizedBox.shrink();
    }

    final isPositive = widget.changeAmount > 0;
    final color = isPositive ? AppColors.success : AppColors.secondary;
    final sign = isPositive ? '+' : '-';
    final formatted = _numberFormat.format(widget.changeAmount.abs());

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _slideAnimation.value),
          child: Opacity(
            opacity: _fadeAnimation.value,
            child: Transform.scale(
              scale: _scaleAnimation.value,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: color.withValues(alpha: 0.3),
                    width: 1,
                  ),
                ),
                child: Text(
                  '$sign$formatted',
                  style: TextStyle(
                    color: color,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    fontFeatures: const [FontFeature.tabularFigures()],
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

/// A convenience wrapper that tracks the previous balance and automatically
/// triggers a [CreditAnimation] when the balance changes.
class CreditChangeTracker extends StatefulWidget {
  const CreditChangeTracker({
    super.key,
    required this.currentBalance,
    required this.child,
  });

  /// The current balance value. Changes trigger the animation overlay.
  final int currentBalance;

  /// The child widget to display beneath the animation overlay.
  final Widget child;

  @override
  State<CreditChangeTracker> createState() => _CreditChangeTrackerState();
}

class _CreditChangeTrackerState extends State<CreditChangeTracker> {
  int _previousBalance = 0;
  int _animatingDelta = 0;

  @override
  void initState() {
    super.initState();
    _previousBalance = widget.currentBalance;
  }

  @override
  void didUpdateWidget(covariant CreditChangeTracker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.currentBalance != oldWidget.currentBalance) {
      setState(() {
        _animatingDelta = widget.currentBalance - _previousBalance;
        _previousBalance = widget.currentBalance;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.topCenter,
      children: [
        widget.child,
        if (_animatingDelta != 0)
          Positioned(
            top: -10,
            child: CreditAnimation(
              changeAmount: _animatingDelta,
              onComplete: () {
                if (mounted) {
                  setState(() => _animatingDelta = 0);
                }
              },
            ),
          ),
      ],
    );
  }
}
