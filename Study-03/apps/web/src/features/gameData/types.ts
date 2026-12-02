import { CategoryType, DifficultyType, GameResult } from '../quiz/types';

// 저장된 게임 기록 (추가 메타데이터)
export interface SavedGameRecord extends GameResult {
  id: string;
  savedAt: number;
  playDuration: number; // 초 단위
}

// 카테고리별 성과
export interface CategoryStats {
  category: CategoryType;
  totalGames: number;
  totalQuestions: number;
  correctAnswers: number;
  correctRate: number; // %
  averageScore: number;
}

// 난이도별 성과
export interface DifficultyStats {
  difficulty: DifficultyType;
  totalQuestions: number;
  correctAnswers: number;
  correctRate: number; // %
  averageScore: number;
}

// 전체 통계
export interface GameStatistics {
  totalGames: number;
  totalScore: number;
  averageScore: number;
  averageCorrectRate: number; // %
  totalPlayTime: number; // 초
  categoryStats: CategoryStats[];
  difficultyStats: DifficultyStats[];
  bestScore: number;
  streakGames: number; // 연속 게임 수
}

// 사용자 프로필
export interface UserProfile {
  nickname: string;
  avatarIndex: number; // 0-5
  level: number;
  experience: number;
  totalGamesPlayed: number;
  createdAt: number;
  updatedAt: number;
}

// 기간별 순위 데이터
export interface LeaderboardEntry {
  rank: number;
  nickname: string;
  score: number;
  date: number;
  id: string;
}

// 필터링 옵션
export interface LeaderboardFilter {
  period: 'all' | 'weekly' | 'daily'; // 전체/주간/일일
  category?: CategoryType; // 선택사항
  limit?: number; // 상위 N개
}
