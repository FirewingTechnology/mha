"use client";

import { useState } from "react";
import { Hero } from "@/components/sections/Hero";
import { DiscoverExperts } from "@/components/sections/DiscoverExperts";
import { LibrarySection } from "@/components/sections/LibrarySection";
import { EnterpriseSection } from "@/components/sections/EnterpriseSection";
import { FaqSection } from "@/components/sections/FaqSection";
import { LiveDemo } from "@/components/demos/LiveDemo";

import dynamic from "next/dynamic";

// Widgets & Zones
import { MoodSelector } from "@/components/widgets/MoodSelector";
const WellnessZone = dynamic(
  () => import("@/components/sections/WellnessZone").then((mod) => mod.WellnessZone),
  { ssr: false }
);
import { AICompanionPreview } from "@/components/widgets/AICompanionPreview";
import { Button } from "@/components/ui/Button";
import Link from "next/link";
import { APP_DOWNLOAD_CONFIG } from "@/lib/appDownloads";
import { Sparkles } from "lucide-react";

export default function Home() {
  const [activeMood, setActiveMood] = useState<string | null>(null);

  return (
    <main className="min-h-screen selection:bg-brand-secondary selection:text-foreground overflow-clip bg-background">
      
      {/* 1. 8-Scene Emotional Story Hero */}
      <Hero />
      
      {/* 2. Mood Selection */}
      <section className="relative z-20 -mt-10 pb-16">
        <MoodSelector onSelect={setActiveMood} />
      </section>

      {/* 3. The Wellness Zone (10 Exercises in horizontal scroll) */}
      <WellnessZone />

      {/* 4. Experts (Human Connection) */}
      <DiscoverExperts />

      {/* 5. Healing Stories / Library */}
      <LibrarySection />
      
      {/* 7. Technology (AI Preview + Demo) */}
      <section className="py-32 relative px-6 lg:px-12 bg-background border-y border-white/5 overflow-hidden">
        <div className="absolute top-0 right-0 w-[800px] h-[800px] bg-brand-secondary/5 rounded-full blur-[120px] pointer-events-none" />
        
        <div className="max-w-7xl mx-auto flex flex-col lg:flex-row items-center gap-16 mb-24">
          <div className="flex-1 text-left relative z-10">
            <h2 className="text-5xl md:text-6xl font-heading font-bold mb-6 text-foreground drop-shadow-md">
              Powered by <span className="text-gradient">Intelligence</span>.
            </h2>
            <p className="text-xl text-muted-foreground mb-8">
              Experience the pinnacle of healthcare technology. Our AI companion is available 24/7, providing instant relief, session summaries, and personalized care routing.
            </p>
            <div className="liquid-glass p-8 rounded-3xl border border-brand-secondary/20">
              <div className="flex items-center gap-3 mb-4">
                <Sparkles className="text-brand-secondary" />
                <h4 className="text-xl font-semibold text-foreground">Military-grade Privacy</h4>
              </div>
              <p className="text-muted-foreground">End-to-end encrypted. Zero data sharing. Compliant with global healthcare standards (HIPAA, GDPR).</p>
            </div>
          </div>
          <div className="flex-1 w-full relative z-10 depth-bloom">
            <AICompanionPreview />
          </div>
        </div>

        {/* Live Demo Integration */}
        <div className="max-w-5xl mx-auto mt-24">
          <div className="text-center mb-16">
            <h3 className="text-3xl md:text-4xl font-heading font-bold text-foreground">A Seamless Experience</h3>
          </div>
          <div className="depth-bloom">
            <LiveDemo />
          </div>
        </div>
      </section>

      {/* 8. Enterprise */}
      <EnterpriseSection />
      
      {/* 9. Download App CTA */}
      <section className="py-24 bg-muted/20 border-y border-border/50 text-center">
        <h2 className="text-4xl md:text-5xl font-heading font-bold mb-6 text-foreground">
          Take your sanctuary anywhere.
        </h2>
        <p className="text-xl text-muted-foreground mb-8 max-w-2xl mx-auto">
          Download the NIVARA app for Android today. iOS is coming soon.
        </p>
        <div className="flex flex-wrap justify-center gap-4">
          <a
            href={APP_DOWNLOAD_CONFIG.androidApkUrl}
            download={APP_DOWNLOAD_CONFIG.androidFileName}
          >
            <Button size="lg" className="rounded-full px-8 py-6 text-lg">
              Download Android APK
            </Button>
          </a>
          <Button
            size="lg"
            variant="outline"
            disabled
            aria-disabled="true"
            className="rounded-full px-8 py-6 text-lg opacity-75 cursor-not-allowed"
          >
            App Store (iOS — Coming Soon)
          </Button>
          <Link href="/download">
            <Button size="lg" variant="ghost" className="rounded-full px-6 py-6 text-base">
              Download Options
            </Button>
          </Link>
        </div>
      </section>

      {/* 11. FAQ */}
      <FaqSection />

      {/* 12. Final CTA */}
      <section className="py-32 text-center relative overflow-hidden">
        <div className="absolute inset-0 aurora-bg opacity-30" />
        <div className="relative z-10 max-w-3xl mx-auto px-6">
          <h2 className="text-5xl md:text-7xl font-heading font-bold mb-8 text-foreground drop-shadow-xl">
            Ready to find your peace?
          </h2>
          <Button size="lg" className="rounded-full px-12 py-8 text-xl font-medium shadow-[0_0_40px_rgba(139,92,246,0.4)] hover:scale-105 transition-transform">
            Start Your Journey
          </Button>
        </div>
      </section>
    </main>
  );
}
