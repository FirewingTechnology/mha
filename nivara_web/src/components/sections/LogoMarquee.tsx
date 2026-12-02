"use client";

import React from 'react';
import { motion } from 'framer-motion';

const partners = [
  "Microsoft", "Google", "Amazon", "Apollo Hospitals", 
  "Harvard Medical", "Stripe", "Sequoia", "Y Combinator",
  "Meta", "Apple", "OpenAI", "Nothing"
];

export function LogoMarquee() {
  return (
    <section className="py-24 bg-background overflow-hidden border-y border-white/5 relative">
      <div className="absolute inset-0 bg-gradient-to-r from-background via-transparent to-background z-10 pointer-events-none" />
      
      <div className="text-center mb-12 relative z-20">
        <h3 className="text-sm font-semibold tracking-widest uppercase text-muted-foreground">
          Trusted by world-class organizations
        </h3>
      </div>

      <div className="flex whitespace-nowrap">
        <motion.div
          animate={{ x: ["0%", "-50%"] }}
          transition={{ ease: "linear", duration: 30, repeat: Infinity }}
          className="flex items-center gap-16 md:gap-24 px-8 md:px-12"
        >
          {/* Double array for seamless looping */}
          {[...partners, ...partners].map((partner, idx) => (
            <div 
              key={idx} 
              className="text-2xl md:text-3xl font-heading font-bold text-muted-foreground/30 hover:text-foreground transition-colors duration-500 cursor-pointer"
            >
              {partner}
            </div>
          ))}
        </motion.div>
      </div>
    </section>
  );
}
