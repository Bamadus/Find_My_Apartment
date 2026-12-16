
import 'package:flutter/material.dart';
import 'package:unicons/unicons.dart';

import 'conversation_store.dart';
import 'messages.dart';

class MessageInbox extends StatelessWidget {
  const MessageInbox({super.key});

  @override
  Widget build(BuildContext context) {
    final store = ConversationStore.instance;

    return Scaffold(
      backgroundColor: const Color(0xffF8F7F4),

      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: const Color(0xffF8F7F4),
        title: const Text(
          'Messages',
          style: TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      body: AnimatedBuilder(
        animation: store,
        builder: (context, child) {
          final conversations = store.conversations;

          // Empty inbox
          if (conversations.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment:
                    MainAxisAlignment.center,
                children: [
                  Icon(
                    UniconsLine.message,
                    size: 75,
                    color: Color(0xff002855),
                  ),

                  SizedBox(height: 20),

                  Text(
                    'No conversations yet',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  SizedBox(height: 8),

                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 30,
                    ),
                    child: Text(
                      'Start a conversation about a property '
                      'and it will appear here.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          // Existing property conversations
          return SafeArea(
            top: false,
            child: ListView.separated(
              padding: const EdgeInsets.only(
                top: 10,
                bottom: 110,
              ),

              itemCount: conversations.length,

              separatorBuilder: (context, index) {
                return const Divider(
                  indent: 95,
                  endIndent: 20,
                  height: 1,
                );
              },

              itemBuilder: (context, index) {
                final conversation =
                    conversations[index];

                final lastMessage =
                    conversation.lastMessage;

                final messagePreview =
                    lastMessage.isUser
                        ? 'You: ${lastMessage.content}'
                        : lastMessage.content;

                return ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),

                  // Property image as chat profile picture
                  leading: ClipOval(
                    child: SizedBox(
                      height: 60,
                      width: 60,

                      child: conversation.isAsset
                          ? Image.asset(
                              conversation.propertyImage,
                              fit: BoxFit.cover,
                              errorBuilder:
                                  (context, error, stack) {
                                return const Icon(
                                  Icons.home,
                                  size: 35,
                                );
                              },
                            )
                          : Image.network(
                              conversation.propertyImage,
                              fit: BoxFit.cover,
                              errorBuilder:
                                  (context, error, stack) {
                                return const Icon(
                                  Icons.home,
                                  size: 35,
                                );
                              },
                            ),
                    ),
                  ),

                  // Property title
                  title: Text(
                    conversation.propertyTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  // Latest message
                  subtitle: Padding(
                    padding:
                        const EdgeInsets.only(top: 5),
                    child: Text(
                      messagePreview,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.black54,
                      ),
                    ),
                  ),

                  // Latest message time
                  trailing: Text(
                    formatMessageTime(
                      context,
                      conversation.lastMessageTime,
                    ),
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),

                  // Open the selected conversation
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => Messages(
                          propertyId:
                              conversation.propertyId,
                          propertyTitle:
                              conversation.propertyTitle,
                          propertyImage:
                              conversation.propertyImage,
                          isAsset: conversation.isAsset,
                          inspectionDate:
                              conversation.inspectionDate,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }

  String formatMessageTime(
    BuildContext context,
    DateTime date,
  ) {
    final now = DateTime.now();

    final today = DateTime(
      now.year,
      now.month,
      now.day,
    );

    final messageDay = DateTime(
      date.year,
      date.month,
      date.day,
    );

    if (messageDay == today) {
      return TimeOfDay.fromDateTime(date)
          .format(context);
    }

    if (messageDay ==
        DateTime(now.year, now.month, now.day - 1)) {
      return 'Yesterday';
    }

    return '${date.day}/${date.month}/${date.year}';
  }
}
