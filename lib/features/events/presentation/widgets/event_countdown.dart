import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sales_bets/core/theme/app_colors.dart';

/// Displays a real-time countdown timer for an event.
///
/// Updates every second while the target time is in the future.
/// Once the countdown reaches zero it displays "Started!" or a
/// custom [completedText] and stops the timer to save resources.
class EventCountdown extends StatefulWidget {
  const EventCountdown({
    super.key,
    required this.targetTime,
    this.style,
    this.compact = false,
    this.completedText = 'Started!',
    this.prefix = '',
    this.showLabels = true,
  });

  /// The future date/time to count down to.
  final DateTime targetTime;

  /// Optional custom text style for the countdown digits.
  final TextStyle? style;

  /// If true, uses a condensed single-line format (e.g., "2d 5h 30m").
  final bool compact;

  /// Text shown when the countdown reaches zero.
  final String completedText;

  /// Optional text prefix (e.g., "Starts in ").
  final String prefix;

  /// Whether to show labels (d, h, m, s) next to the numbers.
  final bool showLabels;

  @override
  State<EventCountdown> createState() => _EventCountdownState();
}

class _EventCountdownState extends State<EventCountdown> {
  Timer? _timer;
  Duration _remaining = Duration.zero;

  @override
  void initState() {
    super.initState();
    _calculateRemaining();
    if (_remaining > Duration.zero) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        _calculateRemaining();
      });
    }
  }

  @override
  void didUpdateWidget(covariant EventCountdown oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.targetTime != widget.targetTime) {
      _timer?.cancel();
      _calculateRemaining();
      if (_remaining > Duration.zero) {
        _timer = Timer.periodic(const Duration(seconds: 1), (_) {
          _calculateRemaining();
        });
      }
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _calculateRemaining() {
    final now = DateTime.now();
    final diff = widget.targetTime.difference(now);
    setState(() {
      _remaining = diff.isNegative ? Duration.zero : diff;
    });

    if (_remaining == Duration.zero) {
      _timer?.cancel();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_remaining == Duration.zero) {
      return Text(
        widget.completedText,
        style: widget.style ??
            const TextStyle(
              color: AppColors.success,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
      );
    }

    final days = _remaining.inDays;
    final hours = _remaining.inHours.remainder(24);
    final minutes = _remaining.inMinutes.remainder(60);
    final seconds = _remaining.inSeconds.remainder(60);

    if (widget.compact) {
      return _buildCompact(days, hours, minutes, seconds);
    }

    return _buildFull(days, hours, minutes, seconds);
  }

  Widget _buildCompact(int days, int hours, int minutes, int seconds) {
    final buffer = StringBuffer();

    if (widget.prefix.isNotEmpty) {
      buffer.write(widget.prefix);
    }

    if (days > 0) {
      buffer.write('${days}d ${hours}h');
    } else if (hours > 0) {
      buffer.write('${hours}h ${minutes}m');
    } else if (minutes > 0) {
      buffer.write('${minutes}m ${seconds}s');
    } else {
      buffer.write('${seconds}s');
    }

    return Text(
      buffer.toString(),
      style: widget.style ??
          const TextStyle(
            color: AppColors.primary,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
    );
  }

  Widget _buildFull(int days, int hours, int minutes, int seconds) {
    final defaultStyle = widget.style ??
        const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 16,
          fontWeight: FontWeight.w700,
          fontFeatures: [FontFeature.tabularFigures()],
        );

    final labelStyle = TextStyle(
      color: AppColors.textTertiary,
      fontSize: defaultStyle.fontSize! * 0.65,
      fontWeight: FontWeight.w500,
    );

    final segments = <Widget>[];

    if (widget.prefix.isNotEmpty) {
      segments.add(
        Text(
          widget.prefix,
          style: defaultStyle.copyWith(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
      );
      segments.add(const SizedBox(width: 4));
    }

    if (days > 0) {
      segments.add(_buildSegment(
        days.toString().padLeft(2, '0'),
        'd',
        defaultStyle,
        labelStyle,
      ));
      segments.add(_buildSeparator(defaultStyle));
    }

    segments.add(_buildSegment(
      hours.toString().padLeft(2, '0'),
      'h',
      defaultStyle,
      labelStyle,
    ));
    segments.add(_buildSeparator(defaultStyle));
    segments.add(_buildSegment(
      minutes.toString().padLeft(2, '0'),
      'm',
      defaultStyle,
      labelStyle,
    ));
    segments.add(_buildSeparator(defaultStyle));
    segments.add(_buildSegment(
      seconds.toString().padLeft(2, '0'),
      's',
      defaultStyle,
      labelStyle,
    ));

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: segments,
    );
  }

  Widget _buildSegment(
    String value,
    String label,
    TextStyle valueStyle,
    TextStyle labelStyle,
  ) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(value, style: valueStyle),
        if (widget.showLabels)
          Text(label, style: labelStyle),
      ],
    );
  }

  Widget _buildSeparator(TextStyle style) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Text(
        ':',
        style: style.copyWith(color: AppColors.textTertiary),
      ),
    );
  }
}
