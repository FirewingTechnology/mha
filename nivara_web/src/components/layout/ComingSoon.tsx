"use client";

import React from 'react';
import { motion } from 'framer-motion';
import { Sparkles, ArrowRight } from 'lucide-react';
import { Button } from '@/components/ui/Button';
import Link from 'next/link';

export default function GenericPageTemplate({ title, desc }: { title: string, desc: string }) {
  return (
    <div className="min-h-screen pt-32 pb-24 px-6 lg:px-12 flex items-center justify-center relative overflow-hidden">
      <div className="absolute top-1/2 left-1/2 -translate-x-1/2 -translate-y-1/2 w-96 h-96 bg-brand-secondary/20 blur-[120px] rounded-full pointer-events-none" />
      
      <div className="max-w-2xl mx-auto text-center relative z-10 glass-panel p-12 rounded-[3rem] border border-foreground/10 shadow-2xl">
        <div className="w-16 h-16 bg-brand-accent/20 rounded-full flex items-center justify-center mx-auto mb-6 text-brand-accent">
          <Sparkles className="w-8 h-8" />
        </div>
        <h1 className="text-4xl md:text-5xl font-heading font-bold mb-6 text-foreground leading-tight">
          {title}
        </h1>
        <p className="text-lg text-muted-foreground mb-10 leading-relaxed">
          {desc}
        </p>
        <Link href="/">
          <Button variant="primary" size="lg" className="gap-2">
            Return Home <ArrowRight className="w-4 h-4" />
          </Button>
        </Link>
      </div>
    </div>
  );
}
