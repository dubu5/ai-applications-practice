import { useEffect, useState, useRef } from 'react';

interface TimerProps {
  initialMs: number;
  onTimeUp: () => void;
  onTick?: (remainingMs: number) => void;
}

const Timer = ({ initialMs, onTimeUp, onTick }: TimerProps) => {
  const [timeRemainingMs, setTimeRemainingMs] = useState(initialMs);
  const onTimeUpRef = useRef(onTimeUp);
  const onTickRef = useRef(onTick);

  useEffect(() => {
    onTimeUpRef.current = onTimeUp;
  }, [onTimeUp]);

  useEffect(() => {
    onTickRef.current = onTick;
  }, [onTick]);

  useEffect(() => {
    if (timeRemainingMs <= 0) {
      onTimeUpRef.current();
      return;
    }

    const interval = setInterval(() => {
      setTimeRemainingMs(prev => {
        const newTime = prev - 100;
        if (newTime <= 0) {
          onTimeUpRef.current();
          return 0;
        }
        onTickRef.current?.(newTime);
        return newTime;
      });
    }, 100);

    return () => clearInterval(interval);
  }, []);

  const seconds = Math.ceil(timeRemainingMs / 1000);
  const displaySeconds = Math.max(0, seconds);
  const isLow = timeRemainingMs < 5000;

  return (
    <div
      className={`flex items-center justify-center w-16 h-16 rounded-full text-2xl font-bold transition-colors ${
        isLow ? 'bg-red-100 text-red-600' : 'bg-blue-100 text-blue-600'
      }`}
      aria-label={`남은 시간: ${displaySeconds}초`}
    >
      {displaySeconds}
    </div>
  );
};

export default Timer;
