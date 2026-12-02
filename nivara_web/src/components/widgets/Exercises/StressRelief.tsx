"use client";

import { useState } from "react";
import { motion, useAnimation } from "framer-motion";
import { Activity } from "lucide-react";

export function StressRelief() {
  const [level, setLevel] = useState(100);
  const controls = useAnimation();

  const handleRelieve = () => {
    if (level > 0) {
      setLevel((prev) => Math.max(0, prev - 20));
      controls.start({
        scale: [1, 0.9, 1],
        filter: ["hue-rotate(0deg)", "hue-rotate(90deg)", "hue-rotate(0deg)"]
      });
    }
  };

  const getGradient = () => {
    if (level > 70) return "from-brand-danger to-brand-warning";
    if (level > 30) return "from-brand-warning to-brand-info";
    return "from-brand-info to-brand-success";
  };

  return (
    <div className="glass-panel p-8 rounded-3xl h-[400px] flex flex-col items-center justify-center relative overflow-hidden">
      
      {/* Background Liquid fill based on level */}
      <motion.div 
        className={`absolute bottom-0 left-0 right-0 bg-gradient-to-t ${getGradient()} opacity-20`}
        animate={{ height: `${level}%` }}
        transition={{ type: "spring", bounce: 0.4 }}
      />
      
      <div className="z-10 flex flex-col items-center w-full">
        <Activity className={`w-8 h-8 mb-4 ${level > 70 ? 'text-brand-danger animate-pulse' : 'text-brand-success'}`} />
        <h3 className="text-xl font-bold mb-2">Stress Reliever</h3>
        <p className="text-sm text-muted-foreground text-center mb-8">
          {level === 0 ? "You are fully relaxed." : "Tap the sphere to release tension."}
        </p>

        <motion.button
          suppressHydrationWarning
          onClick={handleRelieve}
          animate={controls}
          whileHover={{ scale: 1.05 }}
          whileTap={{ scale: 0.95 }}
          className={`w-40 h-40 rounded-full flex items-center justify-center shadow-2xl backdrop-blur-md border border-white/20 bg-gradient-to-br ${getGradient()}`}
        >
          <span className="text-3xl font-bold text-white drop-shadow-md">
            {level}%
          </span>
        </motion.button>
        
        {level === 0 && (
          <button 
            suppressHydrationWarning
            onClick={() => setLevel(100)}
            className="mt-6 text-sm underline text-muted-foreground"
          >
            Reset
          </button>
        )}
      </div>
    </div>
  );
}
