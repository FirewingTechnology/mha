"use client";

import { BookOpen, FileText, Download, BarChart2, Search } from "lucide-react";
import { GlassCard } from "@/components/ui/GlassCard";

export default function ResourcesPage() {
  return (
    <main className="min-h-screen pt-24 pb-16 px-6 lg:px-12 bg-[#05050A]">
      <div className="max-w-7xl mx-auto">
        <div className="text-center mb-16">
          <h1 className="text-4xl md:text-5xl font-heading font-bold mb-6 text-foreground">
            Resource <span className="text-gradient">Center</span>
          </h1>
          <p className="text-xl text-muted-foreground max-w-2xl mx-auto">
            Clinical research, case studies, and whitepapers on the impact of digital mental healthcare.
          </p>
        </div>

        <div className="max-w-2xl mx-auto mb-16 relative">
          <Search className="absolute left-4 top-1/2 -translate-y-1/2 w-5 h-5 text-muted-foreground" />
          <input 
            type="text" 
            placeholder="Search resources, topics, or authors..." 
            className="w-full bg-foreground/5 border border-foreground/10 rounded-full py-4 pl-12 pr-6 text-foreground focus:outline-none focus:border-brand-accent transition-colors"
          />
        </div>

        <div className="grid lg:grid-cols-3 gap-8">
          <div className="lg:col-span-2 space-y-6">
            <h2 className="text-2xl font-bold text-foreground mb-6">Latest Publications</h2>
            {[
              { title: "The Efficacy of Live Digital Therapeutics in Urban Populations", type: "Research Paper", date: "June 2026", author: "NIVARA Clinical Team" },
              { title: "Corporate Wellness ROI: A 12-Month Analysis", type: "Case Study", date: "May 2026", author: "Enterprise Analytics Group" },
              { title: "Gen-Z and the Adoption of Asynchronous Audio Therapy", type: "Whitepaper", date: "April 2026", author: "Dr. Anjali Mehta" },
              { title: "Reducing Therapist Burnout with AI-Assisted Charting", type: "Clinical Report", date: "March 2026", author: "NIVARA Tech Labs" },
            ].map((item, i) => (
              <GlassCard key={i} className="p-6 group hover:border-brand-accent/40 transition-colors">
                <div className="flex flex-col md:flex-row justify-between md:items-center gap-4">
                  <div>
                    <div className="flex items-center gap-2 mb-2">
                      <span className="text-xs font-semibold text-brand-accent uppercase tracking-wider">{item.type}</span>
                      <span className="text-slate-600">•</span>
                      <span className="text-xs text-muted-foreground">{item.date}</span>
                    </div>
                    <h3 className="text-xl font-bold text-foreground mb-2 group-hover:text-brand-accent transition-colors">{item.title}</h3>
                    <p className="text-sm text-muted-foreground">By {item.author}</p>
                  </div>
                  <button className="w-10 h-10 rounded-full bg-foreground/5 flex items-center justify-center text-secondary-foreground hover:bg-brand-primary hover:text-foreground transition-colors shrink-0">
                    <Download className="w-4 h-4" />
                  </button>
                </div>
              </GlassCard>
            ))}
          </div>

          <div>
            <h2 className="text-2xl font-bold text-foreground mb-6">Categories</h2>
            <div className="space-y-4">
              {[
                { name: "Clinical Research", count: 42, icon: BookOpen },
                { name: "Case Studies", count: 18, icon: FileText },
                { name: "Industry Reports", count: 24, icon: BarChart2 },
                { name: "Whitepapers", count: 15, icon: FileText },
              ].map((cat, i) => (
                <GlassCard key={i} className="p-4 flex items-center justify-between cursor-pointer hover:bg-foreground/5">
                  <div className="flex items-center gap-3">
                    <cat.icon className="w-5 h-5 text-muted-foreground" />
                    <span className="text-foreground font-medium">{cat.name}</span>
                  </div>
                  <span className="text-sm text-brand-accent bg-brand-primary/20 px-2 py-0.5 rounded">{cat.count}</span>
                </GlassCard>
              ))}
            </div>
          </div>
        </div>
      </div>
    </main>
  );
}
