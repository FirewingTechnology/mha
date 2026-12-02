"use client";

import { useState, useEffect } from "react";
import { motion, AnimatePresence } from "framer-motion";
import { Wind } from "lucide-react";

type Phase = "idle" | "inhale" | "hold" | "exhale";

export function InteractiveBreathingWidget() {
  const [phase, setPhase] = useState<Phase>("idle");
  const [timeLeft, setTimeLeft] = useState(60); // 60 seconds total

  useEffect(() => {
    let timer: NodeJS.Timeout;
    let cycleTimer: NodeJS.Timeout;

    if (phase !== "idle" && timeLeft > 0) {
      // Total session countdown
      timer = setInterval(() => {
        setTimeLeft((prev) => {
          if (prev <= 1) {
            setPhase("idle");
            return 60;
          }
          return prev - 1;
        });
      }, 1000);

      // Breathing cycle logic (4s Inhale, 4s Hold, 4s Exhale)
      const runCycle = () => {
        if (phase === "inhale") {
          cycleTimer = setTimeout(() => setPhase("hold"), 4000);
        } else if (phase === "hold") {
          cycleTimer = setTimeout(() => setPhase("exhale"), 4000);
        } else if (phase === "exhale") {
          cycleTimer = setTimeout(() => setPhase("inhale"), 4000);
        }
      };
      
      runCycle();
    }

    return () => {
      clearInterval(timer);
      clearTimeout(cycleTimer);
    };
  }, [phase, timeLeft]);

  const startExercise = () => {
    setPhase("inhale");
    setTimeLeft(60);
  };

  const getPhaseText = () => {
    switch (phase) {
      case "inhale": return "Breathe In...";
      case "hold": return "Hold...";
      case "exhale": return "Breathe Out...";
      default: return "Start 60s Exercise";
    }
  };

  return (
    <div className="w-full max-w-sm mx-auto py-12 px-4 flex flex-col items-center">
      <div className="relative w-64 h-64 flex items-center justify-center">
        {/* Outer glowing ring */}
        <motion.div
          animate={{
            scale: phase === "inhale" ? 1.5 : phase === "hold" ? 1.5 : phase === "exhale" ? 1 : 1,
            opacity: phase === "idle" ? 0.2 : 0.8,
            borderColor: phase === "idle" ? "rgba(139,92,246,0.2)" : "rgba(139,92,246,0.6)"
          }}
          transition={{ duration: 4, ease: "easeInOut" }}
          className="absolute inset-0 rounded-full border-4 shadow-[0_0_40px_rgba(139,92,246,0.3)]"
        />
        
        {/* Inner solid circle */}
        <motion.div
          animate={{
            scale: phase === "inhale" ? 1.3 : phase === "hold" ? 1.3 : phase === "exhale" ? 0.8 : 1,
            backgroundColor: phase === "idle" ? "hsl(var(--muted))" : "hsl(var(--brand-secondary))"
          }}
          transition={{ duration: 4, ease: "easeInOut" }}
          className="w-32 h-32 rounded-full flex flex-col items-center justify-center cursor-pointer z-10 text-white shadow-xl"
          onClick={phase === "idle" ? startExercise : () => setPhase("idle")}
        >
          {phase === "idle" ? (
            <Wind className="w-8 h-8 text-foreground/50 mb-2" />
          ) : (
            <span className="text-2xl font-bold font-heading">{Math.ceil(timeLeft)}</span>
          )}
        </motion.div>
      </div>

      <div className="mt-12 text-center h-8">
        <AnimatePresence mode="wait">
          <motion.p
            key={phase}
            initial={{ opacity: 0, y: 10 }}
            animate={{ opacity: 1, y: 0 }}
            exit={{ opacity: 0, y: -10 }}
            className={`text-xl font-medium ${phase === 'idle' ? 'text-muted-foreground' : 'text-brand-secondary'}`}
          >
            {getPhaseText()}
          </motion.p>
        </AnimatePresence>
      </div>
    </div>
  );
}
