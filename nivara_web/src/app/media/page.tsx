"use client";

import { Play, Award, Image as ImageIcon, Download } from "lucide-react";
import { GlassCard } from "@/components/ui/GlassCard";

export default function MediaCenterPage() {
  return (
    <main className="min-h-screen pt-24 pb-16 px-6 lg:px-12 bg-[#05050A]">
      <div className="max-w-7xl mx-auto">
        <div className="text-center mb-16">
          <h1 className="text-4xl md:text-5xl font-heading font-bold mb-6 text-foreground">
            NIVARA <span className="text-gradient">Media Center</span>
          </h1>
          <p className="text-xl text-muted-foreground max-w-2xl mx-auto">
            Explore our latest videos, award recognitions, and high-quality brand assets.
          </p>
        </div>

        <div className="grid md:grid-cols-2 lg:grid-cols-4 gap-6 mb-16">
          {[
            { title: "Videos", count: "24", icon: Play },
            { title: "Awards", count: "12", icon: Award },
            { title: "Gallery", count: "145", icon: ImageIcon },
            { title: "Downloads", count: "8", icon: Download },
          ].map((item, i) => (
            <GlassCard key={i} className="p-6 text-center hover:-translate-y-1 transition-transform cursor-pointer">
              <div className="w-12 h-12 rounded-full bg-brand-primary/20 text-brand-accent flex items-center justify-center mx-auto mb-4">
                <item.icon className="w-6 h-6" />
              </div>
              <h3 className="text-xl font-bold text-foreground">{item.title}</h3>
              <p className="text-muted-foreground">{item.count} items</p>
            </GlassCard>
          ))}
        </div>

        <div className="mb-16">
          <h2 className="text-2xl font-bold text-foreground mb-6">Featured Videos</h2>
          <div className="grid md:grid-cols-2 gap-6">
            <div className="relative aspect-video rounded-2xl overflow-hidden group cursor-pointer border border-foreground/10">
              <div className="absolute inset-0 bg-slate-800" />
              <div className="absolute inset-0 bg-background/40 group-hover:bg-background/20 transition-colors" />
              <div className="absolute inset-0 flex items-center justify-center">
                <div className="w-16 h-16 rounded-full bg-foreground/20 backdrop-blur-md flex items-center justify-center text-foreground group-hover:scale-110 transition-transform">
                  <Play className="w-8 h-8 ml-1" />
                </div>
              </div>
              <div className="absolute bottom-0 inset-x-0 p-6 bg-gradient-to-t from-black to-transparent">
                <h3 className="text-lg font-bold text-foreground">NIVARA V3 Official Launch</h3>
                <p className="text-sm text-secondary-foreground">September 2026</p>
              </div>
            </div>
            
            <div className="relative aspect-video rounded-2xl overflow-hidden group cursor-pointer border border-foreground/10">
              <div className="absolute inset-0 bg-slate-800" />
              <div className="absolute inset-0 bg-background/40 group-hover:bg-background/20 transition-colors" />
              <div className="absolute inset-0 flex items-center justify-center">
                <div className="w-16 h-16 rounded-full bg-foreground/20 backdrop-blur-md flex items-center justify-center text-foreground group-hover:scale-110 transition-transform">
                  <Play className="w-8 h-8 ml-1" />
                </div>
              </div>
              <div className="absolute bottom-0 inset-x-0 p-6 bg-gradient-to-t from-black to-transparent">
                <h3 className="text-lg font-bold text-foreground">How NIVARA is changing lives</h3>
                <p className="text-sm text-secondary-foreground">August 2026</p>
              </div>
            </div>
          </div>
        </div>
      </div>
    </main>
  );
}
