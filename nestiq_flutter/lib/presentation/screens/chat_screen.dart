import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';

import '../providers/chat_provider.dart';
import '../../domain/entities/chat_models.dart';

class ChatScreen extends ConsumerStatefulWidget {
  final String conversationId;
  const ChatScreen({super.key, required this.conversationId});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  Timer? _typingTimer;

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    _typingTimer?.cancel();
    super.dispose();
  }

  void _onTyping(String value) {
    if (value.isNotEmpty) {
       ref.read(chatProvider(widget.conversationId).notifier).sendTyping(true);
       _typingTimer?.cancel();
       _typingTimer = Timer(const Duration(seconds: 2), () {
          ref.read(chatProvider(widget.conversationId).notifier).sendTyping(false);
       });
    }
  }

  void _send() {
    if (_controller.text.trim().isEmpty) return;
    ref.read(chatProvider(widget.conversationId).notifier).sendMessage(
      _controller.text.trim(), MessageType.text
    );
    _controller.clear();
    _scrollController.animateTo(0, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
  }

  @override
  Widget build(BuildContext context) {
    final chatAsync = ref.watch(chatProvider(widget.conversationId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Agent Chat'),
      ),
      body: Column(
        children: [
          Expanded(
            child: chatAsync.when(
              data: (data) {
                return ListView.builder(
                  reverse: true,
                  controller: _scrollController,
                  itemCount: data.messages.length + (data.isTyping ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (data.isTyping && index == 0) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text('Agent is typing...', style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic)),
                        ),
                      );
                    }
                    
                    final msgIdx = data.isTyping ? index - 1 : index;
                    final msg = data.messages[msgIdx];
                    final isMe = msg.senderId == 'me';

                    return Align(
                      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: EdgeInsets.only(
                           top: 4, bottom: 4,
                           left: isMe ? 64 : 16,
                           right: isMe ? 16 : 64,
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: isMe ? Theme.of(context).colorScheme.primary : Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(20).copyWith(
                             bottomRight: isMe ? const Radius.circular(0) : const Radius.circular(20),
                             bottomLeft: isMe ? const Radius.circular(20) : const Radius.circular(0),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            if (msg.type == MessageType.property && msg.metadata != null)
                              GestureDetector(
                                onTap: () => context.push('/property/${msg.metadata!['id']}'),
                                child: Container(
                                  width: 220,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12)
                                  ),
                                  margin: const EdgeInsets.only(bottom: 8),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                    children: [
                                       ClipRRect(
                                          borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                                          child: CachedNetworkImage(imageUrl: msg.metadata!['thumbnail'], height: 120, fit: BoxFit.cover),
                                       ),
                                       Padding(
                                         padding: const EdgeInsets.all(12),
                                         child: Text(msg.metadata!['price'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black)),
                                       )
                                    ]
                                  ),
                                ),
                              ),
                            
                            if (msg.type == MessageType.image && msg.metadata != null)
                              GestureDetector(
                                onTap: () {},
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: CachedNetworkImage(imageUrl: msg.metadata!['url'], height: 180, width: 220, fit: BoxFit.cover),
                                ),
                              ),

                            if (msg.content.isNotEmpty)
                              Text(msg.content, style: TextStyle(fontSize: 15, color: isMe ? Colors.white : Colors.black87)),
                            
                            const SizedBox(height: 4),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(DateFormat('HH:mm').format(msg.createdAt), style: TextStyle(fontSize: 10, color: isMe ? Colors.white70 : Colors.grey)),
                                if (isMe) ...[
                                  const SizedBox(width: 4),
                                  Icon(
                                    msg.status == MessageStatus.sending ? Icons.access_time :
                                    msg.status == MessageStatus.sent ? Icons.check : Icons.done_all,
                                    size: 14,
                                    color: msg.status == MessageStatus.read ? Colors.lightBlueAccent : (isMe ? Colors.white70 : Colors.grey),
                                  )
                                ]
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, s) => Center(child: Text('Error: $e')),
            ),
          ),
          SafeArea(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), offset: const Offset(0,-2), blurRadius: 10)]
              ),
              child: Row(
                children: [
                  IconButton(icon: Icon(Icons.attach_file, color: Theme.of(context).colorScheme.primary), onPressed: () {}),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      onChanged: _onTyping,
                      decoration: InputDecoration(
                        hintText: 'Type a message...',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                        filled: true,
                        fillColor: Colors.grey.shade100,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      ),
                      maxLines: null,
                      textAlignVertical: TextAlignVertical.center,
                    ),
                  ),
                  const SizedBox(width: 12),
                  CircleAvatar(
                     backgroundColor: Theme.of(context).colorScheme.primary,
                     radius: 24,
                     child: IconButton(icon: const Icon(Icons.send, color: Colors.white), onPressed: _send),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
