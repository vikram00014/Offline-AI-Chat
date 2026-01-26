/// Data model representing a chat message
/// 
/// Each message has a role (user or assistant), content,
/// and timestamp for display purposes.
class ChatMessage {
  final String id;
  final MessageRole role;
  final String content;
  final DateTime timestamp;
  final bool isStreaming;
  
  ChatMessage({
    required this.id,
    required this.role,
    required this.content,
    required this.timestamp,
    this.isStreaming = false,
  });
  
  /// Create a user message
  factory ChatMessage.user(String content) {
    return ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      role: MessageRole.user,
      content: content,
      timestamp: DateTime.now(),
    );
  }
  
  /// Create an assistant message (optionally streaming)
  factory ChatMessage.assistant(String content, {bool isStreaming = false}) {
    return ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      role: MessageRole.assistant,
      content: content,
      timestamp: DateTime.now(),
      isStreaming: isStreaming,
    );
  }
  
  /// Create a copy with updated content (for streaming)
  ChatMessage copyWith({
    String? content,
    bool? isStreaming,
  }) {
    return ChatMessage(
      id: id,
      role: role,
      content: content ?? this.content,
      timestamp: timestamp,
      isStreaming: isStreaming ?? this.isStreaming,
    );
  }
  
  @override
  String toString() => 'ChatMessage(role: $role, content: ${content.substring(0, content.length > 50 ? 50 : content.length)}...)';
}

/// Role of the message sender
enum MessageRole {
  user,
  assistant,
  system,
}
