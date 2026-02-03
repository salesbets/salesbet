import 'package:flutter_riverpod/flutter_riverpod.dart';

/// State for the stream video player UI controls.
///
/// Tracks playback state, fullscreen mode, and chat visibility
/// to coordinate the viewer screen layout.
class StreamPlayerState {
  final bool isPlaying;
  final bool isFullscreen;
  final bool isChatVisible;

  const StreamPlayerState({
    this.isPlaying = false,
    this.isFullscreen = false,
    this.isChatVisible = true,
  });

  StreamPlayerState copyWith({
    bool? isPlaying,
    bool? isFullscreen,
    bool? isChatVisible,
  }) {
    return StreamPlayerState(
      isPlaying: isPlaying ?? this.isPlaying,
      isFullscreen: isFullscreen ?? this.isFullscreen,
      isChatVisible: isChatVisible ?? this.isChatVisible,
    );
  }
}

/// Notifier managing the video player UI state.
///
/// Controls play/pause, fullscreen toggle, and chat overlay visibility.
class StreamPlayerNotifier extends Notifier<StreamPlayerState> {
  @override
  StreamPlayerState build() => const StreamPlayerState();

  /// Sets the player to the playing state.
  void play() {
    state = state.copyWith(isPlaying: true);
  }

  /// Sets the player to the paused state.
  void pause() {
    state = state.copyWith(isPlaying: false);
  }

  /// Toggles play/pause state.
  void togglePlayPause() {
    state = state.copyWith(isPlaying: !state.isPlaying);
  }

  /// Toggles the chat overlay visibility.
  void toggleChat() {
    state = state.copyWith(isChatVisible: !state.isChatVisible);
  }

  /// Toggles fullscreen mode.
  void toggleFullscreen() {
    state = state.copyWith(isFullscreen: !state.isFullscreen);
  }

  /// Enters fullscreen mode.
  void enterFullscreen() {
    state = state.copyWith(isFullscreen: true);
  }

  /// Exits fullscreen mode.
  void exitFullscreen() {
    state = state.copyWith(isFullscreen: false);
  }

  /// Shows the chat overlay.
  void showChat() {
    state = state.copyWith(isChatVisible: true);
  }

  /// Hides the chat overlay.
  void hideChat() {
    state = state.copyWith(isChatVisible: false);
  }

  /// Resets all state to defaults.
  void reset() {
    state = const StreamPlayerState();
  }
}

/// Provides the stream player state and actions.
///
/// Scoped per stream using a family provider.
final streamPlayerProvider = NotifierProvider.family<
    StreamPlayerNotifier, StreamPlayerState, String>(
  (_) => StreamPlayerNotifier(),
);
