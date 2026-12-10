import { Body, Controller, Get, Param, Post, UseGuards } from '@nestjs/common';
import { CurrentUser } from '../auth/current-user.decorator';
import { AuthenticatedUser, JwtAuthGuard } from '../auth/jwt-auth.guard';
import { PrismaService } from '../prisma/prisma.service';
import { SendChatMessageDto } from './chat.dto';

@Controller('chats')
@UseGuards(JwtAuthGuard)
export class ChatsController {
  constructor(private readonly prisma: PrismaService) {}

  @Get(':recipient/messages')
  async list(
    @CurrentUser() user: AuthenticatedUser,
    @Param('recipient') recipient: string,
  ) {
    const roomKey = this.roomKey(user.displayName, recipient);
    return this.prisma.chatMessage.findMany({
      where: { roomKey },
      orderBy: { createdAt: 'asc' },
    });
  }

  @Post('messages')
  async send(
    @CurrentUser() user: AuthenticatedUser,
    @Body() body: SendChatMessageDto,
  ) {
    const sender = user.displayName ?? user.email;
    if (!sender) return null;
    const roomKey = this.roomKey(sender, body.recipient);
    return this.prisma.chatMessage.create({
      data: {
        roomKey,
        sender,
        receiver: body.recipient,
        message: body.message,
      },
    });
  }

  private roomKey(first: string | undefined, second: string) {
    return [first ?? '', second].map((name) => name.toLowerCase()).sort().join('_');
  }
}