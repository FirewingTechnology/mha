"use client";

import React from 'react';
import { motion } from 'framer-motion';
import { Quote, Sparkles } from 'lucide-react';

export default function FounderStoryPage() {
  return (
    <div className="min-h-screen pt-32 pb-24 px-6 lg:px-12 relative overflow-hidden bg-background">
      
      {/* Hero */}
      <div className="max-w-4xl mx-auto text-center mb-32 relative z-10">
        <h1 className="text-5xl md:text-7xl font-heading font-extrabold mb-8 text-foreground leading-tight">
          The <span className="text-gradient">Story</span> behind NIVARA.
        </h1>
        <p className="text-xl text-muted-foreground max-w-2xl mx-auto">
          How personal struggle led to the creation of India&apos;s most advanced mental healthcare ecosystem.
        </p>
      </div>

      {/* Intro Quote */}
      <div className="max-w-5xl mx-auto mb-32 glass-panel p-10 md:p-16 rounded-[3rem] border border-foreground/10 relative overflow-hidden text-center">
        <div className="absolute inset-0 bg-brand-secondary/5" />
        <Quote className="w-16 h-16 text-brand-secondary/30 mx-auto mb-8 relative z-10" />
        <p className="text-2xl md:text-4xl font-heading font-bold text-foreground leading-tight relative z-10 max-w-3xl mx-auto">
          &ldquo;I didn&apos;t build NIVARA because I wanted to start a healthcare company. I built it because when I desperately needed help, the system failed me.&rdquo;
        </p>
        <div className="mt-8 relative z-10">
          <h3 className="font-bold text-foreground text-lg">Amol Londhe</h3>
          <p className="text-brand-accent">Founder & CEO</p>
        </div>
      </div>

      {/* The Journey */}
      <div className="max-w-4xl mx-auto space-y-32 relative z-10">
        
        <div className="grid md:grid-cols-2 gap-12 items-center">
          <div className="relative aspect-square rounded-[3rem] overflow-hidden border border-foreground/10">
            <img src="https://images.unsplash.com/photo-1555212697-194d092e3b8f?q=80&w=800&auto=format&fit=crop" alt="The Struggle" className="w-full h-full object-cover grayscale opacity-70 hover:grayscale-0 hover:opacity-100 transition-all duration-700" />
          </div>
          <div>
            <h2 className="text-3xl font-bold text-foreground mb-6">The Breaking Point</h2>
            <p className="text-lg text-muted-foreground leading-relaxed mb-4">
              In 2021, severe burnout led to clinical depression. Seeking help was a nightmare—navigating endless directories, leaving voicemails, and waiting weeks for an appointment.
            </p>
            <p className="text-lg text-muted-foreground leading-relaxed">
              The realization hit hard: if accessing mental healthcare is this difficult for someone with resources, how impossible must it be for millions of others?
            </p>
          </div>
        </div>

        <div className="grid md:grid-cols-2 gap-12 items-center">
          <div className="order-2 md:order-1">
            <h2 className="text-3xl font-bold text-foreground mb-6">The Pivot & Failure</h2>
            <p className="text-lg text-muted-foreground leading-relaxed mb-4">
              The first version of NIVARA was a failure. We tried to build a subscription model, but users hated being locked into expensive monthly contracts when they only needed 15 minutes of advice.
            </p>
            <p className="text-lg text-muted-foreground leading-relaxed">
              We nearly ran out of funding. But that failure birthed the &ldquo;Pay-Per-Minute&rdquo; model—the true breakthrough that made professional help instantly accessible and perfectly scalable.
            </p>
          </div>
          <div className="order-1 md:order-2 relative aspect-square rounded-[3rem] overflow-hidden border border-foreground/10">
            <img src="https://images.unsplash.com/photo-1517048676732-d65bc937f952?q=80&w=800&auto=format&fit=crop" alt="The Breakthrough" className="w-full h-full object-cover grayscale opacity-70 hover:grayscale-0 hover:opacity-100 transition-all duration-700" />
          </div>
        </div>

        <div className="grid md:grid-cols-2 gap-12 items-center">
          <div className="relative aspect-square rounded-[3rem] overflow-hidden border border-foreground/10">
            <img src="https://images.unsplash.com/photo-1522071820081-009f0129c71c?q=80&w=800&auto=format&fit=crop" alt="The Future" className="w-full h-full object-cover opacity-90 hover:scale-105 transition-transform duration-700" />
          </div>
          <div>
            <h2 className="text-3xl font-bold text-foreground mb-6">The Vision Ahead</h2>
            <p className="text-lg text-muted-foreground leading-relaxed mb-4">
              Today, NIVARA connects thousands of people to care every single day. But we&apos;re just getting started. 
            </p>
            <p className="text-lg text-muted-foreground leading-relaxed mb-6">
              Our ultimate mission is to build a world where anyone, regardless of their financial status or geographic location, can press a button and instantly speak to a trained professional.
            </p>
            <div className="flex items-center gap-2 text-brand-accent font-bold">
              <Sparkles className="w-5 h-5" /> We are building the future.
            </div>
          </div>
        </div>

      </div>
    </div>
  );
}
