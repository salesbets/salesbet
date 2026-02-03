import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sales_bets/core/theme/app_colors.dart';

/// Display style for the countdown timer.
enum SbCountdownStyle {
  /// Single-line compact format: "2d 5h 30m 15s".
  compact,

  /// Separate styled boxes for each time unit.
  expanded,
}

/// A countdown timer widget for the Sales Bets app.
///
/// Counts down to a target [DateTime] and displays the remaining time
/// in either compact or expanded format. Calls [onComplete] when the
/// countdown reaches zero.
///
/// Uses [Stream.periodic] for efficient 1-second updates.
///
/// ```dart
/// SbCountdownTimer(
///   targetTime: event.closingTime,
///   style: SbCountdownStyle.expanded,
///   onComplete: () => ref.refresh(eventProvider),
/// )
/// ```
class SbCountdownTimer extends StatefulWidget {
  const SbCountdownTimer({
    super.key,
    required this.targetTime,
    this.onComplete,
    this.style = SbCountdownStyle.compact,
    this.textColor,
    this.highlightColor,
    this.showSeconds = true,
    this.prefix,
  });

  /// The target [DateTime] to count down to.
  final DateTime targetTime;

  /// Callback invoked when the countdown reaches zero.
  final VoidCallback? onComplete;

  /// Display style: compact single-line or expanded boxes.
  final SbCountdownStyle style;

  /// Custom text color for the countdown digits.
  final Color? textColor;

  /// Highlight color for urgent countdowns (< 1 hour remaining).
  final Color? highlightColor;

  /// Whether to display seconds. Defaults to true.
  final bool showSeconds;

  /// Optional prefix text (e.g., "Closes in: ").
  final String? prefix;

  @override
  State<SbCountdownTimer> createState() => _SbCountdownTimerState();
}

class _SbCountdownTimerState extends State<SbCountdownTimer> {
  late StreamSubscription<int> _timerSubscription;
  Duration _remaining = Duration.zero;
  bool _isComplete = false;

  @override
  void initState() {
    super.initState();
    _updateRemaining();
    _timerSubscription = Stream.periodic(
      const Duration(seconds: 1),
      (count) => count,
    ).listen((_) {
      _updateRemaining();
    });
  }

  @override
  void didUpdateWidget(SbCountdownTimer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.targetTime != widget.targetTime) {
      _isComplete = false;
      _updateRemaining();
    }
  }

  @override
  void dispose() {
    _timerSubscription.cancel();
    super.dispose();
  }

  void _updateRemaining() {
    final now = DateTime.now();
    final difference = widget.targetTime.difference(now);

    if (difference.isNegative && !_isComplete) {
      _isComplete = true;
      if (mounted) {
        setState(() {
          _remaining = Duration.zero;
        });
        widget.onComplete?.call();
      }
      return;
    }

    if (!_isComplete && mounted) {
      setState(() {
        _remaining = difference;
      });
    }
  }

  int get _days => _remaining.inDays;
  int get _hours => _remaining.inHours.remainder(24);
  int get _minutes => _remaining.inMinutes.remainder(60);
  int get _seconds => _remaining.inSeconds.remainder(60);

  bool get _isUrgent => _remaining.inHours < 1 && !_isComplete;

  Color get _effectiveColor {
    if (_isUrgent) {
      return widget.highlightColor ?? AppColors.live;
    }
    return widget.textColor ?? AppColors.textPrimary;
  }

  @override
  Widget build(BuildContext context) {
    if (_isComplete) {
      return Text(
        'Ended',
        style: TextStyle(
          color: AppColors.textTertiary,
          fontSize: widget.style == SbCountdownStyle.compact ? 14 : 16,
          fontWeight: FontWeight.w600,
        ),
      );
    }

    switch (widget.style) {
      case SbCountdownStyle.compact:
        return _buildCompact();
      case SbCountdownStyle.expanded:
        return _buildExpanded();
    }
  }

  Widget _buildCompact() {
    final parts = <String>[];

    if (_days > 0) parts.add('${_days}d');
    if (_hours > 0 || _days > 0) parts.add('${_hours}h');
    parts.add('${_minutes}m');
    if (widget.showSeconds) parts.add('${_seconds}s');

    final text = parts.join(' ');

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.prefix != null)
          Text(
            widget.prefix!,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w400,
            ),
          ),
        if (_isUrgent)
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: Icon(
              Icons.schedule_rounded,
              color: _effectiveColor,
              size: 14,
            ),
          ),
        Text(
          text,
          style: TextStyle(
            color: _effectiveColor,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }

  Widget _buildExpanded() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.prefix != null) ...[
          Text(
            widget.prefix!,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 8),
        ],
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_days > 0) ...[
              _TimeUnit(
                value: _days,
                label: 'DAYS',
                color: _effectiveColor,
              ),
              const _TimeSeparator(),
            ],
            _TimeUnit(
              value: _hours,
              label: 'HRS',
              color: _effectiveColor,
            ),
            const _TimeSeparator(),
            _TimeUnit(
              value: _minutes,
              label: 'MIN',
              color: _effectiveColor,
            ),
            if (widget.showSeconds) ...[
              const _TimeSeparator(),
              _TimeUnit(
                value: _seconds,
                label: 'SEC',
                color: _effectiveColor,
              ),
            ],
          ],
        ),
      ],
    );
  }
}

/// A single time unit box in the expanded countdown display.
class _TimeUnit extends StatelessWidget {
  const _TimeUnit({
    required this.value,
    required this.label,
    required this.color,
  });

  final int value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56,
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: color.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value.toString().padLeft(2, '0'),
            style: TextStyle(
              color: color,
              fontSize: 22,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
              height: 1,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: AppColors.textTertiary,
              fontSize: 9,
              fontWeight: FontWeight.w600,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }
}

/// A colon separator between time unit boxes.
class _TimeSeparator extends StatelessWidget {
  const _TimeSeparator();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 6),
      child: Text(
        ':',
        style: TextStyle(
          color: AppColors.textTertiary,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
