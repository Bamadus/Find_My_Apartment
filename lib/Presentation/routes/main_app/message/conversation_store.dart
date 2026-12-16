
import 'package:flutter/foundation.dart';

// Individual chat message
class ChatMessage {
  final String role;
  final String content;
  final DateTime sentAt;

  ChatMessage({
    required this.role,
    required this.content,
    required this.sentAt,
  });

  bool get isUser => role == 'user';
}

// Conversation belonging to a particular property
class PropertyConversation {
  final String propertyId;
  final String propertyTitle;
  final String propertyImage;
  final bool isAsset;

  DateTime? inspectionDate;

  final List<ChatMessage> _messages = [];

  PropertyConversation({
    required this.propertyId,
    required this.propertyTitle,
    required this.propertyImage,
    required this.isAsset,
    this.inspectionDate,
  });

  List<ChatMessage> get messages =>
      List.unmodifiable(_messages);

  ChatMessage get lastMessage => _messages.last;

  DateTime get lastMessageTime =>
      lastMessage.sentAt;
}

// Shared conversation manager
class ConversationStore extends ChangeNotifier {
  ConversationStore._();

  static final ConversationStore instance =
      ConversationStore._();

  final Map<String, PropertyConversation>
      _conversations = {};

  // Return conversations in most recent order
  List<PropertyConversation> get conversations {
    final items = _conversations.values.toList();

    items.sort(
      (a, b) => b.lastMessageTime.compareTo(
        a.lastMessageTime,
      ),
    );

    return items;
  }

  // Find an existing property conversation
  PropertyConversation? find(String propertyId) {
    return _conversations[propertyId];
  }

  // Create or update a property conversation
  void addMessage({
    required String propertyId,
    required String propertyTitle,
    required String propertyImage,
    required bool isAsset,
    required String content,
    String role = 'user',
    DateTime? inspectionDate,
  }) {
    final text = content.trim();

    if (text.isEmpty) return;

    final conversation =
        _conversations.putIfAbsent(
      propertyId,
      () => PropertyConversation(
        propertyId: propertyId,
        propertyTitle: propertyTitle,
        propertyImage: propertyImage,
        isAsset: isAsset,
        inspectionDate: inspectionDate,
      ),
    );

    if (inspectionDate != null) {
      conversation.inspectionDate = inspectionDate;
    }

    conversation._messages.add(
      ChatMessage(
        role: role,
        content: text,
        sentAt: DateTime.now(),
      ),
    );

    // Notify the inbox and chat screen
    notifyListeners();
  }

  // Clear conversations when the user logs out
  void clear() {
    _conversations.clear();
    notifyListeners();
  }
}
