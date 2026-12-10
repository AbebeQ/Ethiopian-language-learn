import {
  CanActivate,
  ExecutionContext,
  Injectable,
  UnauthorizedException,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { jwtVerify } from 'jose';
import { Request } from 'express';

export interface AuthenticatedUser {
  uid: string;
  email?: string;
  displayName?: string;
}

type AuthenticatedRequest = Request & { appUser?: AuthenticatedUser };

@Injectable()
export class JwtAuthGuard implements CanActivate {
  constructor(private readonly config: ConfigService) {}

  async canActivate(context: ExecutionContext): Promise<boolean> {
    const request = context.switchToHttp().getRequest<AuthenticatedRequest>();
    const authorization = request.headers.authorization;
    const token = authorization?.startsWith('Bearer ')
      ? authorization.slice('Bearer '.length)
      : '';
    if (!token) throw new UnauthorizedException('Bearer token required');

    try {
      const secret = this.config.get<string>('JWT_SECRET');
      if (!secret || secret.length < 32) {
        throw new UnauthorizedException('JWT_SECRET must be at least 32 characters');
      }
      const { payload } = await jwtVerify(token, new TextEncoder().encode(secret), {
        issuer: 'ethiopian-languages-api',
        audience: 'ethiopian-languages-app',
        algorithms: ['HS256'],
      });
      if (!payload.sub) throw new UnauthorizedException('Account ID missing');

      request.appUser = {
        uid: payload.sub,
        email: typeof payload.email === 'string' ? payload.email : undefined,
        displayName: typeof payload.name === 'string' ? payload.name : undefined,
      };
      return true;
    } catch (error) {
      if (error instanceof UnauthorizedException) throw error;
      throw new UnauthorizedException('Invalid or expired access token');
    }
  }
}