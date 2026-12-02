"use client";

import { useState } from "react";
import { motion } from "framer-motion";
import { Smile, Frown, CloudRain, Heart, HelpCircle, Flame, LucideIcon } from "lucide-react";

type Mood = {
  id: string;
  label: string;
  icon: LucideIcon;
  color: string;
};

const moods: Mood[] = [
  { id: "happy", label: "Happy", icon: Smile, color: "text-emerald-500" },
  { id: "stressed", label: "Stressed", icon: CloudRain, color: "text-teal-500" },
  { id: "anxious", label: "Anxious", icon: Frown, color: "text-amber-500" },
  { id: "lonely", label: "Lonely", icon: Heart, color: "text-rose-400" },
  { id: "confused", label: "Confused", icon: HelpCircle, color: "text-sky-500" },
  { id: "burned-out", label: "Burned Out", icon: Flame, color: "text-orange-400" },
];

export function MoodSelector({ onSelect }: { onSelect?: (mood: string) => void }) {
  const [selected, setSelected] = useState<string | null>(null);

  const handleSelect = (id: string) => {
    setSelected(id);
    if (onSelect) onSelect(id);
  };

  return (
    <div className="flex flex-col items-center justify-center py-12 px-4 w-full">
      <motion.div 
        initial={{ opacity: 0, y: 20 }}
        whileInView={{ opacity: 1, y: 0 }}
        viewport={{ once: true }}
        className="glass-panel p-8 max-w-4xl w-full text-center"
      >
        <h3 className="text-2xl md:text-3xl font-heading mb-8 text-foreground font-medium">
          How are you feeling today?
        </h3>
        
        <div className="flex flex-wrap justify-center gap-4">
          {moods.map((mood) => {
            const isSelected = selected === mood.id;
            const Icon = mood.icon;
            return (
              <motion.button
                key={mood.id}
                onClick={() => handleSelect(mood.id)}
                whileHover={{ scale: 1.05 }}
                whileTap={{ scale: 0.95 }}
                suppressHydrationWarning
                className={`
                  relative px-6 py-3.5 rounded-full flex items-center gap-3 transition-all duration-300
                  ${isSelected 
                    ? 'bg-emerald-600 text-white shadow-lg shadow-emerald-700/25' 
                    : 'bg-white/80 dark:bg-card/80 hover:bg-white dark:hover:bg-card border border-emerald-900/10 dark:border-white/10 text-foreground/80 hover:text-foreground shadow-sm'
                  }
                `}
              >
                <Icon className={`w-5 h-5 ${isSelected ? 'text-white' : mood.color}`} />
                <span className="font-medium">{mood.label}</span>
                {isSelected && (
                  <motion.div
                    layoutId="mood-selector"
                    className="absolute inset-0 rounded-full border-2 border-emerald-500/40 pointer-events-none"
                    initial={false}
                    transition={{ type: "spring", bounce: 0.2, duration: 0.6 }}
                  />
                )}
              </motion.button>
            );
          })}
        </div>
      </motion.div>
    </div>
  );
}
