import { IsArray, IsInt, IsObject, IsString, Min } from 'class-validator';

export class SaveProgressDto {
  @IsArray()
  @IsString({ each: true })
  completedLessonIds!: string[];

  @IsObject()
  lessonAttempts!: Record<string, number>;

  @IsInt()
  @Min(0)
  correctAnswers!: number;
}