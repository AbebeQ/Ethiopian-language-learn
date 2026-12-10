import {
  ConflictException,
  Injectable,
  ServiceUnavailableException,
  UnauthorizedException,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { randomUUID } from 'node:crypto';
import { compare, hash } from 'bcryptjs';
import { SignJWT } from 'jose';
import { PrismaService } from '../prisma/prisma.service';
import { LoginDto, RegisterDto } from './auth.dto';

@Injectable()
export class AuthService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly config: ConfigService,
  ) {}

  async register(data: RegisterDto) {
    const secret = this.getSigningSecret();
    const email = data.email.trim().toLowerCase();
    const existing = await this.prisma.learner.findUnique({ where: { email } });
    if (existing?.passwordHash) {
      throw new ConflictException('An account already exists for this email');
    }
    if (existing && (
      !existing.legacyClaimHash ||
      !data.legacyClaimCode ||
      !(await compare(data.legacyClaimCode, existing.legacyClaimHash))
    )) {
      throw new UnauthorizedException('A valid legacy profile code is required');
    }

    const passwordHash = await hash(data.password, 12);
    const learner = existing
      ? await this.prisma.learner.update({
          where: { id: existing.id },
          data: {
            passwordHash,
            legacyClaimHash: null,
            displayName: data.name.trim(),
          },
        })
      : await this.prisma.learner.create({
          data: {
            id: randomUUID(),
            email,
            displayName: data.name.trim(),
            passwordHash,
          },
        });

    return this.createSession(
      learner.id,
      learner.email!,
      learner.displayName ?? data.name,
      secret,
    );
  }

  async login(data: LoginDto) {
    const secret = this.getSigningSecret();
    const email = data.email.trim().toLowerCase();
    const learner = await this.prisma.learner.findUnique({ where: { email } });
    if (!learner?.passwordHash || !(await compare(data.password, learner.passwordHash))) {
      throw new UnauthorizedException('Email or password is incorrect');
    }
    return this.createSession(
      learner.id,
      learner.email!,
      learner.displayName ?? 'Learner',
      secret,
    );
  }

  private getSigningSecret() {
    const secret = this.config.get<string>('JWT_SECRET');
    if (!secret || secret.length < 32) {
      throw new ServiceUnavailableException(
        'Configure JWT_SECRET with at least 32 characters before enabling authentication',
      );
    }
    return secret;
  }

  private async createSession(
    id: string,
    email: string,
    displayName: string,
    secret: string,
  ) {
    const token = await new SignJWT({ email, name: displayName })
      .setProtectedHeader({ alg: 'HS256' })
      .setSubject(id)
      .setIssuer('ethiopian-languages-api')
      .setAudience('ethiopian-languages-app')
      .setIssuedAt()
      .setExpirationTime('7d')
      .sign(new TextEncoder().encode(secret));
    return {
      token,
      user: { id, email, displayName },
    };
  }
}