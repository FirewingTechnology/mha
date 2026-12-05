"use client";

import React from 'react';
import { notFound } from 'next/navigation';
import { motion } from 'framer-motion';
import { BookOpen, CheckCircle2, ArrowRight } from 'lucide-react';
import { Button } from '@/components/ui/Button';
import Link from 'next/link';

// Mock content for mental health pages
const contentData: Record<string, { title: string; desc: string; img: string; solutions: string[]; symptoms: string[] }> = {
  stress: {
    title: "Understanding Stress",
    desc: "Stress is a natural physical and mental reaction to life experiences. Learn how to manage it effectively.",
    img: "https://images.unsplash.com/photo-1493836512294-502baa1986e2?q=80&w=1200&auto=format&fit=crop",
    solutions: ["Deep Breathing Exercises", "Regular Physical Activity", "Adequate Sleep", "Professional Counseling"],
    symptoms: ["Headaches", "Muscle Tension", "Fatigue", "Changes in sex drive", "Stomach upset"]
  },
  depression: {
    title: "Overcoming Depression",
    desc: "Depression is more than just feeling sad. It's a mood disorder that can affect your daily life.",
    img: "https://images.unsplash.com/photo-1512438248247-f0f2a5a8b7f0?q=80&w=1200&auto=format&fit=crop",
    solutions: ["Cognitive Behavioral Therapy (CBT)", "Medication Support", "Support Groups", "Lifestyle Changes"],
    symptoms: ["Persistent sad mood", "Loss of interest in activities", "Changes in appetite", "Trouble sleeping"]
  },
  anxiety: {
    title: "Managing Anxiety",
    desc: "Anxiety disorders involve more than temporary worry or fear. The feelings can interfere with daily activities.",
    img: "https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?q=80&w=1200&auto=format&fit=crop",
    solutions: ["Mindfulness Meditation", "Exposure Therapy", "Psychotherapy", "Stress Management Techniques"],
    symptoms: ["Feeling restless", "Being easily fatigued", "Difficulty concentrating", "Irritability"]
  }
};

export default function MentalHealthPage({ params }: { params: { slug: string } }) {
  const data = contentData[params.slug];
  
  if (!data) {
    // If not found in our specific mock, render a generic template
    return (
      <div className="min-h-screen pt-40 pb-24 px-6 lg:px-12 text-center">
        <h1 className="text-4xl font-bold text-foreground mb-6 capitalize">{params.slug.replace('-', ' ')}</h1>
        <p className="text-muted-foreground mb-8 max-w-2xl mx-auto">This educational resource is currently being updated by our clinical board. Please check back soon.</p>
        <Link href="/mental-health"><Button>Back to Library</Button></Link>
      </div>
    );
  }

  return (
    <div className="min-h-screen pt-32 pb-24 px-6 lg:px-12">
      
      {/* Article Hero */}
      <div className="max-w-4xl mx-auto mb-16">
        <div className="inline-flex items-center gap-2 px-3 py-1 rounded-full bg-brand-accent/10 border border-brand-accent/20 text-brand-accent text-sm font-semibold mb-6">
          <BookOpen className="w-4 h-4" /> Educational Resource
        </div>
        <h1 className="text-4xl md:text-6xl font-heading font-bold mb-6 text-foreground leading-tight">
          {data.title}
        </h1>
        <p className="text-xl text-muted-foreground mb-10 leading-relaxed">
          {data.desc}
        </p>
      </div>

      <div className="max-w-5xl mx-auto">
        <div className="rounded-3xl overflow-hidden border border-foreground/10 mb-16 shadow-2xl relative aspect-[21/9]">
          <img src={data.img} alt={data.title} className="w-full h-full object-cover" />
          <div className="absolute inset-0 bg-gradient-to-t from-[#050510] to-transparent opacity-60" />
        </div>

        <div className="grid grid-cols-1 md:grid-cols-3 gap-12">
          
          <div className="md:col-span-2 space-y-12">
            <section>
              <h2 className="text-3xl font-bold text-foreground mb-6">Common Symptoms</h2>
              <div className="glass-panel p-8 rounded-3xl border border-foreground/5">
                <ul className="space-y-4">
                  {data.symptoms.map((symptom: string, idx: number) => (
                    <li key={idx} className="flex items-start gap-3 text-secondary-foreground">
                      <div className="w-6 h-6 rounded-full bg-foreground/5 flex items-center justify-center shrink-0 mt-0.5">
                        <span className="w-2 h-2 rounded-full bg-brand-secondary" />
                      </div>
                      <span className="text-lg">{symptom}</span>
                    </li>
                  ))}
                </ul>
              </div>
            </section>

            <section>
              <h2 className="text-3xl font-bold text-foreground mb-6">Effective Solutions</h2>
              <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
                {data.solutions.map((solution: string, idx: number) => (
                  <div key={idx} className="bg-foreground/5 border border-foreground/10 p-6 rounded-2xl">
                    <CheckCircle2 className="w-6 h-6 text-green-400 mb-4" />
                    <h3 className="font-bold text-foreground">{solution}</h3>
                  </div>
                ))}
              </div>
            </section>
          </div>

          <div className="md:col-span-1">
            <div className="glass-panel p-8 rounded-3xl border border-foreground/10 sticky top-32">
              <h3 className="text-xl font-bold text-foreground mb-4">Need professional help?</h3>
              <p className="text-muted-foreground text-sm mb-6">
                Don&apos;t struggle alone. Connect with an expert on NIVARA right now to discuss your specific situation.
              </p>
              <Link href="/experts" className="block w-full">
                <Button variant="primary" className="w-full justify-between group">
                  Find an Expert <ArrowRight className="w-4 h-4 group-hover:translate-x-1 transition-transform" />
                </Button>
              </Link>
            </div>
          </div>

        </div>
      </div>
    </div>
  );
}
