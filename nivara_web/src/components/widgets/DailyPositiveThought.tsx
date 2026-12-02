"use client";

import { useState, useEffect } from "react";
import { motion, AnimatePresence } from "framer-motion";
import { Sparkles } from "lucide-react";

const thoughts = [
  "You don't have to face everything alone.",
  "Every small step is progress.",
  "Your mental health is a priority, not a luxury.",
  "Healing is not linear, and that's okay.",
  "Take a deep breath. You're doing the best you can.",
  "It's okay to rest when you need it."
];

export function DailyPositiveThought() {
  const [thoughtIndex, setThoughtIndex] = useState(0);

  // Rotate thought daily (mocking it with an interval for the demo)
  useEffect(() => {
    const interval = setInterval(() => {
      setThoughtIndex((prev) => (prev + 1) % thoughts.length);
    }, 10000); // changes every 10 seconds for demo purposes
    return () => clearInterval(interval);
  }, []);

  return (
    <div className="w-full max-w-2xl mx-auto py-8 px-4">
      <motion.div 
        className="glass-panel p-6 md:p-8 relative overflow-hidden group"
        whileHover={{ scale: 1.02 }}
        transition={{ type: "spring", stiffness: 300, damping: 20 }}
      >
        <div className="absolute top-0 right-0 p-6 opacity-10 group-hover:opacity-20 transition-opacity">
          <Sparkles className="w-16 h-16 text-brand-secondary animate-pulse-slow" />
        </div>
        
        <div className="flex flex-col items-center text-center space-y-4">
          <span className="text-xs font-semibold tracking-wider uppercase text-brand-secondary">
            Daily Reflection
          </span>
          
          <div className="h-24 md:h-16 flex items-center justify-center">
            <AnimatePresence mode="wait">
              <motion.p
                key={thoughtIndex}
                initial={{ opacity: 0, y: 10, filter: "blur(4px)" }}
                animate={{ opacity: 1, y: 0, filter: "blur(0px)" }}
                exit={{ opacity: 0, y: -10, filter: "blur(4px)" }}
                transition={{ duration: 0.8 }}
                className="text-xl md:text-2xl font-heading text-foreground/90 font-medium italic"
              >
                &quot;{thoughts[thoughtIndex]}&quot;
              </motion.p>
            </AnimatePresence>
          </div>
        </div>
      </motion.div>
    </div>
  );
}
