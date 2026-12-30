"use client";

import React from 'react';
import { motion } from 'framer-motion';
import { Wallet, Search, Phone, Star, ShieldCheck, HeartPulse, CheckCircle2 } from 'lucide-react';
import { Button } from '@/components/ui/Button';
import Link from 'next/link';

export default function UsersPage() {
  return (
    <div className="min-h-screen pt-32 pb-24 px-6 lg:px-12">
      
      {/* Hero Section */}
      <div className="max-w-6xl mx-auto grid grid-cols-1 lg:grid-cols-2 gap-16 items-center mb-32">
        <div className="order-2 lg:order-1 relative">
          <div className="absolute inset-0 bg-brand-secondary/20 blur-3xl rounded-full" />
          <div className="glass-panel p-8 rounded-3xl relative z-10 border border-brand-secondary/30">
            <img src="https://images.unsplash.com/photo-1600880292203-757bb62b4baf?q=80&w=800&auto=format&fit=crop" alt="User App" className="w-full h-auto rounded-2xl mb-6 shadow-2xl" />
            <div className="absolute -right-6 top-1/4 bg-background border border-foreground/10 p-4 rounded-xl shadow-xl flex items-center gap-4 animate-bounce" style={{ animationDuration: '3s' }}>
              <div className="w-10 h-10 rounded-full bg-green-500/20 flex items-center justify-center">
                <Phone className="w-5 h-5 text-green-500" />
              </div>
              <div>
                <p className="text-foreground font-bold text-sm">Call Connected</p>
                <p className="text-muted-foreground text-xs">Dr. Ananya Sharma</p>
              </div>
            </div>
          </div>
        </div>
        
        <div className="order-1 lg:order-2">
          <div className="inline-flex items-center gap-2 px-3 py-1 rounded-full bg-brand-secondary/10 border border-brand-secondary/20 text-brand-accent text-sm font-semibold mb-6">
            <HeartPulse className="w-4 h-4" /> For Users
          </div>
          <h1 className="text-4xl md:text-6xl font-heading font-bold mb-6 text-foreground leading-tight">
            Healing is now just a <span className="text-gradient">tap away.</span>
          </h1>
          <p className="text-lg text-muted-foreground mb-8 leading-relaxed">
            NIVARA connects you to verified mental health professionals instantly. No waiting rooms. No appointments. Just open the app and talk.
          </p>
          <div className="flex flex-col sm:flex-row gap-4">
            <Link href="/experts">
              <Button variant="primary" size="lg" className="w-full sm:w-auto px-8">Find an Expert</Button>
            </Link>
            <Link href="/download">
              <Button variant="outline" size="lg" className="w-full sm:w-auto px-8">Download App</Button>
            </Link>
          </div>
        </div>
      </div>

      {/* How it Works / Wallet Explanation */}
      <div className="max-w-7xl mx-auto mb-32">
        <div className="text-center mb-16">
          <h2 className="text-3xl md:text-5xl font-heading font-bold mb-4 text-foreground">How NIVARA Works</h2>
          <p className="text-muted-foreground text-lg">The simplest way to get professional help.</p>
        </div>

        <div className="grid grid-cols-1 md:grid-cols-4 gap-8">
          {[
            {
              icon: Wallet,
              title: "Recharge Wallet",
              desc: "Add money to your NIVARA wallet using UPI, Cards, or Net Banking. Your balance never expires.",
              color: "text-blue-400",
              bg: "bg-blue-400/10"
            },
            {
              icon: Search,
              title: "Choose Expert",
              desc: "Filter by language, category, or price. Read reviews and check availability instantly.",
              color: "text-brand-accent",
              bg: "bg-brand-accent/10"
            },
            {
              icon: Phone,
              title: "Start Session",
              desc: "Initiate a chat, voice, or video call. Money is deducted per minute only while connected.",
              color: "text-green-400",
              bg: "bg-green-400/10"
            },
            {
              icon: ShieldCheck,
              title: "100% Private",
              desc: "All calls and chats are end-to-end encrypted. We maintain strict confidentiality.",
              color: "text-purple-400",
              bg: "bg-purple-400/10"
            }
          ].map((feature, i) => (
            <motion.div 
              key={i}
              initial={{ opacity: 0, y: 20 }}
              whileInView={{ opacity: 1, y: 0 }}
              viewport={{ once: true }}
              transition={{ delay: i * 0.1 }}
              className="glass-panel p-8 rounded-3xl text-center flex flex-col items-center hover:-translate-y-2 transition-transform"
            >
              <div className={`w-16 h-16 rounded-full flex items-center justify-center mb-6 ${feature.bg} ${feature.color}`}>
                <feature.icon className="w-8 h-8" />
              </div>
              <h3 className="text-xl font-bold text-foreground mb-3">{feature.title}</h3>
              <p className="text-muted-foreground text-sm">{feature.desc}</p>
            </motion.div>
          ))}
        </div>
      </div>

      {/* Pay Per Minute Highlight */}
      <div className="max-w-5xl mx-auto glass-panel p-10 md:p-16 rounded-[3rem] border border-brand-secondary/30 relative overflow-hidden text-center">
        <div className="absolute inset-0 bg-gradient-to-br from-brand-secondary/20 to-transparent" />
        <div className="relative z-10">
          <h2 className="text-3xl md:text-5xl font-heading font-bold text-foreground mb-6">The &ldquo;Pay Per Minute&rdquo; Advantage</h2>
          <p className="text-lg text-secondary-foreground max-w-2xl mx-auto mb-10">
            Why pay ₹2000 for a 1-hour session when you only need to talk for 15 minutes? 
            On NIVARA, if an expert charges ₹20/min and you talk for 15 mins, you only pay ₹300.
          </p>
          <div className="flex flex-wrap justify-center gap-6">
            <div className="flex items-center gap-2 bg-foreground/10 px-6 py-3 rounded-full border border-foreground/20">
              <CheckCircle2 className="w-5 h-5 text-brand-accent" /> <span className="text-foreground font-medium">No minimum time</span>
            </div>
            <div className="flex items-center gap-2 bg-foreground/10 px-6 py-3 rounded-full border border-foreground/20">
              <CheckCircle2 className="w-5 h-5 text-brand-accent" /> <span className="text-foreground font-medium">No cancellation fees</span>
            </div>
            <div className="flex items-center gap-2 bg-foreground/10 px-6 py-3 rounded-full border border-foreground/20">
              <CheckCircle2 className="w-5 h-5 text-brand-accent" /> <span className="text-foreground font-medium">Instant refunds on drop</span>
            </div>
          </div>
        </div>
      </div>
      
    </div>
  );
}
