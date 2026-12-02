"use client";

import { useState, useEffect } from "react";
import { motion } from "framer-motion";
import { Play, Square, Timer } from "lucide-react";

export function MeditationTimer() {
  const [isActive, setIsActive] = useState(false);
  const [timeLeft, setTimeLeft] = useState(300); // 5 mins
  
  useEffect(() => {
    let interval: NodeJS.Timeout;
    if (isActive && timeLeft > 0) {
      interval = setInterval(() => setTimeLeft((prev) => prev - 1), 1000);
    } else if (timeLeft === 0) {
      // eslint-disable-next-line react-hooks/set-state-in-effect
      setIsActive(false);
    }
    return () => clearInterval(interval);
  }, [isActive, timeLeft]);

  const toggleTimer = () => setIsActive(!isActive);
  const resetTimer = () => { setIsActive(false); setTimeLeft(300); };

  const formatTime = (seconds: number) => {
    const m = Math.floor(seconds / 60);
    const s = seconds % 60;
    return `${m}:${s.toString().padStart(2, '0')}`;
  };

  return (
    <div className="glass-panel p-8 rounded-3xl h-[400px] flex flex-col items-center justify-center relative overflow-hidden group">
      {/* Animated Lotus Graphic */}
      <div className="absolute inset-0 flex items-center justify-center opacity-10 pointer-events-none">
        <motion.div
          animate={{ rotate: isActive ? 360 : 0, scale: isActive ? [1, 1.1, 1] : 1 }}
          transition={{ duration: 20, repeat: Infinity, ease: "linear" }}
          className="w-64 h-64 border-[1px] border-foreground rounded-full"
        />
        <motion.div
          animate={{ rotate: isActive ? -360 : 0 }}
          transition={{ duration: 25, repeat: Infinity, ease: "linear" }}
          className="w-48 h-48 border-[1px] border-brand-secondary absolute rounded-full"
        />
      </div>

      <Timer className="w-8 h-8 text-brand-secondary mb-6" />
      <h3 className="text-xl font-bold mb-2">5-Minute Meditation</h3>
      <p className="text-sm text-muted-foreground mb-8 text-center">Clear your mind. Follow the gentle rotation.</p>
      
      <div className="text-6xl font-heading font-light tracking-widest mb-10 z-10 tabular-nums">
        {formatTime(timeLeft)}
      </div>
      
      <div className="flex gap-4 z-10">
        <button 
          suppressHydrationWarning
          onClick={toggleTimer}
          className="w-14 h-14 rounded-full bg-foreground text-background flex items-center justify-center hover:scale-105 transition-transform"
        >
          {isActive ? <Square className="w-5 h-5 fill-current" /> : <Play className="w-5 h-5 ml-1 fill-current" />}
        </button>
        <button 
          suppressHydrationWarning
          onClick={resetTimer}
          className="w-14 h-14 rounded-full glass-panel border border-border flex items-center justify-center hover:bg-muted transition-colors text-sm font-medium"
        >
          Reset
        </button>
      </div>
    </div>
  );
}
