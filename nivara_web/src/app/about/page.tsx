"use client";

import React from 'react';
import { motion } from 'framer-motion';
import { Target, Lightbulb, Users, Award, TrendingUp, Globe } from 'lucide-react';
import { Button } from '@/components/ui/Button';

export default function AboutPage() {
  return (
    <div className="min-h-screen pt-32 pb-24 px-6 lg:px-12 overflow-hidden">
      
      {/* Hero Section */}
      <div className="max-w-4xl mx-auto text-center mb-32 relative">
        <div className="absolute top-1/2 left-1/2 -translate-x-1/2 -translate-y-1/2 w-96 h-96 bg-brand-secondary/20 blur-[100px] rounded-full pointer-events-none" />
        <h1 className="text-5xl md:text-7xl font-heading font-bold mb-8 text-foreground relative z-10">
          We are building the <span className="text-gradient">future</span> of mental healthcare.
        </h1>
        <p className="text-xl text-muted-foreground max-w-2xl mx-auto relative z-10">
          NIVARA is on a mission to democratize access to high-quality mental health support globally. No stigma. No waiting lists. Just instant human connection.
        </p>
      </div>

      {/* Mission & Vision */}
      <div className="max-w-7xl mx-auto grid grid-cols-1 md:grid-cols-2 gap-8 mb-32">
        <div className="glass-panel p-10 md:p-16 rounded-[3rem] border border-foreground/10 group hover:border-brand-accent/50 transition-colors">
          <Target className="w-12 h-12 text-brand-accent mb-8" />
          <h2 className="text-3xl font-bold text-foreground mb-4">Our Mission</h2>
          <p className="text-lg text-muted-foreground leading-relaxed">
            To provide instant, affordable, and stigma-free access to verified mental health professionals for anyone, anywhere, at any time. We believe healing starts with a conversation.
          </p>
        </div>
        <div className="glass-panel p-10 md:p-16 rounded-[3rem] border border-foreground/10 group hover:border-brand-secondary/50 transition-colors">
          <Lightbulb className="w-12 h-12 text-brand-secondary mb-8" />
          <h2 className="text-3xl font-bold text-foreground mb-4">Our Vision</h2>
          <p className="text-lg text-muted-foreground leading-relaxed">
            To create a world where mental fitness is treated with the same urgency as physical fitness, powered by a global network of empathetic experts and cutting-edge technology.
          </p>
        </div>
      </div>

      {/* Our Story Timeline */}
      <div className="max-w-4xl mx-auto mb-32">
        <h2 className="text-4xl font-bold text-foreground text-center mb-16">Our Story</h2>
        <div className="space-y-12 relative before:absolute before:inset-0 before:ml-[19px] md:before:mx-auto md:before:translate-x-0 before:h-full before:w-0.5 before:bg-foreground/10">
          {[
            { year: "2023", title: "The Inception", desc: "Recognizing the massive gap in instant mental health care, NIVARA was conceptualized by a group of clinicians and technologists." },
            { year: "2024", title: "Building the Core", desc: "Developed the proprietary Pay-Per-Minute engine and onboarded the first 100 clinical psychologists." },
            { year: "2025", title: "Going Live", desc: "Launched NIVARA V1. Achieved 10,000+ successful consultations within the first quarter." },
            { year: "2026", title: "Global Expansion", desc: "Introducing NIVARA V3, expanding our expert pool globally and launching Enterprise solutions." }
          ].map((item, i) => (
            <div key={i} className="relative flex items-center justify-between md:justify-normal md:odd:flex-row-reverse group">
              <div className="flex items-center justify-center w-10 h-10 rounded-full bg-background border-2 border-brand-secondary text-brand-secondary font-bold text-sm shrink-0 md:order-1 md:group-odd:-translate-x-1/2 md:group-even:translate-x-1/2 shadow-[0_0_15px_rgba(88,59,191,0.5)] z-10">
                <div className="w-3 h-3 bg-brand-secondary rounded-full" />
              </div>
              <div className="w-[calc(100%-4rem)] md:w-[calc(50%-2.5rem)] glass-panel p-6 rounded-2xl">
                <span className="text-brand-accent font-bold mb-2 block">{item.year}</span>
                <h3 className="text-xl font-bold text-foreground mb-2">{item.title}</h3>
                <p className="text-muted-foreground">{item.desc}</p>
              </div>
            </div>
          ))}
        </div>
      </div>

      {/* Founders & Leadership */}
      <div className="max-w-7xl mx-auto mb-32">
        <div className="text-center mb-16">
          <h2 className="text-4xl font-bold text-foreground mb-4">Leadership Team</h2>
          <p className="text-muted-foreground text-lg">The minds driving the revolution in mental healthcare.</p>
        </div>
        <div className="grid grid-cols-1 md:grid-cols-3 gap-8">
          {[
            { name: "Amol Londhe", role: "Founder & CEO", img: "https://images.unsplash.com/photo-1560250097-0b93528c311a?q=80&w=400&auto=format&fit=crop" },
            { name: "Dr. Sarah Jenkins", role: "Chief Medical Officer", img: "https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?q=80&w=400&auto=format&fit=crop" },
            { name: "David Chen", role: "Chief Technology Officer", img: "https://images.unsplash.com/photo-1519085360753-af0119f7cbe7?q=80&w=400&auto=format&fit=crop" }
          ].map((member, i) => (
            <div key={i} className="text-center group">
              <div className="relative w-48 h-48 mx-auto mb-6 rounded-full overflow-hidden border-4 border-foreground/10 group-hover:border-brand-secondary transition-colors">
                <img src={member.img} alt={member.name} className="w-full h-full object-cover group-hover:scale-110 transition-transform duration-500" />
              </div>
              <h3 className="text-2xl font-bold text-foreground mb-1">{member.name}</h3>
              <p className="text-brand-accent font-medium">{member.role}</p>
            </div>
          ))}
        </div>
      </div>

      {/* Join Us CTA */}
      <div className="max-w-5xl mx-auto glass-panel p-12 text-center rounded-3xl border border-foreground/10">
        <h2 className="text-3xl font-bold text-foreground mb-4">We are hiring</h2>
        <p className="text-muted-foreground mb-8 max-w-xl mx-auto">
          Passionate about mental health and technology? Join our remote-first team and help us build a happier world.
        </p>
        <Button variant="primary" size="lg">View Open Positions</Button>
      </div>

    </div>
  );
}
