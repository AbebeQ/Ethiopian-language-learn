import { Prisma, PrismaClient } from '@prisma/client';
import lessonsData from '../../assets/lesson_data/lessons.json';

const prisma = new PrismaClient();

async function main() {
  for (const lesson of lessonsData.lessons) {
    await prisma.lesson.upsert({
      where: { id: lesson.id },
      create: {
        id: lesson.id,
        title: lesson.title,
        level: lesson.level,
        skill: lesson.skill,
        sourceText: lesson.sourceText,
        grammarNote: lesson.grammarNote,
        translations: lesson.translations as Prisma.InputJsonValue,
      },
      update: {
        title: lesson.title,
        level: lesson.level,
        skill: lesson.skill,
        sourceText: lesson.sourceText,
        grammarNote: lesson.grammarNote,
        translations: lesson.translations as Prisma.InputJsonValue,
      },
    });
  }
}

main()
  .catch((error: unknown) => {
    console.error(error);
    process.exitCode = 1;
  })
  .finally(async () => prisma.$disconnect());