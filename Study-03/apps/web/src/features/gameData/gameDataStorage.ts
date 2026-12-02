import { GameResult, CategoryType } from '../quiz/types';
import {
  SavedGameRecord,
  GameStatistics,
  UserProfile,
  CategoryStats,
  DifficultyStats,
  LeaderboardEntry,
  LeaderboardFilter,
} from './types';

const STORAGE_KEYS = {
  GAMES: 'quiz_game_records',
  PROFILE: 'quiz_user_profile',
  MAX_RECORDS: 100,
};

// 게임 기록 저장
export const saveGameRecord = (result: GameResult): SavedGameRecord => {
  const record: SavedGameRecord = {
    ...result,
    id: `game_${Date.now()}_${Math.random().toString(36).substr(2, 9)}`,
    savedAt: Date.now(),
    playDuration: Math.floor(result.totalTimeMs / 1000),
  };

  try {
    const existing = getGameRecords();
    const updated = [record, ...existing].slice(0, STORAGE_KEYS.MAX_RECORDS);
    localStorage.setItem(STORAGE_KEYS.GAMES, JSON.stringify(updated));
  } catch (e) {
    console.error('Failed to save game record:', e);
  }

  return record;
};

// 모든 게임 기록 조회
export const getGameRecords = (): SavedGameRecord[] => {
  try {
    const data = localStorage.getItem(STORAGE_KEYS.GAMES);
    return data ? JSON.parse(data) : [];
  } catch (e) {
    console.error('Failed to load game records:', e);
    return [];
  }
};

// 기간별 게임 기록 조회
export const getGameRecordsByPeriod = (period: 'all' | 'weekly' | 'daily'): SavedGameRecord[] => {
  const records = getGameRecords();
  const now = Date.now();
  let cutoffTime = 0;

  switch (period) {
    case 'daily':
      cutoffTime = now - 24 * 60 * 60 * 1000;
      break;
    case 'weekly':
      cutoffTime = now - 7 * 24 * 60 * 60 * 1000;
      break;
    case 'all':
      return records;
  }

  return records.filter(r => r.savedAt >= cutoffTime);
};

// 카테고리별 기록 조회
export const getGameRecordsByCategory = (category: CategoryType): SavedGameRecord[] => {
  const records = getGameRecords();
  return records.filter(r => r.categoryResults.some(cr => cr.category === category));
};

// 순위표 생성 (기간별, 카테고리별)
export const getLeaderboard = (filter: LeaderboardFilter): LeaderboardEntry[] => {
  const records = getGameRecordsByPeriod(filter.period);

  let filtered = records;
  if (filter.category) {
    filtered = filtered.filter(r => r.categoryResults.some(cr => cr.category === filter.category));
  }

  const sorted = filtered
    .sort((a, b) => {
      if (a.totalScore !== b.totalScore) return b.totalScore - a.totalScore;
      return a.totalTimeMs - b.totalTimeMs;
    })
    .slice(0, filter.limit || 10);

  return sorted.map((record, index) => ({
    rank: index + 1,
    nickname: record.nickname,
    score: record.totalScore,
    date: record.savedAt,
    id: record.id,
  }));
};

// 개인 최고 기록
export const getPersonalBest = (nickname: string): SavedGameRecord | null => {
  const records = getGameRecords();
  const userRecords = records.filter(r => r.nickname === nickname);

  if (userRecords.length === 0) return null;

  return userRecords.reduce((best, current) =>
    current.totalScore > best.totalScore ? current : best
  );
};

// 개인 순위
export const getPersonalRank = (nickname: string, filter: LeaderboardFilter): number => {
  const leaderboard = getLeaderboard({ ...filter, limit: 1000 });
  const rank = leaderboard.findIndex(entry => entry.nickname === nickname);
  return rank === -1 ? leaderboard.length + 1 : rank + 1;
};

// 통계 계산
export const calculateStatistics = (nickname?: string): GameStatistics => {
  let records = getGameRecords();
  if (nickname) {
    records = records.filter(r => r.nickname === nickname);
  }

  if (records.length === 0) {
    return {
      totalGames: 0,
      totalScore: 0,
      averageScore: 0,
      averageCorrectRate: 0,
      totalPlayTime: 0,
      categoryStats: [],
      difficultyStats: [],
      bestScore: 0,
      streakGames: 0,
    };
  }

  const totalGames = records.length;
  const totalScore = records.reduce((sum, r) => sum + r.totalScore, 0);
  const averageScore = Math.round(totalScore / totalGames);
  const totalPlayTime = Math.floor(records.reduce((sum, r) => sum + r.totalTimeMs, 0) / 1000);
  const bestScore = Math.max(...records.map(r => r.totalScore));

  // 카테고리별 통계
  const categoryMap: Record<CategoryType, { total: number; correct: number; score: number }> = {
    history: { total: 0, correct: 0, score: 0 },
    science: { total: 0, correct: 0, score: 0 },
    geography: { total: 0, correct: 0, score: 0 },
    general: { total: 0, correct: 0, score: 0 },
  };

  records.forEach(r => {
    r.categoryResults.forEach(cr => {
      categoryMap[cr.category].total += cr.totalQuestions;
      categoryMap[cr.category].correct += cr.correctAnswers;
      categoryMap[cr.category].score += cr.score;
    });
  });

  const categoryStats: CategoryStats[] = Object.entries(categoryMap).map(([cat, stats]) => ({
    category: cat as CategoryType,
    totalGames: records.filter(r => r.categoryResults.some(cr => cr.category === cat as CategoryType)).length,
    totalQuestions: stats.total,
    correctAnswers: stats.correct,
    correctRate: stats.total > 0 ? Math.round((stats.correct / stats.total) * 100) : 0,
    averageScore: stats.total > 0 ? Math.round(stats.score / stats.total) : 0,
  }));

  // 난이도별 통계 (categoryResults에서 추가 정보 필요)
  const difficultyStats: DifficultyStats[] = [
    { difficulty: 'easy', totalQuestions: 0, correctAnswers: 0, correctRate: 0, averageScore: 0 },
    { difficulty: 'medium', totalQuestions: 0, correctAnswers: 0, correctRate: 0, averageScore: 0 },
    { difficulty: 'hard', totalQuestions: 0, correctAnswers: 0, correctRate: 0, averageScore: 0 },
  ];

  // 평균 정답률
  const totalQuestions = categoryStats.reduce((sum, s) => sum + s.totalQuestions, 0);
  const totalCorrect = categoryStats.reduce((sum, s) => sum + s.correctAnswers, 0);
  const averageCorrectRate = totalQuestions > 0 ? Math.round((totalCorrect / totalQuestions) * 100) : 0;

  // 연속 게임 수 (최근 기록부터 같은 사람이 계속 했는지 확인)
  let streakGames = 0;
  const targetNickname = nickname || records[0].nickname;
  for (const record of records) {
    if (record.nickname === targetNickname) {
      streakGames++;
    } else {
      break;
    }
  }

  return {
    totalGames,
    totalScore,
    averageScore,
    averageCorrectRate,
    totalPlayTime,
    categoryStats,
    difficultyStats,
    bestScore,
    streakGames,
  };
};

// 프로필 저장
export const saveProfile = (profile: UserProfile): void => {
  try {
    localStorage.setItem(STORAGE_KEYS.PROFILE, JSON.stringify(profile));
  } catch (e) {
    console.error('Failed to save profile:', e);
  }
};

// 프로필 로드
export const loadProfile = (): UserProfile | null => {
  try {
    const data = localStorage.getItem(STORAGE_KEYS.PROFILE);
    return data ? JSON.parse(data) : null;
  } catch (e) {
    console.error('Failed to load profile:', e);
    return null;
  }
};

// 프로필 초기화 (기본값)
export const getDefaultProfile = (nickname: string = 'Player'): UserProfile => {
  return {
    nickname,
    avatarIndex: 0,
    level: 1,
    experience: 0,
    totalGamesPlayed: 0,
    createdAt: Date.now(),
    updatedAt: Date.now(),
  };
};

// 경험치 업데이트 (레벨 계산)
export const updateExperience = (experience: number): UserProfile => {
  let profile = loadProfile() || getDefaultProfile();
  profile.experience += experience;
  profile.level = Math.floor(profile.experience / 1000) + 1;
  profile.updatedAt = Date.now();
  saveProfile(profile);
  return profile;
};

// 닉네임 변경
export const updateNickname = (newNickname: string): UserProfile => {
  let profile = loadProfile() || getDefaultProfile();
  profile.nickname = newNickname;
  profile.updatedAt = Date.now();
  saveProfile(profile);
  return profile;
};

// 아바타 변경 (0-5)
export const updateAvatar = (avatarIndex: number): UserProfile => {
  let profile = loadProfile() || getDefaultProfile();
  profile.avatarIndex = Math.max(0, Math.min(5, avatarIndex));
  profile.updatedAt = Date.now();
  saveProfile(profile);
  return profile;
};

// 데이터 백업 (JSON 내보내기)
export const exportData = (): {
  games: SavedGameRecord[];
  profile: UserProfile | null;
  exportedAt: number;
} => {
  return {
    games: getGameRecords(),
    profile: loadProfile(),
    exportedAt: Date.now(),
  };
};

// 데이터 복원 (JSON 가져오기)
export const importData = (data: { games: SavedGameRecord[]; profile: UserProfile | null }): boolean => {
  try {
    if (data.games && Array.isArray(data.games)) {
      localStorage.setItem(STORAGE_KEYS.GAMES, JSON.stringify(data.games.slice(0, STORAGE_KEYS.MAX_RECORDS)));
    }
    if (data.profile) {
      localStorage.setItem(STORAGE_KEYS.PROFILE, JSON.stringify(data.profile));
    }
    return true;
  } catch (e) {
    console.error('Failed to import data:', e);
    return false;
  }
};

// 데이터 초기화
export const clearAllData = (): void => {
  try {
    localStorage.removeItem(STORAGE_KEYS.GAMES);
    localStorage.removeItem(STORAGE_KEYS.PROFILE);
  } catch (e) {
    console.error('Failed to clear data:', e);
  }
};
