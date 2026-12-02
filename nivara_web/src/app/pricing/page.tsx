"use client";

import React from 'react';
import { motion } from 'framer-motion';
import { Button } from '@/components/ui/Button';
import { Check } from 'lucide-react';

export default function PricingPage() {
  return (
    <main className="pt-32 pb-24 min-h-screen relative overflow-hidden">
      <div className="absolute top-1/4 left-1/2 -translate-x-1/2 w-[800px] h-[500px] bg-brand-secondary/10 rounded-full mix-blend-screen filter blur-[200px] pointer-events-none" />

      <div className="container relative z-10 mx-auto px-6 lg:px-12 text-center">
        <motion.h1 
          initial={{ opacity: 0, y: 30 }} animate={{ opacity: 1, y: 0 }} transition={{ duration: 0.6 }}
          className="text-5xl md:text-7xl font-heading font-extrabold mb-6"
        >
          Pay Only For What You <span className="text-gradient">Use</span>
        </motion.h1>
        <motion.p 
          initial={{ opacity: 0, y: 30 }} animate={{ opacity: 1, y: 0 }} transition={{ duration: 0.6, delay: 0.1 }}
          className="text-lg md:text-xl text-muted-foreground max-w-3xl mx-auto mb-16"
        >
          No monthly subscriptions. No hidden fees. Add money to your wallet and pay the exact per-minute rate of the expert you choose.
        </motion.p>

        <div className="grid grid-cols-1 md:grid-cols-3 gap-8 max-w-6xl mx-auto mb-20 text-left">
          {/* Chat Tier */}
          <motion.div initial={{ opacity: 0, y: 20 }} whileInView={{ opacity: 1, y: 0 }} viewport={{ once: true }}>
            <div className="glass-panel rounded-3xl p-8 border-foreground/10 h-full flex flex-col">
              <h3 className="text-2xl font-bold text-foreground mb-2">Text Chat</h3>
              <p className="text-muted-foreground text-sm mb-6">Perfect for quick advice and anonymity.</p>
              <div className="mb-8">
                <span className="text-5xl font-extrabold text-foreground">₹5</span>
                <span className="text-muted-foreground">/min</span>
                <span className="block text-xs text-brand-success mt-1">Starting price</span>
              </div>
              <ul className="space-y-4 mb-8 flex-1">
                {["100% Anonymous", "Instant connection", "Share images & docs", "Session history saved"].map((feature, i) => (
                  <li key={i} className="flex items-center gap-3 text-sm text-secondary-foreground">
                    <Check className="w-5 h-5 text-brand-secondary" /> {feature}
                  </li>
                ))}
              </ul>
              <Button variant="outline" className="w-full">View Chat Experts</Button>
            </div>
          </motion.div>

          {/* Voice Tier */}
          <motion.div initial={{ opacity: 0, y: 20 }} whileInView={{ opacity: 1, y: 0 }} viewport={{ once: true }} transition={{ delay: 0.1 }}>
            <div className="glass-panel rounded-3xl p-8 border-brand-secondary/40 h-full flex flex-col relative transform md:-translate-y-4 shadow-[0_0_30px_rgba(88,59,191,0.2)]">
              <div className="absolute top-0 left-1/2 -translate-x-1/2 -translate-y-1/2 bg-brand-secondary text-foreground text-xs font-bold px-4 py-1 rounded-full uppercase tracking-wider">Most Popular</div>
              <h3 className="text-2xl font-bold text-foreground mb-2">Voice Call</h3>
              <p className="text-muted-foreground text-sm mb-6">Deep conversations, just like a phone call.</p>
              <div className="mb-8">
                <span className="text-5xl font-extrabold text-foreground">₹12</span>
                <span className="text-muted-foreground">/min</span>
                <span className="block text-xs text-brand-success mt-1">Starting price</span>
              </div>
              <ul className="space-y-4 mb-8 flex-1">
                {["Crystal clear VOIP", "Completely private", "No phone number shared", "In-call text chat"].map((feature, i) => (
                  <li key={i} className="flex items-center gap-3 text-sm text-secondary-foreground">
                    <Check className="w-5 h-5 text-brand-secondary" /> {feature}
                  </li>
                ))}
              </ul>
              <Button variant="primary" className="w-full">View Voice Experts</Button>
            </div>
          </motion.div>

          {/* Video Tier */}
          <motion.div initial={{ opacity: 0, y: 20 }} whileInView={{ opacity: 1, y: 0 }} viewport={{ once: true }} transition={{ delay: 0.2 }}>
            <div className="glass-panel rounded-3xl p-8 border-brand-accent/20 h-full flex flex-col">
              <h3 className="text-2xl font-bold text-foreground mb-2">Video Call</h3>
              <p className="text-muted-foreground text-sm mb-6">Face-to-face clinical or mentoring sessions.</p>
              <div className="mb-8">
                <span className="text-5xl font-extrabold text-foreground">₹20</span>
                <span className="text-muted-foreground">/min</span>
                <span className="block text-xs text-brand-success mt-1">Starting price</span>
              </div>
              <ul className="space-y-4 mb-8 flex-1">
                {["HD Video", "Body language analysis", "Screen sharing", "Clinical grade"].map((feature, i) => (
                  <li key={i} className="flex items-center gap-3 text-sm text-secondary-foreground">
                    <Check className="w-5 h-5 text-brand-accent" /> {feature}
                  </li>
                ))}
              </ul>
              <Button variant="outline" className="w-full">View Video Experts</Button>
            </div>
          </motion.div>
        </div>

        <div className="max-w-4xl mx-auto glass-panel rounded-3xl p-10 border-foreground/10 flex flex-col md:flex-row items-center justify-between gap-8 text-left">
          <div>
            <h3 className="text-2xl font-bold mb-2">Looking for B2B Enterprise Solutions?</h3>
            <p className="text-muted-foreground">We offer custom licensing and flat-rate monthly billing for hospitals and corporate HR teams.</p>
          </div>
          <Button variant="outline" className="shrink-0">Contact Sales</Button>
        </div>
      </div>
    </main>
  );
}
