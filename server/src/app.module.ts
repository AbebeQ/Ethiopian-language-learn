import { Module } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';
import { JwtAuthGuard } from './auth/jwt-auth.guard';
import { AuthController } from './auth/auth.controller';
import { AuthService } from './auth/auth.service';
import { ChatsController } from './chats/chats.controller';
import { ContentController } from './content/content.controller';
import { HealthController } from './health.controller';
import { LessonsController } from './lessons/lessons.controller';
import { LessonsService } from './lessons/lessons.service';
import { PrismaModule } from './prisma/prisma.module';
import { ProgressController } from './progress/progress.controller';
import { ProgressService } from './progress/progress.service';
import { UsersController } from './users/users.controller';
import { UsersService } from './users/users.service';

@Module({
  imports: [ConfigModule.forRoot({ isGlobal: true }), PrismaModule],
  controllers: [AuthController, HealthController, LessonsController, UsersController, ProgressController, ContentController, ChatsController],
  providers: [JwtAuthGuard, AuthService, LessonsService, UsersService, ProgressService],
})
export class AppModule {}