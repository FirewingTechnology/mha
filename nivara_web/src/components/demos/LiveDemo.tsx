"use client";

import React, { useState, useEffect } from 'react';
import { motion, AnimatePresence } from 'framer-motion';
import { Phone, Video, MessageSquare, ShieldCheck, Wallet, ArrowRight, Star, Clock, Search, User } from 'lucide-react';
import { Button } from '@/components/ui/Button';

type DemoState = 'idle' | 'searching' | 'expert_found' | 'wallet_hold' | 'connecting' | 'active_call' | 'summary';

export function LiveDemo() {
  const [demoState, setDemoState] = useState<DemoState>('idle');
  const [minutes, setMinutes] = useState(0);

  useEffect(() => {
    let interval: NodeJS.Timeout;
    if (demoState === 'active_call') {
      interval = setInterval(() => {
        setMinutes((m) => {
          if (m >= 15) {
            setDemoState('summary');
            return m;
          }
          return m + 1;
        });
      }, 1000); // 1 second = 1 minute for demo purposes
    }
    return () => clearInterval(interval);
  }, [demoState]);

  const simulateFlow = () => {
    setDemoState('searching');
    setTimeout(() => setDemoState('expert_found'), 2000);
  };

  const startCall = () => {
    setDemoState('wallet_hold');
    setTimeout(() => setDemoState('connecting'), 2000);
    setTimeout(() => {
      setDemoState('active_call');
      setMinutes(0);
    }, 4000);
  };

  const endCall = () => {
    setDemoState('summary');
  };

  const resetDemo = () => {
    setDemoState('idle');
    setMinutes(0);
  };

  return (
    <div className="w-full max-w-4xl mx-auto glass-panel rounded-[3rem] border border-foreground/10 overflow-hidden relative min-h-[600px] flex items-center justify-center p-8">
      {/* Background Effects */}
      <div className="absolute inset-0 bg-[url('https://grainy-gradients.vercel.app/noise.svg')] opacity-10 mix-blend-overlay" />
      <div className="absolute top-1/4 left-1/4 w-96 h-96 bg-brand-secondary/20 blur-[100px] rounded-full mix-blend-screen pointer-events-none" />
      <div className="absolute bottom-1/4 right-1/4 w-96 h-96 bg-brand-accent/20 blur-[100px] rounded-full mix-blend-screen pointer-events-none" />

      <div className="relative z-10 w-full max-w-sm">
        <AnimatePresence mode="wait">
          
          {demoState === 'idle' && (
            <motion.div
              key="idle"
              initial={{ opacity: 0, y: 20 }}
              animate={{ opacity: 1, y: 0 }}
              exit={{ opacity: 0, y: -20 }}
              className="text-center"
            >
              <div className="w-20 h-20 rounded-full bg-foreground/5 border border-foreground/10 flex items-center justify-center mx-auto mb-8 relative">
                <div className="absolute inset-0 border border-brand-accent rounded-full animate-ping opacity-20" />
                <MessageSquare className="w-8 h-8 text-brand-accent" />
              </div>
              <h3 className="text-2xl font-bold text-foreground mb-4">Experience NIVARA Live</h3>
              <p className="text-muted-foreground mb-8">
                See how easy it is to find an expert and connect instantly with our Pay-Per-Minute engine.
              </p>
              <Button onClick={simulateFlow} variant="primary" size="lg" className="w-full">
                Start Interactive Demo
              </Button>
            </motion.div>
          )}

          {demoState === 'searching' && (
            <motion.div
              key="searching"
              initial={{ opacity: 0, scale: 0.9 }}
              animate={{ opacity: 1, scale: 1 }}
              exit={{ opacity: 0, scale: 1.1 }}
              className="flex flex-col items-center justify-center"
            >
              <div className="relative w-32 h-32 mb-8 flex items-center justify-center">
                <div className="absolute inset-0 border-2 border-brand-secondary/30 rounded-full animate-[spin_3s_linear_infinite]" />
                <div className="absolute inset-2 border-2 border-brand-accent/40 rounded-full animate-[spin_2s_linear_infinite_reverse]" />
                <div className="absolute inset-4 border-2 border-foreground/10 rounded-full animate-[spin_1.5s_linear_infinite]" />
                <Search className="w-8 h-8 text-brand-secondary animate-pulse" />
              </div>
              <h3 className="text-xl font-bold text-foreground mb-2">Scanning Global Network...</h3>
              <p className="text-muted-foreground text-sm">Matching with the best available clinical psychologists.</p>
            </motion.div>
          )}

          {demoState === 'expert_found' && (
            <motion.div
              key="expert_found"
              initial={{ opacity: 0, y: 20 }}
              animate={{ opacity: 1, y: 0 }}
              exit={{ opacity: 0, x: -100 }}
              className="bg-background border border-foreground/10 rounded-3xl p-6 shadow-2xl"
            >
              <div className="flex items-center gap-4 border-b border-foreground/10 pb-6 mb-6">
                <div className="relative">
                  <img src="https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?q=80&w=150&auto=format&fit=crop" className="w-16 h-16 rounded-full object-cover border-2 border-brand-secondary" alt="Expert" />
                  <div className="absolute bottom-0 right-0 w-4 h-4 bg-green-500 rounded-full border-2 border-background animate-pulse" />
                </div>
                <div>
                  <h3 className="font-bold text-foreground text-lg">Dr. Sarah Jenkins</h3>
                  <p className="text-muted-foreground text-sm">Clinical Psychologist • 12 Yrs Exp</p>
                  <div className="flex items-center gap-1 mt-1 text-xs font-bold text-yellow-400">
                    <Star className="w-3 h-3 fill-current" /> 4.9 (120 reviews)
                  </div>
                </div>
              </div>

              <div className="flex justify-between items-center mb-6 bg-foreground/5 p-4 rounded-xl border border-foreground/10">
                <span className="text-secondary-foreground">Consultation Fee</span>
                <span className="text-xl font-bold text-foreground">₹30<span className="text-xs text-muted-foreground">/min</span></span>
              </div>

              <div className="grid grid-cols-2 gap-3">
                <Button onClick={startCall} variant="primary" className="w-full gap-2">
                  <Phone className="w-4 h-4" /> Audio Call
                </Button>
                <Button onClick={startCall} variant="outline" className="w-full gap-2">
                  <Video className="w-4 h-4" /> Video Call
                </Button>
              </div>
            </motion.div>
          )}

          {demoState === 'wallet_hold' && (
            <motion.div
              key="wallet_hold"
              initial={{ opacity: 0, scale: 0.9 }}
              animate={{ opacity: 1, scale: 1 }}
              exit={{ opacity: 0, y: -20 }}
              className="text-center"
            >
              <div className="w-24 h-24 mx-auto mb-6 relative flex items-center justify-center">
                <motion.div animate={{ rotate: 360 }} transition={{ duration: 4, repeat: Infinity, ease: "linear" }} className="absolute inset-0 border-2 border-dashed border-blue-500/50 rounded-full" />
                <Wallet className="w-10 h-10 text-blue-400" />
              </div>
              <h3 className="text-xl font-bold text-foreground mb-2">Authorizing Wallet</h3>
              <p className="text-muted-foreground text-sm mb-6">Placing a temporary hold of ₹150 (5 mins minimum).</p>
              <div className="w-full bg-foreground/5 rounded-full h-1 overflow-hidden">
                <motion.div initial={{ width: "0%" }} animate={{ width: "100%" }} transition={{ duration: 1.8 }} className="h-full bg-blue-500" />
              </div>
            </motion.div>
          )}

          {demoState === 'connecting' && (
            <motion.div
              key="connecting"
              initial={{ opacity: 0 }}
              animate={{ opacity: 1 }}
              exit={{ opacity: 0 }}
              className="text-center"
            >
              <div className="flex justify-center items-center gap-6 mb-8">
                <div className="w-16 h-16 rounded-full bg-foreground/10 flex items-center justify-center overflow-hidden">
                  <User className="w-8 h-8 text-muted-foreground" />
                </div>
                <div className="flex gap-1">
                  {[0,1,2].map(i => (
                    <motion.div key={i} animate={{ y: [0, -10, 0] }} transition={{ duration: 0.6, repeat: Infinity, delay: i * 0.2 }} className="w-2 h-2 rounded-full bg-brand-secondary" />
                  ))}
                </div>
                <div className="w-16 h-16 rounded-full overflow-hidden border-2 border-brand-secondary">
                  <img src="https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?q=80&w=150&auto=format&fit=crop" className="w-full h-full object-cover" alt="Expert" />
                </div>
              </div>
              <h3 className="text-xl font-bold text-foreground mb-2">Connecting...</h3>
              <p className="text-brand-success text-sm flex items-center justify-center gap-1"><ShieldCheck className="w-4 h-4" /> End-to-end Encrypted</p>
            </motion.div>
          )}

          {demoState === 'active_call' && (
            <motion.div
              key="active_call"
              initial={{ opacity: 0, scale: 0.95 }}
              animate={{ opacity: 1, scale: 1 }}
              exit={{ opacity: 0, scale: 0.95 }}
              className="bg-background rounded-3xl overflow-hidden border border-foreground/10 shadow-2xl relative"
            >
              {/* Fake Video Feed Background */}
              <div className="h-72 bg-slate-900 relative">
                <img src="https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?q=80&w=600&auto=format&fit=crop" className="w-full h-full object-cover opacity-60" alt="Video Feed" />
                
                {/* PIP */}
                <div className="absolute bottom-4 right-4 w-24 h-32 bg-background rounded-xl border border-foreground/20 overflow-hidden">
                  <div className="w-full h-full flex items-center justify-center bg-slate-800"><User className="text-muted-foreground" /></div>
                </div>

                {/* Status Bar */}
                <div className="absolute top-4 left-4 right-4 flex justify-between items-center">
                  <div className="bg-background/50 backdrop-blur px-3 py-1 rounded-full border border-foreground/10 flex items-center gap-2">
                    <div className="w-2 h-2 bg-red-500 rounded-full animate-pulse" />
                    <span className="text-foreground text-xs font-mono">{String(Math.floor(minutes / 60)).padStart(2, '0')}:{String(minutes % 60).padStart(2, '0')}</span>
                  </div>
                  <div className="bg-background/50 backdrop-blur px-3 py-1 rounded-full border border-foreground/10 text-foreground text-xs font-bold">
                    - ₹{minutes * 30}
                  </div>
                </div>
              </div>

              <div className="p-6 flex justify-center gap-4 bg-gradient-to-t from-black to-transparent absolute bottom-0 inset-x-0 pt-20">
                <button className="w-12 h-12 rounded-full bg-foreground/10 border border-foreground/20 flex items-center justify-center text-foreground hover:bg-foreground/20 transition-colors">
                  <Video className="w-5 h-5" />
                </button>
                <button onClick={endCall} className="w-12 h-12 rounded-full bg-red-500 hover:bg-red-600 flex items-center justify-center text-foreground transition-colors shadow-lg shadow-red-500/50">
                  <Phone className="w-5 h-5 rotate-[135deg]" />
                </button>
              </div>
            </motion.div>
          )}

          {demoState === 'summary' && (
            <motion.div
              key="summary"
              initial={{ opacity: 0, y: 20 }}
              animate={{ opacity: 1, y: 0 }}
              exit={{ opacity: 0 }}
              className="bg-background border border-brand-success/30 rounded-3xl p-8 shadow-2xl text-center relative overflow-hidden"
            >
              <div className="absolute inset-0 bg-brand-success/5" />
              <div className="relative z-10">
                <div className="w-16 h-16 rounded-full bg-brand-success/20 flex items-center justify-center mx-auto mb-6 text-brand-success">
                  <ShieldCheck className="w-8 h-8" />
                </div>
                <h3 className="text-2xl font-bold text-foreground mb-2">Session Complete</h3>
                <p className="text-muted-foreground text-sm mb-8">Your conversation was entirely private and secure.</p>
                
                <div className="bg-foreground/5 rounded-2xl p-6 mb-8 border border-foreground/10">
                  <div className="flex justify-between items-center mb-4">
                    <span className="text-muted-foreground">Duration</span>
                    <span className="text-foreground font-bold">{minutes} mins</span>
                  </div>
                  <div className="flex justify-between items-center mb-4">
                    <span className="text-muted-foreground">Rate</span>
                    <span className="text-foreground font-bold">₹30 / min</span>
                  </div>
                  <div className="h-px bg-foreground/10 w-full mb-4" />
                  <div className="flex justify-between items-center">
                    <span className="text-foreground font-bold">Total Deducted</span>
                    <span className="text-2xl font-bold text-brand-accent">₹{minutes * 30}</span>
                  </div>
                </div>

                <Button onClick={resetDemo} variant="outline" className="w-full">End Demo</Button>
              </div>
            </motion.div>
          )}

        </AnimatePresence>
      </div>
    </div>
  );
}
