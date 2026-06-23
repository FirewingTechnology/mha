import React, { useEffect, useState } from 'react';
import API from '../api/axios';
import { 
  Users, 
  Heart, 
  Briefcase, 
  Sparkles, 
  Lightbulb, 
  Calendar,
  Activity,
  TrendingUp,
  ArrowUpRight,
  ArrowDownRight,
  RefreshCcw,
  AlertCircle
} from 'lucide-react';
import { cn } from '../lib/utils';

export default function Dashboard() {
  const [stats, setStats] = useState(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);

  const fetchStats = async () => {
    setLoading(true);
    setError(null);
    try {
      const res = await API.get('/api/admin/history');
      if (res.data.success) {
        setStats(res.data.data);
      } else {
        setError(res.data.message || 'Failed to fetch data');
      }
    } catch (err) {
      console.error("Error fetching stats", err);
      setError(err.message || 'Network error occurred while fetching metrics. Make sure the backend is running.');
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchStats();
  }, []);

  const getTrendIcon = (status) => {
    if (status === 'increased') return <ArrowUpRight className="w-4 h-4 text-emerald-400" />;
    if (status === 'decreased') return <ArrowDownRight className="w-4 h-4 text-rose-400" />;
    return <TrendingUp className="w-4 h-4 text-slate-400" />;
  };

  const getTrendColor = (status) => {
    if (status === 'increased') return 'text-emerald-400 bg-emerald-400/10';
    if (status === 'decreased') return 'text-rose-400 bg-rose-400/10';
    return 'text-slate-400 bg-slate-400/10';
  };

  const MetricCard = ({ title, value, trend, icon: Icon, gradient, delay }) => (
    <div 
      className={cn(
        "group relative overflow-hidden rounded-3xl border border-white/10 bg-[#0f172a]/60 p-6 shadow-2xl backdrop-blur-xl transition-all duration-500 hover:-translate-y-2 hover:shadow-2xl",
        "before:absolute before:inset-0 before:-z-10 before:bg-gradient-to-b before:from-white/5 before:to-transparent before:opacity-0 hover:before:opacity-100 before:transition-opacity",
        `animate-in fade-in zoom-in-95 duration-700`
      )}
      style={{ animationFillMode: 'both', animationDelay: `${delay}ms` }}
    >
      {/* Background glow specific to card */}
      <div className={cn("absolute -right-12 -top-12 h-32 w-32 rounded-full blur-3xl opacity-20 transition-opacity duration-700 group-hover:opacity-60", gradient)} />
      
      <div className="relative flex flex-row items-center justify-between space-y-0 pb-4">
        <h3 className="text-sm font-semibold text-slate-400 tracking-wider uppercase">{title}</h3>
        <div className={cn("p-3 rounded-2xl bg-white/5 backdrop-blur-md border border-white/10 shadow-inner group-hover:scale-110 transition-transform duration-500", gradient.replace('bg-gradient-to-br', 'text-white').replace('from-', 'text-').split(' ')[0])}>
          <Icon className="h-5 w-5" />
        </div>
      </div>
      
      <div className="relative">
        <div className="text-5xl font-black text-white tracking-tighter drop-shadow-md">
          {value !== undefined ? value : '--'}
        </div>
        {trend && (
          <div className="mt-4 flex items-center gap-2">
            <span className={cn("flex items-center px-2 py-1 rounded-lg text-sm font-bold tracking-tight", getTrendColor(trend.status))}>
              {getTrendIcon(trend.status)}
              <span className="ml-1">{trend.percentage !== null ? `${Math.abs(trend.percentage)}%` : 'New'}</span>
            </span>
            <span className="text-xs text-slate-500 font-medium tracking-wide">vs last month</span>
          </div>
        )}
      </div>
    </div>
  );

  if (loading) {
    return (
      <div className="flex min-h-[70vh] flex-col items-center justify-center space-y-8 bg-slate-950 rounded-3xl m-4 border border-white/5">
        <div className="relative flex h-24 w-24 items-center justify-center">
          <div className="absolute inset-0 animate-ping rounded-full bg-indigo-500/20 duration-1000"></div>
          <div className="absolute inset-2 animate-spin rounded-full border-4 border-transparent border-t-indigo-500 border-l-indigo-500 border-b-indigo-500/30 duration-1000"></div>
          <Sparkles className="h-8 w-8 text-indigo-400 animate-pulse" />
        </div>
        <div className="flex flex-col items-center gap-2">
          <h2 className="text-2xl font-bold tracking-tight text-white animate-pulse">Initializing Interface</h2>
          <p className="text-slate-500 text-sm">Syncing secure connection with main server...</p>
        </div>
      </div>
    );
  }

  if (error) {
    return (
      <div className="flex min-h-[70vh] flex-col items-center justify-center p-8 text-center animate-in zoom-in duration-500 bg-slate-950 rounded-3xl m-4 border border-rose-500/20">
        <div className="rounded-full bg-rose-500/10 p-6 mb-6 ring-1 ring-rose-500/30">
          <AlertCircle className="h-14 w-14 text-rose-400" />
        </div>
        <h2 className="text-3xl font-bold text-white mb-3">Connection Interrupted</h2>
        <p className="text-slate-400 mb-8 max-w-md text-lg">{error}</p>
        <button 
          onClick={fetchStats}
          className="flex items-center px-8 py-4 rounded-2xl bg-gradient-to-r from-rose-500 to-orange-500 hover:from-rose-400 hover:to-orange-400 text-white font-bold transition-all shadow-[0_0_30px_rgba(244,63,94,0.3)] hover:shadow-[0_0_40px_rgba(244,63,94,0.5)] active:scale-95"
        >
          <RefreshCcw className="mr-2 h-5 w-5" /> Retry Connection
        </button>
      </div>
    );
  }

  return (
    <div className="relative space-y-8 p-6 md:p-10 min-h-[90vh] bg-slate-950 rounded-[2rem] overflow-hidden m-2 border border-slate-800">
      {/* Background ambient glow */}
      <div className="pointer-events-none absolute -top-[30%] -left-[10%] h-[800px] w-[800px] rounded-full bg-indigo-500/10 blur-[120px]" />
      <div className="pointer-events-none absolute top-[40%] -right-[20%] h-[600px] w-[600px] rounded-full bg-emerald-500/10 blur-[120px]" />

      <div className="relative flex flex-col md:flex-row items-start md:items-center justify-between gap-6 animate-in fade-in slide-in-from-top-8 duration-700">
        <div>
          <div className="flex items-center gap-3 mb-3">
            <span className="inline-flex items-center rounded-full bg-indigo-500/10 px-3 py-1 text-xs font-bold text-indigo-400 ring-1 ring-inset ring-indigo-500/20 uppercase tracking-widest">
              Live Overview
            </span>
            <span className="relative flex h-2.5 w-2.5">
              <span className="animate-ping absolute inline-flex h-full w-full rounded-full bg-emerald-400 opacity-75"></span>
              <span className="relative inline-flex rounded-full h-2.5 w-2.5 bg-emerald-500"></span>
            </span>
          </div>
          <h1 className="text-4xl md:text-6xl font-black tracking-tight text-white mb-2 drop-shadow-lg">
            Command <span className="text-transparent bg-clip-text bg-gradient-to-r from-indigo-400 via-cyan-400 to-emerald-400">Center</span>
          </h1>
          <p className="text-slate-400 text-lg md:text-xl font-medium tracking-wide">Global platform telemetry & operational intelligence</p>
        </div>
        
        <button 
          onClick={fetchStats}
          className="group flex items-center px-6 py-3 rounded-2xl bg-white/5 border border-white/10 hover:bg-white/10 text-white transition-all backdrop-blur-xl shadow-lg hover:shadow-indigo-500/20 active:scale-95"
        >
          <RefreshCcw className="mr-3 h-5 w-5 group-hover:rotate-180 transition-transform duration-700 text-indigo-400 group-hover:text-cyan-400" /> 
          <span className="font-semibold tracking-wide">Sync Data</span>
        </button>
      </div>
      
      <div className="relative grid gap-6 md:grid-cols-2 lg:grid-cols-4 pt-6">
        <MetricCard 
          title="Total Patients" 
          value={stats?.patients?.total} 
          trend={stats?.patients?.trend} 
          icon={Users}
          gradient="bg-gradient-to-br from-indigo-500 to-blue-500"
          delay={100}
        />
        <MetricCard 
          title="Total Appointments" 
          value={stats?.appointments?.total} 
          trend={stats?.appointments?.trend} 
          icon={Calendar}
          gradient="bg-gradient-to-br from-violet-500 to-purple-500"
          delay={200}
        />
        <MetricCard 
          title="Psychiatrists" 
          value={stats?.doctors?.total} 
          trend={stats?.doctors?.trend} 
          icon={Heart}
          gradient="bg-gradient-to-br from-rose-500 to-pink-500"
          delay={300}
        />
        <MetricCard 
          title="Counselors" 
          value={stats?.counselors?.total} 
          trend={stats?.counselors?.trend} 
          icon={Activity}
          gradient="bg-gradient-to-br from-orange-500 to-amber-500"
          delay={400}
        />
      </div>

      <div className="relative grid gap-6 md:grid-cols-2 lg:grid-cols-3 pt-2">
        <MetricCard 
          title="Mentors" 
          value={stats?.mentors?.total} 
          trend={stats?.mentors?.trend} 
          icon={Lightbulb}
          gradient="bg-gradient-to-br from-amber-400 to-yellow-500"
          delay={500}
        />
        <MetricCard 
          title="Business Coaches" 
          value={stats?.businessCoaches?.total} 
          trend={stats?.businessCoaches?.trend} 
          icon={Briefcase}
          gradient="bg-gradient-to-br from-emerald-400 to-teal-500"
          delay={600}
        />
        <MetricCard 
          title="Buddies" 
          value={stats?.buddies?.total} 
          trend={stats?.buddies?.trend} 
          icon={Sparkles}
          gradient="bg-gradient-to-br from-cyan-400 to-blue-500"
          delay={700}
        />
      </div>
    </div>
  );
}
