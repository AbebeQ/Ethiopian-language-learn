import { Injectable } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';

@Injectable()
export class LessonsService {
  constructor(private readonly prisma: PrismaService) {}

  findAll(level?: string) {
    return this.prisma.lesson.findMany({
      where: level ? { level } : undefined,
      orderBy: [{ level: 'asc' }, { title: 'asc' }],
    });
  }
}