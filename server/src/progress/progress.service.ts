import { BadRequestException, Injectable } from '@nestjs/common';
import { Prisma } from '@prisma/client';
import { AuthenticatedUser } from '../auth/jwt-auth.guard';
import { PrismaService } from '../prisma/prisma.service';
import { SaveProgressDto } from './progress.dto';

const supportedLanguages = new Set(['am', 'ti', 'om', 'aa', 'so', 'en']);
const emptyProgress = {
  completedLessonIds: [] as string[],
  lessonAttempts: {} as Record<string, number>,
  correctAnswers: 0,
};

@Injectable()
export class ProgressService {
  constructor(
    private readonly prisma: PrismaService,
  ) {}

  async get(user: AuthenticatedUser, languageCode: string) {
    this.validateLanguage(languageCode);
    const [record, completions] = await Promise.all([
      this.prisma.learnerProgress.findUnique({
        where: {
          learnerId_languageCode: { learnerId: user.uid, languageCode },
        },
      }),
      this.prisma.completedLesson.findMany({
        where: {
          learnerId: user.uid,
          courseKey: { startsWith: `${languageCode}:` },
        },
        select: { courseKey: true },
      }),
    ]);
    const data = (record?.data ?? emptyProgress) as typeof emptyProgress;
    const storedCompletions = completions.map(({ courseKey }) =>
      courseKey.slice(languageCode.length + 1),
    );
    return {
      ...data,
      completedLessonIds: Array.from(
        new Set([...data.completedLessonIds, ...storedCompletions]),
      ),
    };
  }

  async save(
    user: AuthenticatedUser,
    languageCode: string,
    data: SaveProgressDto,
  ) {
    this.validateLanguage(languageCode);
    if (
      Object.values(data.lessonAttempts).some(
        (attempts) => !Number.isInteger(attempts) || attempts < 0,
      )
    ) {
      throw new BadRequestException('Lesson attempts must be non-negative integers');
    }
    const storedData = JSON.parse(JSON.stringify(data)) as Prisma.InputJsonValue;
    const completions = data.completedLessonIds.map((lessonId) => ({
      learnerId: user.uid,
      courseKey: `${languageCode}:${lessonId}`,
    }));
    const [record] = await this.prisma.$transaction([
      this.prisma.learnerProgress.upsert({
        where: {
          learnerId_languageCode: { learnerId: user.uid, languageCode },
        },
        create: { learnerId: user.uid, languageCode, data: storedData },
        update: { data: storedData },
      }),
      ...(completions.length > 0
        ? [
            this.prisma.completedLesson.createMany({
              data: completions,
              skipDuplicates: true,
            }),
          ]
        : []),
    ]);
    return record.data;
  }

  private validateLanguage(languageCode: string) {
    const pair = languageCode.split('_');
    const isLanguagePair =
      pair.length === 2 &&
      pair.every((code) => supportedLanguages.has(code)) &&
      pair[0] !== pair[1];
    if (!supportedLanguages.has(languageCode) && !isLanguagePair) {
      throw new BadRequestException('Unsupported language code');
    }
  }
}