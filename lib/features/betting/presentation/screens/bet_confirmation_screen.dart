import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sales_bets/core/constants/app_constants.dart';
import 'package:sales_bets/core/router/route_names.dart';
import 'package:sales_bets/core/theme/app_colors.dart';
import 'package:sales_bets/core/widgets/sb_app_bar.dart';
import 'package:sales_bets/features/auth/presentation/providers/auth_provider.dart';
import 'package:sales_bets/features/betting/presentation/providers/bet_placement_controller.dart';
import 'package:sales_bets/features/betting/presentation/widgets/bet_slip_widget.dart';
import 'package:sales_bets/features/betting/presentation/widgets/no_loss_indicator.dart';
import 'package:sales_bets/features/wallet/presentation/providers/wallet_provider.dart';

/// Confirmation screen shown before actually placing a bet.
///
/// Displays a summary card with event, participant, amount,
/// and potential payout. Includes the no-loss guarantee message
/// and Confirm / Cancel buttons.
///
/// On confirm: calls the placement controller, navigates to the result screen.
/// On cancel: pops back to the place bet screen.
class BetConfirmationScreen extends ConsumerWidget {
  const BetConfirmationScreen({
    super.key,
    required this.eventId,
  });

  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(betPlacementProvider);
    final userId = ref.watch(currentUserIdProvider);
    final balance = ref.watch(walletBalanceProvider).value ?? 0;

    // Listen for successful placement to navigate to result.
    ref.listen<BetPlacementState>(betPlacementProvider, (previous, next) {
      if (next.isSuccess && next.placedBet != null) {
        context.pushReplacementNamed(
          RouteNames.betResult,
          pathParameters: {'betId': next.placedBet!.id},
        );
      }
    });

    // Guard: must be logged in to confirm bet
    if (userId == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: const SbAppBar(
          title: 'Confirm Bet',
          showCredits: false,
          showNotifications: false,
        ),
        body: const Center(
          child: Text(
            'Please log in to place a bet',
            style: TextStyle(color: AppColors.textPrimary, fontSize: 16),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const SbAppBar(
        title: 'Confirm Bet',
        showCredits: false,
        showNotifications: false,
      ),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppConstants.horizontalPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 16),

                // Review header
                const Center(
                  child: Column(
                    children: [
                      Icon(
                        Icons.receipt_long,
                        size: 40,
                        color: AppColors.primary,
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Review Your Bet',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Please confirm the details below',
                        style: TextStyle(
                          color: AppColors.textTertiary,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Bet summary card
                if (state.event != null && state.selectedParticipant != null)
                  BetSlipWidget(
                    eventTitle: state.event!.title,
                    participantName: state.selectedParticipant!.name,
                    participantType: state.selectedParticipant!.type,
                    amount: state.amount,
                    potentialPayout: state.potentialPayout,
                  ),

                const SizedBox(height: 20),

                // No-loss guarantee
                const NoLossIndicator(),

                const Spacer(),

                // Error message
                if (state.error != null) ...[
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
                      state.error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.error,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],

                // Confirm button
                SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: state.isPlacing
                        ? null
                        : () {
                            ref.read(betPlacementProvider.notifier).placeBet(
                                  userId: userId,
                                  currentBalance: balance,
                                );
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.background,
                      disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppConstants.buttonBorderRadius,
                        ),
                      ),
                      elevation: 0,
                    ),
                    child: state.isPlacing
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              color: AppColors.background,
                              strokeWidth: 2.5,
                            ),
                          )
                        : const Text(
                            'Confirm Bet',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 10),

                // Cancel button
                SizedBox(
                  height: 48,
                  child: TextButton(
                    onPressed: state.isPlacing ? null : () => context.pop(),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.textSecondary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppConstants.buttonBorderRadius,
                        ),
                        side: const BorderSide(color: AppColors.border),
                      ),
                    ),
                    child: const Text(
                      'Cancel',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),

          // Loading overlay during placement
          if (state.isPlacing)
            Positioned.fill(
              child: Container(
                color: AppColors.background.withValues(alpha: 0.5),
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
            ),
        ],
      ),
    );
  }
}
