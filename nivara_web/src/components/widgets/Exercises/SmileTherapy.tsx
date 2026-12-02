"use client";

import { useState } from "react";
import { motion, AnimatePresence } from "framer-motion";
import { Smile } from "lucide-react";

const quotes = [
  "You're doing great!",
  "A smile is a curve that sets everything straight.",
  "You are capable of amazing things.",
  "Breathe. Let go. Smile.",
  "Your potential is endless."
];

export function SmileTherapy() {
  const [index, setIndex] = useState(0);

  const nextSmile = () => {
    setIndex((prev) => (prev + 1) % quotes.length);
  };

  return (
    <div className="glass-panel p-8 rounded-3xl h-[400px] flex flex-col items-center justify-center text-center cursor-pointer group" onClick={nextSmile}>
      <motion.div 
        key={index}
        initial={{ scale: 0.5, rotate: -20, opacity: 0 }}
        animate={{ scale: 1, rotate: 0, opacity: 1 }}
        transition={{ type: "spring", bounce: 0.6 }}
        className="mb-8"
      >
        <div className="w-24 h-24 rounded-full bg-brand-warning/20 flex items-center justify-center">
          <Smile className="w-12 h-12 text-brand-warning" />
        </div>
      </motion.div>
      
      <div className="h-24">
        <AnimatePresence mode="wait">
          <motion.p
            key={index}
            initial={{ opacity: 0, y: 20 }}
            animate={{ opacity: 1, y: 0 }}
            exit={{ opacity: 0, y: -20 }}
            className="text-xl md:text-2xl font-medium font-heading italic text-foreground"
          >
            &quot;{quotes[index]}&quot;
          </motion.p>
        </AnimatePresence>
      </div>
      
      <p className="text-sm text-muted-foreground mt-4 opacity-50 group-hover:opacity-100 transition-opacity">
        Tap for another reason to smile
      </p>
    </div>
  );
}
