"use client";

import React from 'react';
import { motion } from 'framer-motion';
import { GlassCard } from '@/components/ui/GlassCard';
import { Shield, Lock, CheckCircle, Database, FileKey, EyeOff } from 'lucide-react';

export default function SecurityPage() {
  const features = [
    { title: "End-to-End Encryption", desc: "All text, voice, and video consultations are encrypted in transit using industry-standard protocols.", icon: <Lock className="w-8 h-8 text-brand-secondary" /> },
    { title: "Wallet Protection", desc: "Integrated with Razorpay & Stripe for PCI-DSS compliant secure payments and automated reconciliation.", icon: <Shield className="w-8 h-8 text-brand-success" /> },
    { title: "Expert Verification", desc: "Every expert undergoes multi-step verification, including identity, certification, and background checks.", icon: <CheckCircle className="w-8 h-8 text-brand-accent" /> },
    { title: "HIPAA Ready", desc: "Our architecture is designed to support clinical privacy requirements for B2B healthcare integrations.", icon: <Database className="w-8 h-8 text-yellow-400" /> },
    { title: "Strict Access Controls", desc: "Role-based access controls ensure that patient data is only accessible to authorized personnel.", icon: <FileKey className="w-8 h-8 text-red-400" /> },
    { title: "Anonymous Mode", desc: "Users can choose to remain completely anonymous. We don't share real names with experts unless authorized.", icon: <EyeOff className="w-8 h-8 text-pink-400" /> }
  ];

  return (
    <main className="pt-32 pb-24 min-h-screen relative overflow-hidden">
      <div className="absolute top-1/2 left-1/2 -translate-x-1/2 -translate-y-1/2 w-[600px] h-[600px] bg-brand-success/10 rounded-full mix-blend-screen filter blur-[200px] pointer-events-none" />

      <div className="container relative z-10 mx-auto px-6 lg:px-12">
        <div className="text-center mb-20">
          <motion.div 
            initial={{ scale: 0 }} animate={{ scale: 1 }} transition={{ type: "spring", stiffness: 200, damping: 20 }}
            className="inline-flex items-center justify-center w-24 h-24 rounded-full glass-panel mb-8 border-brand-success/30 shadow-[0_0_30px_rgba(16,185,129,0.3)]"
          >
            <Shield className="w-12 h-12 text-brand-success" />
          </motion.div>
          <motion.h1 
            initial={{ opacity: 0, y: 30 }} animate={{ opacity: 1, y: 0 }} transition={{ delay: 0.1 }}
            className="text-5xl md:text-7xl font-heading font-extrabold mb-6"
          >
            Enterprise-Grade <span className="text-brand-success">Security</span>
          </motion.h1>
          <motion.p 
            initial={{ opacity: 0, y: 30 }} animate={{ opacity: 1, y: 0 }} transition={{ delay: 0.2 }}
            className="text-muted-foreground text-lg md:text-xl max-w-2xl mx-auto"
          >
            Your privacy and data security are our highest priority. NIVARA is built on modern security standards to protect every single interaction.
          </motion.p>
        </div>

        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-8 max-w-6xl mx-auto">
          {features.map((feature, idx) => (
            <motion.div key={idx} initial={{ opacity: 0, y: 20 }} whileInView={{ opacity: 1, y: 0 }} viewport={{ once: true }} transition={{ delay: idx * 0.1 }}>
              <GlassCard className="h-full group hover:border-brand-success/30 transition-colors">
                <div className="mb-6 bg-foreground/5 w-16 h-16 rounded-2xl flex items-center justify-center group-hover:scale-110 transition-transform">
                  {feature.icon}
                </div>
                <h3 className="text-xl font-bold text-foreground mb-3">{feature.title}</h3>
                <p className="text-muted-foreground text-sm leading-relaxed">{feature.desc}</p>
              </GlassCard>
            </motion.div>
          ))}
        </div>
      </div>
    </main>
  );
}
