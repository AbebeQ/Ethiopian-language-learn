import {
  Body,
  Controller,
  Get,
  NotFoundException,
  Param,
  Patch,
  Put,
  StreamableFile,
  UseGuards,
} from '@nestjs/common';
import { IsBase64, IsBoolean, IsIn, IsObject, IsString, MaxLength } from 'class-validator';
import { CurrentUser } from '../auth/current-user.decorator';
import { AuthenticatedUser, JwtAuthGuard } from '../auth/jwt-auth.guard';
import { UsersService } from './users.service';

class ProfileDto {
  @IsObject()
  profile!: Record<string, unknown>;
}

class PresenceDto {
  @IsBoolean()
  online!: boolean;
}

class AvatarDto {
  @IsBase64()
  @MaxLength(1_400_000)
  data!: string;

  @IsString()
  @IsIn(['image/jpeg', 'image/png', 'image/webp'])
  contentType!: string;
}

@Controller('users')
@UseGuards(JwtAuthGuard)
export class UsersController {
  constructor(private readonly users: UsersService) {}

  @Get('me')
  getCurrentUser(@CurrentUser() user: AuthenticatedUser) {
    return this.users.getProfile(user);
  }

  @Put('me')
  saveProfile(@CurrentUser() user: AuthenticatedUser, @Body() body: ProfileDto) {
    return this.users.saveProfile(user, body.profile);
  }

  @Patch('me/presence')
  setPresence(@CurrentUser() user: AuthenticatedUser, @Body() body: PresenceDto) {
    return this.users.setOnline(user, body.online);
  }

  @Put('me/avatar')
  saveAvatar(@CurrentUser() user: AuthenticatedUser, @Body() body: AvatarDto) {
    return this.users.saveAvatar(user, body.data, body.contentType);
  }

  @Get(':id/avatar')
  async getAvatar(@Param('id') id: string) {
    const avatar = await this.users.getAvatar(id);
    if (!avatar) throw new NotFoundException('Profile image not found');
    return new StreamableFile(avatar.data, { type: avatar.contentType });
  }

  @Get('leaderboard')
  leaderboard() {
    return this.users.leaderboard();
  }
}