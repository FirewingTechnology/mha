"use client";

import { useState, useEffect } from "react";
import { motion } from "framer-motion";
import { Calendar } from "lucide-react";

export function MoodCalendar() {
  const [hoveredDay, setHoveredDay] = useState<number | null>(null);
  
  const [days, setDays] = useState<{day: number, mood: number}[]>([]);

  useEffect(() => {
    setDays(Array.from({ length: 30 }).map((_, i) => {
      // 0 = bad, 1 = neutral, 2 = good
      const mood = Math.random() > 0.7 ? 0 : Math.random() > 0.5 ? 1 : 2;
      return { day: i + 1, mood };
    }));
  }, []);

  const getMoodColor = (mood: number) => {
    if (mood === 0) return "bg-brand-warning/40";
    if (mood === 1) return "bg-brand-info/40";
    return "bg-brand-success/60";
  };

  return (
    <div className="glass-panel p-6 rounded-3xl h-[400px] flex flex-col relative overflow-hidden">
      <div className="flex items-center justify-between mb-6">
        <div className="flex items-center gap-2">
          <Calendar className="w-5 h-5 text-foreground" />
          <h3 className="font-bold">Mood Journal</h3>
        </div>
        <span className="text-xs font-medium px-2 py-1 bg-muted rounded-md">Last 30 Days</span>
      </div>

      <div className="grid grid-cols-7 gap-2 flex-1 content-start">
        {["M","T","W","T","F","S","S"].map((d, i) => (
          <div key={i} className="text-center text-xs font-medium text-muted-foreground mb-2">{d}</div>
        ))}
        
        {days.map((d, i) => (
          <motion.div
            key={i}
            onHoverStart={() => setHoveredDay(d.day)}
            onHoverEnd={() => setHoveredDay(null)}
            className={`aspect-square rounded-md ${getMoodColor(d.mood)} border border-white/5 cursor-pointer flex items-center justify-center relative group`}
            whileHover={{ scale: 1.1, zIndex: 10 }}
          >
            {hoveredDay === d.day && (
              <motion.div 
                initial={{ opacity: 0, y: 5 }} 
                animate={{ opacity: 1, y: 0 }}
                className="absolute -top-8 left-1/2 -translate-x-1/2 bg-foreground text-background text-xs py-1 px-2 rounded-md whitespace-nowrap z-20 pointer-events-none"
              >
                Day {d.day}: {d.mood === 0 ? 'Rough' : d.mood === 1 ? 'Okay' : 'Great'}
              </motion.div>
            )}
          </motion.div>
        ))}
      </div>
    </div>
  );
}
