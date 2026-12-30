"use client";

import React from 'react';
import { motion } from 'framer-motion';
import { Smartphone, QrCode, Star, ShieldCheck, Zap, Download, Clock } from 'lucide-react';
import { Button } from '@/components/ui/Button';
import { APP_DOWNLOAD_CONFIG } from '@/lib/appDownloads';

export default function DownloadPage() {
  return (
    <div className="min-h-screen pt-32 pb-24 px-6 lg:px-12 overflow-hidden">
      
      <div className="max-w-7xl mx-auto grid grid-cols-1 lg:grid-cols-2 gap-20 items-center">
        
        {/* Left: Text & Actions */}
        <div className="order-2 lg:order-1">
          <div className="inline-flex items-center gap-2 px-3 py-1 rounded-full bg-brand-secondary/10 border border-brand-secondary/20 text-brand-accent text-sm font-semibold mb-6">
            <Smartphone className="w-4 h-4" /> NIVARA Mobile App
          </div>
          <h1 className="text-5xl md:text-7xl font-heading font-bold mb-6 text-foreground leading-tight">
            Therapy in your <span className="text-gradient">pocket.</span>
          </h1>
          <p className="text-xl text-muted-foreground mb-10 leading-relaxed">
            Download the NIVARA app to access instant mental health support, track your well-being, and connect with experts on the go.
          </p>
          
          <div className="flex flex-col sm:flex-row gap-6 mb-6">
            <a
              href={APP_DOWNLOAD_CONFIG.androidApkUrl}
              download={APP_DOWNLOAD_CONFIG.androidFileName}
              className="inline-flex"
            >
              <Button variant="primary" size="lg" className="h-16 px-8 gap-4 shadow-lg">
                <Download className="w-6 h-6" />
                <div className="text-left flex flex-col justify-center leading-tight">
                  <span className="text-[10px] font-semibold uppercase tracking-wider opacity-90">
                    Direct APK • v{APP_DOWNLOAD_CONFIG.androidVersion} ({APP_DOWNLOAD_CONFIG.androidSizeLabel})
                  </span>
                  <span className="text-lg font-bold">Download for Android</span>
                </div>
              </Button>
            </a>

            <div className="relative inline-flex">
              <Button
                variant="outline"
                size="lg"
                disabled
                aria-disabled="true"
                className="h-16 px-8 gap-4 border-foreground/20 opacity-75 cursor-not-allowed"
              >
                <svg viewBox="0 0 384 512" className="w-6 h-6 fill-current"><path d="M318.7 268.7c-.2-36.7 16.4-64.4 50-84.8-18.8-26.9-47.2-41.7-84.7-44.6-35.5-2.8-74.3 20.7-88.5 20.7-15 0-49.4-19.7-76.4-19.7C63.3 141.2 4 184.8 4 273.5q0 39.3 14.4 81.2c12.8 36.7 59 126.7 107.2 125.2 25.2-.6 43-17.9 75.8-17.9 31.8 0 48.3 17.9 76.4 17.3 48.6-.7 90.4-82.5 102.6-119.3-65.2-30.7-61.7-90-61.7-91.3zM34.4 43.4c2.8-84.4 79.8-115 163.2-115 1.6 68.6-59.1 115.6-163.2 115z" transform="translate(0, 100) scale(0.6)"/></svg>
                <div className="text-left flex flex-col justify-center leading-tight">
                  <span className="inline-flex items-center gap-1 text-[10px] font-semibold uppercase tracking-wider text-amber-500">
                    <Clock className="w-3 h-3" /> Coming Soon
                  </span>
                  <span className="text-lg font-bold text-foreground">App Store (iOS)</span>
                </div>
              </Button>
            </div>
          </div>

          <p className="text-xs text-muted-foreground mb-10">
            Android tip: If prompted by your browser or phone, allow &ldquo;Install unknown apps&rdquo; to install the signed NIVARA APK.
          </p>

          <div className="flex items-center gap-6 text-sm text-muted-foreground">
            <div className="flex items-center gap-2">
              <Star className="w-5 h-5 text-yellow-400 fill-yellow-400" />
              <span className="text-foreground font-bold text-lg">4.9/5</span>
            </div>
            <div className="w-px h-6 bg-foreground/10" />
            <div>Over 1M+ downloads</div>
          </div>
        </div>

        {/* Right: Phone Mockup & QR */}
        <div className="order-1 lg:order-2 relative">
          {/* Animated Glows */}
          <div className="absolute top-1/2 left-1/2 -translate-x-1/2 -translate-y-1/2 w-[120%] h-[120%] bg-brand-secondary/20 blur-[100px] rounded-full pointer-events-none" />
          
          <div className="relative z-10 flex justify-center">
            {/* Minimal CSS Phone Mockup */}
            <motion.div 
              initial={{ y: 20, opacity: 0 }}
              animate={{ y: 0, opacity: 1 }}
              transition={{ duration: 0.8, ease: "easeOut" }}
              className="w-[300px] h-[600px] bg-background border-[8px] border-slate-800 rounded-[3rem] shadow-2xl overflow-hidden relative"
            >
              <div className="absolute top-0 inset-x-0 h-6 bg-background z-20 flex justify-center rounded-b-3xl w-1/2 mx-auto"></div>
              <img src="https://images.unsplash.com/photo-1611162617213-7d7a39e9b1d7?q=80&w=400&auto=format&fit=crop" alt="App UI" className="w-full h-full object-cover opacity-80" />
              <div className="absolute inset-0 bg-gradient-to-t from-black via-transparent to-transparent" />
              <div className="absolute bottom-8 inset-x-6">
                <div className="glass-panel p-4 rounded-2xl border border-foreground/20 backdrop-blur-xl">
                  <div className="flex items-center gap-3 mb-2">
                    <ShieldCheck className="w-5 h-5 text-green-400" />
                    <span className="font-bold text-foreground text-sm">Secure Call</span>
                  </div>
                  <p className="text-xs text-secondary-foreground">End-to-end encrypted session with Dr. Sharma.</p>
                </div>
              </div>
            </motion.div>

            {/* QR Code Floating Card */}
            <motion.div 
              initial={{ x: 50, opacity: 0 }}
              animate={{ x: 0, opacity: 1 }}
              transition={{ duration: 0.8, delay: 0.3, ease: "easeOut" }}
              className="absolute -right-4 md:right-10 bottom-20 glass-panel p-4 rounded-2xl border border-foreground/10 shadow-2xl flex flex-col items-center"
            >
              <div className="w-24 h-24 bg-white p-2 rounded-xl mb-3">
                <QrCode className="w-full h-full text-black" />
              </div>
              <span className="text-xs font-bold text-foreground tracking-wider uppercase">Scan to DL</span>
            </motion.div>
          </div>
        </div>

      </div>

      <div className="max-w-7xl mx-auto mt-32 grid grid-cols-1 md:grid-cols-3 gap-8 border-t border-foreground/5 pt-16">
        {[
          { icon: Zap, title: "Instant Access", desc: "Connect with professionals in less than 60 seconds." },
          { icon: ShieldCheck, title: "Private & Secure", desc: "Enterprise-grade encryption for all your conversations." },
          { icon: Star, title: "Premium Experience", desc: "Award-winning interface designed for your mental peace." }
        ].map((feat, i) => (
          <div key={i} className="text-center">
            <div className="w-16 h-16 rounded-full bg-foreground/5 border border-foreground/10 flex items-center justify-center mx-auto mb-6 text-brand-accent">
              <feat.icon className="w-8 h-8" />
            </div>
            <h3 className="text-xl font-bold text-foreground mb-2">{feat.title}</h3>
            <p className="text-muted-foreground">{feat.desc}</p>
          </div>
        ))}
      </div>

    </div>
  );
}
