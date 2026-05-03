const express = require('express');
const { PrismaClient } = require('@prisma/client');
const bodyParser = require('body-parser');
const cors = require('cors');
const http = require('http');
const { Server } = require('socket.io');

const prisma = new PrismaClient();
const app = express();
const server = http.createServer(app);
const io = new Server(server, {
  cors: {
    origin: "*",
    methods: ["GET", "POST"]
  }
});

const port = process.env.PORT || 3000;

app.use(cors());
app.use(bodyParser.json());

// Socket.io Logic
io.on('connection', (socket) => {
  console.log('A user connected:', socket.id);

  socket.on('register_user', (uid) => {
    socket.join(`user_${uid}`);
    console.log(`User ${uid} registered for notifications on socket ${socket.id}`);
  });

  socket.on('join_group', (groupId) => {
    socket.join(groupId);
    console.log(`User ${socket.id} joined group: ${groupId}`);
  });

  socket.on('typing', (data) => {
    const { groupId, senderName, isTyping } = data;
    socket.to(groupId).emit('user_typing', { senderName, isTyping });
  });

  socket.on('send_message', async (data) => {
    const { groupId, senderUid, senderName, message, messageType, mediaUrl, fileName } = data;
    try {
      // Save to Database
      const savedMessage = await prisma.message.create({
        data: {
          groupId,
          senderUid,
          senderName,
          message,
          messageType: messageType || 'text',
          mediaUrl,
          fileName,
        },
      });

      // Emit to everyone in the group including sender
      io.to(groupId).emit('receive_message', savedMessage);
      
      // Real-time Notifications for other members
      const group = await prisma.group.findUnique({
        where: { id: groupId },
        select: { createdByUid: true, name: true }
      });
      
      if (group && group.createdByUid !== senderUid) {
        const notifData = {
          recipientUid: group.createdByUid,
          title: `New message in ${group.name}`,
          body: `${senderName}: ${message.substring(0, 50)}`,
          type: 'group_message',
          groupId
        };
        
        // Save notification to DB
        await prisma.notification.create({ data: notifData });
        
        // Emit live notification
        io.to(`user_${group.createdByUid}`).emit('notification', notifData);
      }
    } catch (error) {
      console.error('Error saving message:', error);
    }
  });

  socket.on('disconnect', () => {
    console.log('User disconnected:', socket.id);
  });
});

// --- REST API ROUTES ---

// Users
app.get('/users/:uid', async (req, res) => {
  const { uid } = req.params;
  try {
    const user = await prisma.user.findUnique({
      where: { uid },
    });
    if (user) {
      res.json(user);
    } else {
      res.status(404).json({ error: 'User not found' });
    }
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.post('/users', async (req, res) => {
  const { uid, name, email, ...rest } = req.body;
  try {
    const user = await prisma.user.upsert({
      where: { uid },
      update: { name, email, ...rest },
      create: { uid, name, email, ...rest },
    });
    res.json(user);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Sessions
app.get('/sessions', async (req, res) => {
  try {
    const sessions = await prisma.session.findMany({
      orderBy: { timestamp: 'asc' },
    });
    res.json(sessions);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.post('/sessions', async (req, res) => {
  try {
    const session = await prisma.session.create({
      data: req.body,
    });
    res.json(session);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Groups
app.get('/groups', async (req, res) => {
  try {
    const groups = await prisma.group.findMany({
      orderBy: { createdAt: 'desc' },
    });
    res.json(groups);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.get('/groups/:id', async (req, res) => {
  try {
    const group = await prisma.group.findUnique({
      where: { id: req.params.id },
    });
    if (group) res.json(group);
    else res.status(404).json({ error: 'Group not found' });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.post('/groups', async (req, res) => {
  try {
    const group = await prisma.group.create({
      data: req.body,
    });
    res.json(group);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Messages (History)
app.get('/messages/:groupId', async (req, res) => {
  try {
    const messages = await prisma.message.findMany({
      where: { groupId: req.params.groupId },
      orderBy: { timestamp: 'desc' },
      take: 50,
    });
    res.json(messages);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Notifications
app.get('/notifications/:uid', async (req, res) => {
  try {
    const notifications = await prisma.notification.findMany({
      where: { recipientUid: req.params.uid },
      orderBy: { createdAt: 'desc' },
    });
    res.json(notifications);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Flashcard Sets
app.get('/flashcard-sets/:uid', async (req, res) => {
  try {
    const sets = await prisma.flashcardSet.findMany({
      where: { userId: req.params.uid },
      orderBy: { createdAt: 'desc' },
    });
    res.json(sets);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.post('/flashcard-sets', async (req, res) => {
  try {
    const set = await prisma.flashcardSet.create({
      data: req.body,
    });
    res.json(set);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Health check
app.get('/health', (req, res) => {
  res.json({ status: 'ok', socket: 'ready' });
});

server.listen(port, () => {
  console.log(`Backend server running at http://localhost:${port}`);
});
