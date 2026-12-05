"use client";

import React from 'react';
import useEmblaCarousel from 'embla-carousel-react';
import { motion } from 'framer-motion';
import { MessageSquare, Phone, Video, Star, ChevronLeft, ChevronRight } from 'lucide-react';
import { Button } from '../ui/Button';

const experts = [
  {
    name: "Dr. Ananya Sharma",
    role: "Clinical Psychologist",
    image: "https://images.unsplash.com/photo-1559839734-2b71ea197ec2?q=80&w=400&auto=format&fit=crop",
    rating: "4.9",
    reviews: "1.2k",
    exp: "8 Yrs Exp",
    lang: "English, Hindi",
    price: "₹15/min",
    moods: ["Empathetic", "Calm"],
    verified: true
  },
  {
    name: "Dr. Vikram Singh",
    role: "Psychiatrist",
    image: "https://images.unsplash.com/photo-1612349317150-e413f6a5b16d?q=80&w=400&auto=format&fit=crop",
    rating: "4.8",
    reviews: "850",
    exp: "12 Yrs Exp",
    lang: "English, Marathi",
    price: "₹25/min",
    moods: ["Clinical", "Direct"],
    verified: true
  },
  {
    name: "Priya Desai",
    role: "Relationship Coach",
    image: "https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?q=80&w=400&auto=format&fit=crop",
    rating: "5.0",
    reviews: "3k",
    exp: "5 Yrs Exp",
    lang: "English, Gujarati",
    price: "₹10/min",
    moods: ["Warm", "Supportive"],
    verified: true
  },
  {
    name: "Rahul Verma",
    role: "Career Mentor",
    image: "https://images.unsplash.com/photo-1519085360753-af0119f7cbe7?q=80&w=400&auto=format&fit=crop",
    rating: "4.7",
    reviews: "420",
    exp: "10 Yrs Exp",
    lang: "English",
    price: "₹12/min",
    moods: ["Motivational", "Focus"],
    verified: true
  },
  {
    name: "Dr. Neha Gupta",
    role: "Child Psychologist",
    image: "https://images.unsplash.com/photo-1594824436951-7f12bc44ce7e?q=80&w=400&auto=format&fit=crop",
    rating: "4.9",
    reviews: "2.1k",
    exp: "15 Yrs Exp",
    lang: "English, Hindi, Punjabi",
    price: "₹20/min",
    moods: ["Gentle", "Patient"],
    verified: true
  }
];

export function DiscoverExperts() {
  const [emblaRef, emblaApi] = useEmblaCarousel({ loop: true, align: "start" });

  const scrollPrev = () => emblaApi && emblaApi.scrollPrev();
  const scrollNext = () => emblaApi && emblaApi.scrollNext();

  return (
    <section className="py-32 relative bg-background border-t border-foreground/5">
      <div className="absolute top-0 right-0 w-[500px] h-[500px] bg-brand-accent/10 rounded-full mix-blend-screen filter blur-[150px] pointer-events-none" />
      
      <div className="container mx-auto px-6 lg:px-12">
        <div className="flex flex-col md:flex-row md:items-end justify-between gap-6 mb-16">
          <div className="max-w-2xl">
            <h2 className="text-4xl md:text-5xl font-heading font-bold mb-4 text-foreground">
              Discover Top <span className="text-gradient">Experts</span>
            </h2>
            <p className="text-muted-foreground text-lg">
              Connect with India&apos;s top 1% verified professionals. Available 24/7.
            </p>
          </div>
          
          <div className="flex items-center gap-3">
            <button onClick={scrollPrev} className="w-12 h-12 rounded-full glass-panel flex items-center justify-center text-foreground hover:bg-foreground/10 transition-colors">
              <ChevronLeft className="w-5 h-5" />
            </button>
            <button onClick={scrollNext} className="w-12 h-12 rounded-full glass-panel flex items-center justify-center text-foreground hover:bg-foreground/10 transition-colors">
              <ChevronRight className="w-5 h-5" />
            </button>
          </div>
        </div>

        <div className="overflow-hidden" ref={emblaRef}>
          <div className="flex gap-6 -ml-4 pl-4">
            {experts.map((expert, i) => (
              <motion.div 
                key={i} 
                className="flex-[0_0_85%] sm:flex-[0_0_45%] lg:flex-[0_0_30%] min-w-0 perspective-1000"
                whileHover={{ scale: 1.02, rotateY: 2, rotateX: 2 }}
                transition={{ type: "spring", stiffness: 400, damping: 30 }}
              >
                <div className="liquid-glass p-5 rounded-3xl h-full flex flex-col group transition-all duration-500 hover:shadow-[0_20px_50px_rgba(139,92,246,0.15)]">
                  <div className="relative w-full aspect-square rounded-2xl overflow-hidden mb-6">
                    <img 
                      src={expert.image} 
                      alt={expert.name} 
                      className="w-full h-full object-cover group-hover:scale-105 transition-transform duration-500"
                    />
                    <div className="absolute top-3 right-3 glass-panel px-3 py-1.5 rounded-full flex items-center gap-1.5">
                      <Star className="w-3.5 h-3.5 text-yellow-400 fill-yellow-400" />
                      <span className="text-xs font-bold text-foreground">{expert.rating}</span>
                    </div>
                  </div>
                  
                  <div className="flex-1">
                    <div className="flex items-center gap-2 mb-1">
                      <h3 className="text-xl font-bold text-foreground">{expert.name}</h3>
                      {expert.verified && (
                        <div className="w-4 h-4 rounded-full bg-brand-success/20 flex items-center justify-center text-brand-success" title="Verified Expert">
                          <svg width="10" height="10" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="3" strokeLinecap="round" strokeLinejoin="round"><polyline points="20 6 9 17 4 12"></polyline></svg>
                        </div>
                      )}
                    </div>
                    <p className="text-brand-accent text-sm font-medium mb-4">{expert.role}</p>
                    
                    <div className="flex flex-wrap gap-2 mb-3">
                      {expert.moods.map((mood, idx) => (
                        <span key={idx} className="px-2.5 py-1 rounded-full bg-brand-secondary/10 text-brand-secondary text-xs font-medium border border-brand-secondary/20">{mood}</span>
                      ))}
                    </div>

                    <div className="flex flex-wrap gap-2 mb-6">
                      <span className="px-2.5 py-1 rounded-md bg-foreground/5 text-secondary-foreground text-xs border border-foreground/10">{expert.exp}</span>
                      <span className="px-2.5 py-1 rounded-md bg-foreground/5 text-secondary-foreground text-xs border border-foreground/10">{expert.lang}</span>
                    </div>
                  </div>

                  <div className="border-t border-foreground/10 pt-5 mt-auto">
                    <div className="flex items-center justify-between mb-4">
                      <span className="text-sm text-muted-foreground">Starting from</span>
                      <span className="font-bold text-lg text-foreground">{expert.price}</span>
                    </div>
                    
                    <div className="grid grid-cols-3 gap-2">
                      <Button variant="glass" size="sm" className="w-full !px-0 bg-teal-500/10 hover:bg-teal-500/20 text-teal-400 border-teal-500/20">
                        <MessageSquare className="w-4 h-4" />
                      </Button>
                      <Button variant="glass" size="sm" className="w-full !px-0 bg-blue-500/10 hover:bg-blue-500/20 text-blue-400 border-blue-500/20">
                        <Phone className="w-4 h-4" />
                      </Button>
                      <Button variant="glass" size="sm" className="w-full !px-0 bg-purple-500/10 hover:bg-purple-500/20 text-purple-400 border-purple-500/20">
                        <Video className="w-4 h-4" />
                      </Button>
                    </div>
                  </div>
                </div>
              </motion.div>
            ))}
          </div>
        </div>
        
        <div className="mt-12 text-center">
          <Button variant="outline" size="lg">
            View All Experts
          </Button>
        </div>
      </div>
    </section>
  );
}
