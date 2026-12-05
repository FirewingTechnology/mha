"use client";

import React, { useState } from 'react';
import { motion, AnimatePresence } from 'framer-motion';
import { Building2, ActivitySquare, ShieldCheck, FileSpreadsheet, Users, GraduationCap, Building, Landmark, ChevronRight } from 'lucide-react';
import { Button } from '@/components/ui/Button';
import Link from 'next/link';

const solutions = [
  { id: 'corporate', name: 'Corporate Wellness', icon: Building2 },
  { id: 'hospitals', name: 'Hospital Solutions', icon: ActivitySquare },
  { id: 'universities', name: 'Universities', icon: GraduationCap },
  { id: 'government', name: 'Government & NGOs', icon: Landmark },
];

const contentMap: Record<string, { title: string; desc: string; features: string[]; image: string }> = {
  corporate: {
    title: "Supercharge your workforce.",
    desc: "Reduce burnout, decrease absenteeism, and boost productivity with instant mental health support for your employees.",
    features: ["White-labeled employee app", "Aggregated HR dashboard", "ROI tracking", "Preventative wellness pathways"],
    image: "https://images.unsplash.com/photo-1497215728101-856f4ea42174?q=80&w=800&auto=format&fit=crop"
  },
  hospitals: {
    title: "Extend your clinical reach.",
    desc: "Deploy a custom telemedicine platform for your hospital network overnight. Seamless EHR integration and HIPAA compliance out of the box.",
    features: ["White-labeled patient portal", "Doctor availability management", "HL7/FHIR integrations", "Secure video consultations"],
    image: "https://images.unsplash.com/photo-1516549655169-df83a0774514?q=80&w=800&auto=format&fit=crop"
  },
  universities: {
    title: "Support your students 24/7.",
    desc: "Student mental health is at an all-time low. Give them immediate, confidential access to counselors directly from their phones.",
    features: ["Student anonymity mode", "Crisis intervention routing", "Campus resource mapping", "Aggregate stress reporting"],
    image: "https://images.unsplash.com/photo-1523050854058-8df90110c9f1?q=80&w=800&auto=format&fit=crop"
  },
  government: {
    title: "Scale public health impact.",
    desc: "Power national or state-level mental health helplines with a robust, scalable infrastructure that handles millions of concurrent users.",
    features: ["Massive concurrency support", "Multi-lingual capabilities", "Data sovereignty guarantees", "Public health analytics"],
    image: "https://images.unsplash.com/photo-1523292562811-6fa0ee1096eb?q=80&w=800&auto=format&fit=crop"
  }
};

export default function EnterprisePage() {
  const [activeTab, setActiveTab] = useState('corporate');

  return (
    <main className="pt-32 pb-24 min-h-screen relative overflow-hidden">
      <div className="absolute inset-0 z-0 bg-[url('https://grainy-gradients.vercel.app/noise.svg')] opacity-10 mix-blend-overlay pointer-events-none" />
      <div className="absolute top-0 right-1/4 w-[800px] h-[500px] bg-brand-secondary/10 rounded-full mix-blend-screen filter blur-[150px] pointer-events-none" />

      <div className="max-w-7xl relative z-10 mx-auto px-6 lg:px-12">
        
        {/* Hero */}
        <div className="text-center max-w-4xl mx-auto mb-20">
          <motion.div initial={{ opacity: 0, y: 20 }} animate={{ opacity: 1, y: 0 }} className="inline-flex items-center gap-2 px-3 py-1.5 rounded-full border border-brand-secondary/30 bg-brand-secondary/10 mb-6">
            <Building2 className="w-4 h-4 text-brand-secondary" />
            <span className="text-xs font-bold tracking-widest text-brand-secondary uppercase">B2B SaaS Operating System</span>
          </motion.div>
          <motion.h1 initial={{ opacity: 0, y: 30 }} animate={{ opacity: 1, y: 0 }} transition={{ delay: 0.1 }} className="text-5xl lg:text-7xl font-heading font-extrabold mb-6 leading-tight text-foreground">
            Powering the World&apos;s Best <span className="text-gradient">Networks.</span>
          </motion.h1>
          <motion.p initial={{ opacity: 0, y: 30 }} animate={{ opacity: 1, y: 0 }} transition={{ delay: 0.2 }} className="text-xl text-muted-foreground mb-10 leading-relaxed">
            NIVARA&apos;s Multi-Tenant architecture allows hospitals, corporate HR, and clinics to deploy their own white-labeled expert marketplace in days, not months.
          </motion.p>
          <motion.div initial={{ opacity: 0 }} animate={{ opacity: 1 }} transition={{ delay: 0.3 }} className="flex justify-center gap-4">
            <Button variant="primary" size="lg" className="px-8">Contact Sales</Button>
            <Link href="/roi-calculator">
              <Button variant="outline" size="lg" className="px-8">Calculate ROI</Button>
            </Link>
          </motion.div>
        </div>

        {/* Interactive Solutions Tab */}
        <div className="mb-32">
          <div className="flex flex-wrap justify-center gap-2 mb-12">
            {solutions.map((sol) => (
              <button
                key={sol.id}
                onClick={() => setActiveTab(sol.id)}
                className={`flex items-center gap-2 px-6 py-3 rounded-full font-bold transition-all ${
                  activeTab === sol.id 
                    ? 'bg-brand-secondary text-foreground shadow-[0_0_20px_rgba(88,59,191,0.4)]' 
                    : 'bg-foreground/5 border border-foreground/10 text-muted-foreground hover:text-foreground hover:bg-foreground/10'
                }`}
              >
                <sol.icon className="w-5 h-5" /> {sol.name}
              </button>
            ))}
          </div>

          <div className="glass-panel p-2 rounded-[3rem] border border-foreground/10 overflow-hidden">
            <AnimatePresence mode="wait">
              <motion.div
                key={activeTab}
                initial={{ opacity: 0, scale: 0.95 }}
                animate={{ opacity: 1, scale: 1 }}
                exit={{ opacity: 0, scale: 0.95 }}
                transition={{ duration: 0.3 }}
                className="grid grid-cols-1 lg:grid-cols-2 gap-0"
              >
                <div className="p-10 md:p-16 flex flex-col justify-center">
                  <h2 className="text-4xl font-bold text-foreground mb-6 leading-tight">{contentMap[activeTab].title}</h2>
                  <p className="text-lg text-muted-foreground mb-10">{contentMap[activeTab].desc}</p>
                  
                  <div className="space-y-4 mb-10">
                    {contentMap[activeTab].features.map((feat: string, idx: number) => (
                      <div key={idx} className="flex items-center gap-3">
                        <div className="w-6 h-6 rounded-full bg-brand-success/20 flex items-center justify-center shrink-0">
                          <ShieldCheck className="w-4 h-4 text-brand-success" />
                        </div>
                        <span className="text-foreground font-medium">{feat}</span>
                      </div>
                    ))}
                  </div>

                  <Button variant="outline" className="w-fit gap-2 group">
                    Explore Case Studies <ChevronRight className="w-4 h-4 group-hover:translate-x-1 transition-transform" />
                  </Button>
                </div>
                
                <div className="relative min-h-[400px] rounded-[2.5rem] overflow-hidden m-2 hidden lg:block">
                  <img src={contentMap[activeTab].image} alt="Solution" className="absolute inset-0 w-full h-full object-cover" />
                  <div className="absolute inset-0 bg-gradient-to-r from-[#050510] via-transparent to-transparent" />
                  
                  {/* Floating Mockup Element */}
                  <div className="absolute top-1/2 left-1/2 -translate-x-1/2 -translate-y-1/2 glass-panel p-6 rounded-2xl border border-foreground/20 shadow-2xl backdrop-blur-xl w-64">
                    <div className="h-4 w-3/4 bg-foreground/20 rounded mb-4" />
                    <div className="space-y-2">
                      <div className="h-2 w-full bg-foreground/10 rounded" />
                      <div className="h-2 w-5/6 bg-foreground/10 rounded" />
                      <div className="h-2 w-4/6 bg-foreground/10 rounded" />
                    </div>
                    <div className="mt-6 flex justify-between items-center">
                      <div className="w-8 h-8 rounded-full bg-brand-secondary" />
                      <div className="px-3 py-1 bg-green-500/20 text-green-400 text-xs rounded-full">Active</div>
                    </div>
                  </div>
                </div>
              </motion.div>
            </AnimatePresence>
          </div>
        </div>

        {/* Global Features Grid */}
        <div className="mb-24">
          <h2 className="text-3xl font-bold text-center text-foreground mb-12">The Enterprise Standard</h2>
          <div className="grid grid-cols-1 md:grid-cols-3 gap-8">
            <div className="glass-panel p-8 rounded-3xl border border-foreground/5 hover:border-brand-secondary/50 transition-colors">
              <Building2 className="w-10 h-10 text-brand-secondary mb-6" />
              <h3 className="text-xl font-bold text-foreground mb-3">White-Labeling</h3>
              <p className="text-muted-foreground text-sm leading-relaxed">Deploy the app with your own branding, colors, and specific expert pool while utilizing our robust backend.</p>
            </div>
            <div className="glass-panel p-8 rounded-3xl border border-foreground/5 hover:border-brand-success/50 transition-colors">
              <ShieldCheck className="w-10 h-10 text-brand-success mb-6" />
              <h3 className="text-xl font-bold text-foreground mb-3">HIPAA Compliant</h3>
              <p className="text-muted-foreground text-sm leading-relaxed">Data isolation per tenant, end-to-end encryption, and comprehensive audit logs designed for clinical use.</p>
            </div>
            <div className="glass-panel p-8 rounded-3xl border border-foreground/5 hover:border-brand-accent/50 transition-colors">
              <FileSpreadsheet className="w-10 h-10 text-brand-accent mb-6" />
              <h3 className="text-xl font-bold text-foreground mb-3">Aggregate Analytics</h3>
              <p className="text-muted-foreground text-sm leading-relaxed">Get macro-level insights on employee or patient wellness trends without violating individual privacy.</p>
            </div>
          </div>
        </div>

      </div>
    </main>
  );
}
