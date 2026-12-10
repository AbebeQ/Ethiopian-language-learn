import 'dotenv/config';
import { applicationDefault, getApps, initializeApp } from 'firebase-admin/app';
import { getAuth } from 'firebase-admin/auth';
import { getFirestore, Timestamp } from 'firebase-admin/firestore';
import { getStorage } from 'firebase-admin/storage';
import { randomBytes } from 'node:crypto';
import { hash } from 'bcryptjs';
import { Prisma, PrismaClient } from '@prisma/client';

const projectId = process.env.FIREBASE_PROJECT_ID;
if (!projectId) throw new Error('FIREBASE_PROJECT_ID is required');

if (getApps().length === 0) {
  initializeApp({ projectId, credential: applicationDefault() });
}

const firestore = getFirestore();
const auth = getAuth();
const prisma = new PrismaClient();

function toJson(value: unknown): Prisma.InputJsonValue {
  return JSON.parse(JSON.stringify(value)) as Prisma.InputJsonValue;
}

async function importUsers() {
  const storage = getStorage().bucket(process.env.FIREBASE_STORAGE_BUCKET);
  const documents = await firestore.collection('user').get();
  let imported = 0;
  let skipped = 0;

  for (const document of documents.docs) {
    let firebaseUser;
    try {
      firebaseUser = await auth.getUserByEmail(document.id);
    } catch {
      console.warn(`Skipping user without a Firebase Auth account: ${document.id}`);
      skipped++;
      continue;
    }

    const profile = document.data();
    const email = firebaseUser.email ?? document.id;
    const existing = await prisma.learner.findUnique({ where: { email } });
    let legacyClaimHash = existing?.legacyClaimHash ?? null;
    if (!existing?.passwordHash && !legacyClaimHash) {
      const claimCode = randomBytes(16).toString('hex');
      legacyClaimHash = await hash(claimCode, 12);
      console.log(`Legacy profile code for ${email}: ${claimCode}`);
    }
    const firstLanguage = profile['1'] as { name?: unknown } | undefined;
    const score = Number(profile['leader_board'] ?? 0);
    let avatarData: Uint8Array<ArrayBuffer> | null = null;
    let avatarMimeType: string | null = null;
    const [avatarFiles] = await storage.getFiles({
      prefix: `files/${document.id}/file`,
    });
    const avatarFile = avatarFiles.find((file) => !file.name.endsWith('/'));
    if (avatarFile) {
      const [bytes] = await avatarFile.download();
      const [metadata] = await avatarFile.getMetadata();
      avatarData = Uint8Array.from(bytes);
      avatarMimeType =
        typeof metadata.contentType === 'string' ? metadata.contentType : 'image/jpeg';
    }
    const migratedAvatarUrl = avatarData
      ? `/api/users/${firebaseUser.uid}/avatar`
      : null;
    const migratedProfile = {
      ...profile,
      avtar_url: migratedAvatarUrl,
    };
    await prisma.learner.upsert({
      where: { id: firebaseUser.uid },
      create: {
        id: firebaseUser.uid,
        email,
        legacyClaimHash,
        displayName:
          typeof firstLanguage?.name === 'string'
            ? firstLanguage.name
            : firebaseUser.displayName,
        avatarUrl: migratedAvatarUrl,
        avatarData,
        avatarMimeType,
        isOnline: profile['status'] === true,
        leaderboardScore: Number.isFinite(score) ? score : 0,
        profileData: toJson(migratedProfile),
      },
      update: {
        email,
        legacyClaimHash,
        displayName:
          typeof firstLanguage?.name === 'string'
            ? firstLanguage.name
            : firebaseUser.displayName,
        avatarUrl: migratedAvatarUrl,
        avatarData,
        avatarMimeType,
        isOnline: profile['status'] === true,
        leaderboardScore: Number.isFinite(score) ? score : 0,
        profileData: toJson(migratedProfile),
      },
    });
    imported++;
  }

  console.log(`Imported ${imported} user profiles; skipped ${skipped}.`);
}

async function importContent() {
  const documents = await firestore.collection('DataBase').get();
  for (const document of documents.docs) {
    await prisma.appContent.upsert({
      where: { key: document.id },
      create: { key: document.id, data: toJson(document.data()) },
      update: { data: toJson(document.data()) },
    });
  }
  console.log(`Imported ${documents.size} content documents.`);
}

async function importChats() {
  const rooms = await firestore.collection('chat_db').get();
  let imported = 0;

  for (const room of rooms.docs) {
    const messages = await room.ref.collection('chat').get();
    for (let offset = 0; offset < messages.docs.length; offset += 500) {
      const batch = messages.docs.slice(offset, offset + 500).flatMap((document) => {
        const data = document.data();
        const sender = data['Sender'];
        const receiver = data['Reciver'];
        const message = data['Message'];
        if (
          typeof sender !== 'string' ||
          typeof receiver !== 'string' ||
          typeof message !== 'string'
        ) {
          return [];
        }
        const timestamp = data['TimeStamp'];
        const createdAt =
          timestamp instanceof Timestamp ? timestamp.toDate() : new Date();
        return [
          {
            id: `firestore:${room.id}:${document.id}`,
            roomKey: room.id,
            sender,
            receiver,
            message,
            createdAt,
          },
        ];
      });
      if (batch.length > 0) {
        await prisma.chatMessage.createMany({ data: batch, skipDuplicates: true });
        imported += batch.length;
      }
    }
  }

  console.log(`Imported ${imported} chat messages.`);
}

async function main() {
  if (process.argv.includes('--content-only')) {
    await importContent();
    return;
  }
  await importUsers();
  await importContent();
  await importChats();
}

main()
  .catch((error: unknown) => {
    console.error(error);
    process.exitCode = 1;
  })
  .finally(async () => prisma.$disconnect());