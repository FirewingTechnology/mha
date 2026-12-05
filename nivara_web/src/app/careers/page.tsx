"use client";

import React from 'react';
import { motion } from 'framer-motion';
import { Users, Globe2, Zap, Target, ArrowRight } from 'lucide-react';
import { Button } from '@/components/ui/Button';

const openPositions = [
  { id: 1, title: "Senior AI Engineer", dept: "Engineering", location: "Remote (Global)", type: "Full-time" },
  { id: 2, title: "Clinical Director", dept: "Medical", location: "Mumbai, India", type: "Full-time" },
  { id: 3, title: "Product Designer (UI/UX)", dept: "Design", location: "Remote (Global)", type: "Full-time" },
  { id: 4, title: "Enterprise Account Executive", dept: "Sales", location: "London, UK", type: "Full-time" }
];

export default function CareersPage() {
  return (
    <div className="min-h-screen pt-32 pb-24 px-6 lg:px-12 relative overflow-hidden">
      
      <div className="absolute top-0 right-0 w-[800px] h-[800px] bg-brand-secondary/10 blur-[150px] rounded-full mix-blend-screen pointer-events-none" />

      {/* Hero */}
      <div className="max-w-4xl mx-auto text-center mb-32 relative z-10">
        <h1 className="text-4xl md:text-7xl font-heading font-extrabold mb-8 text-foreground leading-tight">
          Help us build a <span className="text-gradient">happier</span> world.
        </h1>
        <p className="text-xl text-muted-foreground max-w-2xl mx-auto mb-10">
          We&apos;re a team of engineers, clinicians, and designers working to make premium mental healthcare accessible to 8 billion people.
        </p>
        <Button variant="primary" size="lg" className="px-10">View Open Roles</Button>
      </div>

      {/* Culture/Values */}
      <div className="max-w-7xl mx-auto grid grid-cols-1 md:grid-cols-2 gap-8 mb-32 relative z-10">
        <div className="glass-panel p-10 md:p-16 rounded-[3rem] border border-foreground/10 relative overflow-hidden group">
          <div className="absolute inset-0 bg-gradient-to-tr from-brand-secondary/20 to-transparent opacity-0 group-hover:opacity-100 transition-opacity duration-500" />
          <Globe2 className="w-12 h-12 text-brand-secondary mb-8 relative z-10" />
          <h2 className="text-3xl font-bold text-foreground mb-4 relative z-10">Remote-First Culture</h2>
          <p className="text-muted-foreground text-lg relative z-10">Work from anywhere. We believe talent is distributed globally and empower our team to work in environments where they thrive.</p>
        </div>
        <div className="glass-panel p-10 md:p-16 rounded-[3rem] border border-foreground/10 relative overflow-hidden group">
          <div className="absolute inset-0 bg-gradient-to-tr from-brand-accent/20 to-transparent opacity-0 group-hover:opacity-100 transition-opacity duration-500" />
          <Target className="w-12 h-12 text-brand-accent mb-8 relative z-10" />
          <h2 className="text-3xl font-bold text-foreground mb-4 relative z-10">Mission Driven</h2>
          <p className="text-muted-foreground text-lg relative z-10">Every line of code you write and every design you create directly impacts someone&apos;s mental well-being in a positive way.</p>
        </div>
      </div>

      {/* Open Positions */}
      <div className="max-w-5xl mx-auto relative z-10">
        <div className="flex items-end justify-between mb-10">
          <div>
            <h2 className="text-3xl font-bold text-foreground mb-2">Open Positions</h2>
            <p className="text-muted-foreground">Join our rapidly growing team.</p>
          </div>
          <select className="bg-foreground/5 border border-foreground/10 rounded-xl px-4 py-2 text-foreground focus:outline-none focus:border-brand-secondary transition-colors appearance-none hidden sm:block">
            <option>All Departments</option>
            <option>Engineering</option>
            <option>Design</option>
            <option>Medical</option>
            <option>Sales</option>
          </select>
        </div>

        <div className="space-y-4">
          {openPositions.map((job) => (
            <div key={job.id} className="glass-panel p-6 md:p-8 rounded-2xl border border-foreground/10 hover:border-brand-secondary/50 hover:bg-foreground/5 transition-all group flex flex-col md:flex-row md:items-center justify-between gap-6 cursor-pointer">
              <div>
                <h3 className="text-xl font-bold text-foreground mb-2 group-hover:text-brand-secondary transition-colors">{job.title}</h3>
                <div className="flex items-center gap-4 text-sm text-muted-foreground">
                  <span className="font-medium text-brand-accent">{job.dept}</span>
                  <div className="w-1 h-1 rounded-full bg-foreground/20" />
                  <span>{job.location}</span>
                  <div className="w-1 h-1 rounded-full bg-foreground/20" />
                  <span>{job.type}</span>
                </div>
              </div>
              <Button variant="outline" className="shrink-0 gap-2">Apply Now <ArrowRight className="w-4 h-4" /></Button>
            </div>
          ))}
        </div>
      </div>

    </div>
  );
}
