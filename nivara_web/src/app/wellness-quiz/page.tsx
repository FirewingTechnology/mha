"use client";

import React, { useState } from 'react';
import { motion, AnimatePresence } from 'framer-motion';
import { Brain, ArrowRight, ShieldCheck, Activity } from 'lucide-react';
import { Button } from '@/components/ui/Button';
import Link from 'next/link';

const questions = [
  {
    question: "Over the last 2 weeks, how often have you felt overwhelmed or highly stressed?",
    options: ["Not at all", "Several days", "More than half the days", "Nearly every day"],
    scores: [0, 1, 2, 3]
  },
  {
    question: "How has your sleep quality been recently?",
    options: ["Great, I wake up refreshed", "Okay, but could be better", "Poor, I struggle to fall or stay asleep", "Terrible, I barely sleep at all"],
    scores: [0, 1, 2, 3]
  },
  {
    question: "Do you often feel anxious, nervous, or on edge?",
    options: ["Rarely", "Sometimes", "Often", "Constantly"],
    scores: [0, 1, 2, 3]
  },
  {
    question: "How is your energy level during the day?",
    options: ["Consistent and high", "Moderate", "Often low", "I feel exhausted most of the time"],
    scores: [0, 1, 2, 3]
  }
];

export default function WellnessQuiz() {
  const [currentStep, setCurrentStep] = useState(-1);
  const [answers, setAnswers] = useState<number[]>([]);
  const [isCalculating, setIsCalculating] = useState(false);

  const handleStart = () => setCurrentStep(0);

  const handleSelect = (score: number) => {
    const newAnswers = [...answers, score];
    setAnswers(newAnswers);
    
    if (currentStep < questions.length - 1) {
      setCurrentStep(currentStep + 1);
    } else {
      setCurrentStep(questions.length); // Moving to calculation phase
      setIsCalculating(true);
      setTimeout(() => setIsCalculating(false), 2500);
    }
  };

  const totalScore = answers.reduce((a, b) => a + b, 0);
  const maxScore = questions.length * 3;
  
  // Logic for recommendation
  let recommendation = {
    title: "Routine Check-in",
    desc: "You're managing well! A casual chat with a Counselor can help maintain your mental fitness.",
    link: "/categories/counselor",
    color: "text-green-400",
    bg: "bg-green-400/20"
  };

  if (totalScore >= 5 && totalScore <= 8) {
    recommendation = {
      title: "Guided Support",
      desc: "You're experiencing some moderate stress. We recommend connecting with a Clinical Psychologist to build coping strategies.",
      link: "/categories/clinical-psychologist",
      color: "text-yellow-400",
      bg: "bg-yellow-400/20"
    };
  } else if (totalScore > 8) {
    recommendation = {
      title: "Professional Intervention",
      desc: "Your responses indicate high levels of distress. We highly recommend consulting a Psychiatrist for comprehensive evaluation and support.",
      link: "/categories/psychiatrist",
      color: "text-red-400",
      bg: "bg-red-400/20"
    };
  }

  return (
    <div className="min-h-screen pt-32 pb-24 px-6 lg:px-12 flex items-center justify-center relative overflow-hidden">
      <div className="absolute top-1/2 left-1/2 -translate-x-1/2 -translate-y-1/2 w-[800px] h-[800px] bg-brand-secondary/10 blur-[120px] rounded-full pointer-events-none" />
      
      <div className="w-full max-w-2xl relative z-10">
        
        <AnimatePresence mode="wait">
          {/* Start Screen */}
          {currentStep === -1 && (
            <motion.div
              key="start"
              initial={{ opacity: 0, y: 20 }}
              animate={{ opacity: 1, y: 0 }}
              exit={{ opacity: 0, y: -20 }}
              className="glass-panel p-10 md:p-16 rounded-[3rem] border border-foreground/10 text-center shadow-2xl"
            >
              <div className="w-20 h-20 bg-brand-secondary/20 rounded-full flex items-center justify-center mx-auto mb-8">
                <Brain className="w-10 h-10 text-brand-secondary" />
              </div>
              <h1 className="text-4xl font-heading font-bold mb-6 text-foreground">Mental Wellness Assessment</h1>
              <p className="text-lg text-muted-foreground mb-10 leading-relaxed">
                Take our scientifically-backed 2-minute assessment to understand your current mental fitness level and get personalized expert recommendations.
              </p>
              <div className="flex items-center justify-center gap-2 text-sm text-muted-foreground mb-10">
                <ShieldCheck className="w-4 h-4" /> 100% Anonymous & Private
              </div>
              <Button onClick={handleStart} variant="primary" size="lg" className="w-full md:w-auto px-12 py-6 text-lg">
                Start Assessment
              </Button>
            </motion.div>
          )}

          {/* Question Flow */}
          {currentStep >= 0 && currentStep < questions.length && (
            <motion.div
              key={`q-${currentStep}`}
              initial={{ opacity: 0, x: 50 }}
              animate={{ opacity: 1, x: 0 }}
              exit={{ opacity: 0, x: -50 }}
              className="glass-panel p-8 md:p-12 rounded-[3rem] border border-foreground/10 shadow-2xl"
            >
              <div className="flex items-center justify-between mb-8">
                <span className="text-brand-accent font-bold tracking-widest text-sm uppercase">Question {currentStep + 1} of {questions.length}</span>
                <div className="w-32 h-2 bg-foreground/10 rounded-full overflow-hidden">
                  <motion.div 
                    initial={{ width: 0 }} 
                    animate={{ width: `${((currentStep) / questions.length) * 100}%` }} 
                    className="h-full bg-brand-accent rounded-full" 
                  />
                </div>
              </div>
              
              <h2 className="text-2xl md:text-4xl font-bold text-foreground mb-10 leading-tight">
                {questions[currentStep].question}
              </h2>
              
              <div className="space-y-4">
                {questions[currentStep].options.map((option, idx) => (
                  <button
                    key={idx}
                    onClick={() => handleSelect(questions[currentStep].scores[idx])}
                    className="w-full p-5 text-left rounded-2xl border border-foreground/10 bg-foreground/5 hover:bg-brand-secondary/20 hover:border-brand-secondary transition-all text-foreground font-medium flex items-center justify-between group"
                  >
                    <span>{option}</span>
                    <div className="w-6 h-6 rounded-full border border-foreground/20 flex items-center justify-center group-hover:border-brand-secondary">
                      <div className="w-2 h-2 bg-brand-secondary rounded-full opacity-0 group-hover:opacity-100 transition-opacity" />
                    </div>
                  </button>
                ))}
              </div>
            </motion.div>
          )}

          {/* Calculation & Results Screen */}
          {currentStep === questions.length && (
            <motion.div
              key="result"
              initial={{ opacity: 0, scale: 0.95 }}
              animate={{ opacity: 1, scale: 1 }}
              className="glass-panel p-10 md:p-12 rounded-[3rem] border border-foreground/10 text-center shadow-2xl"
            >
              {isCalculating ? (
                <div className="py-20 flex flex-col items-center">
                  <Activity className="w-16 h-16 text-brand-secondary animate-pulse mb-6" />
                  <h2 className="text-2xl font-bold text-foreground mb-2">Analyzing Responses...</h2>
                  <p className="text-muted-foreground">Finding the best recommendation for you.</p>
                </div>
              ) : (
                <motion.div initial={{ opacity: 0, y: 20 }} animate={{ opacity: 1, y: 0 }}>
                  <div className={`w-24 h-24 rounded-full flex items-center justify-center mx-auto mb-8 border-4 border-background ${recommendation.bg} ${recommendation.color} shadow-[0_0_30px_rgba(0,0,0,0.5)]`}>
                    <span className="text-3xl font-black">{totalScore}</span>
                  </div>
                  
                  <span className={`inline-block px-4 py-1 rounded-full text-xs font-bold uppercase tracking-wider mb-6 ${recommendation.bg} ${recommendation.color}`}>
                    {recommendation.title}
                  </span>
                  
                  <h2 className="text-3xl font-bold text-foreground mb-6">Your Wellness Result</h2>
                  <p className="text-lg text-muted-foreground mb-10">
                    {recommendation.desc}
                  </p>
                  
                  <div className="flex flex-col sm:flex-row gap-4 justify-center">
                    <Link href={recommendation.link}>
                      <Button variant="primary" size="lg" className="w-full gap-2 px-8">
                        View Recommended Experts <ArrowRight className="w-4 h-4" />
                      </Button>
                    </Link>
                    <Button onClick={() => { setCurrentStep(-1); setAnswers([]); }} variant="outline" size="lg" className="w-full px-8">
                      Retake Assessment
                    </Button>
                  </div>
                </motion.div>
              )}
            </motion.div>
          )}
        </AnimatePresence>
        
      </div>
    </div>
  );
}
