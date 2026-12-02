"use client";

import React from 'react';
import { motion, useScroll, useTransform } from 'framer-motion';

export function HeroVideoBackground() {
  const { scrollY } = useScroll();
  const opacity = useTransform(scrollY, [0, 500], [0.6, 0.2]);
  const scale = useTransform(scrollY, [0, 800], [1, 1.1]);

  return (
    <div className="absolute inset-0 w-full h-full overflow-hidden z-0 bg-background">
      {/* Fallback & Video Container */}
      <motion.div 
        style={{ scale, opacity }}
        className="absolute inset-0 w-full h-full"
      >
        <video
          autoPlay
          loop
          muted
          playsInline
          className="absolute inset-0 w-full h-full object-cover mix-blend-luminosity opacity-40"
          poster="/hero-fallback.jpg"
        >
          {/* Note: Provide a real cinematic video here. Using a placeholder path. */}
          <source src="https://cdn.pixabay.com/video/2023/10/22/186115-877148560_large.mp4" type="video/mp4" />
        </video>
      </motion.div>

      {/* Animated Gradients / Aurora */}
      <div className="absolute inset-0 dark:mix-blend-screen mix-blend-multiply pointer-events-none">
        <motion.div 
          animate={{ 
            scale: [1, 1.2, 1],
            opacity: [0.3, 0.5, 0.3],
            x: [0, 50, 0],
            y: [0, -30, 0]
          }}
          transition={{ duration: 15, repeat: Infinity, ease: "linear" }}
          className="absolute top-[-10%] left-[-10%] w-[50%] h-[50%] bg-brand-secondary/40 dark:bg-brand-secondary/20 rounded-full filter blur-[120px]"
        />
        <motion.div 
          animate={{ 
            scale: [1, 1.3, 1],
            opacity: [0.2, 0.4, 0.2],
            x: [0, -40, 0],
            y: [0, 60, 0]
          }}
          transition={{ duration: 20, repeat: Infinity, ease: "linear" }}
          className="absolute bottom-[-10%] right-[-10%] w-[60%] h-[60%] bg-brand-info/30 dark:bg-brand-accent/20 rounded-full filter blur-[150px]"
        />
      </div>

      {/* Overlay for Text Readability */}
      <div className="absolute inset-0 bg-gradient-to-b from-background/40 via-transparent to-background pointer-events-none" />
      <div className="absolute inset-0 bg-gradient-to-r from-background/90 via-background/40 to-transparent pointer-events-none" />
    </div>
  );
}
