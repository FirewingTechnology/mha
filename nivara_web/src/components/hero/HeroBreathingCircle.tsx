"use client";

import React, { useState, useEffect } from 'react';
import { motion, AnimatePresence } from 'framer-motion';
import { Wind, X, Sparkles, CheckCircle2 } from 'lucide-react';

export function HeroBreathingCircle({ onClose }: { onClose: () => void }) {
  const [phase, setPhase] = useState<'inhale' | 'hold' | 'exhale' | 'rest'>('inhale');
  const [countdown, setCountdown] = useState(4);
  const [cyclesCompleted, setCyclesCompleted] = useState(0);

  useEffect(() => {
    const timer = setInterval(() => {
      setCountdown((prev) => {
        if (prev > 1) return prev - 1;

        // Advance phase
        setPhase((currentPhase) => {
          if (currentPhase === 'inhale') return 'hold';
          if (currentPhase === 'hold') return 'exhale';
          if (currentPhase === 'exhale') return 'rest';
          setCyclesCompleted((c) => c + 1);
          return 'inhale';
        });

        return 4;
      });
    }, 1000);

    return () => clearInterval(timer);
  }, []);

  const phaseDetails = {
    inhale: {
      label: "Breathe In Slowly",
      sub: "Draw in clean, peaceful air",
      scale: 1.45,
      color: "from-emerald-500/25 to-teal-400/20 border-emerald-400/40",
      text: "text-emerald-700 dark:text-emerald-300"
    },
    hold: {
      label: "Gently Hold",
      sub: "Feel the calm stillness within",
      scale: 1.45,
      color: "from-teal-500/30 to-sky-400/25 border-teal-400/50",
      text: "text-teal-700 dark:text-teal-300"
    },
    exhale: {
      label: "Release & Let Go",
      sub: "Let all tension leave your shoulders",
      scale: 0.9,
      color: "from-sky-500/20 to-emerald-400/15 border-sky-400/40",
      text: "text-sky-700 dark:text-sky-300"
    },
    rest: {
      label: "Rest in Peace",
      sub: "You are completely safe right now",
      scale: 0.9,
      color: "from-emerald-400/15 to-teal-500/15 border-emerald-300/30",
      text: "text-emerald-800 dark:text-emerald-400"
    }
  };

  const current = phaseDetails[phase];

  return (
    <motion.div
      initial={{ opacity: 0, scale: 0.95 }}
      animate={{ opacity: 1, scale: 1 }}
      exit={{ opacity: 0, scale: 0.95 }}
      transition={{ duration: 0.4 }}
      className="relative w-full max-w-lg mx-auto mt-6 p-6 sm:p-8 rounded-3xl bg-white/95 dark:bg-[#112019]/95 backdrop-blur-2xl border border-emerald-600/20 dark:border-white/15 shadow-2xl shadow-emerald-950/15 z-40 text-center"
    >
      {/* Close button */}
      <button
        onClick={onClose}
        className="absolute top-4 right-4 p-2 rounded-full hover:bg-emerald-500/10 text-muted-foreground hover:text-foreground transition-colors"
        title="Close Breather"
      >
        <X className="w-5 h-5" />
      </button>

      {/* Header Badge */}
      <div className="inline-flex items-center gap-2 px-3 py-1 rounded-full bg-emerald-500/10 text-emerald-700 dark:text-emerald-300 text-xs font-semibold mb-6">
        <Wind className="w-3.5 h-3.5 animate-pulse" />
        <span>4-4-4 Box Breathing Reset</span>
      </div>

      {/* Breathing Ring Visualization */}
      <div className="relative w-48 h-48 sm:w-56 sm:h-56 mx-auto flex items-center justify-center my-4">
        {/* Outer ambient glow */}
        <motion.div
          animate={{
            scale: current.scale * 1.15,
            opacity: phase === 'inhale' || phase === 'hold' ? 0.6 : 0.2
          }}
          transition={{ duration: 4, ease: "easeInOut" }}
          className="absolute inset-0 rounded-full bg-emerald-400/20 blur-xl pointer-events-none"
        />

        {/* Dynamic Breathing Circle */}
        <motion.div
          animate={{ scale: current.scale }}
          transition={{ duration: 4, ease: "easeInOut" }}
          className={`w-36 h-36 sm:w-44 sm:h-44 rounded-full bg-gradient-to-tr ${current.color} border-2 flex flex-col items-center justify-center shadow-inner`}
        >
          <span className="text-4xl sm:text-5xl font-mono font-bold text-foreground">
            {countdown}
          </span>
          <span className={`text-xs font-bold uppercase tracking-wider mt-1 ${current.text}`}>
            {phase}
          </span>
        </motion.div>
      </div>

      {/* Guidance Subtitle */}
      <h3 className={`text-xl font-heading font-bold mb-1 ${current.text}`}>
        {current.label}
      </h3>
      <p className="text-xs sm:text-sm text-muted-foreground max-w-xs mx-auto">
        {current.sub}
      </p>

      {/* Progress Footer */}
      <div className="mt-6 pt-4 border-t border-emerald-900/10 dark:border-white/5 flex items-center justify-between text-xs text-muted-foreground">
        <span className="flex items-center gap-1.5">
          <Sparkles className="w-3.5 h-3.5 text-emerald-500" />
          Cycles Completed: <strong className="text-foreground">{cyclesCompleted}</strong>
        </span>
        <button
          onClick={onClose}
          className="text-emerald-700 dark:text-emerald-400 font-semibold hover:underline"
        >
          I feel grounded now
        </button>
      </div>
    </motion.div>
  );
}

