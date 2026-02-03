import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sales_bets/core/constants/app_constants.dart';
import 'package:sales_bets/core/router/route_names.dart';
import 'package:sales_bets/core/theme/app_colors.dart';
import 'package:sales_bets/core/widgets/sb_app_bar.dart';
import 'package:sales_bets/features/betting/presentation/providers/bet_placement_controller.dart';
import 'package:sales_bets/features/betting/presentation/widgets/bet_amount_selector.dart';
import 'package:sales_bets/features/betting/presentation/widgets/no_loss_indicator.dart';
import 'package:sales_bets/features/events/presentation/providers/events_provider.dart';
import 'package:sales_bets/features/events/presentation/widgets/event_participants_list.dart';
import 'package:sales_bets/features/events/presentation/widgets/event_status_chip.dart';
import 'package:sales_bets/features/wallet/presentation/providers/wallet_provider.dart';

/// Screen for placing a bet on an event.
///
/// Shows:
/// - Event info header (title, participants)
/// - Participant selection (tappable cards with radio indicators)
/// - Amount selector: slider + preset amount buttons (50, 100, 250, 500)
/// - Potential payout display
/// - No-loss guarantee badge
/// - Current balance display
/// - "Review Bet" button
/// - Loading overlay when placing
class PlaceBetScreen extends ConsumerStatefulWidget {
  const PlaceBetScreen({
    super.key,
    required this.eventId,
  });

  final String eventId;

  @override
  ConsumerState<PlaceBetScreen> createState() => _PlaceBetScreenState();
}

class _PlaceBetScreenState extends ConsumerState<PlaceBetScreen> {
  @override
  void initState() {
    super.initState();
    // Initialize the event on the controller once loaded.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final eventAsync = ref.read(eventDetailProvider(widget.eventId));
      eventAsync.whenData((event) {
        ref.read(betPlacementProvider.notifier).setEvent(event);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final eventAsync = ref.watch(eventDetailProvider(widget.eventId));
    final placementState = ref.watch(betPlacementProvider);
    final balance = ref.watch(walletBalanceProvider).value ?? 0;

    // Update the controller's event when the stream emits.
    ref.listen(eventDetailProvider(widget.eventId), (previous, next) {
      next.whenData((event) {
        if (placementState.event?.id != event.id) {
          ref.read(betPlacementProvider.notifier).setEvent(event);
        }
      });
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const SbAppBar(
        title: 'Place Bet',
        showCredits: false,
        showNotifications: false,
      ),
      body: eventAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: AppColors.error),
              const SizedBox(height: 12),
              const Text(
                'Failed to load event',
                style: TextStyle(color: AppColors.textPrimary, fontSize: 16),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => ref.invalidate(eventDetailProvider(widget.eventId)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.background,
                ),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        data: (event) {
          return Stack(
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.all(AppConstants.horizontalPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Event header
                    _buildEventHeader(event.title, event.status),
                    const SizedBox(height: 20),

                    // Select participant
                    const Text(
                      'Select Your Pick',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),

                    EventParticipantsList(
                      participants: event.participants,
                      selectedParticipantId:
                          placementState.selectedParticipant?.id,
                      onParticipantTap: (participant) {
                        ref
                            .read(betPlacementProvider.notifier)
                            .selectParticipant(participant);
                      },
                      showProgress: false,
                    ),
                    const SizedBox(height: 24),

                    // Amount selector
                    BetAmountSelector(
                      amount: placementState.amount,
                      maxAvailable: balance,
                      onAmountChanged: (amount) {
                        ref
                            .read(betPlacementProvider.notifier)
                            .setAmount(amount, balance: balance);
                      },
                    ),
                    const SizedBox(height: 20),

                    // No-loss indicator
                    const NoLossIndicator(),
                    const SizedBox(height: 16),

                    // Balance display
                    _buildBalanceDisplay(balance),
                    const SizedBox(height: 16),

                    // Error message
                    if (placementState.error != null) ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.error.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: AppColors.error.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Text(
                          placementState.error!,
                          style: const TextStyle(
                            color: AppColors.error,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Review Bet button
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: placementState.isReady
                            ? () {
                                context.pushNamed(
                                  RouteNames.betConfirm,
                                  pathParameters: {
                                    'eventId': widget.eventId,
                                  },
                                );
                              }
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: AppColors.background,
                          disabledBackgroundColor: AppColors.surfaceLight,
                          disabledForegroundColor: AppColors.textDisabled,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              AppConstants.buttonBorderRadius,
                            ),
                          ),
                          elevation: 0,
                        ),
                        child: const Text(
                          'Review Bet',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),

              // Loading overlay
              if (placementState.isPlacing)
                Container(
                  color: AppColors.background.withValues(alpha: 0.7),
                  child: const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(color: AppColors.primary),
                        SizedBox(height: 16),
                        Text(
                          'Placing your bet...',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildEventHeader(String title, String status) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.event,
              size: 22,
              color: AppColors.accent,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          EventStatusChip(status: status, compact: true),
        ],
      ),
    );
  }

  Widget _buildBalanceDisplay(int balance) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Your Balance',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.account_balance_wallet,
                size: 16,
                color: AppColors.primary,
              ),
              const SizedBox(width: 6),
              Text(
                '$balance credits',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
