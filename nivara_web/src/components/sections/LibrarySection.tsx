"use client";

import React from 'react';
import { motion } from 'framer-motion';
import { PlayCircle, FileText, ArrowRight } from 'lucide-react';
import { Button } from '../ui/Button';

const libraryItems = [
  {
    title: "Understanding High-Functioning Anxiety",
    category: "Anxiety",
    type: "article",
    img: "https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?q=80&w=600&auto=format&fit=crop",
    colSpan: "col-span-1 md:col-span-2 row-span-2",
  },
  {
    title: "10-Minute Guided Meditation for Sleep",
    category: "Sleep",
    type: "video",
    img: "https://images.unsplash.com/photo-1511293744955-fcece6295551?q=80&w=600&auto=format&fit=crop",
    colSpan: "col-span-1 md:col-span-1 row-span-1",
  },
  {
    title: "Overcoming Imposter Syndrome at Work",
    category: "Career",
    type: "article",
    img: "https://images.unsplash.com/photo-1522071820081-009f0129c71c?q=80&w=600&auto=format&fit=crop",
    colSpan: "col-span-1 md:col-span-1 row-span-1",
  },
  {
    title: "Healing from Toxic Relationships",
    category: "Relationships",
    type: "guide",
    img: "https://images.unsplash.com/photo-1474552226712-ac0f0961a954?q=80&w=600&auto=format&fit=crop",
    colSpan: "col-span-1 md:col-span-1 row-span-1",
  },
  {
    title: "The Science of Breathing Techniques",
    category: "Mindfulness",
    type: "video",
    img: "https://images.unsplash.com/photo-1506126613408-eca07ce68773?q=80&w=600&auto=format&fit=crop",
    colSpan: "col-span-1 md:col-span-1 row-span-1",
  }
];

export function LibrarySection() {
  return (
    <section className="py-32 relative bg-background border-t border-foreground/5">
      <div className="container mx-auto px-6 lg:px-12">
        <div className="flex flex-col md:flex-row md:items-end justify-between gap-6 mb-16">
          <div className="max-w-2xl">
            <h2 className="text-4xl md:text-5xl font-heading font-bold mb-4 text-foreground">
              Mental Health <span className="text-gradient">Library</span>
            </h2>
            <p className="text-muted-foreground text-lg">
              Explore our curated collection of articles, videos, and guides for your mental well-being.
            </p>
          </div>
          <Button variant="outline" size="md" className="shrink-0 gap-2">
            View All Resources <ArrowRight className="w-4 h-4" />
          </Button>
        </div>

        <div className="grid grid-cols-1 md:grid-cols-3 gap-6 auto-rows-[250px]">
          {libraryItems.map((item, i) => (
            <motion.div 
              key={i}
              initial={{ opacity: 0, y: 30 }}
              whileInView={{ opacity: 1, y: 0 }}
              viewport={{ once: true }}
              transition={{ duration: 0.5, delay: i * 0.1 }}
              className={`group relative rounded-3xl overflow-hidden cursor-pointer ${item.colSpan}`}
            >
              <img 
                src={item.img} 
                alt={item.title} 
                className="absolute inset-0 w-full h-full object-cover group-hover:scale-105 transition-transform duration-700 ease-out"
              />
              <div className="absolute inset-0 bg-gradient-to-t from-black via-black/40 to-transparent opacity-90 group-hover:opacity-80 transition-opacity" />
              
              <div className="absolute inset-0 p-6 flex flex-col justify-between z-10">
                <div className="flex justify-between items-start">
                  <span className="px-3 py-1 bg-foreground/10 backdrop-blur-md rounded-full text-xs font-semibold text-foreground border border-foreground/20">
                    {item.category}
                  </span>
                  
                  {item.type === 'video' && (
                    <div className="w-10 h-10 rounded-full bg-foreground/20 backdrop-blur-md flex items-center justify-center text-foreground border border-foreground/30 shadow-lg">
                      <PlayCircle className="w-5 h-5" />
                    </div>
                  )}
                  {item.type === 'article' && (
                    <div className="w-10 h-10 rounded-full bg-foreground/10 backdrop-blur-md flex items-center justify-center text-foreground border border-foreground/20">
                      <FileText className="w-5 h-5" />
                    </div>
                  )}
                </div>
                
                <div>
                  <h3 className="text-xl md:text-2xl font-bold text-foreground leading-tight group-hover:text-brand-secondary transition-colors">
                    {item.title}
                  </h3>
                </div>
              </div>
            </motion.div>
          ))}
        </div>
      </div>
    </section>
  );
}
