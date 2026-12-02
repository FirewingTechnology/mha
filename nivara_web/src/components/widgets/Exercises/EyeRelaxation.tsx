"use client";

import { useState, useEffect } from "react";
import { motion } from "framer-motion";
import { Eye, EyeOff } from "lucide-react";

export function EyeRelaxation() {
  const [isActive, setIsActive] = useState(false);
  const [timeLeft, setTimeLeft] = useState(20); // 20 seconds
  const [isResting, setIsResting] = useState(false);

  useEffect(() => {
    let interval: NodeJS.Timeout;
    if (isActive && timeLeft > 0) {
      interval = setInterval(() => setTimeLeft(prev => prev - 1), 1000);
    } else if (isActive && timeLeft === 0) {
      // eslint-disable-next-line react-hooks/set-state-in-effect
      setIsActive(false);
      // eslint-disable-next-line react-hooks/set-state-in-effect
      setIsResting(true);
    }
    return () => clearInterval(interval);
  }, [isActive, timeLeft]);

  const startExercise = () => {
    setIsActive(true);
    setIsResting(false);
    setTimeLeft(20);
  };

  return (
    <div className="glass-panel p-8 rounded-3xl h-[400px] flex flex-col items-center justify-center text-center relative overflow-hidden">
      <div className="absolute top-0 right-0 p-6">
        <Eye className="w-6 h-6 text-brand-info opacity-20" />
      </div>

      <h3 className="text-2xl font-bold mb-4">20-20-20 Rule</h3>
      
      {!isActive && !isResting ? (
        <>
          <p className="text-muted-foreground mb-8 max-w-[250px]">
            Every 20 minutes, look at something 20 feet away for 20 seconds to prevent digital eye strain.
          </p>
          <button 
            suppressHydrationWarning
            onClick={startExercise}
            className="px-8 py-3 rounded-full bg-brand-info text-white font-medium hover:bg-brand-info/90 transition-all shadow-lg shadow-brand-info/20"
          >
            Start 20s Rest
          </button>
        </>
      ) : isActive ? (
        <>
          <motion.div 
            animate={{ scale: [1, 1.1, 1] }} 
            transition={{ repeat: Infinity, duration: 2 }}
            className="w-32 h-32 rounded-full border-4 border-brand-info flex items-center justify-center mb-6 shadow-[0_0_30px_rgba(59,130,246,0.2)]"
          >
            <span className="text-4xl font-bold text-brand-info tabular-nums">{timeLeft}</span>
          </motion.div>
          <p className="text-lg font-medium">Look away from your screen...</p>
        </>
      ) : (
        <>
          <div className="w-24 h-24 rounded-full bg-brand-info/20 flex items-center justify-center mb-6">
            <EyeOff className="w-10 h-10 text-brand-info" />
          </div>
          <p className="text-lg font-medium mb-6">Great job resting your eyes!</p>
          <button 
            suppressHydrationWarning
            onClick={() => setIsResting(false)}
            className="px-6 py-2 rounded-full border border-border hover:bg-muted transition-colors"
          >
            Done
          </button>
        </>
      )}
    </div>
  );
}
