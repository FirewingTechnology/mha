"use client";

import React from 'react';
import { Brain, Heart, GraduationCap, Star, Briefcase, BarChart, Users, Flower2 } from 'lucide-react';

const categories = [
  { name: "Psychiatrists", icon: <Brain className="w-4 h-4 text-purple-400" /> },
  { name: "Counselors", icon: <Heart className="w-4 h-4 text-pink-400" /> },
  { name: "Mentors", icon: <GraduationCap className="w-4 h-4 text-blue-400" /> },
  { name: "Life Coaches", icon: <Star className="w-4 h-4 text-yellow-400" /> },
  { name: "Career Coaches", icon: <Briefcase className="w-4 h-4 text-orange-400" /> },
  { name: "Business Coaches", icon: <BarChart className="w-4 h-4 text-green-400" /> },
  { name: "Relationship Coaches", icon: <Users className="w-4 h-4 text-red-400" /> },
  { name: "Meditation Experts", icon: <Flower2 className="w-4 h-4 text-indigo-400" /> }
];

export function CategoriesMarquee() {
  return (
    <section className="py-6 border-y border-brand-secondary/20 bg-brand-primary/80 overflow-hidden backdrop-blur-md relative z-20 shadow-[0_0_20px_rgba(88,59,191,0.15)]">
      <div className="relative flex overflow-x-hidden group">
        {/* Gradient fades for the edges */}
        <div className="absolute top-0 left-0 w-32 h-full bg-gradient-to-r from-brand-primary to-transparent z-10 pointer-events-none" />
        <div className="absolute top-0 right-0 w-32 h-full bg-gradient-to-l from-brand-primary to-transparent z-10 pointer-events-none" />
        
        <div className="flex animate-marquee group-hover:[animation-play-state:paused] whitespace-nowrap items-center">
          {[...categories, ...categories, ...categories].map((category, i) => (
            <React.Fragment key={i}>
              <div className="flex items-center gap-2 mx-6 text-sm text-secondary-foreground font-medium hover:text-foreground transition-colors cursor-pointer group/item">
                <div className="opacity-80 group-hover/item:opacity-100 group-hover/item:scale-110 transition-transform">
                  {category.icon}
                </div>
                {category.name}
              </div>
              <div className="w-1.5 h-1.5 rounded-full bg-brand-secondary/40 shadow-[0_0_5px_rgba(88,59,191,0.5)]" />
            </React.Fragment>
          ))}
        </div>
      </div>
    </section>
  );
}
