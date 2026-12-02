"use client";

import { Download, FileText, Briefcase, Mail } from "lucide-react";
import { GlassCard } from "@/components/ui/GlassCard";
import { Button } from "@/components/ui/Button";

export default function PressKitPage() {
  return (
    <main className="min-h-screen pt-24 pb-16 px-6 lg:px-12 bg-[#05050A]">
      <div className="max-w-4xl mx-auto">
        <div className="text-center mb-16">
          <h1 className="text-4xl md:text-5xl font-heading font-bold mb-6 text-foreground">
            <span className="text-gradient">Press Kit</span>
          </h1>
          <p className="text-xl text-muted-foreground">
            Everything you need to cover NIVARA in your publication.
          </p>
        </div>

        <div className="grid md:grid-cols-2 gap-8 mb-12">
          <GlassCard className="p-8">
            <div className="w-12 h-12 rounded-xl bg-brand-primary/20 text-brand-accent flex items-center justify-center mb-6">
              <FileText className="w-6 h-6" />
            </div>
            <h2 className="text-2xl font-bold text-foreground mb-2">Brand Assets</h2>
            <p className="text-muted-foreground mb-6">Download high-resolution logos, brand guidelines, and color palettes.</p>
            <Button className="w-full flex items-center justify-center gap-2">
              <Download className="w-4 h-4" /> Download .ZIP (45 MB)
            </Button>
          </GlassCard>

          <GlassCard className="p-8">
            <div className="w-12 h-12 rounded-xl bg-purple-500/20 text-purple-400 flex items-center justify-center mb-6">
              <Briefcase className="w-6 h-6" />
            </div>
            <h2 className="text-2xl font-bold text-foreground mb-2">Company Fact Sheet</h2>
            <p className="text-muted-foreground mb-6">Quick facts, mission statement, history, and key milestones.</p>
            <Button variant="secondary" className="w-full flex items-center justify-center gap-2">
              <Download className="w-4 h-4" /> Download PDF (2 MB)
            </Button>
          </GlassCard>
        </div>

        <GlassCard className="p-8 text-center border-brand-accent/20 bg-gradient-to-b from-brand-secondary/10 to-transparent">
          <Mail className="w-8 h-8 text-brand-accent mx-auto mb-4" />
          <h2 className="text-2xl font-bold text-foreground mb-2">Press Contact</h2>
          <p className="text-muted-foreground mb-6 max-w-md mx-auto">
            For media inquiries, interview requests, or additional materials, please contact our PR team.
          </p>
          <a href="mailto:press@nivara.in" className="text-brand-accent font-bold text-lg hover:underline">press@nivara.in</a>
        </GlassCard>
      </div>
    </main>
  );
}
