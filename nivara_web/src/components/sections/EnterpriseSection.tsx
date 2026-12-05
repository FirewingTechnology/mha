"use client";

import React from 'react';
import { motion } from 'framer-motion';
import { Button } from '../ui/Button';
import { Building2, TrendingUp, ShieldCheck } from 'lucide-react';

export function EnterpriseSection() {
  return (
    <section className="py-32 relative bg-background border-t border-foreground/5 overflow-hidden">
      {/* Abstract Background */}
      <div className="absolute top-0 right-0 w-1/2 h-full bg-gradient-to-l from-brand-secondary/10 to-transparent pointer-events-none" />
      <div className="absolute bottom-0 left-0 w-full h-1/2 bg-gradient-to-t from-brand-accent/5 to-transparent pointer-events-none" />
      
      <div className="container relative z-10 mx-auto px-6 lg:px-12">
        <div className="grid grid-cols-1 lg:grid-cols-2 gap-16 items-center">
          
          <div className="relative z-20 pr-4 lg:pr-8">
            <div className="inline-flex items-center justify-center px-4 py-1.5 rounded-full border border-foreground/10 bg-foreground/5 mb-6">
              <span className="text-xs font-semibold tracking-wider text-secondary-foreground uppercase">Enterprise Solutions</span>
            </div>
            
            <h2 className="text-4xl md:text-5xl lg:text-6xl font-heading font-bold mb-6 text-foreground leading-tight">
              Scale Your <span className="text-gradient">Organization&apos;s</span> Well-being
            </h2>
            
            <p className="text-lg text-muted-foreground mb-10 max-w-xl">
              Partner with NIVARA to provide world-class mental health support for your employees, students, or patients. Comprehensive analytics, dedicated support, and scalable infrastructure.
            </p>
            
            <div className="space-y-6 mb-12">
              <div className="flex items-start gap-4">
                <div className="w-12 h-12 rounded-xl bg-brand-secondary/20 flex items-center justify-center border border-brand-secondary/30 shrink-0">
                  <Building2 className="w-6 h-6 text-brand-secondary" />
                </div>
                <div>
                  <h4 className="text-xl font-bold text-foreground mb-1">Corporate Wellness</h4>
                  <p className="text-muted-foreground text-sm">Reduce burnout and improve productivity with tailored employee assistance programs (EAP).</p>
                </div>
              </div>
              
              <div className="flex items-start gap-4">
                <div className="w-12 h-12 rounded-xl bg-brand-accent/20 flex items-center justify-center border border-brand-accent/30 shrink-0">
                  <TrendingUp className="w-6 h-6 text-brand-accent" />
                </div>
                <div>
                  <h4 className="text-xl font-bold text-foreground mb-1">Investor Relations</h4>
                  <p className="text-muted-foreground text-sm">Join us in building a $100B+ mental health ecosystem. Profitable unit economics and exponential growth.</p>
                </div>
              </div>
              
              <div className="flex items-start gap-4">
                <div className="w-12 h-12 rounded-xl bg-brand-success/20 flex items-center justify-center border border-brand-success/30 shrink-0">
                  <ShieldCheck className="w-6 h-6 text-brand-success" />
                </div>
                <div>
                  <h4 className="text-xl font-bold text-foreground mb-1">Enterprise Grade Security</h4>
                  <p className="text-muted-foreground text-sm">HIPAA & GDPR ready. End-to-end encryption, regular audits, and strict data privacy controls.</p>
                </div>
              </div>
            </div>
            
            <div className="flex flex-wrap items-center gap-4">
              <Button variant="primary" size="lg">
                Book a Demo
              </Button>
              <Button variant="outline" size="lg">
                View Investor Deck
              </Button>
            </div>
          </div>
          
          <div className="relative h-[600px] hidden lg:block">
            {/* Abstract 3D Dashboard representation */}
            <motion.div
              initial={{ opacity: 0, x: 50 }}
              whileInView={{ opacity: 1, x: 0 }}
              viewport={{ once: true }}
              transition={{ duration: 0.8 }}
              className="absolute right-0 top-10 w-[120%] glass-panel rounded-2xl border-foreground/10 p-6 shadow-2xl rotate-y-[-10deg] rotate-x-[5deg] transform-gpu"
              style={{ perspective: "1000px" }}
            >
              <div className="flex items-center justify-between mb-8 border-b border-foreground/10 pb-4">
                <div className="flex items-center gap-3">
                  <div className="w-8 h-8 rounded bg-brand-secondary/20 flex items-center justify-center"><Building2 className="w-4 h-4 text-brand-secondary" /></div>
                  <div>
                    <h5 className="text-sm font-bold text-foreground">Acme Corp Dashboard</h5>
                    <p className="text-[10px] text-muted-foreground">Enterprise Wellness Plan</p>
                  </div>
                </div>
                <div className="px-3 py-1 bg-green-500/20 text-green-400 text-xs rounded-full border border-green-500/30">Active</div>
              </div>
              
              <div className="grid grid-cols-2 gap-4 mb-6">
                <div className="bg-foreground/5 rounded-xl p-4 border border-foreground/5">
                  <p className="text-xs text-muted-foreground mb-1">Employee Usage</p>
                  <p className="text-2xl font-bold text-foreground">78%</p>
                  <div className="w-full bg-foreground/10 h-1.5 mt-3 rounded-full overflow-hidden">
                    <div className="bg-brand-secondary h-full w-[78%]" />
                  </div>
                </div>
                <div className="bg-foreground/5 rounded-xl p-4 border border-foreground/5">
                  <p className="text-xs text-muted-foreground mb-1">Avg Response Time</p>
                  <p className="text-2xl font-bold text-foreground">30s</p>
                  <div className="mt-2 flex items-center gap-1">
                    <TrendingUp className="w-3 h-3 text-brand-success" />
                    <span className="text-[10px] text-brand-success">Faster than avg</span>
                  </div>
                </div>
              </div>
              
              <div className="bg-foreground/5 rounded-xl p-4 border border-foreground/5 h-40 flex items-end gap-2">
                {/* Fake Chart */}
                {[40, 65, 45, 80, 55, 90, 75, 100].map((h, i) => (
                  <motion.div 
                    key={i}
                    initial={{ height: 0 }}
                    whileInView={{ height: `${h}%` }}
                    viewport={{ once: true }}
                    transition={{ duration: 1, delay: i * 0.1 }}
                    className="flex-1 bg-gradient-to-t from-brand-secondary/20 to-brand-secondary rounded-t-sm"
                  />
                ))}
              </div>
            </motion.div>
          </div>
          
        </div>
      </div>
    </section>
  );
}
