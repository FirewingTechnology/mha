"use client";

import { useEffect, useState } from "react";
import { motion, useMotionValue, useSpring } from "framer-motion";

export function LivingBackground() {
  const [mounted, setMounted] = useState(false);
  
  // Mouse position tracking
  const mouseX = useMotionValue(0);
  const mouseY = useMotionValue(0);
  
  // Smooth spring physics for the glowing particles
  const smoothX = useSpring(mouseX, { damping: 50, stiffness: 400 });
  const smoothY = useSpring(mouseY, { damping: 50, stiffness: 400 });
  
  const smoothX2 = useSpring(mouseX, { damping: 100, stiffness: 200 });
  const smoothY2 = useSpring(mouseY, { damping: 100, stiffness: 200 });

  useEffect(() => {
    // eslint-disable-next-line react-hooks/set-state-in-effect
    setMounted(true);
    
    const handleMouseMove = (e: MouseEvent) => {
      // Normalize mouse coordinates to center of screen (0,0)
      const x = e.clientX - window.innerWidth / 2;
      const y = e.clientY - window.innerHeight / 2;
      mouseX.set(x);
      mouseY.set(y);
    };

    window.addEventListener("mousemove", handleMouseMove);
    return () => window.removeEventListener("mousemove", handleMouseMove);
  }, [mouseX, mouseY]);

  if (!mounted) return null;

  return (
    <div className="fixed inset-0 z-[-1] overflow-hidden pointer-events-none bg-background">
      
      {/* Layer 1: Base Aurora Gradient */}
      <div className="absolute inset-0 aurora-bg opacity-40 dark:opacity-30" />
      
      {/* Layer 2: Moving Light Rays */}
      <motion.div 
        className="absolute -inset-[100%] opacity-20 dark:opacity-10 mix-blend-screen"
        style={{
          background: 'conic-gradient(from 180deg at 50% 50%, transparent 0deg, rgba(255,255,255,0.3) 180deg, transparent 360deg)',
        }}
        animate={{ rotate: 360 }}
        transition={{ duration: 120, repeat: Infinity, ease: "linear" }}
      />
      
      {/* Layer 3: Mouse-Reactive Glowing Particles */}
      <motion.div
        className="absolute left-1/2 top-1/2 w-[60vw] h-[60vw] rounded-full blur-[150px] bg-brand-secondary/30 mix-blend-screen"
        style={{
          x: smoothX,
          y: smoothY,
          translateX: "-50%",
          translateY: "-50%"
        }}
      />
      <motion.div
        className="absolute left-1/2 top-1/2 w-[40vw] h-[40vw] rounded-full blur-[100px] bg-brand-info/20 mix-blend-screen"
        style={{
          x: smoothX2,
          y: smoothY2,
          translateX: "-50%",
          translateY: "-50%"
        }}
      />

      {/* Layer 4: Floating Glass Orbs (Breathing) */}
      <motion.div 
        className="absolute top-[10%] left-[10%] w-64 h-64 rounded-full border border-white/10 bg-white/5 backdrop-blur-3xl shadow-[0_0_50px_rgba(255,255,255,0.05)]"
        animate={{ 
          y: [0, -40, 0],
          rotate: [0, 45, 0],
          scale: [1, 1.05, 1]
        }}
        transition={{ duration: 20, repeat: Infinity, ease: "easeInOut" }}
      />
      
      <motion.div 
        className="absolute bottom-[20%] right-[10%] w-96 h-96 rounded-full border border-white/10 bg-white/5 backdrop-blur-3xl shadow-[0_0_50px_rgba(255,255,255,0.05)]"
        animate={{ 
          y: [0, 60, 0],
          rotate: [0, -30, 0],
          scale: [1, 1.1, 1]
        }}
        transition={{ duration: 25, repeat: Infinity, ease: "easeInOut", delay: 5 }}
      />

      {/* Layer 5: Noise Texture Overlay */}
      <div 
        className="absolute inset-0 opacity-[0.04] mix-blend-overlay dark:opacity-[0.06] z-10" 
        style={{ backgroundImage: `url("data:image/svg+xml,%3Csvg viewBox='0 0 200 200' xmlns='http://www.w3.org/2000/svg'%3E%3Cfilter id='noiseFilter'%3E%3CfeTurbulence type='fractalNoise' baseFrequency='0.8' numOctaves='3' stitchTiles='stitch'/%3E%3C/filter%3E%3Crect width='100%25' height='100%25' filter='url(%23noiseFilter)'/%3E%3C/svg%3E")` }}
      />
      
    </div>
  );
}
