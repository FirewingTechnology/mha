"use client";

import React, { ReactNode } from 'react';
import { motion } from 'framer-motion';
import { cn } from './Button';

interface GlassCardProps {
  children: ReactNode;
  className?: string;
  hoverEffect?: boolean;
}

export function GlassCard({ children, className, hoverEffect = true }: GlassCardProps) {
  return (
    <motion.div
      whileHover={hoverEffect ? { y: -5 } : {}}
      className={cn(
        "glass-panel rounded-3xl p-6 relative overflow-hidden group",
        className
      )}
    >
      {/* Subtle animated border gradient */}
      <div className="absolute inset-0 bg-gradient-to-br from-white/10 to-transparent opacity-0 group-hover:opacity-100 transition-opacity duration-500 pointer-events-none" />
      
      <div className="relative z-10">
        {children}
      </div>
    </motion.div>
  );
}
