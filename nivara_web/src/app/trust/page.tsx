"use client";

import React from 'react';
import { ShieldCheck, Lock, FileKey, ActivitySquare, Server, CheckCircle2 } from 'lucide-react';
import { Button } from '@/components/ui/Button';

export default function TrustCenterPage() {
  return (
    <div className="min-h-screen pt-32 pb-24 px-6 lg:px-12">
      
      {/* Hero */}
      <div className="max-w-4xl mx-auto text-center mb-24">
        <div className="inline-flex items-center gap-2 px-3 py-1 rounded-full bg-brand-success/10 border border-brand-success/20 text-brand-success text-sm font-semibold mb-6">
          <ShieldCheck className="w-4 h-4" /> Security First
        </div>
        <h1 className="text-4xl md:text-6xl font-heading font-bold mb-6 text-foreground">
          Trust & <span className="text-gradient">Security Center</span>
        </h1>
        <p className="text-xl text-muted-foreground max-w-2xl mx-auto">
          At NIVARA, your privacy isn&apos;t just a feature—it&apos;s our foundation. We employ military-grade encryption and adhere to the strictest global healthcare compliance standards.
        </p>
      </div>

      {/* Highlights */}
      <div className="max-w-7xl mx-auto grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6 mb-32">
        {[
          { icon: Lock, title: "End-to-End Encryption", desc: "All video, voice, and text communications are E2EE." },
          { icon: FileKey, title: "HIPAA Compliant", desc: "Our infrastructure meets all HIPAA data protection requirements." },
          { icon: Server, title: "Data Localization", desc: "Data is stored securely in compliant servers within your region." },
          { icon: ActivitySquare, title: "Continuous Audits", desc: "Regular third-party security audits and penetration testing." }
        ].map((feat, i) => (
          <div key={i} className="glass-panel p-8 rounded-3xl border border-foreground/5 hover:border-brand-success/50 transition-colors group">
            <feat.icon className="w-10 h-10 text-brand-success mb-6 group-hover:scale-110 transition-transform" />
            <h3 className="text-lg font-bold text-foreground mb-2">{feat.title}</h3>
            <p className="text-sm text-muted-foreground">{feat.desc}</p>
          </div>
        ))}
      </div>

      {/* Compliance Frameworks */}
      <div className="max-w-7xl mx-auto bg-background border border-foreground/10 rounded-[3rem] p-10 md:p-16 mb-32 relative overflow-hidden">
        <div className="absolute top-0 right-0 w-96 h-96 bg-brand-success/10 blur-[100px] rounded-full" />
        
        <h2 className="text-3xl font-bold text-foreground mb-10 relative z-10">Global Compliance Standards</h2>
        
        <div className="grid grid-cols-1 md:grid-cols-2 gap-10 relative z-10">
          
          <div className="space-y-6">
            <h3 className="text-xl font-bold text-brand-success flex items-center gap-2"><CheckCircle2 className="w-5 h-5" /> HIPAA (US)</h3>
            <p className="text-muted-foreground leading-relaxed">
              We adhere to the Health Insurance Portability and Accountability Act. Business Associate Agreements (BAAs) are available for all Enterprise tier customers, ensuring protected health information (PHI) is rigorously safeguarded.
            </p>
          </div>

          <div className="space-y-6">
            <h3 className="text-xl font-bold text-brand-success flex items-center gap-2"><CheckCircle2 className="w-5 h-5" /> GDPR (Europe)</h3>
            <p className="text-muted-foreground leading-relaxed">
              Fully compliant with the General Data Protection Regulation. Users have complete sovereignty over their data, including the right to be forgotten and data portability requests within 72 hours.
            </p>
          </div>

          <div className="space-y-6">
            <h3 className="text-xl font-bold text-brand-success flex items-center gap-2"><CheckCircle2 className="w-5 h-5" /> SOC 2 Type II</h3>
            <p className="text-muted-foreground leading-relaxed">
              NIVARA&apos;s internal controls regarding security, availability, and processing integrity have been certified by independent auditors.
            </p>
          </div>

          <div className="space-y-6">
            <h3 className="text-xl font-bold text-brand-success flex items-center gap-2"><CheckCircle2 className="w-5 h-5" /> Payment Card Industry (PCI-DSS)</h3>
            <p className="text-muted-foreground leading-relaxed">
              Wallet recharges and payments are processed through PCI-DSS Level 1 compliant partners. We do not store any sensitive card data on our servers.
            </p>
          </div>

        </div>
      </div>

      <div className="max-w-4xl mx-auto text-center">
        <h2 className="text-2xl font-bold text-foreground mb-6">Need detailed documentation?</h2>
        <p className="text-muted-foreground mb-8">
          Enterprise clients can request our full security whitepaper, SOC 2 reports, and compliance matrices.
        </p>
        <Button variant="outline" size="lg">Request Security Whitepaper</Button>
      </div>

    </div>
  );
}
