const { Server } = require('socket.io');

let io;

const initSocket = (server) => {
  io = new Server(server, {
    cors: { origin: '*' }
  });

  io.on('connection', (socket) => {
    console.log(`🔌 Client connected: ${socket.id}`);

    socket.on('join_conversation', (roomId) => {
      socket.join(roomId);
    });

    socket.on('send_message', (data) => {
      io.to(data.conversationId).emit('new_message', data);
    });

    socket.on('typing_start', (roomId) => {
      socket.to(roomId).emit('typing_start', roomId);
    });

    socket.on('typing_stop', (roomId) => {
      socket.to(roomId).emit('typing_stop', roomId);
    });

    socket.on('mark_read', (data) => {
      io.to(data.conversationId).emit('messages_read', data);
    });

    socket.on('disconnect', () => {
      console.log(`🔌 Client disconnected: ${socket.id}`);
    });
  });
};

const getIo = () => {
  if (!io) throw new Error('Socket.io is not initialized!');
  return io;
};

module.exports = { initSocket, getIo };
