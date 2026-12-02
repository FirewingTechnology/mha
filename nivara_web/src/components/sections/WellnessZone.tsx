"use client";

import React from 'react';
import { motion } from 'framer-motion';
import { InteractiveBreathingWidget } from '../widgets/InteractiveBreathingWidget';
import { MeditationTimer } from '../widgets/Exercises/MeditationTimer';
import { StressRelief } from '../widgets/Exercises/StressRelief';
import { SmileTherapy } from '../widgets/Exercises/SmileTherapy';
import { GratitudeJournal } from '../widgets/Exercises/GratitudeJournal';
import { FocusGame } from '../widgets/Exercises/FocusGame';
import { EyeRelaxation } from '../widgets/Exercises/EyeRelaxation';
import { MoodCalendar } from '../widgets/Exercises/MoodCalendar';
import { AffirmationCards } from '../widgets/Exercises/AffirmationCards';
import { Leaf } from 'lucide-react';

export function WellnessZone() {
  return (
    <section className="relative bg-background border-t border-white/5 py-24 overflow-hidden">
      <div className="flex flex-col">
        
        {/* Header */}
        <div className="px-6 lg:px-12 mb-12 shrink-0">
          <motion.div 
            initial={{ opacity: 0, y: 20 }}
            whileInView={{ opacity: 1, y: 0 }}
            viewport={{ once: true }}
            className="flex items-center gap-3 mb-4"
          >
            <div className="w-12 h-12 rounded-full glass-panel flex items-center justify-center text-brand-success shadow-lg shadow-brand-success/20">
              <Leaf className="w-6 h-6" />
            </div>
            <div>
              <h2 className="text-4xl md:text-5xl font-heading font-bold text-foreground">
                The <span className="text-gradient">Wellness Zone</span>
              </h2>
              <p className="text-muted-foreground text-lg mt-2">Take a moment for yourself. Choose an exercise below.</p>
            </div>
          </motion.div>
        </div>

        {/* Horizontal Scrolling Track */}
        <div className="w-full relative">
          <div className="flex gap-6 overflow-x-auto pb-8 pt-4 px-6 lg:px-12 snap-x snap-mandatory scroll-smooth" style={{ scrollbarWidth: 'none', msOverflowStyle: 'none' }}>
            
            <div className="w-[85vw] sm:w-[400px] shrink-0 h-full flex flex-col justify-center snap-center">
              <InteractiveBreathingWidget />
            </div>
            
            <div className="w-[85vw] sm:w-[400px] shrink-0 snap-center">
              <MeditationTimer />
            </div>
            
            <div className="w-[85vw] sm:w-[400px] shrink-0 snap-center">
              <StressRelief />
            </div>
            
            <div className="w-[85vw] sm:w-[400px] shrink-0 snap-center">
              <SmileTherapy />
            </div>
            
            <div className="w-[85vw] sm:w-[400px] shrink-0 snap-center">
              <GratitudeJournal />
            </div>
            
            <div className="w-[85vw] sm:w-[400px] shrink-0 snap-center">
              <FocusGame />
            </div>

            <div className="w-[85vw] sm:w-[400px] shrink-0 snap-center">
              <EyeRelaxation />
            </div>

            <div className="w-[85vw] sm:w-[400px] shrink-0 snap-center">
              <MoodCalendar />
            </div>

            <div className="w-[85vw] sm:w-[400px] shrink-0 snap-center pr-6 lg:pr-12">
              <AffirmationCards />
            </div>

          </div>
        </div>
      </div>
      
      <style dangerouslySetInnerHTML={{__html: `
        ::-webkit-scrollbar {
          display: none;
        }
      `}} />
    </section>
  );
}
