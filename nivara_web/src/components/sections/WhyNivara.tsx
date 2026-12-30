"use client";

import React, { useRef, useState } from 'react';
import { motion, useScroll, useTransform } from 'framer-motion';
import { Zap, ShieldCheck, Clock, BrainCircuit, ArrowRight, Activity } from 'lucide-react';
import { Button } from '@/components/ui/Button';
import Link from 'next/link';

// Reusing the beautiful spotlight effect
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

// Reusing AnimatedText for that premium reveal
const AnimatedText = ({ text, className, gradient = false }: { text: string, className?: string, gradient?: boolean }) => {
  const words = text.split(" ");
  
  const container = {
    hidden: { opacity: 0 },
    visible: (i = 1) => ({
      opacity: 1,
      transition: { staggerChildren: 0.1, delayChildren: 0.1 * i },
    }),
  };
  
  const child: import('framer-motion').Variants = {
    visible: {
      opacity: 1,
      y: 0,
      scale: 1,
      filter: "blur(0px)",
      transition: { type: "spring", damping: 15, stiffness: 100 },
    },
    hidden: {
      opacity: 0,
      y: 40,
      scale: 0.8,
      filter: "blur(15px)",
      transition: { type: "spring", damping: 15, stiffness: 100 },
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
          className={gradient && index === words.length - 1 ? "text-transparent bg-clip-text bg-gradient-to-r from-brand-secondary via-brand-accent to-pink-400" : ""}
        >
          {word}
        </motion.span>
      ))}
    </motion.span>
  );
};

const FeatureCard = ({ feature, index }: { feature: { icon: React.ComponentType<{ className?: string }>; title: string; desc: string; glowColor: string; bgIcon: string; iconColor: string; borderHover: string; colSpan?: string }, index: number }) => {
  const [mousePosition, setMousePosition] = useState({ x: 0, y: 0 });

  function handleMouseMove({ currentTarget, clientX, clientY }: React.MouseEvent) {
    const { left, top } = currentTarget.getBoundingClientRect();
    setMousePosition({ x: clientX - left, y: clientY - top });
  }

  return (
    <motion.div
      initial={{ opacity: 0, y: 50, scale: 0.95, filter: "blur(10px)" }}
      whileInView={{ opacity: 1, y: 0, scale: 1, filter: "blur(0px)" }}
      viewport={{ once: false, margin: "-50px" }}
      transition={{ duration: 0.8, ease: [0.16, 1, 0.3, 1], delay: index * 0.15 }}
      onMouseMove={handleMouseMove}
      className={`group relative rounded-[2rem] border border-foreground/10 bg-[#0A0A12]/80 backdrop-blur-xl p-10 hover:bg-[#10101a] transition-all duration-500 overflow-hidden cursor-pointer ${feature.borderHover} ${feature.colSpan} flex flex-col justify-between`}
    >
      {/* Spotlight effect */}
      <CardSpotlight mouseX={mousePosition.x} mouseY={mousePosition.y} color={feature.glowColor} />

      {/* Top Icon */}
      <div className="relative z-10 flex items-start justify-between">
        <motion.div 
          whileHover={{ rotate: 10, scale: 1.1 }}
          transition={{ type: "spring", stiffness: 300 }}
          className={`w-16 h-16 rounded-2xl ${feature.bgIcon} flex items-center justify-center border border-foreground/5 shadow-lg group-hover:shadow-2xl transition-all duration-300`}
        >
          <feature.icon className={`w-8 h-8 ${feature.iconColor}`} />
        </motion.div>
        
        <div className="w-12 h-12 rounded-full bg-foreground/5 flex items-center justify-center opacity-0 -translate-x-4 group-hover:opacity-100 group-hover:translate-x-0 transition-all duration-300 border border-foreground/10 backdrop-blur-sm">
          <ArrowRight className="w-5 h-5 text-foreground" />
        </div>
      </div>
      
      {/* Bottom Content */}
      <div className="relative z-10 mt-auto">
        <h3 className="text-3xl font-bold text-foreground mb-4 group-hover:text-transparent group-hover:bg-clip-text group-hover:bg-gradient-to-r group-hover:from-white group-hover:to-slate-400 transition-all duration-300">
          {feature.title}
        </h3>
        <p className="text-lg text-muted-foreground leading-relaxed max-w-lg">
          {feature.desc}
        </p>
      </div>
    </motion.div>
  );
};

export function WhyNivara() {
  const containerRef = useRef<HTMLDivElement>(null);
  
  const { scrollYProgress } = useScroll({
    target: containerRef,
    offset: ["start end", "end start"]
  });

  const opacity = useTransform(scrollYProgress, [0, 0.2, 0.8, 1], [0, 1, 1, 0]);
  const yOffset = useTransform(scrollYProgress, [0, 0.2, 0.8, 1], [50, 0, 0, -50]);

  const features = [
    {
      icon: Zap,
      iconColor: "text-yellow-400",
      bgIcon: "bg-yellow-500/10",
      glowColor: "rgba(250, 204, 21, 0.15)",
      borderHover: "group-hover:border-yellow-500/50",
      title: "Instant Access",
      desc: "Connect in under 30 seconds. No waiting rooms, no scheduling conflicts. Immediate help when you need it most.",
      colSpan: "md:col-span-1 lg:col-span-2"
    },
    {
      icon: ShieldCheck,
      iconColor: "text-green-400",
      bgIcon: "bg-green-500/10",
      glowColor: "rgba(74, 222, 128, 0.15)",
      borderHover: "group-hover:border-green-500/50",
      title: "Verified Experts",
      desc: "Every professional is rigorously vetted, background checked, and highly experienced. Your safety is guaranteed.",
      colSpan: "md:col-span-1 lg:col-span-1"
    },
    {
      icon: Clock,
      iconColor: "text-blue-400",
      bgIcon: "bg-blue-500/10",
      glowColor: "rgba(96, 165, 250, 0.15)",
      borderHover: "group-hover:border-blue-500/50",
      title: "Pay Per Minute",
      desc: "No expensive hourly rates or subscriptions. Pay only for the exact minutes you talk. Transparent and incredibly affordable.",
      colSpan: "md:col-span-1 lg:col-span-1"
    },
    {
      icon: BrainCircuit,
      iconColor: "text-purple-400",
      bgIcon: "bg-purple-500/10",
      glowColor: "rgba(192, 132, 252, 0.15)",
      borderHover: "group-hover:border-purple-500/50",
      title: "AI Deep Matching",
      desc: "Our proprietary AI analyzes your mood, preferences, and needs to instantly match you with the absolute perfect expert.",
      colSpan: "md:col-span-1 lg:col-span-2"
    }
  ];

  return (
    <section ref={containerRef} className="py-32 relative bg-background border-t border-foreground/5 overflow-hidden">
      
      {/* Abstract Background Orbs */}
      <div className="absolute inset-0 overflow-hidden pointer-events-none">
        <div className="absolute top-1/4 left-1/4 w-[600px] h-[600px] bg-brand-secondary/5 rounded-full mix-blend-screen filter blur-[150px] animate-pulse" style={{ animationDuration: '8s' }} />
        <div className="absolute bottom-1/4 right-1/4 w-[800px] h-[800px] bg-brand-accent/5 rounded-full mix-blend-screen filter blur-[150px] animate-pulse" style={{ animationDuration: '12s', animationDelay: '2s' }} />
      </div>

      <motion.div style={{ opacity, y: yOffset }} className="container mx-auto px-6 lg:px-12 relative z-10">
        
        {/* Header Section */}
        <div className="text-center max-w-4xl mx-auto mb-24 relative">
          <motion.div 
            initial={{ opacity: 0, scale: 0.8, y: 20 }}
            whileInView={{ opacity: 1, scale: 1, y: 0 }}
            viewport={{ once: false, margin: "-50px" }}
            transition={{ type: "spring", damping: 15 }}
            className="inline-flex items-center gap-2 px-5 py-2 rounded-full border border-foreground/10 bg-foreground/5 mb-8 backdrop-blur-md shadow-[0_0_30px_rgba(255,255,255,0.05)]"
          >
            <Activity className="w-4 h-4 text-emerald-400 animate-pulse" />
            <span className="text-sm font-semibold tracking-wider text-secondary-foreground uppercase">The Future of Therapy</span>
          </motion.div>
          
          <h2 className="text-5xl md:text-6xl lg:text-7xl font-heading font-extrabold mb-8 text-foreground leading-[1.1] tracking-tight">
            <AnimatedText text="Millions Are Finding Hope & Healing on" gradient={false} /> <br/>
            <AnimatedText text="NIVARA" className="mt-2" gradient={true} />
          </h2>
          
          <motion.p 
            initial={{ opacity: 0, filter: "blur(10px)", y: 20 }}
            whileInView={{ opacity: 1, filter: "blur(0px)", y: 0 }}
            transition={{ duration: 0.8, delay: 0.6 }}
            viewport={{ once: false }}
            className="text-xl md:text-2xl text-muted-foreground max-w-3xl mx-auto leading-relaxed font-medium"
          >
            We didn&apos;t just build an app. We engineered a lifeline. Experience a revolutionary way to access professional mental health support.
          </motion.p>
        </div>

        {/* Feature Grid */}
        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6 lg:gap-8 max-w-7xl mx-auto auto-rows-[320px]">
          {features.map((feature, index) => (
            <FeatureCard key={index} feature={feature} index={index} />
          ))}
        </div>

        {/* Global Download CTA */}
        <motion.div 
          initial={{ opacity: 0, y: 40, scale: 0.9 }}
          whileInView={{ opacity: 1, y: 0, scale: 1 }}
          viewport={{ once: false }}
          transition={{ duration: 0.8, delay: 0.8, type: "spring" }}
          className="mt-32 max-w-5xl mx-auto"
        >
          <div className="relative rounded-[3rem] p-1 overflow-hidden group">
            {/* Animated Gradient Border */}
            <div className="absolute inset-0 bg-gradient-to-r from-brand-secondary via-brand-accent to-pink-500 group-hover:opacity-100 opacity-70 transition-opacity duration-500 rounded-[3rem]" />
            <div className="absolute inset-0 bg-gradient-to-r from-brand-secondary via-brand-accent to-pink-500 animate-spin-slow opacity-0 group-hover:opacity-100 transition-opacity duration-500" style={{ filter: 'blur(20px)' }} />
            
            {/* Inner Content */}
            <div className="relative bg-background rounded-[2.9rem] px-10 py-16 md:px-20 text-center flex flex-col items-center justify-center z-10">
              <h3 className="text-4xl md:text-5xl font-extrabold text-foreground mb-6">
                Ready to take the first step?
              </h3>
              <p className="text-xl text-muted-foreground mb-10 max-w-2xl">
                Download NIVARA today. It&apos;s completely free to join. Your pocket sanctuary is waiting.
              </p>
              
              <Link href="/download">
                <Button variant="primary" size="lg" className="rounded-full px-12 py-7 text-xl font-bold shadow-[0_0_40px_rgba(88,59,191,0.4)] hover:shadow-[0_0_80px_rgba(88,59,191,0.8)] transition-all duration-500 hover:scale-110">
                  <span className="relative z-10 flex items-center">
                    Get The App Now
                    <ArrowRight className="w-6 h-6 ml-3" />
                  </span>
                </Button>
              </Link>
            </div>
          </div>
        </motion.div>

      </motion.div>
    </section>
  );
}
