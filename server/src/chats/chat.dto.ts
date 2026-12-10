import { IsString, MinLength } from 'class-validator';

export class SendChatMessageDto {
  @IsString()
  @MinLength(1)
  recipient!: string;

  @IsString()
  @MinLength(1)
  message!: string;
}