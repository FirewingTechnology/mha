"use client";

import React, { useState } from 'react';
import { motion, AnimatePresence } from 'framer-motion';
import { Button } from '../ui/Button';
import { ShieldCheck, ArrowRight, Wind, Heart, Sparkles, MessageCircle, Moon, Zap, UserCheck } from 'lucide-react';
import { useRouter } from 'next/navigation';
import { HeroBreathingCircle } from './HeroBreathingCircle';

const emotionalNeeds = [
  { id: 'anxiety', label: 'Panic & Racing Thoughts', icon: Wind, advice: 'Deep breaths. We have gentle somatic specialists and psychologists ready to guide you back to center.' },
  { id: 'vent', label: 'I Need to Vent Freely', icon: MessageCircle, advice: 'Zero judgment, 100% confidential. Talk openly about what is weighing on your chest.' },
  { id: 'lonely', label: 'Feeling Alone & Heavy', icon: Heart, advice: 'You are not invisible. Connect with an empathetic listener who truly hears and validates you.' },
  { id: 'burnout', label: 'Exhausted & Burnt Out', icon: Zap, advice: 'You have been carrying too much for too long. Let someone help you put the heavy load down.' },
  { id: 'insomnia', label: 'Can’t Sleep at 2:00 AM', icon: Moon, advice: 'Calm your nervous system with late-night active listeners available right this minute.' },
];

export function HeroContent() {
  const router = useRouter();
  const [showBreather, setShowBreather] = useState(false);
  const [selectedNeed, setSelectedNeed] = useState<string | null>(null);

  const activeNeedData = emotionalNeeds.find(n => n.id === selectedNeed);

  return (
    <div className="relative z-30 container mx-auto px-4 sm:px-6 lg:px-8 flex flex-col items-center text-center">
      
      {/* 1. Sanctuary Sacred Pill Badge */}
      <motion.div
        initial={{ opacity: 0, y: 15 }}
        animate={{ opacity: 1, y: 0 }}
        transition={{ duration: 0.7, ease: [0.16, 1, 0.3, 1] }}
        className="inline-flex items-center gap-2.5 px-4 sm:px-5 py-2 rounded-full border border-emerald-900/10 dark:border-emerald-400/20 bg-white/90 dark:bg-[#112019]/90 backdrop-blur-xl mb-6 shadow-sm shadow-emerald-900/5"
      >
        <span className="w-2.5 h-2.5 rounded-full bg-emerald-500 animate-pulse shadow-md shadow-emerald-500/50" />
        <span className="text-xs sm:text-sm font-semibold tracking-wide text-emerald-800 dark:text-emerald-300">
          A SAFE HARBOR FOR YOUR MIND • 100% ANONYMOUS & PRIVATE
        </span>
      </motion.div>

      {/* 2. Majestic, Poetic Centered Headline */}
      <motion.h1
        initial={{ opacity: 0, y: 20 }}
        animate={{ opacity: 1, y: 0 }}
        transition={{ duration: 0.8, delay: 0.1, ease: [0.16, 1, 0.3, 1] }}
        className="text-4xl sm:text-6xl md:text-7xl lg:text-[76px] font-heading font-extrabold tracking-tight mb-6 leading-[1.08] text-foreground max-w-4xl"
      >
        When your mind feels <br className="hidden sm:inline" />
        <span className="text-transparent bg-clip-text bg-gradient-to-r from-emerald-600 via-teal-500 to-emerald-700 dark:from-emerald-400 dark:via-teal-300 dark:to-emerald-500">
          too heavy to carry alone.
        </span>
      </motion.h1>

      {/* 3. Deeply Compassionate Reassurance */}
      <motion.p
        initial={{ opacity: 0, y: 20 }}
        animate={{ opacity: 1, y: 0 }}
        transition={{ duration: 0.8, delay: 0.2, ease: [0.16, 1, 0.3, 1] }}
        className="text-base sm:text-xl text-foreground/80 max-w-2xl mb-8 leading-relaxed font-normal"
      >
        For the unexplainable tears, the 2:00 AM racing thoughts, and the burnout you can’t tell family about. Step into a gentle, non-judgmental sanctuary with verified psychologists, listeners, and coaches in 60 seconds.
      </motion.p>

      {/* 4. Instant Empathetic Action Row */}
      <motion.div
        initial={{ opacity: 0, y: 20 }}
        animate={{ opacity: 1, y: 0 }}
        transition={{ duration: 0.8, delay: 0.3, ease: [0.16, 1, 0.3, 1] }}
        className="flex flex-wrap items-center justify-center gap-3.5 mb-10 w-full max-w-xl"
      >
        {/* Main CTA: Talk Now */}
        <Button 
          onClick={() => router.push('/experts')} 
          variant="primary" 
          size="lg" 
          className="w-full sm:w-auto px-8 py-4 gap-2 text-base font-semibold shadow-xl shadow-emerald-700/20 hover:shadow-emerald-700/35 transition-all"
        >
          <span className="relative z-10 flex items-center gap-2">
            Talk to Someone Now <ArrowRight className="w-4 h-4" />
          </span>
        </Button>

        {/* Somatic Breather Interactive Trigger */}
        <Button 
          onClick={() => setShowBreather(!showBreather)} 
          variant="outline" 
          size="lg" 
          className={`w-full sm:w-auto gap-2 px-6 py-4 text-base backdrop-blur-xl border-emerald-900/10 dark:border-white/15 transition-all font-medium shadow-sm ${
            showBreather 
              ? 'bg-emerald-600 text-white border-emerald-600 shadow-emerald-700/20' 
              : 'bg-white/85 dark:bg-card/85 hover:bg-white dark:hover:bg-card'
          }`}
        >
          <Wind className={`w-4 h-4 ${showBreather ? 'animate-spin' : 'text-emerald-600 dark:text-emerald-400'}`} />
          {showBreather ? 'Close Breather' : 'Take a 60-Sec Breather'}
        </Button>

        {/* Quiz Link */}
        <Button 
          onClick={() => router.push('/wellness-quiz')} 
          variant="ghost" 
          size="lg" 
          className="w-full sm:w-auto gap-2 px-5 py-4 text-sm text-foreground/80 hover:text-foreground font-medium"
        >
          <Sparkles className="w-4 h-4 text-emerald-600 dark:text-emerald-400" />
          Gentle Wellness Quiz
        </Button>
      </motion.div>

      {/* 5. Interactive Somatic Box Breather (Opens inline on demand) */}
      <AnimatePresence>
        {showBreather && (
          <HeroBreathingCircle onClose={() => setShowBreather(false)} />
        )}
      </AnimatePresence>

      {/* 6. "What does your mind need right now?" Intention Selector */}
      <motion.div
        initial={{ opacity: 0, y: 20 }}
        animate={{ opacity: 1, y: 0 }}
        transition={{ duration: 0.8, delay: 0.4, ease: [0.16, 1, 0.3, 1] }}
        className="w-full max-w-3xl mt-4 p-5 rounded-3xl bg-white/60 dark:bg-[#112019]/60 backdrop-blur-xl border border-emerald-900/10 dark:border-white/10 shadow-sm"
      >
        <p className="text-xs uppercase tracking-wider font-bold text-muted-foreground mb-3">
          What does your heart need right now?
        </p>

        <div className="flex flex-wrap justify-center gap-2 sm:gap-2.5">
          {emotionalNeeds.map((need) => {
            const isSelected = selectedNeed === need.id;
            const Icon = need.icon;
            return (
              <button
                key={need.id}
                onClick={() => setSelectedNeed(isSelected ? null : need.id)}
                className={`flex items-center gap-2 px-3.5 py-2 rounded-full text-xs font-semibold transition-all duration-200 border ${
                  isSelected
                    ? 'bg-emerald-600 text-white border-emerald-600 shadow-md shadow-emerald-700/25 scale-105'
                    : 'bg-white/80 dark:bg-card/80 text-foreground/80 border-emerald-900/10 dark:border-white/10 hover:border-emerald-500/40 hover:bg-white dark:hover:bg-card'
                }`}
              >
                <Icon className={`w-3.5 h-3.5 ${isSelected ? 'text-white' : 'text-emerald-600 dark:text-emerald-400'}`} />
                <span>{need.label}</span>
              </button>
            );
          })}
        </div>

        {/* Selected Intention Compassionate Guidance */}
        <AnimatePresence>
          {activeNeedData && (
            <motion.div
              initial={{ opacity: 0, height: 0 }}
              animate={{ opacity: 1, height: 'auto' }}
              exit={{ opacity: 0, height: 0 }}
              className="mt-4 pt-3 border-t border-emerald-900/10 dark:border-white/10 flex flex-col sm:flex-row items-center justify-between gap-3 text-left"
            >
              <p className="text-xs sm:text-sm text-foreground/90 font-medium">
                {activeNeedData.advice}
              </p>
              <button
                onClick={() => router.push('/experts')}
                className="flex-shrink-0 inline-flex items-center gap-1.5 px-4 py-1.5 rounded-full bg-emerald-500/15 text-emerald-800 dark:text-emerald-300 text-xs font-bold hover:bg-emerald-500/25 transition-colors"
              >
                Find Specialists <ArrowRight className="w-3 h-3" />
              </button>
            </motion.div>
          )}
        </AnimatePresence>
      </motion.div>

      {/* 7. Authentic Sanctuary Guarantees Strip */}
      <motion.div
        initial={{ opacity: 0 }}
        animate={{ opacity: 1 }}
        transition={{ duration: 1, delay: 0.6 }}
        className="mt-8 flex flex-wrap items-center justify-center gap-6 sm:gap-8 text-xs font-medium text-muted-foreground"
      >
        <span className="flex items-center gap-1.5 text-foreground/80">
          <ShieldCheck className="w-4 h-4 text-emerald-600 dark:text-emerald-400" />
          100% Confidential & Encrypted
        </span>
        <span className="flex items-center gap-1.5 text-foreground/80">
          <UserCheck className="w-4 h-4 text-teal-600 dark:text-teal-400" />
          Licensed Psychologists & Verified Listeners
        </span>
        <span className="flex items-center gap-1.5 text-foreground/80">
          <Heart className="w-4 h-4 text-rose-500" />
          Pay-Per-Minute • Zero Subscriptions
        </span>
      </motion.div>

    </div>
  );
}
