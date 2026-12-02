'use client';

import React from 'react';
import { motion } from 'framer-motion';
import { MapPin, Zap, ShieldCheck, Users, Activity } from 'lucide-react';

const networkNodes = [
  { city: "Mumbai", top: "48%", left: "68%", users: "2,400+ Active", color: "bg-emerald-500" },
  { city: "Delhi NCR", top: "36%", left: "70%", users: "3,100+ Active", color: "bg-teal-500" },
  { city: "Bengaluru", top: "58%", left: "71%", users: "2,900+ Active", color: "bg-emerald-400" },
  { city: "Kolkata", top: "44%", left: "76%", users: "1,500+ Active", color: "bg-teal-400" },
  { city: "Hyderabad", top: "52%", left: "72%", users: "1,800+ Active", color: "bg-emerald-500" },
  { city: "London", top: "30%", left: "48%", users: "Global NRI Care", color: "bg-sky-400" },
  { city: "Singapore", top: "55%", left: "80%", users: "APAC Hub", color: "bg-emerald-400" },
  { city: "San Francisco", top: "35%", left: "18%", users: "West Coast", color: "bg-sky-400" },
];

export function GlobalMap() {
  return (
    <section className="py-28 relative overflow-hidden bg-background border-t border-border/50">
      {/* Subtle Biophilic Ambient Glow */}
      <div className="absolute top-1/2 left-1/2 -translate-x-1/2 -translate-y-1/2 w-[700px] h-[350px] bg-emerald-500/10 rounded-full blur-[140px] pointer-events-none" />

      <div className="max-w-7xl mx-auto px-6 lg:px-12 relative z-10">
        
        {/* Section Header */}
        <div className="text-center mb-16">
          <motion.div
            initial={{ opacity: 0, y: 15 }}
            whileInView={{ opacity: 1, y: 0 }}
            viewport={{ once: true }}
            className="inline-flex items-center gap-2 px-4 py-1.5 rounded-full border border-emerald-900/10 dark:border-white/10 bg-emerald-500/10 mb-4"
          >
            <Activity className="w-3.5 h-3.5 text-emerald-600 dark:text-emerald-400 animate-pulse" />
            <span className="text-xs font-semibold tracking-wider text-emerald-800 dark:text-emerald-300 uppercase">
              Decentralized Care Infrastructure
            </span>
          </motion.div>

          <motion.h2 
            initial={{ opacity: 0, y: 20 }}
            whileInView={{ opacity: 1, y: 0 }}
            viewport={{ once: true }}
            transition={{ delay: 0.1 }}
            className="text-4xl md:text-5xl lg:text-6xl font-heading font-extrabold mb-6 tracking-tight text-foreground"
          >
            The NIVARA <span className="text-transparent bg-clip-text bg-gradient-to-r from-emerald-600 via-teal-500 to-emerald-700">Ecosystem</span>
          </motion.h2>

          <motion.p 
            initial={{ opacity: 0, y: 20 }}
            whileInView={{ opacity: 1, y: 0 }}
            viewport={{ once: true }}
            transition={{ delay: 0.2 }}
            className="text-lg md:text-xl text-muted-foreground max-w-2xl mx-auto font-normal leading-relaxed"
          >
            A growing network of verified professionals helping thousands of seekers in real-time, backed by sub-second encrypted audio/video channels.
          </motion.p>
        </div>

        {/* High-Visibility Globe & Map Display */}
        <motion.div
          initial={{ opacity: 0, scale: 0.95 }}
          whileInView={{ opacity: 1, scale: 1 }}
          viewport={{ once: true }}
          transition={{ duration: 0.8 }}
          className="relative w-full max-w-5xl mx-auto aspect-[2.1/1] rounded-3xl lg:rounded-[40px] border border-emerald-900/10 dark:border-white/15 overflow-hidden bg-white/70 dark:bg-[#112019]/70 backdrop-blur-2xl shadow-[0_20px_70px_rgba(16,185,129,0.08)] dark:shadow-[0_20px_70px_rgba(0,0,0,0.4)] p-4 flex items-center justify-center"
        >
          {/* High-Contrast SVG World Map Background */}
          <div 
            className="absolute inset-0 bg-center bg-no-repeat bg-contain opacity-35 dark:opacity-25 dark:invert transition-opacity duration-500 pointer-events-none"
            style={{
              backgroundImage: `url('https://upload.wikimedia.org/wikipedia/commons/8/80/World_map_-_low_resolution.svg')`,
              filter: 'grayscale(100%) brightness(0.6)'
            }}
          />

          {/* Calming Vignette */}
          <div className="absolute inset-0 bg-gradient-to-t from-background/40 via-transparent to-background/40 pointer-events-none" />
          <div className="absolute inset-0 bg-gradient-to-r from-background/40 via-transparent to-background/40 pointer-events-none" />

          {/* Animated Active Network Nodes */}
          {networkNodes.map((node, i) => (
            <PulseNode 
              key={node.city}
              top={node.top}
              left={node.left}
              city={node.city}
              users={node.users}
              color={node.color}
              delay={i * 0.2}
            />
          ))}

          {/* Floating Key Metrics Pill (Top Left) */}
          <div className="absolute top-6 left-6 hidden sm:flex items-center gap-3 px-4 py-2 rounded-2xl bg-white/90 dark:bg-card/90 backdrop-blur-md border border-emerald-900/10 dark:border-white/10 shadow-md">
            <div className="w-8 h-8 rounded-xl bg-emerald-500/15 flex items-center justify-center">
              <MapPin className="w-4 h-4 text-emerald-600 dark:text-emerald-400" />
            </div>
            <div>
              <p className="text-xs font-bold text-foreground">28 States & UTs</p>
              <p className="text-[10px] text-muted-foreground">Pan-India Licensed Network</p>
            </div>
          </div>

          {/* Floating Key Metrics Pill (Top Right) */}
          <div className="absolute top-6 right-6 hidden sm:flex items-center gap-3 px-4 py-2 rounded-2xl bg-white/90 dark:bg-card/90 backdrop-blur-md border border-emerald-900/10 dark:border-white/10 shadow-md">
            <div className="w-8 h-8 rounded-xl bg-teal-500/15 flex items-center justify-center">
              <Zap className="w-4 h-4 text-teal-600 dark:text-teal-400" />
            </div>
            <div>
              <p className="text-xs font-bold text-foreground">&lt; 45 Seconds</p>
              <p className="text-[10px] text-muted-foreground">Average Expert Connection</p>
            </div>
          </div>

          {/* Floating Security Badge (Bottom Center) */}
          <div className="absolute bottom-6 left-1/2 -translate-x-1/2 flex items-center gap-2.5 px-5 py-2.5 rounded-full bg-white/90 dark:bg-card/90 backdrop-blur-md border border-emerald-900/10 dark:border-white/10 shadow-md">
            <ShieldCheck className="w-4 h-4 text-emerald-600 dark:text-emerald-400" />
            <span className="text-xs font-semibold text-foreground">
              End-to-End Encrypted • Zero Data Retention • Confidential
            </span>
          </div>

        </motion.div>

        {/* Live Network Stats Strip Below Map */}
        <div className="grid grid-cols-2 md:grid-cols-4 gap-6 mt-12 max-w-5xl mx-auto">
          <StatCard number="10,000+" label="Consultation Hours" detail="Conducted securely" />
          <StatCard number="500+" label="Verified Practitioners" detail="Psychiatrists, Psychologists & Buddies" />
          <StatCard number="99.4%" label="Satisfaction Rate" detail="From post-session feedback" />
          <StatCard number="24 / 7" label="Emergency Support" detail="Immediate crisis escalation" />
        </div>

      </div>
    </section>
  );
}

function PulseNode({ top, left, city, users, color, delay }: { top: string; left: string; city: string; users: string; color: string; delay: number }) {
  return (
    <div className="absolute group z-20 cursor-pointer" style={{ top, left }}>
      <motion.div
        initial={{ scale: 0.5, opacity: 0 }}
        animate={{ scale: [1, 2, 1], opacity: [0.7, 0, 0.7] }}
        transition={{ duration: 2.5, repeat: Infinity, delay, ease: "easeInOut" }}
        className={`absolute -inset-2 rounded-full ${color}/40 blur-xs`}
      />
      <div className={`relative w-3.5 h-3.5 rounded-full ${color} border-2 border-white dark:border-slate-900 shadow-md shadow-emerald-700/30 group-hover:scale-125 transition-transform`} />
      
      {/* Node Tooltip on hover */}
      <div className="absolute bottom-full left-1/2 -translate-x-1/2 mb-2 px-2.5 py-1 rounded-lg bg-slate-900/90 text-white text-[11px] font-medium whitespace-nowrap opacity-0 group-hover:opacity-100 transition-opacity pointer-events-none shadow-lg">
        <span className="font-bold">{city}</span> • {users}
      </div>
    </div>
  );
}

function StatCard({ number, label, detail }: { number: string; label: string; detail: string }) {
  return (
    <div className="p-6 rounded-2xl bg-white/70 dark:bg-card/70 border border-emerald-900/10 dark:border-white/10 backdrop-blur-md shadow-sm hover:shadow-md transition-shadow text-center">
      <p className="text-3xl font-heading font-extrabold text-transparent bg-clip-text bg-gradient-to-r from-emerald-600 to-teal-600 mb-1">
        {number}
      </p>
      <p className="text-sm font-bold text-foreground mb-1">{label}</p>
      <p className="text-xs text-muted-foreground">{detail}</p>
    </div>
  );
}
