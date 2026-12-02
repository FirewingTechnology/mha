"use client";

import { useState } from "react";
import { motion, AnimatePresence } from "framer-motion";
import { Quote } from "lucide-react";

const affirmations = [
  "I am worthy of peace and happiness.",
  "I choose to let go of what I cannot control.",
  "My feelings are valid and important.",
  "I am growing stronger every single day.",
  "I deserve to take up space and be heard."
];

export function AffirmationCards() {
  const [index, setIndex] = useState(0);
  const [direction, setDirection] = useState(1);

  const nextCard = () => {
    setDirection(1);
    setIndex((prev) => (prev + 1) % affirmations.length);
  };

  const variants = {
    enter: (direction: number) => ({
      x: direction > 0 ? 100 : -100,
      opacity: 0,
      scale: 0.8,
      rotate: direction > 0 ? 10 : -10
    }),
    center: {
      zIndex: 1,
      x: 0,
      opacity: 1,
      scale: 1,
      rotate: 0
    },
    exit: (direction: number) => ({
      zIndex: 0,
      x: direction < 0 ? 100 : -100,
      opacity: 0,
      scale: 0.8,
      rotate: direction < 0 ? 10 : -10
    })
  };

  return (
    <div className="glass-panel p-8 rounded-3xl h-[400px] flex flex-col relative overflow-hidden group cursor-pointer" onClick={nextCard}>
      <div className="flex items-center gap-2 mb-8 z-10 text-brand-secondary">
        <Quote className="w-6 h-6" />
        <span className="font-semibold text-sm uppercase tracking-wider">Affirmations</span>
      </div>

      <div className="flex-1 relative flex items-center justify-center">
        <AnimatePresence custom={direction} mode="wait">
          <motion.div
            key={index}
            custom={direction}
            variants={variants}
            initial="enter"
            animate="center"
            exit="exit"
            transition={{ type: "spring", stiffness: 300, damping: 30 }}
            className="absolute inset-0 flex items-center justify-center text-center p-6 bg-gradient-to-br from-brand-secondary/10 to-brand-info/10 rounded-2xl border border-white/20 shadow-xl"
          >
            <p className="text-2xl font-heading font-medium leading-relaxed">
              &quot;{affirmations[index]}&quot;
            </p>
          </motion.div>
        </AnimatePresence>
      </div>

      <div className="text-center mt-6 z-10 text-xs text-muted-foreground opacity-50 group-hover:opacity-100 transition-opacity">
        Tap to pull the next card
      </div>
    </div>
  );
}
