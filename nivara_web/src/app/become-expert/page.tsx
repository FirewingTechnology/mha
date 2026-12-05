"use client";

import React, { useState } from 'react';
import { motion } from 'framer-motion';
import { ShieldCheck, CheckCircle2, TrendingUp, IndianRupee, PieChart, Users, ChevronRight, FileText } from 'lucide-react';
import { Button } from '@/components/ui/Button';

const timelineSteps = [
  { title: "Registration", desc: "Create your profile with basic details and professional background.", icon: FileText },
  { title: "KYC & Verification", desc: "Upload your educational certificates, ID proof, and specialized licenses.", icon: ShieldCheck },
  { title: "Interview", desc: "A brief video call with our clinical board to verify expertise.", icon: Users },
  { title: "Approval & Onboarding", desc: "Get trained on the platform dashboard and best practices.", icon: CheckCircle2 },
  { title: "Go Live & Earn", desc: "Set your availability, receive calls, and get settled weekly.", icon: TrendingUp },
];

export default function BecomeExpertPage() {
  const [hours, setHours] = useState(4);
  const [rate, setRate] = useState(20);
  const [days, setDays] = useState(20);

  const calculateEarnings = () => {
    const minsPerMonth = hours * 60 * days;
    const gross = minsPerMonth * rate;
    const net = gross * 0.8; // Assuming 20% platform commission
    return new Intl.NumberFormat('en-IN', { style: 'currency', currency: 'INR', maximumFractionDigits: 0 }).format(net);
  };

  return (
    <div className="min-h-screen pt-32 pb-24 px-6 lg:px-12 relative overflow-hidden">
      
      {/* Background Glow */}
      <div className="absolute top-1/4 -left-64 w-96 h-96 bg-brand-secondary/30 rounded-full blur-[120px] pointer-events-none" />
      <div className="absolute bottom-1/4 -right-64 w-96 h-96 bg-brand-accent/30 rounded-full blur-[120px] pointer-events-none" />

      {/* Hero */}
      <div className="max-w-4xl mx-auto text-center mb-24 relative z-10">
        <div className="inline-flex items-center gap-2 px-3 py-1 rounded-full bg-brand-secondary/10 border border-brand-secondary/20 text-brand-accent text-sm font-semibold mb-6">
          <TrendingUp className="w-4 h-4" /> Join India&apos;s fastest growing network
        </div>
        <h1 className="text-4xl md:text-7xl font-heading font-bold mb-6 text-foreground leading-tight">
          Turn your expertise into <span className="text-gradient">impact & income.</span>
        </h1>
        <p className="text-xl text-muted-foreground mb-10 max-w-2xl mx-auto">
          No marketing costs. No clinic rent. Just you, your phone, and millions of users seeking your help globally.
        </p>
        <div className="flex flex-col sm:flex-row gap-4 justify-center">
          <Button variant="primary" size="lg" className="px-8 text-lg">Apply Now</Button>
          <Button variant="outline" size="lg" className="px-8 text-lg">View Requirements</Button>
        </div>
      </div>

      <div className="max-w-7xl mx-auto grid grid-cols-1 lg:grid-cols-2 gap-20 relative z-10 mb-32">
        
        {/* Animated Timeline */}
        <div>
          <h2 className="text-3xl font-bold text-foreground mb-12">The Onboarding Journey</h2>
          <div className="space-y-8 relative before:absolute before:inset-0 before:ml-[19px] before:-translate-x-px md:before:mx-auto md:before:translate-x-0 before:h-full before:w-0.5 before:bg-gradient-to-b before:from-brand-secondary before:via-brand-accent before:to-transparent">
            {timelineSteps.map((step, index) => {
              const Icon = step.icon;
              return (
                <motion.div 
                  key={index}
                  initial={{ opacity: 0, x: -20 }}
                  whileInView={{ opacity: 1, x: 0 }}
                  viewport={{ once: true, margin: "-50px" }}
                  transition={{ duration: 0.5, delay: index * 0.1 }}
                  className="relative flex items-center justify-between md:justify-normal md:odd:flex-row-reverse group is-active"
                >
                  <div className="flex items-center justify-center w-10 h-10 rounded-full border-4 border-background bg-brand-secondary text-foreground shrink-0 md:order-1 md:group-odd:-translate-x-1/2 md:group-even:translate-x-1/2 shadow-lg z-10">
                    <Icon className="w-4 h-4" />
                  </div>
                  
                  <div className="w-[calc(100%-4rem)] md:w-[calc(50%-2.5rem)] glass-panel p-6 rounded-2xl group-hover:border-brand-secondary/50 transition-colors">
                    <h3 className="font-bold text-foreground text-lg mb-1">{step.title}</h3>
                    <p className="text-muted-foreground text-sm">{step.desc}</p>
                  </div>
                </motion.div>
              );
            })}
          </div>
        </div>

        {/* Income Calculator */}
        <div className="lg:pl-10">
          <div className="sticky top-32">
            <h2 className="text-3xl font-bold text-foreground mb-6">Calculate Your Potential</h2>
            <p className="text-muted-foreground mb-10">See how much you could earn on NIVARA. You have full control over your per-minute rate and working hours.</p>
            
            <div className="glass-panel p-8 rounded-3xl border border-brand-secondary/30 relative overflow-hidden">
              <div className="absolute top-0 right-0 w-32 h-32 bg-brand-secondary/20 rounded-full blur-3xl" />
              
              <div className="space-y-8 relative z-10">
                <div>
                  <div className="flex justify-between text-foreground font-medium mb-4">
                    <label>Hours per day</label>
                    <span>{hours} hrs</span>
                  </div>
                  <input type="range" min="1" max="12" value={hours} onChange={(e) => setHours(Number(e.target.value))} className="w-full accent-brand-secondary" />
                </div>
                
                <div>
                  <div className="flex justify-between text-foreground font-medium mb-4">
                    <label>Days per month</label>
                    <span>{days} days</span>
                  </div>
                  <input type="range" min="1" max="30" value={days} onChange={(e) => setDays(Number(e.target.value))} className="w-full accent-brand-secondary" />
                </div>

                <div>
                  <div className="flex justify-between text-foreground font-medium mb-4">
                    <label>Your Rate (per minute)</label>
                    <span>₹{rate}/min</span>
                  </div>
                  <input type="range" min="5" max="100" step="5" value={rate} onChange={(e) => setRate(Number(e.target.value))} className="w-full accent-brand-secondary" />
                </div>
                
                <div className="pt-8 border-t border-foreground/10">
                  <p className="text-muted-foreground text-sm mb-2 uppercase tracking-wider font-bold">Estimated Monthly Net Income</p>
                  <div className="text-5xl font-bold text-transparent bg-clip-text bg-gradient-to-r from-brand-secondary to-brand-accent">
                    {calculateEarnings()}
                  </div>
                  <p className="text-xs text-muted-foreground mt-2">*Calculation assumes 80% utilization during active hours and deducts 20% platform commission.</p>
                </div>
              </div>
            </div>
          </div>
        </div>

      </div>

      {/* Benefits Grid */}
      <div className="max-w-7xl mx-auto mb-32">
        <h2 className="text-3xl font-bold text-foreground mb-12 text-center">Why Top Experts Choose NIVARA</h2>
        <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
          <div className="glass-panel p-8 rounded-3xl group hover:-translate-y-2 transition-transform duration-300">
            <div className="w-14 h-14 bg-brand-secondary/20 rounded-2xl flex items-center justify-center mb-6 text-brand-secondary group-hover:scale-110 transition-transform">
              <IndianRupee className="w-6 h-6" />
            </div>
            <h3 className="text-xl font-bold text-foreground mb-3">Weekly Settlements</h3>
            <p className="text-muted-foreground">Get your earnings deposited directly into your bank account every week without fail.</p>
          </div>
          
          <div className="glass-panel p-8 rounded-3xl group hover:-translate-y-2 transition-transform duration-300">
            <div className="w-14 h-14 bg-brand-accent/20 rounded-2xl flex items-center justify-center mb-6 text-brand-accent group-hover:scale-110 transition-transform">
              <PieChart className="w-6 h-6" />
            </div>
            <h3 className="text-xl font-bold text-foreground mb-3">Advanced Analytics</h3>
            <p className="text-muted-foreground">Track your calls, ratings, revenue, and profile views through a premium dashboard.</p>
          </div>
          
          <div className="glass-panel p-8 rounded-3xl group hover:-translate-y-2 transition-transform duration-300">
            <div className="w-14 h-14 bg-blue-500/20 rounded-2xl flex items-center justify-center mb-6 text-blue-400 group-hover:scale-110 transition-transform">
              <Users className="w-6 h-6" />
            </div>
            <h3 className="text-xl font-bold text-foreground mb-3">Global Reach</h3>
            <p className="text-muted-foreground">Consult with users across the globe. Language and region filters connect you with the right people.</p>
          </div>
        </div>
      </div>

    </div>
  );
}
