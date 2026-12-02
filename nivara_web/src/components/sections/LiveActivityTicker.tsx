'use client';

import React, { useState, useEffect } from 'react';
import { motion, AnimatePresence } from 'framer-motion';
import { Activity, MessageSquare, PhoneCall, Video, UserPlus, Wallet } from 'lucide-react';

const ACTIVITIES = [
  { icon: MessageSquare, text: "Someone started a chat consultation", color: "text-blue-400" },
  { icon: UserPlus, text: "A new Expert joined NIVARA", color: "text-emerald-400" },
  { icon: PhoneCall, text: "Audio session completed successfully", color: "text-purple-400" },
  { icon: Video, text: "Enterprise video conference started", color: "text-orange-400" },
  { icon: Wallet, text: "Wallet recharge of ₹5,000 processed", color: "text-teal-400" },
  { icon: Activity, text: "Community crossed 10,000 active members", color: "text-pink-400" },
];

export function LiveActivityTicker() {
  const [currentIndex, setCurrentIndex] = useState(0);

  useEffect(() => {
    const timer = setInterval(() => {
      setCurrentIndex((prev) => (prev + 1) % ACTIVITIES.length);
    }, 4000); // Change activity every 4 seconds
    return () => clearInterval(timer);
  }, []);

  return (
    <div className="w-full bg-brand-primary/50 border-y border-foreground/5 py-3 overflow-hidden flex items-center justify-center backdrop-blur-md">
      <div className="flex items-center gap-4 px-6">
        <div className="flex items-center gap-2">
          <span className="relative flex h-3 w-3">
            <span className="animate-ping absolute inline-flex h-full w-full rounded-full bg-emerald-400 opacity-75"></span>
            <span className="relative inline-flex rounded-full h-3 w-3 bg-emerald-500"></span>
          </span>
          <span className="text-xs font-semibold uppercase tracking-wider text-emerald-400">Live Activity</span>
        </div>
        
        <div className="h-6 w-px bg-foreground/10" />

        <div className="relative h-6 flex items-center min-w-[300px]">
          <AnimatePresence mode="wait">
            <motion.div
              key={currentIndex}
              initial={{ y: 20, opacity: 0 }}
              animate={{ y: 0, opacity: 1 }}
              exit={{ y: -20, opacity: 0 }}
              transition={{ duration: 0.4, ease: "easeInOut" }}
              className="absolute inset-0 flex items-center gap-2"
            >
              {React.createElement(ACTIVITIES[currentIndex].icon, { className: `w-4 h-4 ${ACTIVITIES[currentIndex].color}` })}
              <span className="text-sm text-secondary-foreground">{ACTIVITIES[currentIndex].text}</span>
            </motion.div>
          </AnimatePresence>
        </div>
      </div>
    </div>
  );
}
