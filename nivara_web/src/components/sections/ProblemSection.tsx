"use client";

import React, { useRef, useState, useEffect } from 'react';
import { motion, useScroll, useTransform, AnimatePresence } from 'framer-motion';
import { CloudRain, Moon, HeartCrack, Compass, Users, Smile, ArrowRight, Sparkles, Heart } from 'lucide-react';
import { Button } from '@/components/ui/Button';
import Link from 'next/link';

// A beautifully animated glowing orb background for each card
const CardSpotlight = ({ mouseX, mouseY, color }: { mouseX: number, mouseY: number, color: string }) => {
  return (
    <motion.div
      className="pointer-events-none absolute -inset-px rounded-3xl opacity-0 transition duration-300 group-hover:opacity-100"
      style={{
        background: `radial-gradient(600px circle at ${mouseX}px ${mouseY}px, ${color}, transparent 40%)`,
      }}
    />
  );
};

// Word-by-word staggered text animation
const AnimatedText = ({ text, className, gradient = false }: { text: string, className?: string, gradient?: boolean }) => {
  const words = text.split(" ");
  
  const container = {
    hidden: { opacity: 0 },
    visible: (i = 1) => ({
      opacity: 1,
      transition: { staggerChildren: 0.12, delayChildren: 0.2 * i },
    }),
  };
  
  const child: import('framer-motion').Variants = {
    visible: {
      opacity: 1,
      y: 0,
      scale: 1,
      filter: "blur(0px)",
      transition: { type: "spring", damping: 12, stiffness: 100 },
    },
    hidden: {
      opacity: 0,
      y: 30,
      scale: 0.9,
      filter: "blur(10px)",
      transition: { type: "spring", damping: 12, stiffness: 100 },
    },
  };

  return (
    <motion.span
      className={`inline-block ${className}`}
      variants={container}
      initial="hidden"
      whileInView="visible"
      viewport={{ once: false, margin: "-100px" }}
    >
      {words.map((word, index) => (
        <motion.span
          variants={child}
          style={{ display: "inline-block", paddingRight: "0.25em" }}
          key={index}
          className={gradient && index >= words.length - 2 ? "text-transparent bg-clip-text bg-gradient-to-r from-brand-secondary via-brand-accent to-pink-400" : ""}
        >
          {word}
        </motion.span>
      ))}
    </motion.span>
  );
};

const ProblemCard = ({ problem, index }: { problem: { icon: React.ComponentType<{ className?: string }>; title: string; desc: string; color: string; iconColor: string; bgIcon: string; border: string }, index: number }) => {
  const [mousePosition, setMousePosition] = useState({ x: 0, y: 0 });

  function handleMouseMove({ currentTarget, clientX, clientY }: React.MouseEvent) {
    const { left, top } = currentTarget.getBoundingClientRect();
    setMousePosition({ x: clientX - left, y: clientY - top });
  }

  return (
    <motion.div 
      initial={{ opacity: 0, y: 50, filter: "blur(10px)" }}
      whileInView={{ opacity: 1, y: 0, filter: "blur(0px)" }}
      viewport={{ once: false, margin: "-50px" }}
      transition={{ duration: 0.8, ease: [0.16, 1, 0.3, 1], delay: index * 0.1 + 0.2 }}
      onMouseMove={handleMouseMove}
      className={`group relative rounded-3xl border border-foreground/10 bg-[#0A0A12]/80 backdrop-blur-xl p-8 hover:bg-[#0f0f1a] transition-colors duration-500 overflow-hidden cursor-pointer ${problem.border}`}
    >
      {/* Spotlight effect on hover */}
      <CardSpotlight mouseX={mousePosition.x} mouseY={mousePosition.y} color={problem.color} />

      {/* Content */}
      <div className="relative z-10 flex flex-col h-full">
        <div className="flex items-start justify-between mb-8">
          <motion.div 
            whileHover={{ rotate: 10, scale: 1.1 }}
            transition={{ type: "spring", stiffness: 300 }}
            className={`w-16 h-16 rounded-2xl ${problem.bgIcon} flex items-center justify-center border border-foreground/5 shadow-lg group-hover:shadow-2xl transition-all duration-300`}
          >
            <problem.icon className={`w-8 h-8 ${problem.iconColor}`} />
          </motion.div>
          
          <div className="w-10 h-10 rounded-full bg-foreground/5 flex items-center justify-center opacity-0 -translate-x-4 group-hover:opacity-100 group-hover:translate-x-0 transition-all duration-300 border border-foreground/10">
            <ArrowRight className="w-5 h-5 text-foreground" />
          </div>
        </div>
        
        <h3 className="text-2xl font-bold text-foreground mb-4 group-hover:text-transparent group-hover:bg-clip-text group-hover:bg-gradient-to-r group-hover:from-white group-hover:to-slate-400 transition-all duration-300">
          {problem.title}
        </h3>
        
        <p className="text-muted-foreground leading-relaxed flex-grow">
          {problem.desc}
        </p>

        <div className="mt-8 pt-6 border-t border-foreground/5 flex items-center text-sm font-semibold text-brand-accent opacity-0 translate-y-4 group-hover:opacity-100 group-hover:translate-y-0 transition-all duration-500">
          Find Relief Now <ArrowRight className="w-4 h-4 ml-2" />
        </div>
      </div>
    </motion.div>
  );
};

export function ProblemSection() {
  const containerRef = useRef<HTMLDivElement>(null);
  
  const { scrollYProgress } = useScroll({
    target: containerRef,
    offset: ["start end", "end start"]
  });

  const opacity = useTransform(scrollYProgress, [0, 0.2, 0.8, 1], [0, 1, 1, 0]);
  const yOffset = useTransform(scrollYProgress, [0, 0.2, 0.8, 1], [100, 0, 0, -100]);
  
  const problems = [
    { title: "Stress & Anxiety", desc: "Racing thoughts, tight chest, constant worry. We'll help you breathe again.", icon: CloudRain, color: "rgba(96, 165, 250, 0.15)", iconColor: "text-blue-400", bgIcon: "bg-blue-500/10", border: "group-hover:border-blue-500/50" },
    { title: "Depression", desc: "Feeling heavy, exhausted, and disconnected. Let's find your spark together.", icon: Moon, color: "rgba(129, 140, 248, 0.15)", iconColor: "text-indigo-400", bgIcon: "bg-indigo-500/10", border: "group-hover:border-indigo-500/50" },
    { title: "Relationship Issues", desc: "Arguments, misunderstandings, broken trust. Build the love you deserve.", icon: HeartCrack, color: "rgba(251, 113, 133, 0.15)", iconColor: "text-rose-400", bgIcon: "bg-rose-500/10", border: "group-hover:border-rose-500/50" },
    { title: "Career & Growth", desc: "Feeling stuck, burnt out, or lost in your professional journey. Find your true path.", icon: Compass, color: "rgba(52, 211, 153, 0.15)", iconColor: "text-emerald-400", bgIcon: "bg-emerald-500/10", border: "group-hover:border-emerald-500/50" },
    { title: "Loneliness", desc: "Feeling isolated even in a room full of people. You have a community here.", icon: Users, color: "rgba(192, 132, 252, 0.15)", iconColor: "text-purple-400", bgIcon: "bg-purple-500/10", border: "group-hover:border-purple-500/50" },
    { title: "Self Doubt", desc: "Imposter syndrome and lack of confidence holding you back. Step into your power.", icon: Smile, color: "rgba(251, 191, 36, 0.15)", iconColor: "text-amber-400", bgIcon: "bg-amber-500/10", border: "group-hover:border-amber-500/50" },
  ];

  return (
    <section ref={containerRef} className="py-32 relative z-10 overflow-hidden bg-[#030308]">
      {/* Dynamic atmospheric background */}
      <div className="absolute top-0 left-0 w-full h-full overflow-hidden pointer-events-none">
        <motion.div 
          animate={{ rotate: 360, scale: [1, 1.2, 1] }} 
          transition={{ duration: 30, repeat: Infinity, ease: "linear" }}
          className="absolute top-[-20%] left-[-10%] w-[800px] h-[800px] bg-brand-secondary/5 rounded-full mix-blend-screen filter blur-[120px]" 
        />
        <motion.div 
          animate={{ rotate: -360, scale: [1, 1.3, 1] }} 
          transition={{ duration: 40, repeat: Infinity, ease: "linear" }}
          className="absolute bottom-[-20%] right-[-10%] w-[1000px] h-[1000px] bg-brand-accent/5 rounded-full mix-blend-screen filter blur-[150px]" 
        />
      </div>

      <motion.div style={{ opacity, y: yOffset }} className="container mx-auto px-6 lg:px-12 relative z-10">
        
        {/* Header Section */}
        <div className="text-center max-w-4xl mx-auto mb-24 relative">
          <motion.div 
            initial={{ opacity: 0, scale: 0.8, y: 20 }}
            whileInView={{ opacity: 1, scale: 1, y: 0 }}
            viewport={{ once: false, margin: "-50px" }}
            transition={{ type: "spring", damping: 15 }}
            className="inline-flex items-center gap-2 px-5 py-2 rounded-full border border-brand-accent/30 bg-brand-accent/10 mb-8 backdrop-blur-md shadow-[0_0_30px_rgba(88,59,191,0.2)]"
          >
            <Heart className="w-4 h-4 text-pink-500 animate-pulse fill-pink-500" />
            <span className="text-sm font-semibold tracking-wider text-brand-accent uppercase">This Is Your Safe Space</span>
          </motion.div>
          
          <h2 className="text-5xl md:text-6xl lg:text-7xl font-heading font-extrabold mb-8 text-foreground leading-[1.1] tracking-tight flex flex-col items-center justify-center">
            <AnimatedText text="Healing Starts With" />
            <AnimatedText text="Feeling Understood." gradient={true} />
          </h2>
          
          <motion.p 
            initial={{ opacity: 0, filter: "blur(10px)", y: 20 }}
            whileInView={{ opacity: 1, filter: "blur(0px)", y: 0 }}
            transition={{ duration: 0.8, delay: 0.8 }}
            viewport={{ once: false }}
            className="text-xl md:text-2xl text-secondary-foreground max-w-3xl mx-auto leading-relaxed font-medium"
          >
            No matter what you&apos;re carrying, you don&apos;t have to carry it alone. Connect instantly with someone who truly gets it.
          </motion.p>
        </div>

        {/* Cards Grid */}
        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-8 max-w-7xl mx-auto">
          {problems.map((problem, index) => (
            <ProblemCard key={index} problem={problem} index={index} />
          ))}
        </div>
        
        {/* Bottom CTA */}
        <motion.div 
          initial={{ opacity: 0, y: 30, scale: 0.9 }}
          whileInView={{ opacity: 1, y: 0, scale: 1 }}
          viewport={{ once: false }}
          transition={{ duration: 0.8, delay: 0.5, type: "spring" }}
          className="mt-24 text-center relative"
        >
          {/* Subtle pulse behind the button */}
          <div className="absolute top-1/2 left-1/2 -translate-x-1/2 -translate-y-1/2 w-64 h-64 bg-brand-accent/20 rounded-full blur-[80px] animate-pulse pointer-events-none" />
          
          <Link href="/download" className="inline-block">
            <Button variant="primary" size="lg" className="relative z-10 rounded-full px-12 py-7 text-xl font-bold shadow-[0_0_40px_rgba(88,59,191,0.4)] hover:shadow-[0_0_80px_rgba(88,59,191,0.8)] transition-all duration-500 hover:scale-105 group overflow-hidden">
              <span className="relative z-10 flex items-center">
                Download NIVARA Free
                <ArrowRight className="w-6 h-6 ml-3 group-hover:translate-x-2 transition-transform" />
              </span>
              {/* Shimmer effect */}
              <div className="absolute inset-0 -translate-x-full group-hover:animate-shimmer bg-gradient-to-r from-transparent via-white/20 to-transparent" />
            </Button>
          </Link>
          <motion.p 
            initial={{ opacity: 0 }}
            whileInView={{ opacity: 1 }}
            transition={{ delay: 1 }}
            className="mt-6 text-base text-muted-foreground font-medium"
          >
            Join 10,000+ others finding peace today. <span className="text-brand-success">Pay only for the minutes you use.</span>
          </motion.p>
        </motion.div>

      </motion.div>
    </section>
  );
}
