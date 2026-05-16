import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/chat_models.dart';

final chatRepositoryProvider = Provider((ref) => ChatRepository());

class ChatRepository {
  Future<List<Conversation>> getConversations() async {
    await Future.delayed(const Duration(milliseconds: 600));
    return [
      Conversation(
        id: 'c1',
        participantName: 'Sarah Jessica Parker',
        participantAvatarUrl: 'https://i.pravatar.cc/150?img=5',
        participantId: 'a1',
        unreadCount: 2,
        lastMessage: Message(
           id: 'm1', conversationId: 'c1', senderId: 'a1', content: 'Is the property still available?',
           type: MessageType.text, status: MessageStatus.read, createdAt: DateTime.now().subtract(const Duration(minutes: 5))
        )
      ),
      Conversation(
        id: 'c2',
        participantName: 'William Smith',
        participantAvatarUrl: 'https://i.pravatar.cc/150?img=33',
        participantId: 'a3',
        unreadCount: 0,
        lastMessage: Message(
           id: 'm2', conversationId: 'c2', senderId: 'me', content: 'Thank you for the virtual tour!',
           type: MessageType.text, status: MessageStatus.read, createdAt: DateTime.now().subtract(const Duration(hours: 3))
        )
      ),
    ];
  }

  Future<List<Message>> getMessages(String conversationId, {int page = 1}) async {
    await Future.delayed(const Duration(milliseconds: 600));
    // Provide generic mock outputs simulating infinite-scroll reverse mappings
    return [
      Message(
         id: 'd1', conversationId: conversationId, senderId: conversationId == 'c1' ? 'a1' : 'a3', content: 'Is the property still available?',
         type: MessageType.text, status: MessageStatus.read, createdAt: DateTime.now().subtract(const Duration(minutes: 5))
      ),
      Message(
         id: 'd2', conversationId: conversationId, senderId: 'me', content: '',
         type: MessageType.property, status: MessageStatus.read, createdAt: DateTime.now().subtract(const Duration(minutes: 10)),
         metadata: {
            'id': '1',
            'thumbnail': 'https://images.unsplash.com/photo-1600596542815-ffad4c1539a9?q=80&w=800',
            'price': r'$2,500,000'
         }
      )
    ];
  }

  Future<String> createConversation(String propertyId, String agentId) async {
    await Future.delayed(const Duration(milliseconds: 500)); // POST /api/conversations
    return 'c_new_$propertyId';
  }
}
