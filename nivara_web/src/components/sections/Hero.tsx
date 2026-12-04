"use client";

import React from 'react';
import { HeroContent } from '../hero/HeroContent';
import { HeroFloatingUI } from '../hero/HeroFloatingUI';
import { motion } from 'framer-motion';

export function Hero() {
  return (
    <section className="relative min-h-[96vh] overflow-hidden flex flex-col items-center justify-center pt-32 sm:pt-36 pb-20 px-4 bg-background">
      
      {/* 1. Luminous Biophilic Atmosphere Background */}
      {/* Top Center Radiant Sun-Mist Aura */}
      <div className="absolute -top-32 left-1/2 -translate-x-1/2 w-[850px] h-[550px] bg-gradient-to-b from-brand-secondary/20 via-brand-accent/10 to-transparent rounded-full blur-[140px] pointer-events-none" />

      {/* Left Wing Ambient Jade Glow */}
      <div className="absolute top-1/3 -left-20 w-[550px] h-[550px] bg-brand-secondary/15 rounded-full blur-[150px] pointer-events-none" />

      {/* Right Wing Ambient Sky / Turquoise Glow */}
      <div className="absolute top-1/3 -right-20 w-[550px] h-[550px] bg-brand-accent/15 rounded-full blur-[150px] pointer-events-none" />

      {/* Bottom Grounding Soft Dawn Amber Whisper */}
      <div className="absolute -bottom-24 left-1/2 -translate-x-1/2 w-[700px] h-[350px] bg-amber-500/5 rounded-full blur-[130px] pointer-events-none" />

      {/* Subtle Tranquil Dot Grid Pattern */}
      <div 
        className="absolute inset-0 opacity-[0.03] dark:opacity-[0.05] pointer-events-none"
        style={{
          backgroundImage: `radial-gradient(circle at 1px 1px, currentColor 1px, transparent 0)`,
          backgroundSize: '40px 40px'
        }}
      />

      {/* Floating Gentle Light Specks / Zen Particles */}
      <div className="absolute inset-0 pointer-events-none overflow-hidden">
        {[
          { top: '20%', left: '15%', size: 3, duration: 8, delay: 0 },
          { top: '35%', left: '80%', size: 4, duration: 10, delay: 1 },
          { top: '65%', left: '25%', size: 3, duration: 9, delay: 2 },
          { top: '75%', left: '70%', size: 5, duration: 11, delay: 0.5 },
          { top: '50%', left: '50%', size: 3, duration: 12, delay: 3 },
          { top: '15%', left: '60%', size: 4, duration: 7, delay: 1.5 },
        ].map((pt, i) => (
          <motion.div
            key={i}
            animate={{
              y: [0, -30, 0],
              opacity: [0.2, 0.7, 0.2],
            }}
            transition={{
              duration: pt.duration,
              repeat: Infinity,
              ease: "easeInOut",
              delay: pt.delay,
            }}
            className="absolute rounded-full bg-brand-secondary/40 blur-[1px]"
            style={{
              top: pt.top,
              left: pt.left,
              width: `${pt.size}px`,
              height: `${pt.size}px`,
            }}
          />
        ))}
      </div>

      {/* 2. Main Sanctuary Core Headline & Actions */}
      <div className="relative z-30 w-full max-w-5xl mx-auto">
        <HeroContent />
      </div>

      {/* 3. Dedicated Comfort Quotes Shelf (Zero Overlapping, Natural Flow) */}
      <div className="relative z-30 w-full max-w-6xl mx-auto">
        <HeroFloatingUI />
      </div>

    </section>
  );
}
