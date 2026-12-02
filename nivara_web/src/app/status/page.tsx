"use client";

import React from 'react';
import { Activity, CheckCircle2, AlertTriangle, Clock } from 'lucide-react';

const systems = [
  { name: "Global API Gateway", status: "operational", uptime: "99.99%" },
  { name: "User Authentication (Firebase)", status: "operational", uptime: "100%" },
  { name: "Primary Database (PostgreSQL)", status: "operational", uptime: "99.98%" },
  { name: "Real-time Chat Engine", status: "operational", uptime: "99.99%" },
  { name: "Video & Audio Signaling (WebRTC)", status: "operational", uptime: "99.95%" },
  { name: "Payment Processing (Stripe)", status: "operational", uptime: "100%" },
  { name: "Push Notifications", status: "operational", uptime: "99.97%" },
  { name: "Expert Matching AI", status: "operational", uptime: "99.99%" }
];

export default function StatusPage() {
  return (
    <div className="min-h-screen pt-32 pb-24 px-6 lg:px-12">
      
      <div className="max-w-4xl mx-auto mb-16">
        <h1 className="text-4xl md:text-6xl font-heading font-bold mb-6 text-foreground">
          System <span className="text-gradient">Status</span>
        </h1>
        <p className="text-xl text-muted-foreground mb-8">
          Real-time visibility into the performance and availability of the NIVARA platform.
        </p>
        
        {/* Main Status Banner */}
        <div className="glass-panel p-6 md:p-8 rounded-2xl border border-green-500/30 bg-green-500/5 flex flex-col md:flex-row items-center justify-between gap-6">
          <div className="flex items-center gap-4">
            <div className="w-12 h-12 rounded-full bg-green-500/20 flex items-center justify-center border-2 border-green-500">
              <CheckCircle2 className="w-6 h-6 text-green-500" />
            </div>
            <div>
              <h2 className="text-2xl font-bold text-foreground">All Systems Operational</h2>
              <p className="text-green-400 text-sm">Last updated: Just now</p>
            </div>
          </div>
          <div className="text-right">
            <div className="text-3xl font-mono font-bold text-foreground">99.99%</div>
            <div className="text-sm text-muted-foreground">90-Day Uptime</div>
          </div>
        </div>
      </div>

      <div className="max-w-4xl mx-auto">
        <h3 className="text-xl font-bold text-foreground mb-6">Core Services</h3>
        
        <div className="glass-panel rounded-3xl border border-foreground/10 overflow-hidden divide-y divide-white/10 mb-16">
          {systems.map((sys, i) => (
            <div key={i} className="p-6 flex items-center justify-between hover:bg-foreground/5 transition-colors">
              <span className="font-medium text-foreground">{sys.name}</span>
              <div className="flex items-center gap-6">
                <span className="text-xs text-muted-foreground font-mono hidden sm:inline-block">{sys.uptime}</span>
                <div className="flex items-center gap-2">
                  <span className="w-2.5 h-2.5 rounded-full bg-green-500 shadow-[0_0_10px_rgba(34,197,94,0.8)] animate-pulse" />
                  <span className="text-sm text-green-400 font-bold uppercase tracking-wider">Operational</span>
                </div>
              </div>
            </div>
          ))}
        </div>

        {/* Incident History */}
        <h3 className="text-xl font-bold text-foreground mb-6">Past Incidents</h3>
        <div className="space-y-6">
          
          <div className="glass-panel p-6 rounded-2xl border border-foreground/5">
            <div className="flex items-center gap-3 mb-4">
              <Activity className="w-5 h-5 text-muted-foreground" />
              <h4 className="font-bold text-foreground text-lg">Degraded Video Quality (Asia Pacific)</h4>
            </div>
            <p className="text-sm text-secondary-foreground mb-6">
              Some users experienced increased latency during video consultations due to a regional ISP routing issue. The issue was resolved by falling back to secondary TURN servers.
            </p>
            <div className="space-y-4 border-l-2 border-foreground/10 pl-4 text-sm">
              <div>
                <span className="text-muted-foreground block mb-1">Oct 12, 14:30 UTC</span>
                <span className="text-green-400 font-medium">Resolved</span> - Services have fully recovered and are operating normally.
              </div>
              <div>
                <span className="text-muted-foreground block mb-1">Oct 12, 14:05 UTC</span>
                <span className="text-yellow-400 font-medium">Monitoring</span> - A fix has been implemented and we are monitoring the results.
              </div>
              <div>
                <span className="text-muted-foreground block mb-1">Oct 12, 13:45 UTC</span>
                <span className="text-red-400 font-medium">Investigating</span> - We are currently investigating reports of degraded video performance in the AP region.
              </div>
            </div>
          </div>

          <div className="glass-panel p-6 rounded-2xl border border-foreground/5 opacity-70 hover:opacity-100 transition-opacity">
            <div className="flex items-center gap-3 mb-2">
              <CheckCircle2 className="w-5 h-5 text-green-500" />
              <h4 className="font-bold text-foreground text-lg">Scheduled Maintenance: Database Upgrades</h4>
            </div>
            <p className="text-sm text-muted-foreground mb-2">Oct 05, 02:00 UTC</p>
            <p className="text-sm text-secondary-foreground">
              Routine maintenance was completed successfully with zero downtime thanks to our multi-AZ failover cluster.
            </p>
          </div>

        </div>

      </div>

    </div>
  );
}
