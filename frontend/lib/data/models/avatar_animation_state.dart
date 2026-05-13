/// Animation states for character avatar during conversation
enum AvatarAnimationState {
  /// Default state - video loops continuously when no activity
  idle,

  /// User is typing in the text input field
  listening,

  /// After user sends message, waiting for LLM response
  thinking,

  /// Bot is speaking (TTS playback active)
  speaking,
}
