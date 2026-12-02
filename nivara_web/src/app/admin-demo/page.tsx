"use client";

import { Activity, Users, ShieldAlert, HeartPulse, PieChart, TrendingUp, IndianRupee, MapPin } from "lucide-react";
import { GlassCard } from "@/components/ui/GlassCard";

const metrics = [
  { label: "Total Platform Users", value: "24,592", trend: "+12%", icon: Users },
  { label: "Active Experts", value: "1,204", trend: "+5%", icon: HeartPulse },
  { label: "Daily Revenue", value: "₹4.2L", trend: "+18%", icon: IndianRupee },
  { label: "Avg Session Duration", value: "42 min", trend: "+2 min", icon: Activity },
];

export default function AdminDashboardDemo() {
  return (
    <main className="min-h-screen pt-24 pb-16 px-6 lg:px-12 bg-[#05050A]">
      <div className="max-w-[1400px] mx-auto">
        <div className="flex flex-col md:flex-row md:items-center justify-between mb-10">
          <div>
            <h1 className="text-3xl font-heading font-bold text-foreground mb-2">Super Admin Dashboard</h1>
            <p className="text-muted-foreground">System overview and real-time platform metrics.</p>
          </div>
          <div className="mt-4 md:mt-0 flex gap-3">
            <button className="bg-foreground/10 text-foreground px-4 py-2 rounded-lg border border-foreground/20 text-sm font-medium hover:bg-foreground/20 transition-colors">
              Generate Report
            </button>
            <button className="bg-brand-primary text-foreground px-4 py-2 rounded-lg text-sm font-medium shadow-lg shadow-brand-primary/30">
              System Settings
            </button>
          </div>
        </div>

        {/* Top Metrics */}
        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6 mb-8">
          {metrics.map((m, i) => (
            <GlassCard key={i} className="p-6">
              <div className="flex justify-between items-start mb-4">
                <div className="text-muted-foreground font-medium text-sm">{m.label}</div>
                <div className="p-2 bg-foreground/5 rounded-lg text-brand-accent">
                  <m.icon className="w-5 h-5" />
                </div>
              </div>
              <div className="flex items-end gap-3">
                <h3 className="text-3xl font-bold text-foreground">{m.value}</h3>
                <span className="text-emerald-400 text-sm font-medium mb-1">{m.trend}</span>
              </div>
            </GlassCard>
          ))}
        </div>

        <div className="grid lg:grid-cols-3 gap-8">
          {/* Main Chart Area */}
          <div className="lg:col-span-2 space-y-8">
            <GlassCard className="p-6">
              <div className="flex justify-between items-center mb-6">
                <h2 className="text-lg font-bold text-foreground">Platform Usage (Real-time)</h2>
                <div className="flex gap-2">
                  <span className="text-xs bg-foreground/10 text-foreground px-3 py-1 rounded-full border border-foreground/20 cursor-pointer">Live</span>
                  <span className="text-xs text-muted-foreground px-3 py-1 cursor-pointer">24h</span>
                </div>
              </div>
              
              {/* Mock Area Chart */}
              <div className="h-72 w-full relative">
                {/* Grid lines */}
                <div className="absolute inset-0 flex flex-col justify-between border-l border-b border-foreground/10 pb-6 pl-2">
                  {[4,3,2,1,0].map(i => (
                    <div key={i} className="w-full h-px bg-foreground/5 relative">
                      <span className="absolute -left-8 -top-3 text-xs text-muted-foreground">{i * 25}k</span>
                    </div>
                  ))}
                </div>
                {/* SVG Graph simulation */}
                <svg className="absolute inset-0 h-full w-full" preserveAspectRatio="none">
                  <path d="M0,200 C50,150 100,180 150,100 C200,20 250,120 300,50 C350,-20 400,80 500,200 L500,288 L0,288 Z" fill="url(#grad)" opacity="0.5" />
                  <path d="M0,200 C50,150 100,180 150,100 C200,20 250,120 300,50 C350,-20 400,80 500,200" fill="none" stroke="#2DD4BF" strokeWidth="3" />
                  <defs>
                    <linearGradient id="grad" x1="0" y1="0" x2="0" y2="1">
                      <stop offset="0%" stopColor="#2DD4BF" stopOpacity="0.4" />
                      <stop offset="100%" stopColor="#2DD4BF" stopOpacity="0" />
                    </linearGradient>
                  </defs>
                </svg>
              </div>
            </GlassCard>

            <div className="grid md:grid-cols-2 gap-6">
              <GlassCard className="p-6">
                <h2 className="text-lg font-bold text-foreground mb-4">Top Regions</h2>
                <div className="space-y-4">
                  {[
                    { loc: "Mumbai, MH", val: "32%", bar: "80%" },
                    { loc: "Bengaluru, KA", val: "24%", bar: "60%" },
                    { loc: "Delhi, DL", val: "18%", bar: "45%" },
                    { loc: "Pune, MH", val: "12%", bar: "30%" },
                  ].map((r, i) => (
                    <div key={i}>
                      <div className="flex justify-between text-sm mb-1">
                        <span className="text-secondary-foreground flex items-center gap-1"><MapPin className="w-3 h-3 text-brand-accent"/> {r.loc}</span>
                        <span className="text-foreground font-medium">{r.val}</span>
                      </div>
                      <div className="h-1.5 bg-foreground/10 rounded-full overflow-hidden">
                        <div className="h-full bg-brand-primary rounded-full" style={{ width: r.bar }}></div>
                      </div>
                    </div>
                  ))}
                </div>
              </GlassCard>

              <GlassCard className="p-6">
                <h2 className="text-lg font-bold text-foreground mb-4">System Health</h2>
                <div className="space-y-4">
                  <div className="flex items-center justify-between p-3 bg-emerald-500/10 border border-emerald-500/20 rounded-xl">
                    <div className="flex items-center gap-3">
                      <div className="w-2 h-2 rounded-full bg-emerald-500 animate-pulse"></div>
                      <span className="text-emerald-400 font-medium text-sm">Video Servers</span>
                    </div>
                    <span className="text-xs text-emerald-500">99.99% Uptime</span>
                  </div>
                  <div className="flex items-center justify-between p-3 bg-emerald-500/10 border border-emerald-500/20 rounded-xl">
                    <div className="flex items-center gap-3">
                      <div className="w-2 h-2 rounded-full bg-emerald-500 animate-pulse"></div>
                      <span className="text-emerald-400 font-medium text-sm">Wallet API</span>
                    </div>
                    <span className="text-xs text-emerald-500">12ms latency</span>
                  </div>
                  <div className="flex items-center justify-between p-3 bg-amber-500/10 border border-amber-500/20 rounded-xl">
                    <div className="flex items-center gap-3">
                      <div className="w-2 h-2 rounded-full bg-amber-500"></div>
                      <span className="text-amber-400 font-medium text-sm">Chat DB Load</span>
                    </div>
                    <span className="text-xs text-amber-500">Warning (78%)</span>
                  </div>
                </div>
              </GlassCard>
            </div>
          </div>

          {/* Right Sidebar */}
          <div className="space-y-6">
            <GlassCard className="p-6 bg-red-500/5 border-red-500/20">
              <div className="flex items-center gap-2 mb-4 text-red-400">
                <ShieldAlert className="w-5 h-5" />
                <h2 className="text-lg font-bold">Fraud Alerts (3)</h2>
              </div>
              <div className="space-y-3">
                <div className="bg-background/40 p-3 rounded-lg border border-red-500/10">
                  <div className="text-foreground text-sm font-medium">Multiple failed payments</div>
                  <div className="text-xs text-muted-foreground mt-1">User ID: #84920 • 2 mins ago</div>
                  <button className="text-xs text-red-400 font-medium mt-2 hover:underline">Review Account</button>
                </div>
                <div className="bg-background/40 p-3 rounded-lg border border-red-500/10">
                  <div className="text-foreground text-sm font-medium">Suspicious login location</div>
                  <div className="text-xs text-muted-foreground mt-1">Expert ID: #1045 • 15 mins ago</div>
                  <button className="text-xs text-red-400 font-medium mt-2 hover:underline">Lock Account</button>
                </div>
              </div>
            </GlassCard>

            <GlassCard className="p-6">
              <h2 className="text-lg font-bold text-foreground mb-4">Recent Transactions</h2>
              <div className="space-y-4">
                {[
                  { user: "User #9921", amt: "+₹1500", type: "Wallet Add", status: "Success" },
                  { user: "User #4410", amt: "-₹250", type: "Session Payout", status: "Processed" },
                  { user: "Expert #120", amt: "-₹4500", type: "Withdrawal", status: "Pending" },
                  { user: "User #8821", amt: "+₹500", type: "Wallet Add", status: "Success" },
                ].map((t, i) => (
                  <div key={i} className="flex justify-between items-center pb-3 border-b border-foreground/5 last:border-0 last:pb-0">
                    <div>
                      <div className="text-foreground text-sm font-medium">{t.user}</div>
                      <div className="text-xs text-muted-foreground">{t.type}</div>
                    </div>
                    <div className="text-right">
                      <div className={`text-sm font-bold ${t.amt.startsWith('+') ? 'text-emerald-400' : 'text-secondary-foreground'}`}>{t.amt}</div>
                      <div className={`text-xs ${t.status === 'Success' || t.status === 'Processed' ? 'text-emerald-500' : 'text-amber-500'}`}>{t.status}</div>
                    </div>
                  </div>
                ))}
              </div>
              <button className="w-full mt-4 text-sm text-brand-accent hover:underline py-2">View All Transactions</button>
            </GlassCard>
          </div>
        </div>
      </div>
    </main>
  );
}
