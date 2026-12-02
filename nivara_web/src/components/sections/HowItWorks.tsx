"use client";

import React from 'react';
import { motion } from 'framer-motion';
import { Star } from 'lucide-react';

const steps = [
  {
    num: "1",
    title: "Create Account",
    description: "Sign up in 30 seconds and verify your identity",
    color: "bg-green-500",
    border: "border-green-500/30"
  },
  {
    num: "2",
    title: "Add Money",
    description: "Add money to your wallet securely",
    color: "bg-blue-500",
    border: "border-blue-500/30"
  },
  {
    num: "3",
    title: "Find Expert",
    description: "Browse experts or get AI recommendations",
    color: "bg-purple-500",
    border: "border-purple-500/30"
  },
  {
    num: "4",
    title: "Start Session",
    description: "Chat, Voice or Video. Pay per minute",
    color: "bg-red-500",
    border: "border-red-500/30"
  },
  {
    num: "5",
    title: "Rate & Continue",
    description: "Rate the session and continue your journey",
    color: "bg-orange-500",
    border: "border-orange-500/30"
  }
];

export function HowItWorks() {
  return (
    <section id="how-it-works" className="py-24 relative z-10 border-t border-foreground/5 bg-background overflow-hidden">
      <div className="absolute inset-0 bg-[linear-gradient(to_right,#80808012_1px,transparent_1px),linear-gradient(to_bottom,#80808012_1px,transparent_1px)] bg-[size:24px_24px] [mask-image:radial-gradient(ellipse_60%_50%_at_50%_0%,#000_70%,transparent_100%)] dark:opacity-20 pointer-events-none"></div>
      <div className="container relative z-10 mx-auto px-6 lg:px-12">
        <div className="text-center mb-16">
          <div className="inline-flex items-center gap-2 px-3 py-1 rounded-full border border-foreground/10 bg-foreground/5 mb-6">
            <Star className="w-3 h-3 text-brand-secondary fill-brand-secondary" />
            <span className="text-[10px] font-bold tracking-wider text-muted-foreground uppercase">Simple. Fast. Effective.</span>
          </div>
          <h2 className="text-4xl md:text-5xl font-heading font-bold mb-4">
            How <span className="text-brand-accent">NIVARA</span> Works
          </h2>
        </div>

        <div className="relative flex flex-col lg:flex-row items-stretch justify-between gap-4 lg:gap-2 max-w-6xl mx-auto">
          {steps.map((step, index) => (
            <React.Fragment key={index}>
              <motion.div
                initial={{ opacity: 0, y: 20 }}
                whileInView={{ opacity: 1, y: 0 }}
                viewport={{ once: true, margin: "-50px" }}
                transition={{ duration: 0.5, delay: index * 0.15 }}
                className={`relative flex-1 glass-panel rounded-2xl p-6 pt-10 border ${step.border} group hover:shadow-[0_0_20px_rgba(255,255,255,0.1)] transition-all`}
              >
                {/* Number Badge */}
                <div className={`absolute -top-5 left-6 w-10 h-10 rounded-xl ${step.color} border border-white/20 flex items-center justify-center text-lg font-bold text-white shadow-lg shadow-${step.color.split('-')[1]}-500/30`}>
                  {step.num}
                </div>

                <h3 className="text-lg font-bold text-foreground mb-2">{step.title}</h3>
                <p className="text-xs text-muted-foreground leading-relaxed">
                  {step.description}
                </p>
              </motion.div>

              {/* Arrow Connector (hide on mobile, show on lg) */}
              {index < steps.length - 1 && (
                <div className="hidden lg:flex items-center justify-center w-12 shrink-0">
                  <svg width="40" height="20" viewBox="0 0 40 20" fill="none" xmlns="http://www.w3.org/2000/svg" className="text-slate-600">
                    <path d="M0 10 Q 20 20 35 10" stroke="currentColor" strokeWidth="1.5" strokeDasharray="4 4" fill="none" strokeLinecap="round" />
                    <path d="M35 10 L 30 5 M 35 10 L 30 15" stroke="currentColor" strokeWidth="1.5" fill="none" strokeLinecap="round" strokeLinejoin="round" />
                  </svg>
                </div>
              )}
            </React.Fragment>
          ))}
        </div>
      </div>
    </section>
  );
}
