"use client";

import { GlassCard } from "@/components/ui/GlassCard";
import { Button } from "@/components/ui/Button";
import { Brain, Heart, Activity, Target, Briefcase, Zap } from "lucide-react";
import Link from "next/link";

const assessments = [
  {
    title: "Mental Wellness Score",
    description: "A comprehensive assessment of your overall mental and emotional wellbeing.",
    icon: Brain,
    color: "from-blue-500 to-cyan-500",
    time: "5 mins",
  },
  {
    title: "Stress & Anxiety Check",
    description: "Measure your current stress levels and identify triggers.",
    icon: Activity,
    color: "from-rose-500 to-orange-500",
    time: "3 mins",
  },
  {
    title: "Burnout Risk Assessment",
    description: "Evaluate your work-life balance and risk of professional burnout.",
    icon: Zap,
    color: "from-amber-500 to-yellow-500",
    time: "4 mins",
  },
  {
    title: "Relationship Health",
    description: "Analyze communication and emotional connection in your relationships.",
    icon: Heart,
    color: "from-pink-500 to-rose-500",
    time: "5 mins",
  },
  {
    title: "Career Clarity Test",
    description: "Discover your professional strengths and areas for growth.",
    icon: Briefcase,
    color: "from-indigo-500 to-purple-500",
    time: "7 mins",
  },
  {
    title: "Leadership Potential",
    description: "Assess your ability to lead, inspire, and manage teams effectively.",
    icon: Target,
    color: "from-emerald-500 to-teal-500",
    time: "6 mins",
  },
];

export default function AssessmentsPage() {
  return (
    <main className="min-h-screen pt-24 pb-16 px-6 lg:px-12 relative">
      <div className="absolute top-0 inset-x-0 h-96 bg-gradient-to-b from-brand-secondary/20 to-transparent"></div>
      
      <div className="max-w-7xl mx-auto relative z-10">
        <div className="text-center mb-16">
          <h1 className="text-4xl md:text-5xl font-heading font-bold mb-6 text-foreground">
            Wellness <span className="text-gradient">Assessments</span>
          </h1>
          <p className="text-xl text-muted-foreground max-w-2xl mx-auto">
            Discover insights about your mental health, career, and relationships with our clinical-grade assessments.
          </p>
        </div>

        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
          {assessments.map((assessment, index) => (
            <GlassCard key={index} className="p-8 group hover:-translate-y-2 transition-transform duration-300">
              <div className={`w-14 h-14 rounded-2xl bg-gradient-to-br ${assessment.color} flex items-center justify-center mb-6 shadow-lg`}>
                <assessment.icon className="w-7 h-7 text-foreground" />
              </div>
              <h3 className="text-xl font-bold text-foreground mb-3">{assessment.title}</h3>
              <p className="text-muted-foreground mb-6 line-clamp-2">{assessment.description}</p>
              
              <div className="flex items-center justify-between mt-auto">
                <span className="text-sm font-medium text-muted-foreground bg-foreground/5 px-3 py-1 rounded-full">
                  {assessment.time}
                </span>
                <Link href="/wellness-quiz">
                  <Button variant="secondary" className="px-6">Take Test</Button>
                </Link>
              </div>
            </GlassCard>
          ))}
        </div>
      </div>
    </main>
  );
}
