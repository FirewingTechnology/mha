"use client";

import { BarChart3, Users, Clock, IndianRupee, TrendingUp, Calendar, MessageSquare, PhoneCall, Video } from "lucide-react";
import { GlassCard } from "@/components/ui/GlassCard";

const stats = [
  { label: "Today's Earnings", value: "₹4,250", icon: IndianRupee, trend: "+12.5%", positive: true },
  { label: "Active Queue", value: "3 Patients", icon: Users, trend: "High demand", positive: true },
  { label: "Consultation Hours", value: "5h 20m", icon: Clock, trend: "+45m", positive: true },
  { label: "Completion Rate", value: "98%", icon: TrendingUp, trend: "+2%", positive: true },
];

const sessions = [
  { name: "Aarav K.", type: "Video", time: "10:30 AM", duration: "45 min", fee: "₹1,200", status: "Completed" },
  { name: "Sneha M.", type: "Audio", time: "11:45 AM", duration: "30 min", fee: "₹750", status: "Completed" },
  { name: "Rahul S.", type: "Chat", time: "02:00 PM", duration: "15 min", fee: "₹250", status: "In Progress" },
  { name: "Priya D.", type: "Video", time: "03:15 PM", duration: "60 min", fee: "₹1,500", status: "Waiting" },
];

export default function ExpertDashboardDemo() {
  return (
    <main className="min-h-screen pt-24 pb-16 px-6 lg:px-12 bg-[#05050A]">
      <div className="max-w-7xl mx-auto">
        <div className="flex flex-col md:flex-row md:items-center justify-between mb-10">
          <div>
            <h1 className="text-3xl font-heading font-bold text-foreground mb-2">Expert Dashboard</h1>
            <p className="text-muted-foreground">Welcome back, Dr. Sharma. Here&apos;s your practice overview.</p>
          </div>
          <div className="mt-4 md:mt-0 flex items-center gap-4">
            <div className="flex items-center gap-2 bg-emerald-500/10 text-emerald-400 px-4 py-2 rounded-full border border-emerald-500/20">
              <div className="w-2 h-2 rounded-full bg-emerald-500 animate-pulse"></div>
              <span className="text-sm font-medium">Online & Accepting Requests</span>
            </div>
          </div>
        </div>

        {/* Stats Grid */}
        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6 mb-10">
          {stats.map((stat, i) => (
            <GlassCard key={i} className="p-6">
              <div className="flex justify-between items-start mb-4">
                <div className="p-3 bg-foreground/5 rounded-xl border border-foreground/10">
                  <stat.icon className="w-5 h-5 text-brand-accent" />
                </div>
                <span className={`text-xs font-medium px-2 py-1 rounded-full ${stat.positive ? 'bg-emerald-500/10 text-emerald-400' : 'bg-red-500/10 text-red-400'}`}>
                  {stat.trend}
                </span>
              </div>
              <h3 className="text-muted-foreground text-sm mb-1">{stat.label}</h3>
              <p className="text-2xl font-bold text-foreground">{stat.value}</p>
            </GlassCard>
          ))}
        </div>

        <div className="grid lg:grid-cols-3 gap-8">
          {/* Main Content Area */}
          <div className="lg:col-span-2 space-y-8">
            <GlassCard className="p-6">
              <div className="flex justify-between items-center mb-6">
                <h2 className="text-lg font-bold text-foreground">Today&apos;s Sessions</h2>
                <button className="text-sm text-brand-accent hover:underline">View All</button>
              </div>
              <div className="overflow-x-auto">
                <table className="w-full text-sm text-left">
                  <thead className="text-xs text-muted-foreground uppercase bg-foreground/5 border-b border-foreground/10">
                    <tr>
                      <th className="px-4 py-3 rounded-tl-xl">Patient</th>
                      <th className="px-4 py-3">Type</th>
                      <th className="px-4 py-3">Time</th>
                      <th className="px-4 py-3">Fee</th>
                      <th className="px-4 py-3 rounded-tr-xl">Status</th>
                    </tr>
                  </thead>
                  <tbody>
                    {sessions.map((s, i) => (
                      <tr key={i} className="border-b border-foreground/5 hover:bg-foreground/5 transition-colors">
                        <td className="px-4 py-4 font-medium text-foreground">{s.name}</td>
                        <td className="px-4 py-4">
                          <div className="flex items-center gap-2 text-secondary-foreground">
                            {s.type === 'Video' ? <Video className="w-4 h-4 text-blue-400" /> : 
                             s.type === 'Audio' ? <PhoneCall className="w-4 h-4 text-emerald-400" /> : 
                             <MessageSquare className="w-4 h-4 text-purple-400" />}
                            {s.type}
                          </div>
                        </td>
                        <td className="px-4 py-4 text-secondary-foreground">
                          <div>{s.time}</div>
                          <div className="text-xs text-muted-foreground">{s.duration}</div>
                        </td>
                        <td className="px-4 py-4 font-medium text-emerald-400">{s.fee}</td>
                        <td className="px-4 py-4">
                          <span className={`px-2.5 py-1 rounded-full text-xs font-medium ${
                            s.status === 'Completed' ? 'bg-emerald-500/10 text-emerald-400' :
                            s.status === 'In Progress' ? 'bg-blue-500/10 text-blue-400 animate-pulse' :
                            'bg-amber-500/10 text-amber-400'
                          }`}>
                            {s.status}
                          </span>
                        </td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            </GlassCard>
            
            <GlassCard className="p-6">
              <h2 className="text-lg font-bold text-foreground mb-6">Revenue Analytics</h2>
              <div className="h-64 flex items-end justify-between gap-2">
                {[40, 70, 45, 90, 65, 85, 100].map((h, i) => (
                  <div key={i} className="w-full relative group">
                    <div className="absolute -top-10 left-1/2 -translate-x-1/2 opacity-0 group-hover:opacity-100 transition-opacity bg-slate-800 text-foreground text-xs px-2 py-1 rounded">₹{h * 50}</div>
                    <div className="bg-brand-primary/20 hover:bg-brand-primary border border-brand-accent/30 rounded-t-sm w-full transition-all duration-300" style={{ height: `${h}%` }}></div>
                    <div className="text-center text-xs text-muted-foreground mt-2">{'SMTWTFS'[i]}</div>
                  </div>
                ))}
              </div>
            </GlassCard>
          </div>

          {/* Sidebar */}
          <div className="space-y-6">
            <GlassCard className="p-6">
              <h2 className="text-lg font-bold text-foreground mb-4">Patient Queue</h2>
              <div className="space-y-4">
                {[
                  { name: "Karan T.", wait: "5 mins", type: "Chat" },
                  { name: "Neha P.", wait: "12 mins", type: "Video" }
                ].map((q, i) => (
                  <div key={i} className="bg-foreground/5 border border-foreground/10 p-3 rounded-xl flex justify-between items-center">
                    <div>
                      <div className="text-foreground font-medium text-sm">{q.name}</div>
                      <div className="text-xs text-muted-foreground flex items-center gap-1 mt-1">
                        <Clock className="w-3 h-3" /> Waiting {q.wait}
                      </div>
                    </div>
                    <button className="bg-brand-primary text-foreground text-xs px-3 py-1.5 rounded-lg font-medium hover:bg-brand-primary/80 transition-colors">
                      Accept
                    </button>
                  </div>
                ))}
              </div>
            </GlassCard>
            
            <GlassCard className="p-6 bg-gradient-to-br from-brand-secondary/40 to-brand-primary/20 border-brand-accent/30">
              <div className="flex items-start gap-4">
                <div className="p-3 bg-brand-accent/20 rounded-xl text-brand-accent">
                  <BarChart3 className="w-6 h-6" />
                </div>
                <div>
                  <h3 className="text-foreground font-bold mb-1">Weekly Goal</h3>
                  <p className="text-sm text-secondary-foreground mb-3">You&apos;re 85% towards your weekly earnings goal.</p>
                  <div className="w-full h-2 bg-background/50 rounded-full overflow-hidden">
                    <div className="h-full bg-brand-accent w-[85%] rounded-full"></div>
                  </div>
                </div>
              </div>
            </GlassCard>
          </div>
        </div>
      </div>
    </main>
  );
}
