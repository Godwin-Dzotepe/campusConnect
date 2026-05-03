require('dotenv').config();
const { PrismaClient } = require('@prisma/client');
const prisma = new PrismaClient();

async function main() {
  console.log('Starting seed...');

  // 1. Create a test user
  const user = await prisma.user.upsert({
    where: { uid: 'test-user-id-123' },
    update: {},
    create: {
      uid: 'test-user-id-123',
      name: 'John Doe',
      email: 'john.doe@university.edu',
      school: 'Tech University',
      department: 'Computer Science',
      year: 'Junior',
    },
  });
  console.log('Created user:', user.name);

  // 2. Create a group
  const group = await prisma.group.create({
    data: {
      name: 'Data Structures Group',
      description: 'Preparing for the midterms',
      topic: 'CS201',
      courseCode: 'CS201',
      createdByUid: user.uid,
      createdByName: user.name,
      department: 'Computer Science',
    },
  });
  console.log('Created group:', group.name);

  // 3. Create a session
  const session = await prisma.session.create({
    data: {
      title: 'Study Session 1',
      month: 'May',
      day: '10',
      time: '2:00 PM',
      location: 'Library Room 2',
      isVideoCall: false,
      createdByUid: user.uid,
    },
  });
  console.log('Created session:', session.title);

  console.log('Seed finished successfully.');
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
