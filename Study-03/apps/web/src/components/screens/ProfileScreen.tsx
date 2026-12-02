import { useState, useEffect } from 'react';
import {
  loadProfile,
  updateNickname,
  updateAvatar,
  exportData,
  importData,
  clearAllData,
  getDefaultProfile,
} from '../../features/gameData/gameDataStorage';
import { UserProfile } from '../../features/gameData/types';
import Button from '../common/Button';

interface ProfileScreenProps {
  onClose: () => void;
  onProfileUpdate?: (profile: UserProfile) => void;
}

const AVATARS = ['😊', '😎', '🤓', '😄', '🎮', '🏆'];

const ProfileScreen = ({ onClose, onProfileUpdate }: ProfileScreenProps) => {
  const [profile, setProfile] = useState<UserProfile | null>(null);
  const [editingNickname, setEditingNickname] = useState(false);
  const [newNickname, setNewNickname] = useState('');
  const [message, setMessage] = useState<{ type: 'success' | 'error'; text: string } | null>(null);

  useEffect(() => {
    const loadedProfile = loadProfile() || getDefaultProfile();
    setProfile(loadedProfile);
    setNewNickname(loadedProfile.nickname);
  }, []);

  const handleNicknameChange = () => {
    if (newNickname.trim().length === 0) {
      setMessage({ type: 'error', text: '닉네임을 입력해주세요.' });
      return;
    }
    if (newNickname.length > 20) {
      setMessage({ type: 'error', text: '닉네임은 20자 이하여야 합니다.' });
      return;
    }

    const updated = updateNickname(newNickname);
    setProfile(updated);
    setEditingNickname(false);
    setMessage({ type: 'success', text: '닉네임이 변경되었습니다.' });
    onProfileUpdate?.(updated);
    setTimeout(() => setMessage(null), 2000);
  };

  const handleAvatarChange = (index: number) => {
    if (!profile) return;
    const updated = updateAvatar(index);
    setProfile(updated);
    setMessage({ type: 'success', text: '아바타가 변경되었습니다.' });
    onProfileUpdate?.(updated);
    setTimeout(() => setMessage(null), 2000);
  };

  const handleExportData = () => {
    const data = exportData();
    const json = JSON.stringify(data, null, 2);
    const blob = new Blob([json], { type: 'application/json' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = `quiz-backup-${new Date().toISOString().split('T')[0]}.json`;
    a.click();
    URL.revokeObjectURL(url);
    setMessage({ type: 'success', text: '데이터가 다운로드되었습니다.' });
    setTimeout(() => setMessage(null), 2000);
  };

  const handleImportData = () => {
    const input = document.createElement('input');
    input.type = 'file';
    input.accept = 'application/json';
    input.onchange = async (e) => {
      const file = (e.target as HTMLInputElement).files?.[0];
      if (!file) return;

      try {
        const text = await file.text();
        const data = JSON.parse(text);
        if (importData(data)) {
          setMessage({ type: 'success', text: '데이터가 복원되었습니다.' });
          const loadedProfile = loadProfile() || getDefaultProfile();
          setProfile(loadedProfile);
          onProfileUpdate?.(loadedProfile);
        } else {
          setMessage({ type: 'error', text: '데이터 복원에 실패했습니다.' });
        }
      } catch {
        setMessage({ type: 'error', text: '잘못된 파일 형식입니다.' });
      }
      setTimeout(() => setMessage(null), 2000);
    };
    input.click();
  };

  const handleClearData = () => {
    if (confirm('정말 모든 데이터를 삭제하시겠습니까? 이 작업은 되돌릴 수 없습니다.')) {
      clearAllData();
      const newProfile = getDefaultProfile();
      setProfile(newProfile);
      setMessage({ type: 'success', text: '모든 데이터가 초기화되었습니다.' });
      onProfileUpdate?.(newProfile);
      setTimeout(() => setMessage(null), 2000);
    }
  };

  if (!profile) {
    return (
      <div className="fixed inset-0 bg-black/50 flex items-center justify-center p-4 z-50">
        <div className="bg-white rounded-lg shadow-2xl max-w-2xl w-full p-8">
          <p className="text-gray-600">로드 중...</p>
        </div>
      </div>
    );
  }

  return (
    <div className="fixed inset-0 bg-black/50 flex items-center justify-center p-4 z-50 overflow-y-auto">
      <div className="bg-white rounded-lg shadow-2xl max-w-2xl w-full my-4">
        {/* Header */}
        <div className="sticky top-0 bg-gradient-to-r from-purple-600 to-purple-700 p-6 text-white">
          <div className="flex justify-between items-center">
            <h2 className="text-3xl font-bold">👤 프로필</h2>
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
          {/* Message */}
          {message && (
            <div
              className={`p-4 rounded-lg ${
                message.type === 'success'
                  ? 'bg-green-100 text-green-800 border border-green-300'
                  : 'bg-red-100 text-red-800 border border-red-300'
              }`}
            >
              {message.text}
            </div>
          )}

          {/* Avatar Selection */}
          <div>
            <h3 className="text-xl font-bold text-gray-800 mb-4">아바타 선택</h3>
            <div className="flex gap-4 flex-wrap">
              {AVATARS.map((avatar, index) => (
                <button
                  key={index}
                  onClick={() => handleAvatarChange(index)}
                  className={`text-6xl p-4 rounded-lg transition ${
                    profile.avatarIndex === index
                      ? 'bg-purple-100 scale-110'
                      : 'bg-gray-100 hover:bg-gray-200'
                  }`}
                >
                  {avatar}
                </button>
              ))}
            </div>
          </div>

          {/* Nickname */}
          <div className="bg-gray-50 p-6 rounded-lg">
            <h3 className="text-xl font-bold text-gray-800 mb-4">닉네임</h3>
            {editingNickname ? (
              <div className="flex gap-2">
                <input
                  type="text"
                  value={newNickname}
                  onChange={(e) => setNewNickname(e.target.value.slice(0, 20))}
                  maxLength={20}
                  className="flex-1 px-4 py-2 border border-gray-300 rounded-lg focus:outline-none focus:border-purple-500"
                  autoFocus
                />
                <Button
                  variant="primary"
                  onClick={handleNicknameChange}
                >
                  저장
                </Button>
                <Button
                  variant="secondary"
                  onClick={() => {
                    setEditingNickname(false);
                    setNewNickname(profile.nickname);
                  }}
                >
                  취소
                </Button>
              </div>
            ) : (
              <div className="flex justify-between items-center">
                <p className="text-2xl font-bold text-purple-600">{profile.nickname}</p>
                <Button
                  variant="secondary"
                  onClick={() => setEditingNickname(true)}
                >
                  변경
                </Button>
              </div>
            )}
          </div>

          {/* Profile Stats */}
          <div className="grid grid-cols-2 gap-4">
            <div className="bg-gradient-to-br from-blue-50 to-blue-100 p-4 rounded-lg">
              <p className="text-sm text-gray-600 mb-1">총 게임 수</p>
              <p className="text-3xl font-bold text-blue-600">
                {Math.floor(Math.max(0, (profile.experience || 0) / 10))}
              </p>
            </div>
            <div className="bg-gradient-to-br from-purple-50 to-purple-100 p-4 rounded-lg">
              <p className="text-sm text-gray-600 mb-1">레벨</p>
              <p className="text-3xl font-bold text-purple-600">{profile.level}</p>
            </div>
            <div className="bg-gradient-to-br from-yellow-50 to-yellow-100 p-4 rounded-lg col-span-2">
              <p className="text-sm text-gray-600 mb-1">경험치</p>
              <p className="text-2xl font-bold text-yellow-600">{profile.experience} / {profile.level * 1000}</p>
              <div className="w-full h-2 bg-gray-300 rounded-full overflow-hidden mt-2">
                <div
                  className="h-full bg-yellow-500"
                  style={{ width: `${((profile.experience % 1000) / 1000) * 100}%` }}
                />
              </div>
            </div>
          </div>

          {/* Data Management */}
          <div className="bg-gray-50 p-6 rounded-lg">
            <h3 className="text-xl font-bold text-gray-800 mb-4">데이터 관리</h3>
            <div className="space-y-3">
              <Button
                variant="primary"
                onClick={handleExportData}
                className="w-full"
              >
                📥 데이터 백업 (내보내기)
              </Button>
              <Button
                variant="secondary"
                onClick={handleImportData}
                className="w-full"
              >
                📤 데이터 복원 (가져오기)
              </Button>
              <Button
                variant="secondary"
                onClick={handleClearData}
                className="w-full bg-red-500 hover:bg-red-600"
              >
                🗑️ 모든 데이터 삭제
              </Button>
            </div>
          </div>

          {/* Account Info */}
          <div className="text-center text-sm text-gray-500 space-y-1">
            <p>가입일: {new Date(profile.createdAt).toLocaleDateString('ko-KR')}</p>
            <p>최종 수정: {new Date(profile.updatedAt).toLocaleDateString('ko-KR')}</p>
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

export default ProfileScreen;
