import { Controller, Get, Query } from '@nestjs/common';
import { LessonsService } from './lessons.service';

@Controller('lessons')
export class LessonsController {
  constructor(private readonly lessons: LessonsService) {}

  @Get()
  findAll(@Query('level') level?: string) {
    return this.lessons.findAll(level);
  }
}