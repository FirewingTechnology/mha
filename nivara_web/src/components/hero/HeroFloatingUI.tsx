"use client";

import React from 'react';
import { motion } from 'framer-motion';
import { Feather, Heart, Sparkles, Wind, Moon, Shield } from 'lucide-react';

interface FloatingQuoteProps {
  badge: string;
  quote: string;
  author: string;
  accent: 'teal' | 'emerald' | 'sky' | 'rose' | 'amber';
  yOffset?: number;
  duration?: number;
  delay?: number;
  className?: string;
}

const accentStyles = {
  teal: {
    badge: 'border-teal-500/25 bg-teal-500/10 text-teal-800 dark:text-teal-300',
    dot: 'bg-teal-500 shadow-teal-500/50',
    icon: <Moon className="w-3.5 h-3.5 text-teal-600 dark:text-teal-400" />
  },
  emerald: {
    badge: 'border-emerald-500/25 bg-emerald-500/10 text-emerald-800 dark:text-emerald-300',
    dot: 'bg-emerald-500 shadow-emerald-500/50',
    icon: <Heart className="w-3.5 h-3.5 text-emerald-600 dark:text-emerald-400" />
  },
  sky: {
    badge: 'border-sky-500/25 bg-sky-500/10 text-sky-800 dark:text-sky-300',
    dot: 'bg-sky-500 shadow-sky-500/50',
    icon: <Wind className="w-3.5 h-3.5 text-sky-600 dark:text-sky-400" />
  },
  rose: {
    badge: 'border-rose-500/25 bg-rose-500/10 text-rose-800 dark:text-rose-300',
    dot: 'bg-rose-500 shadow-rose-500/50',
    icon: <Sparkles className="w-3.5 h-3.5 text-rose-600 dark:text-rose-400" />
  },
  amber: {
    badge: 'border-amber-500/25 bg-amber-500/10 text-amber-800 dark:text-amber-300',
    dot: 'bg-amber-500 shadow-amber-500/50',
    icon: <Shield className="w-3.5 h-3.5 text-amber-600 dark:text-amber-400" />
  }
};

export function FloatingQuoteCard({
  badge,
  quote,
  author,
  accent,
  yOffset = 6,
  duration = 5,
  delay = 0,
  className = "",
}: FloatingQuoteProps) {
  const style = accentStyles[accent];

  return (
    <motion.div
      initial={{ opacity: 0, y: 15 }}
      whileInView={{ opacity: 1, y: 0 }}
      viewport={{ once: true }}
      animate={{ 
        y: [0, -yOffset, 0],
      }}
      transition={{ 
        opacity: { duration: 0.7, delay },
        y: { duration, repeat: Infinity, ease: "easeInOut", delay }
      }}
      whileHover={{ scale: 1.02, y: -yOffset - 2 }}
      className={`rounded-2xl p-5 border shadow-sm hover:shadow-md backdrop-blur-xl transition-all duration-300 select-none bg-white/85 dark:bg-[#112019]/85 border-emerald-900/10 dark:border-white/10 ${className}`}
    >
      {/* Badge Header */}
      <div className="flex items-center justify-between gap-2 mb-3">
        <span className={`inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full text-[11px] font-semibold tracking-wide border ${style.badge}`}>
          <span className={`w-1.5 h-1.5 rounded-full shadow-sm animate-pulse ${style.dot}`} />
          {badge}
        </span>
        <Feather className="w-3.5 h-3.5 text-muted-foreground/40" />
      </div>

      {/* Quote Body */}
      <p className="text-xs sm:text-sm font-medium text-foreground/90 leading-relaxed italic mb-4">
        &ldquo;{quote}&rdquo;
      </p>

      {/* Footer */}
      <div className="flex items-center gap-2 pt-2.5 border-t border-emerald-900/5 dark:border-white/5 text-[11px] font-medium text-muted-foreground mt-auto">
        <div className="w-4 h-4 rounded-full bg-emerald-500/10 flex items-center justify-center">
          {style.icon}
        </div>
        <span>{author}</span>
      </div>
    </motion.div>
  );
}

const quotesData = [
  {
    id: 1,
    badge: "🌙 For Difficult Nights",
    quote: "Even the heaviest storm eventually runs out of rain. Please hold on — you are still becoming.",
    author: "Gentle Whisper of Hope",
    accent: "teal" as const,
  },
  {
    id: 2,
    badge: "🕊️ Somatic Grounding",
    quote: "Inhale calm for 4 seconds... exhale fear. You are completely safe in this exact moment.",
    author: "Mindful Breath Anchor",
    accent: "sky" as const,
  },
  {
    id: 3,
    badge: "🌿 Self-Compassion",
    quote: "You don't have to carry everything all at once. Just getting through today is enough.",
    author: "Daily Grace Reminder",
    accent: "emerald" as const,
  },
  {
    id: 4,
    badge: "✨ Safe Space",
    quote: "There is absolutely nothing wrong with you for feeling overwhelmed. Take all the time you need.",
    author: "Safe Space Affirmation",
    accent: "amber" as const,
  },
];

export function HeroFloatingUI() {
  return (
    <div className="w-full max-w-6xl mx-auto px-4 mt-10">
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4 sm:gap-5">
        {quotesData.map((item, idx) => (
          <FloatingQuoteCard
            key={item.id}
            badge={item.badge}
            quote={item.quote}
            author={item.author}
            accent={item.accent}
            yOffset={6}
            duration={5 + idx * 0.4}
            delay={idx * 0.1}
            className="h-full flex flex-col justify-between"
          />
        ))}
      </div>
    </div>
  );
}
