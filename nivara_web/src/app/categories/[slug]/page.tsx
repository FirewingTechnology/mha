"use client";

import React from 'react';
import { notFound } from 'next/navigation';
import { motion } from 'framer-motion';
import { ShieldCheck, Users, Search, ArrowRight, Activity } from 'lucide-react';
import { Button } from '@/components/ui/Button';
import { categories, expertsData } from '@/lib/data';
import Link from 'next/link';

export default function CategoryPage({ params }: { params: { slug: string } }) {
  const category = categories.find(c => c.slug === params.slug);
  
  if (!category) {
    notFound();
  }

  // Find top experts for this category
  const topExperts = expertsData
    .filter(e => e.categoryId === category.id)
    .sort((a, b) => b.rating - a.rating)
    .slice(0, 4);

  return (
    <div className="min-h-screen pt-32 pb-24 px-6 lg:px-12">
      
      {/* Category Hero */}
      <div className="max-w-7xl mx-auto glass-panel p-10 md:p-16 rounded-[3rem] border border-foreground/10 relative overflow-hidden mb-24">
        <div className="absolute inset-0 bg-gradient-to-r from-brand-secondary/20 to-transparent" />
        <div className="relative z-10 max-w-3xl">
          <div className="inline-flex items-center gap-2 px-3 py-1 rounded-full bg-foreground/5 border border-foreground/10 text-secondary-foreground text-sm font-semibold mb-6">
            <Activity className="w-4 h-4 text-brand-accent" /> Category
          </div>
          <h1 className="text-4xl md:text-6xl font-heading font-bold mb-6 text-foreground leading-tight">
            Consult a top <span className="text-gradient">{category.name}</span> online.
          </h1>
          <p className="text-lg text-muted-foreground mb-8 leading-relaxed">
            Connect instantly with India&apos;s best {category.name.toLowerCase()}s. No appointments required. Discuss your challenges in a safe, confidential environment via chat, voice, or video.
          </p>
          <div className="flex items-center gap-6">
            <Link href="/experts">
              <Button variant="primary" size="lg" className="px-8">View All {category.count}+ Experts</Button>
            </Link>
            <div className="flex -space-x-4">
              {[1,2,3,4].map(i => (
                <div key={i} className="w-10 h-10 rounded-full border-2 border-background bg-slate-800 flex items-center justify-center overflow-hidden">
                  <img src={`https://i.pravatar.cc/100?img=${i+10}`} alt="User" />
                </div>
              ))}
            </div>
          </div>
        </div>
      </div>

      {/* Benefits */}
      <div className="max-w-7xl mx-auto mb-24">
        <h2 className="text-2xl font-bold text-foreground mb-10 text-center">Why consult a {category.name} on NIVARA?</h2>
        <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
          {[
            { icon: ShieldCheck, title: "100% Verified", desc: `Every ${category.name.toLowerCase()} undergoes strict credential checks by our medical board.` },
            { icon: Search, title: "Instant Access", desc: "No waiting rooms. Start a consultation within 60 seconds of opening the app." },
            { icon: Users, title: "Private & Secure", desc: "Your conversations are encrypted. We guarantee absolute confidentiality." },
          ].map((item, i) => (
            <div key={i} className="glass-panel p-8 rounded-3xl border border-foreground/5 hover:border-brand-secondary/30 transition-colors">
              <item.icon className="w-8 h-8 text-brand-accent mb-6" />
              <h3 className="text-xl font-bold text-foreground mb-3">{item.title}</h3>
              <p className="text-muted-foreground">{item.desc}</p>
            </div>
          ))}
        </div>
      </div>

      {/* Top Experts in this category */}
      {topExperts.length > 0 && (
        <div className="max-w-7xl mx-auto mb-24">
          <div className="flex items-end justify-between mb-10">
            <div>
              <h2 className="text-3xl font-bold text-foreground mb-2">Top {category.name}s</h2>
              <p className="text-muted-foreground">Highest rated experts available right now.</p>
            </div>
            <Link href="/experts">
              <Button variant="outline" className="hidden md:flex gap-2">View All <ArrowRight className="w-4 h-4" /></Button>
            </Link>
          </div>
          
          <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6">
            {topExperts.map(expert => (
              <div key={expert.id} className="glass-panel p-4 rounded-3xl group">
                <Link href={`/experts/${expert.id}`} className="block relative aspect-square rounded-2xl overflow-hidden mb-4">
                  <img src={expert.image} alt={expert.name} className="w-full h-full object-cover group-hover:scale-105 transition-transform duration-500" />
                  {expert.isOnline && (
                    <div className="absolute top-3 right-3 w-3 h-3 bg-green-500 rounded-full border-2 border-background animate-pulse" />
                  )}
                </Link>
                <Link href={`/experts/${expert.id}`}>
                  <h3 className="text-lg font-bold text-foreground mb-1 group-hover:text-brand-accent transition-colors">{expert.name}</h3>
                </Link>
                <p className="text-sm text-muted-foreground mb-3">{expert.experience} Yrs Exp • {expert.languages[0]}</p>
                <div className="flex items-center justify-between">
                  <span className="font-bold text-foreground">₹{expert.pricePerMin}<span className="text-xs text-muted-foreground font-normal">/min</span></span>
                  <div className="flex items-center gap-1 bg-yellow-500/10 px-2 py-0.5 rounded text-xs font-bold text-yellow-400">
                    ★ {expert.rating}
                  </div>
                </div>
              </div>
            ))}
          </div>
        </div>
      )}
      
    </div>
  );
}
