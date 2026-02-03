import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sales_bets/core/constants/app_constants.dart';
import 'package:sales_bets/features/betting/domain/entities/bet.dart';
import 'package:sales_bets/features/betting/presentation/providers/betting_provider.dart';
import 'package:sales_bets/features/events/domain/entities/event.dart';
import 'package:sales_bets/features/events/domain/entities/event_participant.dart';

/// Immutable state for the bet placement flow.
///
/// Tracks the selected event, participant, wager amount, and
/// the current placement status (idle, placing, success, error).
class BetPlacementState {
  const BetPlacementState({
    this.event,
    this.selectedParticipant,
    this.amount = AppConstants.minBetAmount,
    this.potentialPayout = AppConstants.minBetAmount * AppConstants.payoutMultiplier,
    this.isPlacing = false,
    this.placedBet,
    this.error,
  });

  /// The event being bet on.
  final Event? event;

  /// The participant the user has selected.
  final EventParticipant? selectedParticipant;

  /// The credit amount the user wants to wager.
  final int amount;

  /// The computed potential payout (amount * multiplier).
  final int potentialPayout;

  /// Whether a bet placement transaction is in progress.
  final bool isPlacing;

  /// The placed bet, set after successful placement.
  final Bet? placedBet;

  /// Error message if placement failed.
  final String? error;

  /// Whether the user has selected both a participant and a valid amount.
  bool get isReady =>
      event != null &&
      selectedParticipant != null &&
      amount >= AppConstants.minBetAmount &&
      amount <= AppConstants.maxBetAmount;

  /// Whether placement completed successfully.
  bool get isSuccess => placedBet != null;

  BetPlacementState copyWith({
    Event? event,
    EventParticipant? selectedParticipant,
    int? amount,
    int? potentialPayout,
    bool? isPlacing,
    Bet? placedBet,
    String? Function()? error,
  }) {
    return BetPlacementState(
      event: event ?? this.event,
      selectedParticipant: selectedParticipant ?? this.selectedParticipant,
      amount: amount ?? this.amount,
      potentialPayout: potentialPayout ?? this.potentialPayout,
      isPlacing: isPlacing ?? this.isPlacing,
      placedBet: placedBet ?? this.placedBet,
      error: error != null ? error() : this.error,
    );
  }
}

/// Manages the bet placement flow state.
///
/// Handles participant selection, amount validation, and the
/// actual bet placement call to the repository. Validates that
/// the user has sufficient balance before attempting placement.
class BetPlacementController extends Notifier<BetPlacementState> {
  @override
  BetPlacementState build() => const BetPlacementState();

  /// Initializes the controller with the event being bet on.
  void setEvent(Event event) {
    state = BetPlacementState(event: event);
  }

  /// Selects a participant to bet on.
  void selectParticipant(EventParticipant participant) {
    state = state.copyWith(
      selectedParticipant: participant,
      error: () => null,
    );
  }

  /// Sets the wager amount.
  ///
  /// Validates the amount against min/max constraints and the
  /// user's available balance. The potential payout is automatically
  /// recalculated using the fixed multiplier.
  ///
  /// [balance] is the user's current wallet balance for validation.
  void setAmount(int amount, {required int balance}) {
    // Clamp to valid range.
    final clamped = amount.clamp(
      AppConstants.minBetAmount,
      AppConstants.maxBetAmount,
    );

    // Further clamp to available balance.
    final effectiveAmount = clamped > balance ? balance : clamped;

    String? errorMsg;
    if (amount > balance) {
      errorMsg = 'Insufficient credits. Max available: $balance';
    } else if (amount > AppConstants.maxBetAmount) {
      errorMsg = 'Max bet is ${AppConstants.maxBetAmount} credits';
    } else if (amount < AppConstants.minBetAmount) {
      errorMsg = 'Min bet is ${AppConstants.minBetAmount} credit';
    }

    state = state.copyWith(
      amount: effectiveAmount,
      potentialPayout: effectiveAmount * AppConstants.payoutMultiplier,
      error: () => errorMsg,
    );
  }

  /// Places the bet by calling the repository.
  ///
  /// Performs a final balance check before submitting.
  /// On success, sets [BetPlacementState.placedBet].
  /// On failure, sets [BetPlacementState.error].
  Future<void> placeBet({
    required String userId,
    required int currentBalance,
  }) async {
    final event = state.event;
    final participant = state.selectedParticipant;

    if (event == null || participant == null) {
      state = state.copyWith(
        error: () => 'Please select an event and participant.',
      );
      return;
    }

    if (state.amount > currentBalance) {
      state = state.copyWith(
        error: () => 'Insufficient credits. You have $currentBalance.',
      );
      return;
    }

    if (state.amount < AppConstants.minBetAmount ||
        state.amount > AppConstants.maxBetAmount) {
      state = state.copyWith(
        error: () =>
            'Amount must be between ${AppConstants.minBetAmount} and ${AppConstants.maxBetAmount}.',
      );
      return;
    }

    state = state.copyWith(
      isPlacing: true,
      error: () => null,
    );

    try {
      final repo = ref.read(betRepositoryProvider);
      final bet = await repo.placeBet(
        userId: userId,
        eventId: event.id,
        eventTitle: event.title,
        participantId: participant.id,
        participantName: participant.name,
        participantType: participant.type,
        amount: state.amount,
      );

      state = state.copyWith(
        isPlacing: false,
        placedBet: bet,
      );
    } catch (e) {
      state = state.copyWith(
        isPlacing: false,
        error: () => e.toString().replaceAll('StateError: ', ''),
      );
    }
  }

  /// Resets the controller to its initial state.
  void reset() {
    state = const BetPlacementState();
  }
}

/// Provides the [BetPlacementController] and its state.
final betPlacementProvider =
    NotifierProvider<BetPlacementController, BetPlacementState>(BetPlacementController.new);
