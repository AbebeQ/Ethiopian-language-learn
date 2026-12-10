import { Body, Controller, Get, Param, Put, UseGuards } from '@nestjs/common';
import { CurrentUser } from '../auth/current-user.decorator';
import { AuthenticatedUser, JwtAuthGuard } from '../auth/jwt-auth.guard';
import { SaveProgressDto } from './progress.dto';
import { ProgressService } from './progress.service';

@Controller('progress')
@UseGuards(JwtAuthGuard)
export class ProgressController {
  constructor(private readonly progress: ProgressService) {}

  @Get(':languageCode')
  get(
    @CurrentUser() user: AuthenticatedUser,
    @Param('languageCode') languageCode: string,
  ) {
    return this.progress.get(user, languageCode);
  }

  @Put(':languageCode')
  save(
    @CurrentUser() user: AuthenticatedUser,
    @Param('languageCode') languageCode: string,
    @Body() data: SaveProgressDto,
  ) {
    return this.progress.save(user, languageCode, data);
  }
}