"use client";

import React from 'react';
import { motion } from 'framer-motion';
import { TrendingUp, BarChart3, PieChart, Globe, Zap, Target } from 'lucide-react';
import { Button } from '@/components/ui/Button';

export default function InvestorsPage() {
  return (
    <div className="min-h-screen pt-32 pb-24 px-6 lg:px-12 bg-background">
      
      {/* Hero */}
      <div className="max-w-5xl mx-auto text-center mb-32 relative">
        <div className="absolute top-1/2 left-1/2 -translate-x-1/2 -translate-y-1/2 w-96 h-96 bg-brand-accent/20 blur-[120px] rounded-full pointer-events-none" />
        <div className="inline-flex items-center gap-2 px-3 py-1 rounded-full bg-brand-accent/10 border border-brand-accent/30 text-brand-accent text-sm font-semibold mb-6">
          <TrendingUp className="w-4 h-4" /> Investor Relations
        </div>
        <h1 className="text-5xl md:text-7xl font-heading font-extrabold mb-8 text-foreground relative z-10 leading-tight">
          Invest in the <span className="text-gradient">Future</span> of Global Mental Health.
        </h1>
        <p className="text-xl text-muted-foreground max-w-3xl mx-auto relative z-10 leading-relaxed">
          NIVARA is addressing a $200B global market gap by building the definitive infrastructure for instant, scalable, and affordable human expertise.
        </p>
      </div>

      {/* Market Size & Metrics */}
      <div className="max-w-7xl mx-auto grid grid-cols-1 md:grid-cols-3 gap-8 mb-32">
        <div className="glass-panel p-10 rounded-[2rem] border border-foreground/10 relative overflow-hidden group">
          <div className="absolute inset-0 bg-gradient-to-t from-brand-secondary/20 to-transparent opacity-0 group-hover:opacity-100 transition-opacity duration-500" />
          <Globe className="w-10 h-10 text-brand-secondary mb-6 relative z-10" />
          <div className="text-5xl font-black text-foreground mb-2 relative z-10">$200B+</div>
          <h3 className="text-lg font-bold text-secondary-foreground relative z-10">Global TAM</h3>
          <p className="text-sm text-muted-foreground mt-4 relative z-10">The global mental health software and services market is expanding rapidly.</p>
        </div>
        <div className="glass-panel p-10 rounded-[2rem] border border-foreground/10 relative overflow-hidden group">
          <div className="absolute inset-0 bg-gradient-to-t from-brand-accent/20 to-transparent opacity-0 group-hover:opacity-100 transition-opacity duration-500" />
          <Target className="w-10 h-10 text-brand-accent mb-6 relative z-10" />
          <div className="text-5xl font-black text-foreground mb-2 relative z-10">10x</div>
          <h3 className="text-lg font-bold text-secondary-foreground relative z-10">Unit Economics</h3>
          <p className="text-sm text-muted-foreground mt-4 relative z-10">Our Pay-Per-Minute model yields 10x higher engagement and retention than subscription models.</p>
        </div>
        <div className="glass-panel p-10 rounded-[2rem] border border-foreground/10 relative overflow-hidden group">
          <div className="absolute inset-0 bg-gradient-to-t from-green-500/20 to-transparent opacity-0 group-hover:opacity-100 transition-opacity duration-500" />
          <Zap className="w-10 h-10 text-green-500 mb-6 relative z-10" />
          <div className="text-5xl font-black text-foreground mb-2 relative z-10">85%</div>
          <h3 className="text-lg font-bold text-secondary-foreground relative z-10">Gross Margin</h3>
          <p className="text-sm text-muted-foreground mt-4 relative z-10">Platform fees and B2B SaaS licensing generate highly predictable, high-margin revenue.</p>
        </div>
      </div>

      {/* Animated Charts Section (Simulated with CSS) */}
      <div className="max-w-7xl mx-auto glass-panel p-10 md:p-16 rounded-[3rem] border border-foreground/10 mb-32 flex flex-col lg:flex-row gap-16 items-center">
        
        <div className="lg:w-1/2 space-y-8">
          <h2 className="text-3xl md:text-5xl font-bold text-foreground leading-tight">Revenue Streams & Growth Velocity</h2>
          <p className="text-muted-foreground text-lg">
            NIVARA operates a dual-engine business model. Our B2C marketplace captures high-volume retail transactions via Pay-Per-Minute, while our B2B Enterprise OS secures high-ACV, multi-year recurring revenue.
          </p>
          <ul className="space-y-4 text-secondary-foreground font-medium">
            <li className="flex items-center gap-3"><div className="w-4 h-4 rounded bg-brand-secondary" /> B2C Platform Fees (20%)</li>
            <li className="flex items-center gap-3"><div className="w-4 h-4 rounded bg-brand-accent" /> B2B White-label Licensing</li>
            <li className="flex items-center gap-3"><div className="w-4 h-4 rounded bg-brand-success" /> Aggregated Data Analytics API</li>
          </ul>
        </div>

        <div className="lg:w-1/2 w-full">
          {/* Simulated Bar Chart */}
          <div className="w-full h-80 border-l-2 border-b-2 border-foreground/20 relative flex items-end justify-between px-4 pb-0 pt-10">
            {/* Grid lines */}
            <div className="absolute inset-0 flex flex-col justify-between opacity-10 pointer-events-none">
              <div className="border-t border-white" />
              <div className="border-t border-white" />
              <div className="border-t border-white" />
              <div className="border-t border-white" />
            </div>
            
            {/* Bars */}
            {[
              { year: '2024', val1: 20, val2: 5 },
              { year: '2025', val1: 45, val2: 15 },
              { year: '2026', val1: 75, val2: 40 },
              { year: '2027', val1: 100, val2: 85 }
            ].map((col, i) => (
              <div key={i} className="flex flex-col items-center w-16 relative group">
                <div className="flex gap-1 items-end w-full">
                  <motion.div initial={{ height: 0 }} whileInView={{ height: `${col.val1}%` }} viewport={{ once: true }} transition={{ duration: 1, delay: i * 0.2 }} className="w-1/2 bg-brand-secondary rounded-t-sm" />
                  <motion.div initial={{ height: 0 }} whileInView={{ height: `${col.val2}%` }} viewport={{ once: true }} transition={{ duration: 1, delay: i * 0.2 + 0.1 }} className="w-1/2 bg-brand-accent rounded-t-sm" />
                </div>
                <span className="absolute -bottom-8 text-sm text-muted-foreground font-mono">{col.year}</span>
              </div>
            ))}
          </div>
        </div>
      </div>

      {/* Roadmap Timeline */}
      <div className="max-w-4xl mx-auto mb-32">
        <h2 className="text-4xl font-bold text-foreground text-center mb-16">Strategic Roadmap</h2>
        
        <div className="relative border-l-2 border-brand-secondary/30 ml-4 md:ml-1/2">
          {[
            { phase: "Q1 2026", title: "Global Expansion (US & EU)", desc: "Launching the marketplace in key western demographics with localized expert pools.", status: "Current" },
            { phase: "Q3 2026", title: "Enterprise OS Launch", desc: "General availability of our white-label SaaS solution for hospitals and corporate HR.", status: "Upcoming" },
            { phase: "Q1 2027", title: "AI Clinical Co-Pilot", desc: "Integrating advanced LLMs to provide real-time session summaries and diagnostic support for experts.", status: "Planned" },
            { phase: "Q4 2027", title: "Series B & IPO Preparation", desc: "Targeting $50M ARR and preparing for public market readiness.", status: "Planned" }
          ].map((item, i) => (
            <div key={i} className="mb-12 ml-10 relative">
              <div className={`absolute -left-[51px] w-6 h-6 rounded-full border-4 border-[#020205] ${item.status === 'Current' ? 'bg-brand-secondary animate-pulse' : 'bg-slate-700'}`} />
              <div className="glass-panel p-6 rounded-2xl border border-foreground/10 hover:border-brand-secondary/50 transition-colors">
                <div className="flex justify-between items-center mb-2">
                  <span className="text-brand-accent font-bold font-mono text-sm">{item.phase}</span>
                  <span className={`text-xs px-2 py-1 rounded-full ${item.status === 'Current' ? 'bg-brand-secondary/20 text-brand-secondary' : 'bg-foreground/10 text-muted-foreground'}`}>{item.status}</span>
                </div>
                <h3 className="text-xl font-bold text-foreground mb-2">{item.title}</h3>
                <p className="text-muted-foreground text-sm">{item.desc}</p>
              </div>
            </div>
          ))}
        </div>
      </div>

      <div className="max-w-4xl mx-auto text-center glass-panel p-12 rounded-[3rem] border border-brand-secondary/30">
        <h2 className="text-3xl font-bold text-foreground mb-4">Request Data Room Access</h2>
        <p className="text-muted-foreground mb-8 max-w-2xl mx-auto">
          Accredited investors and institutional partners can request access to our secure data room containing financial models, cap table, and detailed technical architecture.
        </p>
        <Button variant="primary" size="lg" className="px-10">Request Access</Button>
      </div>

    </div>
  );
}
