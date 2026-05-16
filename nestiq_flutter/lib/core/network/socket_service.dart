import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:flutter/foundation.dart';

class SocketService {
  late IO.Socket socket;

  void initSocket() {
    socket = IO.io('https://api.example.com', IO.OptionBuilder()
      .setTransports(['websocket'])
      .disableAutoConnect()
      .build()
    );
    // Simulate connection flow without actual ping
    socket.connect();
  }

  void joinConversation(String convId) {
    socket.emit('join_conversation', convId);
  }

  void leaveConversation(String convId) {
    socket.emit('leave_conversation', convId);
  }

  void sendMessage(Map<String, dynamic> msgData) {
    socket.emit('send_message', msgData);
  }

  void sendTypingState(String convId, bool isTyping) {
    if (isTyping) {
      socket.emit('typing_start', convId);
    } else {
      socket.emit('typing_stop', convId);
    }
  }

  void onMessage(Function(dynamic) callback) => socket.on('new_message', callback);
  void offMessage(Function(dynamic) callback) => socket.off('new_message', callback);

  void onTypingStart(Function(dynamic) callback) => socket.on('typing_start', callback);
  void offTypingStart(Function(dynamic) callback) => socket.off('typing_start', callback);

  void onTypingStop(Function(dynamic) callback) => socket.on('typing_stop', callback);
  void offTypingStop(Function(dynamic) callback) => socket.off('typing_stop', callback);
  
  void onReadReceipt(Function(dynamic) callback) => socket.on('message_read', callback);
  void offReadReceipt(Function(dynamic) callback) => socket.off('message_read', callback);
}

final socketService = SocketService()..initSocket();
