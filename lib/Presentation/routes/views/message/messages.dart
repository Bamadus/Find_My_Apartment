
import 'package:flutter/material.dart';
import 'package:unicons/unicons.dart';

import 'conversation_store.dart';

class Messages extends StatefulWidget {
  final String propertyId;
  final String propertyTitle;
  final String propertyImage;
  final bool isAsset;
  final DateTime? inspectionDate;

  const Messages({
    super.key,
    required this.propertyId,
    required this.propertyTitle,
    required this.propertyImage,
    this.isAsset = true,
    this.inspectionDate,
  });

  @override
  State<Messages> createState() => _MessagesState();
}

class _MessagesState extends State<Messages> {
  final TextEditingController messageController =
      TextEditingController();

  final ConversationStore store =
      ConversationStore.instance;

  void sendMessage() {
    final text = messageController.text.trim();

    if (text.isEmpty) return;

    // Save the message in its property conversation
    store.addMessage(
      propertyId: widget.propertyId,
      propertyTitle: widget.propertyTitle,
      propertyImage: widget.propertyImage,
      isAsset: widget.isAsset,
      inspectionDate: widget.inspectionDate,
      content: text,
    );

    messageController.clear();

    // Next step:
    // Send the message to the AI backend.
  }

  @override
  void dispose() {
    messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF8F7F4),

      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            Navigator.maybePop(context);
          },
          icon: const Icon(
            UniconsLine.arrow_circle_left,
            size: 30,
          ),
        ),

        backgroundColor: const Color(0xffF8F7F4),

        title: Row(
          children: [
            // Property profile picture
            ClipOval(
              child: SizedBox(
                height: 42,
                width: 42,

                child: widget.isAsset
                    ? Image.asset(
                        widget.propertyImage,
                        fit: BoxFit.cover,
                        errorBuilder:
                            (context, error, stack) {
                          return const Icon(Icons.home);
                        },
                      )
                    : Image.network(
                        widget.propertyImage,
                        fit: BoxFit.cover,
                        errorBuilder:
                            (context, error, stack) {
                          return const Icon(Icons.home);
                        },
                      ),
              ),
            ),

            const SizedBox(width: 10),

            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.propertyTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const Text(
                    'AI Property Agent',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),

      body: SafeArea(
        top: false,

        child: AnimatedBuilder(
          animation: store,

          builder: (context, child) {
            final conversation =
                store.find(widget.propertyId);

            final messages =
                conversation?.messages ??
                <ChatMessage>[];

            final inspectionDate =
                widget.inspectionDate ??
                conversation?.inspectionDate;

            return Column(
              children: [
                // Display inspection date only if selected
                if (inspectionDate != null)
                  Padding(
                    padding: const EdgeInsets.all(16),

                    child: Text(
                      'Inspection date: '
                      '${inspectionDate.day}/'
                      '${inspectionDate.month}/'
                      '${inspectionDate.year}',
                    ),
                  ),

                Expanded(
                  child: ListView.builder(
                    reverse: true,

                    padding: const EdgeInsets.all(16),

                    // Include the assistant's welcome message
                    itemCount: messages.length + 1,

                    itemBuilder: (context, index) {
                      final bool isGreeting =
                          index == messages.length;

                      final ChatMessage? message =
                          isGreeting
                              ? null
                              : messages[
                                  messages.length -
                                  1 -
                                  index
                                ];

                      final bool isUser =
                          message?.isUser ?? false;

                      final String content =
                          isGreeting
                              ? "Hello! I'm your AI property "
                                "assistant. Feel free to ask me "
                                "anything about this property."
                              : message!.content;

                      return Align(
                        alignment: isUser
                            ? Alignment.centerRight
                            : Alignment.centerLeft,

                        child: Container(
                          margin:
                              const EdgeInsets.only(
                            bottom: 12,
                          ),

                          padding:
                              const EdgeInsets.all(14),

                          constraints: BoxConstraints(
                            maxWidth:
                                MediaQuery.sizeOf(context)
                                    .width * 0.8,
                          ),

                          decoration: BoxDecoration(
                            color: isUser
                                ? const Color(0xff002855)
                                : Colors.white,

                            borderRadius:
                                BorderRadius.circular(16),
                          ),

                          child: Text(
                            content,

                            style: TextStyle(
                              color: isUser
                                  ? Colors.white
                                  : Colors.black87,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // Message input field
                Padding(
                  padding: const EdgeInsets.all(16),

                  child: Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: messageController,

                          decoration: InputDecoration(
                            hintText:
                                'Ask about this property...',

                            border: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.circular(25),
                            ),
                          ),

                          onFieldSubmitted:
                              (_) => sendMessage(),
                        ),
                      ),

                      IconButton(
                        onPressed: sendMessage,

                        icon: const Icon(Icons.send),

                        color: const Color(0xff002855),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
