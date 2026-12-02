"use client";

import { useState, useEffect } from "react";
import { motion } from "framer-motion";
import { Crosshair } from "lucide-react";

export function FocusGame() {
  const [position, setPosition] = useState({ x: 50, y: 50 });
  const [score, setScore] = useState(0);

  // Move the dot randomly every 2 seconds
  useEffect(() => {
    const interval = setInterval(() => {
      setPosition({
        x: 10 + Math.random() * 80, // Keep within 10-90% bounds
        y: 10 + Math.random() * 80
      });
    }, 2000);
    return () => clearInterval(interval);
  }, []);

  const handleCatch = () => {
    setScore(s => s + 1);
    // Immediately move it
    setPosition({
      x: 10 + Math.random() * 80,
      y: 10 + Math.random() * 80
    });
  };

  return (
    <div className="glass-panel p-6 rounded-3xl h-[400px] flex flex-col relative overflow-hidden">
      <div className="flex items-center justify-between mb-4 z-10 pointer-events-none">
        <div className="flex items-center gap-2">
          <Crosshair className="w-5 h-5 text-brand-accent" />
          <h3 className="font-bold">Focus Exercise</h3>
        </div>
        <div className="px-3 py-1 bg-brand-accent/20 text-brand-accent rounded-full font-bold text-sm">
          Score: {score}
        </div>
      </div>
      <p className="text-sm text-muted-foreground mb-4 z-10 pointer-events-none">
        Improve concentration by tapping the moving dot.
      </p>

      {/* Game Area */}
      <div className="flex-1 relative bg-background/30 rounded-2xl border border-border/50 overflow-hidden cursor-crosshair">
        <motion.button
          onClick={handleCatch}
          animate={{
            left: `${position.x}%`,
            top: `${position.y}%`
          }}
          transition={{ type: "spring", stiffness: 100, damping: 20 }}
          className="absolute w-12 h-12 -ml-6 -mt-6 rounded-full bg-brand-accent/20 flex items-center justify-center border-2 border-brand-accent shadow-[0_0_15px_rgba(157,78,221,0.5)]"
        >
          <div className="w-3 h-3 bg-brand-accent rounded-full" />
        </motion.button>
      </div>
    </div>
  );
}
