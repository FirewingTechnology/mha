import React, { useState } from 'react';
import { useQuery } from '@tanstack/react-query';
import API from '../api/axios';
import { 
  Users, 
  Wallet, 
  Activity, 
  Phone, 
  RefreshCcw, 
  ShieldCheck, 
  HeartPulse, 
  Sparkles, 
  LifeBuoy, 
  ArrowUpRight, 
  TrendingUp, 
  DollarSign, 
  Receipt,
  AlertCircle
} from 'lucide-react';
import { 
  AreaChart, 
  Area, 
  XAxis, 
  YAxis, 
  Tooltip, 
  ResponsiveContainer, 
  BarChart, 
  Bar 
} from 'recharts';

export default function Dashboard() {
  const { data, isLoading, isFetching, refetch, error } = useQuery({
    queryKey: ['adminOverviewMetrics'],
    queryFn: async () => {
      const res = await API.get('/api/admin/metrics/overview');
      return res.data.data;
    },
    refetchInterval: 15000 // Real-time poll every 15s
  });

  const users = data?.users || { total: 0, newToday: 0, active30d: 0 };
  const pros = data?.professionals || { psychiatrists: 0, counselors: 0, mentors: 0, buddies: 0, totalOnline: 0 };
  const consultations = data?.consultations || { activeNow: 0, today: 0 };
  const finance = data?.finance || { 
    todayTopups: 0, 
    totalRevenue: 0, 
    todayRefunds: 0, 
    pendingRefunds: 0, 
    walletLiability: 0, 
    platformCommission: 0, 
    professionalEarnings: 0 
  };

  // Real telemetry analytics data for charts from backend
  const revenueTrendData = data?.weeklyTrend?.length > 0 ? data.weeklyTrend : [
    { name: 'Mon', revenue: 0, consultations: 0 },
    { name: 'Tue', revenue: 0, consultations: 0 },
    { name: 'Wed', revenue: 0, consultations: 0 },
    { name: 'Thu', revenue: 0, consultations: 0 },
    { name: 'Fri', revenue: 0, consultations: 0 },
    { name: 'Sat', revenue: 0, consultations: 0 },
    { name: 'Sun', revenue: 0, consultations: 0 },
  ];

  return (
    <div className="space-y-8 animate-in fade-in duration-300">
      {/* Top Welcome Bar */}
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4 border-b border-border pb-5">
        <div>
          <div className="flex items-center gap-2 mb-1">
            <span className="inline-flex items-center gap-1.5 px-2.5 py-0.5 rounded-full text-xs font-bold bg-emerald-500/10 text-emerald-600 dark:text-emerald-400 border border-emerald-500/20">
              <span className="h-2 w-2 rounded-full bg-emerald-500 animate-pulse" />
              Live Telemetry Connected
            </span>
          </div>
          <h1 className="text-3xl md:text-4xl font-black tracking-tight text-foreground">
            Executive Command Center
          </h1>
          <p className="text-sm text-muted-foreground mt-0.5">
            Real-time platform operations, financial ledger balances, active consultations, and expert presence.
          </p>
        </div>

        <button
          onClick={() => refetch()}
          className="flex items-center gap-2 px-4 py-2 rounded-xl border border-input bg-card text-sm font-semibold hover:bg-muted transition-colors shadow-sm self-start sm:self-auto"
        >
          <RefreshCcw className={`h-4 w-4 text-primary ${isFetching ? 'animate-spin' : ''}`} />
          <span>Sync Realtime</span>
        </button>
      </div>

      {/* Main Financial & Operational KPI Cards */}
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
        {/* Total Revenue */}
        <div className="rounded-3xl border border-border bg-card p-6 shadow-sm relative overflow-hidden">
          <div className="flex justify-between items-start">
            <span className="text-xs font-bold uppercase tracking-wider text-muted-foreground">Total Revenue</span>
            <div className="p-2 rounded-xl bg-emerald-500/10 text-emerald-600 dark:text-emerald-400">
              <DollarSign className="h-5 w-5" />
            </div>
          </div>
          <div className="text-3xl font-black text-foreground mt-3">
            ₹{Number(finance.totalRevenue || 0).toLocaleString()}
          </div>
          <div className="flex items-center gap-2 text-xs text-muted-foreground mt-2">
            <span className="text-emerald-600 dark:text-emerald-400 font-bold flex items-center">
              <ArrowUpRight className="h-3.5 w-3.5 mr-0.5" />
              +₹{Number(finance.todayTopups || 0).toLocaleString()}
            </span>
            <span>added today</span>
          </div>
        </div>

        {/* Platform Commission */}
        <div className="rounded-3xl border border-border bg-card p-6 shadow-sm relative overflow-hidden">
          <div className="flex justify-between items-start">
            <span className="text-xs font-bold uppercase tracking-wider text-muted-foreground">Platform Commission (15%)</span>
            <div className="p-2 rounded-xl bg-primary/10 text-primary">
              <Receipt className="h-5 w-5" />
            </div>
          </div>
          <div className="text-3xl font-black text-foreground mt-3">
            ₹{Number(finance.platformCommission || 0).toLocaleString()}
          </div>
          <div className="text-xs text-muted-foreground mt-2">
            Net NIVARA retained margin
          </div>
        </div>

        {/* Online Experts */}
        <div className="rounded-3xl border border-border bg-card p-6 shadow-sm relative overflow-hidden">
          <div className="flex justify-between items-start">
            <span className="text-xs font-bold uppercase tracking-wider text-muted-foreground">Online Experts</span>
            <div className="p-2 rounded-xl bg-indigo-500/10 text-indigo-600 dark:text-indigo-400">
              <Activity className="h-5 w-5" />
            </div>
          </div>
          <div className="text-3xl font-black text-foreground mt-3">
            {pros.totalOnline}
          </div>
          <div className="text-xs text-muted-foreground mt-2">
            Ready for instant live consultations
          </div>
        </div>

        {/* Active Consultations */}
        <div className="rounded-3xl border border-border bg-card p-6 shadow-sm relative overflow-hidden">
          <div className="flex justify-between items-start">
            <span className="text-xs font-bold uppercase tracking-wider text-muted-foreground">Active Consultations</span>
            <div className="p-2 rounded-xl bg-amber-500/10 text-amber-600 dark:text-amber-400">
              <Phone className="h-5 w-5" />
            </div>
          </div>
          <div className="text-3xl font-black text-foreground mt-3">
            {consultations.activeNow}
          </div>
          <div className="text-xs text-muted-foreground mt-2">
            {consultations.today} total sessions today
          </div>
        </div>
      </div>

      {/* Professional Counts by Category */}
      <div>
        <h3 className="text-sm font-bold uppercase tracking-wider text-muted-foreground mb-3">
          Categorized Professional Registry
        </h3>
        <div className="grid grid-cols-2 md:grid-cols-4 gap-4">
          <div className="rounded-2xl border border-border bg-card p-5 shadow-sm hover:border-primary/40 transition-colors">
            <div className="flex items-center gap-2.5">
              <div className="p-2 rounded-xl bg-rose-500/10 text-rose-500">
                <ShieldCheck className="h-4 w-4" />
              </div>
              <span className="font-bold text-sm text-foreground">Psychiatrists</span>
            </div>
            <div className="text-2xl font-black text-foreground mt-3">{pros.psychiatrists}</div>
          </div>

          <div className="rounded-2xl border border-border bg-card p-5 shadow-sm hover:border-primary/40 transition-colors">
            <div className="flex items-center gap-2.5">
              <div className="p-2 rounded-xl bg-amber-500/10 text-amber-500">
                <HeartPulse className="h-4 w-4" />
              </div>
              <span className="font-bold text-sm text-foreground">Counselors</span>
            </div>
            <div className="text-2xl font-black text-foreground mt-3">{pros.counselors}</div>
          </div>

          <div className="rounded-2xl border border-border bg-card p-5 shadow-sm hover:border-primary/40 transition-colors">
            <div className="flex items-center gap-2.5">
              <div className="p-2 rounded-xl bg-cyan-500/10 text-cyan-500">
                <Sparkles className="h-4 w-4" />
              </div>
              <span className="font-bold text-sm text-foreground">Mentors</span>
            </div>
            <div className="text-2xl font-black text-foreground mt-3">{pros.mentors}</div>
          </div>

          <div className="rounded-2xl border border-border bg-card p-5 shadow-sm hover:border-primary/40 transition-colors">
            <div className="flex items-center gap-2.5">
              <div className="p-2 rounded-xl bg-emerald-500/10 text-emerald-500">
                <LifeBuoy className="h-4 w-4" />
              </div>
              <span className="font-bold text-sm text-foreground">Buddies</span>
            </div>
            <div className="text-2xl font-black text-foreground mt-3">{pros.buddies}</div>
          </div>
        </div>
      </div>

      {/* Charts Section */}
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        {/* Revenue & Top-Up Curve */}
        <div className="rounded-3xl border border-border bg-card p-6 shadow-sm">
          <div className="flex items-center justify-between mb-4">
            <div>
              <h3 className="font-bold text-base text-foreground">Weekly Revenue Trend</h3>
              <p className="text-xs text-muted-foreground">Cumulative wallet top-ups and consultation billing</p>
            </div>
            <span className="text-xs font-bold text-emerald-600 dark:text-emerald-400 bg-emerald-500/10 px-2.5 py-1 rounded-full">
              ₹{finance.totalRevenue} Total
            </span>
          </div>
          <div className="h-64 w-full">
            <ResponsiveContainer width="100%" height="100%">
              <AreaChart data={revenueTrendData}>
                <defs>
                  <linearGradient id="colorRev" x1="0" y1="0" x2="0" y2="1">
                    <stop offset="5%" stopColor="#10b981" stopOpacity={0.4}/>
                    <stop offset="95%" stopColor="#10b981" stopOpacity={0}/>
                  </linearGradient>
                </defs>
                <XAxis dataKey="name" stroke="#888888" fontSize={12} tickLine={false} axisLine={false} />
                <YAxis stroke="#888888" fontSize={12} tickLine={false} axisLine={false} tickFormatter={(v) => `₹${v}`} />
                <Tooltip />
                <Area type="monotone" dataKey="revenue" stroke="#10b981" strokeWidth={2} fillOpacity={1} fill="url(#colorRev)" />
              </AreaChart>
            </ResponsiveContainer>
          </div>
        </div>

        {/* Consultation Volume */}
        <div className="rounded-3xl border border-border bg-card p-6 shadow-sm">
          <div className="flex items-center justify-between mb-4">
            <div>
              <h3 className="font-bold text-base text-foreground">Consultation Sessions</h3>
              <p className="text-xs text-muted-foreground">Daily volume of completed voice and chat consultations</p>
            </div>
            <span className="text-xs font-bold text-primary bg-primary/10 px-2.5 py-1 rounded-full">
              {consultations.today} Today
            </span>
          </div>
          <div className="h-64 w-full">
            <ResponsiveContainer width="100%" height="100%">
              <BarChart data={revenueTrendData}>
                <XAxis dataKey="name" stroke="#888888" fontSize={12} tickLine={false} axisLine={false} />
                <YAxis stroke="#888888" fontSize={12} tickLine={false} axisLine={false} />
                <Tooltip />
                <Bar dataKey="consultations" fill="#6366f1" radius={[6, 6, 0, 0]} />
              </BarChart>
            </ResponsiveContainer>
          </div>
        </div>
      </div>
    </div>
  );
}
