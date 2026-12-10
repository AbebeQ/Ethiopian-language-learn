import { Controller, Get, NotFoundException, Param } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';

@Controller('content')
export class ContentController {
  constructor(private readonly prisma: PrismaService) {}

  @Get(':key')
  async get(@Param('key') key: string) {
    const content = await this.prisma.appContent.findUnique({ where: { key } });
    if (!content) throw new NotFoundException('Content not found');
    return content.data;
  }
}