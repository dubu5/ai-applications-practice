import { useState, useMemo } from 'react';
import { CategoryType } from '../../features/quiz/types';
import { getLeaderboard, getPersonalBest } from '../../features/gameData/gameDataStorage';
import Button from '../common/Button';

interface LeaderboardScreenProps {
  nickname?: string;
  onClose: () => void;
}

const PERIODS = [
  { value: 'all' as const, label: '전체' },
  { value: 'weekly' as const, label: '주간' },
  { value: 'daily' as const, label: '일일' },
];

const CATEGORIES: { label: string; value: CategoryType | undefined }[] = [
  { label: '전체', value: undefined },
  { label: '한국사', value: 'history' },
  { label: '과학', value: 'science' },
  { label: '지리', value: 'geography' },
  { label: '일반상식', value: 'general' },
];

const LeaderboardScreen = ({ nickname, onClose }: LeaderboardScreenProps) => {
  const [selectedPeriod, setSelectedPeriod] = useState<'all' | 'weekly' | 'daily'>('all');
  const [selectedCategory, setSelectedCategory] = useState<CategoryType | undefined>(undefined);

  const leaderboard = useMemo(() => {
    return getLeaderboard({
      period: selectedPeriod,
      category: selectedCategory,
      limit: 10,
    });
  }, [selectedPeriod, selectedCategory]);

  const personalBest = useMemo(() => {
    if (!nickname) return null;
    return getPersonalBest(nickname);
  }, [nickname]);

  const getMedalIcon = (rank: number) => {
    switch (rank) {
      case 1:
        return '🥇';
      case 2:
        return '🥈';
      case 3:
        return '🥉';
      default:
        return `${rank}`;
    }
  };

  return (
    <div className="fixed inset-0 bg-black/50 flex items-center justify-center p-4 z-50">
      <div className="bg-white rounded-lg shadow-2xl max-w-2xl w-full max-h-[90vh] overflow-auto">
        {/* Header */}
        <div className="sticky top-0 bg-gradient-to-r from-blue-600 to-blue-700 p-6 text-white">
          <div className="flex justify-between items-center mb-4">
            <h2 className="text-3xl font-bold">🏆 순위표</h2>
            <button
              onClick={onClose}
              className="text-2xl hover:opacity-80 transition"
            >
              ✕
            </button>
          </div>

          {/* Filters */}
          <div className="space-y-3">
            <div>
              <p className="text-sm mb-2 opacity-90">기간</p>
              <div className="flex gap-2 flex-wrap">
                {PERIODS.map(period => (
                  <button
                    key={period.value}
                    onClick={() => setSelectedPeriod(period.value)}
                    className={`px-3 py-1 rounded text-sm font-medium transition ${
                      selectedPeriod === period.value
                        ? 'bg-white text-blue-600'
                        : 'bg-blue-500 hover:bg-blue-400'
                    }`}
                  >
                    {period.label}
                  </button>
                ))}
              </div>
            </div>

            <div>
              <p className="text-sm mb-2 opacity-90">카테고리</p>
              <div className="flex gap-2 flex-wrap">
                {CATEGORIES.map(cat => (
                  <button
                    key={cat.value || 'all'}
                    onClick={() => setSelectedCategory(cat.value)}
                    className={`px-3 py-1 rounded text-sm font-medium transition ${
                      selectedCategory === cat.value
                        ? 'bg-white text-blue-600'
                        : 'bg-blue-500 hover:bg-blue-400'
                    }`}
                  >
                    {cat.label}
                  </button>
                ))}
              </div>
            </div>
          </div>
        </div>

        {/* Content */}
        <div className="p-6">
          {/* Personal Best */}
          {personalBest && nickname && (
            <div className="mb-8 p-4 bg-gradient-to-r from-yellow-50 to-orange-50 rounded-lg border-2 border-yellow-300">
              <p className="text-sm text-gray-600 mb-2">당신의 최고 기록</p>
              <div className="flex justify-between items-center">
                <div>
                  <p className="text-lg font-bold text-gray-800">{nickname}</p>
                  <p className="text-sm text-gray-600">
                    {new Date(personalBest.savedAt).toLocaleDateString('ko-KR')}
                  </p>
                </div>
                <div className="text-right">
                  <p className="text-3xl font-bold text-yellow-600">{personalBest.totalScore}</p>
                  <p className="text-sm text-gray-600">점</p>
                </div>
              </div>
            </div>
          )}

          {/* Leaderboard */}
          <div>
            <h3 className="text-xl font-bold text-gray-800 mb-4">상위 10명</h3>
            {leaderboard.length > 0 ? (
              <div className="space-y-3">
                {leaderboard.map((entry) => (
                  <div
                    key={entry.id}
                    className={`flex items-center gap-4 p-4 rounded-lg transition ${
                      entry.nickname === nickname
                        ? 'bg-blue-100 border-2 border-blue-500'
                        : 'bg-gray-50 hover:bg-gray-100'
                    }`}
                  >
                    {/* Rank */}
                    <div className="text-2xl font-bold w-12 text-center">
                      {getMedalIcon(entry.rank)}
                    </div>

                    {/* Name */}
                    <div className="flex-1">
                      <p className="font-semibold text-gray-800">{entry.nickname}</p>
                      <p className="text-xs text-gray-500">
                        {new Date(entry.date).toLocaleDateString('ko-KR')}
                      </p>
                    </div>

                    {/* Score */}
                    <div className="text-right">
                      <p className="text-2xl font-bold text-blue-600">{entry.score}</p>
                      <p className="text-xs text-gray-500">점</p>
                    </div>
                  </div>
                ))}
              </div>
            ) : (
              <div className="text-center py-8">
                <p className="text-gray-600">데이터가 없습니다</p>
              </div>
            )}
          </div>
        </div>

        {/* Close Button */}
        <div className="p-6 border-t">
          <Button
            variant="primary"
            size="lg"
            onClick={onClose}
            className="w-full"
          >
            닫기
          </Button>
        </div>
      </div>
    </div>
  );
};

export default LeaderboardScreen;
