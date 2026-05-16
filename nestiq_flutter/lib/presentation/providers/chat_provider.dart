import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/chat_models.dart';
import '../../data/repositories/chat_repository.dart';
import '../../core/network/socket_service.dart';

final conversationsProvider = AsyncNotifierProvider<ConversationsNotifier, List<Conversation>>(() {
  return ConversationsNotifier();
});

class ConversationsNotifier extends AsyncNotifier<List<Conversation>> {
  @override
  Future<List<Conversation>> build() async {
    final repo = ref.read(chatRepositoryProvider);
    return await repo.getConversations();
  }

  void updateConversationLastMessage(String id, Message msg) {
    if (state.value == null) return;
    final list = List<Conversation>.from(state.value!);
    final idx = list.indexWhere((c) => c.id == id);
    if (idx != -1) {
       list[idx] = list[idx].copyWith(lastMessage: msg);
       state = AsyncData(list);
    } else {
       ref.invalidateSelf();
    }
  }
}

class ChatState {
  final List<Message> messages;
  final bool isTyping;

  ChatState({this.messages = const [], this.isTyping = false});

  ChatState copyWith({List<Message>? messages, bool? isTyping}) {
     return ChatState(messages: messages ?? this.messages, isTyping: isTyping ?? this.isTyping);
  }
}

final chatProvider = AsyncNotifierProviderFamily<ChatNotifier, ChatState, String>(() {
  return ChatNotifier();
});

class ChatNotifier extends FamilyAsyncNotifier<ChatState, String> {
  late String _conversationId;

  @override
  Future<ChatState> build(String arg) async {
    _conversationId = arg;
    final repo = ref.read(chatRepositoryProvider);
    final initialMessages = await repo.getMessages(arg);
    
    socketService.joinConversation(arg);
    
    socketService.onMessage(_onMessageData);
    socketService.onTypingStart(_onTypingStart);
    socketService.onTypingStop(_onTypingStop);
    socketService.onReadReceipt(_onReadReceipt);

    ref.onDispose(() {
      socketService.offMessage(_onMessageData);
      socketService.offTypingStart(_onTypingStart);
      socketService.offTypingStop(_onTypingStop);
      socketService.offReadReceipt(_onReadReceipt);
      socketService.leaveConversation(_conversationId);
    });

    return ChatState(messages: initialMessages);
  }

  void _onMessageData(dynamic payload) {
     if (state.value == null) return;
     final newMessage = Message(
        id: payload['id'] ?? 'm_${DateTime.now().millisecondsSinceEpoch}',
        conversationId: _conversationId,
        senderId: payload['senderId'] ?? 'other',
        content: payload['content'] ?? '',
        type: MessageType.values.firstWhere((e) => e.name == (payload['type'] ?? 'text'), orElse: ()=> MessageType.text),
        status: MessageStatus.read,
        createdAt: DateTime.now(),
     );
     state = AsyncData(state.value!.copyWith(messages: [newMessage, ...state.value!.messages]));
     ref.read(conversationsProvider.notifier).updateConversationLastMessage(_conversationId, newMessage);
  }

  void _onTypingStart(dynamic payload) {
     if (state.value != null && payload == _conversationId) {
        state = AsyncData(state.value!.copyWith(isTyping: true));
     }
  }

  void _onTypingStop(dynamic payload) {
     if (state.value != null && payload == _conversationId) {
        state = AsyncData(state.value!.copyWith(isTyping: false));
     }
  }
  
  void _onReadReceipt(dynamic payload) {
     if (state.value == null) return;
     final updatedList = state.value!.messages.map((m) {
        if (m.senderId == 'me' && m.status != MessageStatus.read) {
           return m.copyWith(status: MessageStatus.read);
        }
        return m;
     }).toList();
     state = AsyncData(state.value!.copyWith(messages: updatedList));
  }

  void sendMessage(String content, MessageType type, {Map<String, dynamic>? metadata}) {
     if (state.value == null) return;
     
     final tempMsg = Message(
        id: DateTime.now().millisecondsSinceEpoch.toString(), 
        conversationId: _conversationId, 
        senderId: 'me', 
        content: content, 
        type: type, 
        status: MessageStatus.sending, 
        createdAt: DateTime.now(), 
        metadata: metadata
     );
     
     final list = [tempMsg, ...state.value!.messages];
     state = AsyncData(state.value!.copyWith(messages: list));
     
     ref.read(conversationsProvider.notifier).updateConversationLastMessage(_conversationId, tempMsg);

     socketService.sendMessage({
       'conversationId': _conversationId,
       'content': content,
       'type': type.name,
     });
     
     Future.delayed(const Duration(milliseconds: 500), () {
        if (state.value == null) return;
        final updatedList = List<Message>.from(state.value!.messages);
        final idx = updatedList.indexWhere((m) => m.id == tempMsg.id);
        if (idx != -1) {
           updatedList[idx] = updatedList[idx].copyWith(status: MessageStatus.sent);
           state = AsyncData(state.value!.copyWith(messages: updatedList));
        }
     });
  }

  void sendTyping(bool isTyping) {
     socketService.sendTypingState(_conversationId, isTyping);
  }
}
