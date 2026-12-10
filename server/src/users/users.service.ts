import { Injectable } from '@nestjs/common';
import { BadRequestException } from '@nestjs/common';
import { Prisma } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';
import { AuthenticatedUser } from '../auth/jwt-auth.guard';

@Injectable()
export class UsersService {
  constructor(private readonly prisma: PrismaService) {}

  async getProfile(user: AuthenticatedUser) {
    const learner = await this.prisma.learner.findUniqueOrThrow({
      where: { id: user.uid },
    });
    return learner.profileData;
  }

  async saveProfile(user: AuthenticatedUser, profile: Record<string, unknown>) {
    const profileData = profile as Prisma.InputJsonValue;
    const firstLanguage = profile['1'] as Record<string, unknown> | undefined;
    const rank = Number(profile['leader_board'] ?? 0);
    return this.prisma.learner.update({
      where: { id: user.uid },
      data: {
        profileData,
        leaderboardScore: Number.isFinite(rank) ? rank : 0,
        ...(typeof firstLanguage?.name === 'string'
          ? { displayName: firstLanguage.name }
          : {}),
      },
    });
  }

  async setOnline(user: AuthenticatedUser, isOnline: boolean) {
    return this.prisma.learner.update({
      where: { id: user.uid },
      data: { isOnline },
    });
  }

  async leaderboard() {
    const learners = await this.prisma.learner.findMany({
      where: { profileData: { not: Prisma.JsonNull } },
      orderBy: [{ leaderboardScore: 'desc' }, { createdAt: 'asc' }],
    });
    return learners.map((learner) => {
      const profile = learner.profileData as Record<string, unknown>;
      const firstLanguage = profile['1'] as Record<string, unknown> | undefined;
      return {
        id: learner.id,
        email: learner.email,
        name: firstLanguage?.name ?? learner.displayName ?? '',
        status: learner.isOnline,
        leader_board: learner.leaderboardScore,
        avtar_url: learner.avatarUrl,
      };
    });
  }

  async saveAvatar(user: AuthenticatedUser, encodedData: string, contentType: string) {
    const avatarData = Buffer.from(encodedData, 'base64');
    if (avatarData.length > 1_000_000) {
      throw new BadRequestException('Profile image must be smaller than 1 MB');
    }
    const avatarUrl = `/api/users/${user.uid}/avatar`;
    const learner = await this.prisma.learner.findUniqueOrThrow({
      where: { id: user.uid },
    });
    const profileData = {
      ...(learner.profileData as Record<string, unknown>),
      avtar_url: avatarUrl,
    } as Prisma.InputJsonValue;
    await this.prisma.learner.update({
      where: { id: user.uid },
      data: { avatarUrl, avatarData, avatarMimeType: contentType, profileData },
    });
    return { avatarUrl };
  }

  async getAvatar(id: string) {
    const learner = await this.prisma.learner.findUnique({
      where: { id },
      select: { avatarData: true, avatarMimeType: true },
    });
    if (!learner?.avatarData || !learner.avatarMimeType) return null;
    return { data: learner.avatarData, contentType: learner.avatarMimeType };
  }
}