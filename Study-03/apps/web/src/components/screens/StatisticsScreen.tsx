import { useMemo } from 'react';
import { calculateStatistics, getGameRecords } from '../../features/gameData/gameDataStorage';
import Button from '../common/Button';

interface StatisticsScreenProps {
  nickname?: string;
  onClose: () => void;
}

const StatisticsScreen = ({ nickname, onClose }: StatisticsScreenProps) => {
  const stats = useMemo(() => {
    return calculateStatistics(nickname);
  }, [nickname]);

  const recentGames = useMemo(() => {
    const records = getGameRecords();
    return nickname ? records.filter(r => r.nickname === nickname).slice(0, 10) : records.slice(0, 10);
  }, [nickname]);

  const getLevel = (experience: number) => {
    return Math.floor(experience / 1000) + 1;
  };

  const getNextLevelExp = (experience: number) => {
    const level = getLevel(experience);
    const currentLevelExp = (level - 1) * 1000;
    const nextLevelExp = level * 1000;
    return {
      current: experience - currentLevelExp,
      next: nextLevelExp - currentLevelExp,
    };
  };

  if (stats.totalGames === 0) {
    return (
      <div className="fixed inset-0 bg-black/50 flex items-center justify-center p-4 z-50">
        <div className="bg-white rounded-lg shadow-2xl max-w-2xl w-full p-8">
          <div className="text-center">
            <h2 className="text-2xl font-bold text-gray-800 mb-4">📊 통계</h2>
            <p className="text-gray-600 mb-8">아직 게임 기록이 없습니다.</p>
            <Button variant="primary" onClick={onClose} className="w-full">
              닫기
            </Button>
          </div>
        </div>
      </div>
    );
  }

  return (
    <div className="fixed inset-0 bg-black/50 flex items-center justify-center p-4 z-50 overflow-y-auto">
      <div className="bg-white rounded-lg shadow-2xl max-w-2xl w-full my-4">
        {/* Header */}
        <div className="sticky top-0 bg-gradient-to-r from-green-600 to-green-700 p-6 text-white">
          <div className="flex justify-between items-center">
            <h2 className="text-3xl font-bold">📊 통계</h2>
            <button
              onClick={onClose}
              className="text-2xl hover:opacity-80 transition"
            >
              ✕
            </button>
          </div>
        </div>

        {/* Content */}
        <div className="p-6 space-y-6">
          {/* Overall Stats */}
          <div className="bg-gradient-to-br from-green-50 to-blue-50 p-6 rounded-lg">
            <h3 className="text-xl font-bold text-gray-800 mb-6">전체 성과</h3>
            <div className="grid grid-cols-2 gap-4">
              <div className="bg-white p-4 rounded-lg">
                <p className="text-sm text-gray-600 mb-1">총 게임 수</p>
                <p className="text-3xl font-bold text-green-600">{stats.totalGames}</p>
              </div>
              <div className="bg-white p-4 rounded-lg">
                <p className="text-sm text-gray-600 mb-1">총 점수</p>
                <p className="text-3xl font-bold text-blue-600">{stats.totalScore}</p>
              </div>
              <div className="bg-white p-4 rounded-lg">
                <p className="text-sm text-gray-600 mb-1">평균 점수</p>
                <p className="text-3xl font-bold text-purple-600">{stats.averageScore}</p>
              </div>
              <div className="bg-white p-4 rounded-lg">
                <p className="text-sm text-gray-600 mb-1">평균 정답률</p>
                <p className="text-3xl font-bold text-orange-600">{stats.averageCorrectRate}%</p>
              </div>
            </div>
          </div>

          {/* Level & Experience */}
          <div className="bg-gradient-to-br from-yellow-50 to-orange-50 p-6 rounded-lg">
            <h3 className="text-xl font-bold text-gray-800 mb-4">레벨 & 경험치</h3>
            <div>
              <div className="flex justify-between items-end mb-2">
                <p className="text-lg font-bold">Level {getLevel(stats.totalScore / 10)}</p>
                <p className="text-sm text-gray-600">
                  {getNextLevelExp(stats.totalScore / 10).current} / {getNextLevelExp(stats.totalScore / 10).next} EXP
                </p>
              </div>
              <div className="w-full h-4 bg-gray-300 rounded-full overflow-hidden">
                <div
                  className="h-full bg-gradient-to-r from-yellow-400 to-orange-500 transition-all"
                  style={{
                    width: `${(getNextLevelExp(stats.totalScore / 10).current / getNextLevelExp(stats.totalScore / 10).next) * 100}%`,
                  }}
                />
              </div>
            </div>
          </div>

          {/* Category Performance */}
          {stats.categoryStats.length > 0 && (
            <div className="p-6 rounded-lg border-2 border-gray-200">
              <h3 className="text-xl font-bold text-gray-800 mb-4">카테고리별 성과</h3>
              <div className="space-y-4">
                {stats.categoryStats.map((cat) => (
                  <div key={cat.category}>
                    <div className="flex justify-between items-center mb-2">
                      <p className="font-semibold text-gray-800">
                        {cat.category === 'history' && '🏛️ 한국사'}
                        {cat.category === 'science' && '🔬 과학'}
                        {cat.category === 'geography' && '🌍 지리'}
                        {cat.category === 'general' && '💡 일반상식'}
                      </p>
                      <p className="text-sm font-bold text-gray-700">
                        {cat.correctAnswers} / {cat.totalQuestions} ({cat.correctRate}%)
                      </p>
                    </div>
                    <div className="w-full h-2 bg-gray-300 rounded-full overflow-hidden">
                      <div
                        className="h-full bg-blue-500"
                        style={{ width: `${cat.correctRate}%` }}
                      />
                    </div>
                  </div>
                ))}
              </div>
            </div>
          )}

          {/* Recent Games */}
          {recentGames.length > 0 && (
            <div className="p-6 rounded-lg border-2 border-gray-200">
              <h3 className="text-xl font-bold text-gray-800 mb-4">최근 10게임</h3>
              <div className="space-y-2">
                {recentGames.map((game, index) => (
                  <div key={game.id} className="flex justify-between items-center p-3 bg-gray-50 rounded">
                    <div>
                      <p className="text-sm font-semibold text-gray-800">게임 {index + 1}</p>
                      <p className="text-xs text-gray-500">
                        {new Date(game.savedAt).toLocaleDateString('ko-KR')}
                      </p>
                    </div>
                    <div className="text-right">
                      <p className="text-lg font-bold text-blue-600">{game.totalScore}점</p>
                      <p className="text-xs text-gray-500">
                        {Math.round((game.categoryResults.reduce((sum, c) => sum + c.correctAnswers, 0) / 40) * 100)}% 정답
                      </p>
                    </div>
                  </div>
                ))}
              </div>
            </div>
          )}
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

export default StatisticsScreen;
