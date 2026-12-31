import { useEffect, useState } from 'react';
import { useQuery } from '@tanstack/react-query';
import API from './../api/axios';
import { io } from 'socket.io-client';
import {
  Activity, PhoneCall, Video, MessageSquare,
  Users, Wallet, Clock, AlertTriangle
} from 'lucide-react';
import { Card, CardContent, CardHeader, CardTitle } from './../components/ui/card';

const SOCKET_URL = import.meta.env.VITE_SOCKET_URL || import.meta.env.VITE_API_URL || (typeof window !== 'undefined' ? window.location.origin : '');

// ── Helpers ──────────────────────────────────────────────────────────────────
const sessionTypeIcon = (type) => {
  if (type === 'video') return <Video className="w-4 h-4 text-purple-400" />;
  if (type === 'voice') return <PhoneCall className="w-4 h-4 text-blue-400" />;
  return <MessageSquare className="w-4 h-4 text-emerald-400" />;
};

const sessionTypeColor = (type) => {
  if (type === 'video') return 'bg-purple-500/10 text-purple-300 border-purple-500/20';
  if (type === 'voice') return 'bg-blue-500/10 text-blue-300 border-blue-500/20';
  return 'bg-emerald-500/10 text-emerald-300 border-emerald-500/20';
};

function formatDuration(startTimeISO) {
  if (!startTimeISO) return '0m 0s';
  const diff = Math.floor((Date.now() - new Date(startTimeISO).getTime()) / 1000);
  const m = Math.floor(diff / 60);
  const s = diff % 60;
  return `${m}m ${s}s`;
}

// ── Main Component ────────────────────────────────────────────────────────────
export default function LiveSessionMonitor() {
  const [activeSessions, setActiveSessions] = useState([]);
  const [liveMetrics, setLiveMetrics] = useState({
    activeCount: 0, chatCount: 0, voiceCount: 0, videoCount: 0,
    onlineExperts: 0, todayRevenue: 0,
  });
  const [connected, setConnected] = useState(false);
  const [currentTime, setCurrentTime] = useState(() => Date.now());

  // Force re-render every second and update currentTime
  useEffect(() => {
    const t = setInterval(() => setCurrentTime(Date.now()), 1000);
    return () => clearInterval(t);
  }, []);

  // Fetch active sessions from REST
  const { data: sessionsData, refetch } = useQuery({
    queryKey: ['activeSessions'],
    queryFn: async () => {
      const res = await API.get('/api/live_sessions/active');
      return res.data;
    },
    refetchInterval: 10000,
  });

  useEffect(() => {
    const timer = setTimeout(() => {
      if (sessionsData?.sessions) {
        setActiveSessions(sessionsData.sessions);
      }
      if (sessionsData?.metrics) {
        setLiveMetrics(sessionsData.metrics);
      }
    }, 0);
    return () => clearTimeout(timer);
  }, [sessionsData]);

  // Socket.IO for real-time updates
  useEffect(() => {
    const token = localStorage.getItem('adminToken');
    const socket = io(SOCKET_URL, {
      transports: ['websocket'],
      withCredentials: true,
      auth: token ? { token } : undefined,
    });

    socket.on('connect', () => {
      setConnected(true);
      socket.emit('admin_join_realtime');
    });
    socket.on('disconnect', () => setConnected(false));

    socket.on('session_started', (data) => {
      setActiveSessions(prev => [...prev, data]);
      setLiveMetrics(m => ({ ...m, activeCount: m.activeCount + 1 }));
    });

    socket.on('session_ended', (data) => {
      setActiveSessions(prev => prev.filter(s => s.sessionId !== data.sessionId));
      setLiveMetrics(m => ({ ...m, activeCount: Math.max(0, m.activeCount - 1) }));
    });

    socket.on('active_sessions_update', (data) => {
      setLiveMetrics(m => ({ ...m, activeCount: data.count || m.activeCount }));
    });

    return () => socket.disconnect();
  }, []);

  const handleForceEnd = async (sessionId) => {
    if (!window.confirm('Force end this session?')) return;
    try {
      await API.post('/api/live_sessions/force_end', { sessionId });
      refetch();
    } catch {
      alert('Failed to end session');
    }
  };

  return (
    <div className="space-y-8 animate-in fade-in slide-in-from-bottom-4 duration-500">
      {/* Header */}
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-3xl font-bold tracking-tight">Live Session Monitor</h1>
          <p className="text-muted-foreground mt-1 flex items-center gap-2">
            <Activity className="w-4 h-4 text-emerald-500" />
            Real-time per-minute billing engine
          </p>
        </div>
        <span className={`relative flex h-3 w-3`}>
          {connected && <span className="animate-ping absolute inline-flex h-full w-full rounded-full bg-emerald-400 opacity-75" />}
          <span className={`relative inline-flex rounded-full h-3 w-3 ${connected ? 'bg-emerald-500' : 'bg-destructive'}`} />
        </span>
      </div>

      {/* Metric cards */}
      <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
        <MetricCard title="Active Sessions" value={liveMetrics.activeCount} icon={<Activity className="w-4 h-4 text-emerald-500" />} accent="emerald" />
        <MetricCard title="Live Chats" value={liveMetrics.chatCount} icon={<MessageSquare className="w-4 h-4 text-green-400" />} accent="green" />
        <MetricCard title="Voice Calls" value={liveMetrics.voiceCount} icon={<PhoneCall className="w-4 h-4 text-blue-400" />} accent="blue" />
        <MetricCard title="Video Calls" value={liveMetrics.videoCount} icon={<Video className="w-4 h-4 text-purple-400" />} accent="purple" />
      </div>

      <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
        <MetricCard title="Online Experts" value={liveMetrics.onlineExperts} icon={<Users className="w-4 h-4 text-amber-400" />} accent="amber" />
        <MetricCard title="Today's Revenue" value={`₹${(liveMetrics.todayRevenue || 0).toLocaleString('en-IN')}`} icon={<Wallet className="w-4 h-4 text-indigo-400" />} accent="indigo" />
        <MetricCard title="Avg Session" value={liveMetrics.avgDurationMin ? `${liveMetrics.avgDurationMin}m` : '—'} icon={<Clock className="w-4 h-4 text-rose-400" />} accent="rose" />
      </div>

      {/* Active sessions table */}
      <Card className="bg-[#0f172a]/60 border-white/5 backdrop-blur-xl">
        <CardHeader>
          <CardTitle className="flex items-center gap-2">
            <span>Active Sessions</span>
            <span className="ml-2 rounded-full bg-emerald-500/15 text-emerald-400 text-xs px-2 py-0.5 font-semibold">
              {activeSessions.length} Live
            </span>
          </CardTitle>
        </CardHeader>
        <CardContent className="p-0">
          {activeSessions.length === 0 ? (
            <div className="py-16 text-center text-muted-foreground">
              <Activity className="w-10 h-10 mx-auto mb-3 opacity-20" />
              <p>No active sessions right now</p>
            </div>
          ) : (
            <div className="overflow-x-auto">
              <table className="w-full text-sm">
                <thead>
                  <tr className="border-b border-white/5 text-muted-foreground text-xs uppercase tracking-wider">
                    <th className="px-4 py-3 text-left">User</th>
                    <th className="px-4 py-3 text-left">Expert</th>
                    <th className="px-4 py-3 text-left">Type</th>
                    <th className="px-4 py-3 text-left">Duration</th>
                    <th className="px-4 py-3 text-right">Cost So Far</th>
                    <th className="px-4 py-3 text-right">Balance</th>
                    <th className="px-4 py-3 text-right">Actions</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-white/5">
                  {activeSessions.map((s) => {
                    const elapsed = s.startTime
                      ? Math.floor((currentTime - new Date(s.startTime).getTime()) / 1000)
                      : 0;
                    const costSoFar = ((elapsed / 60) * (s.ratePerMinute || 0)).toFixed(2);
                    const balanceLow = (s.userBalance || 0) < (s.ratePerMinute || 0) * 2;

                    return (
                      <tr key={s.sessionId || s._id} className="hover:bg-white/2 transition-colors">
                        <td className="px-4 py-3 font-medium text-white">{s.userName || s.userId?.slice(-6)}</td>
                        <td className="px-4 py-3 text-muted-foreground">{s.expertName || s.expertId?.slice(-6)}</td>
                        <td className="px-4 py-3">
                          <span className={`inline-flex items-center gap-1.5 px-2 py-0.5 rounded-full text-xs border ${sessionTypeColor(s.sessionType)}`}>
                            {sessionTypeIcon(s.sessionType)}
                            {s.sessionType}
                          </span>
                        </td>
                        <td className="px-4 py-3 text-muted-foreground font-mono">
                          {formatDuration(s.startTime)}
                        </td>
                        <td className="px-4 py-3 text-right font-mono text-amber-400">₹{costSoFar}</td>
                        <td className="px-4 py-3 text-right">
                          <span className={`font-mono font-bold ${balanceLow ? 'text-red-400' : 'text-emerald-400'}`}>
                            {balanceLow && <AlertTriangle className="inline w-3 h-3 mr-1" />}
                            ₹{(s.userBalance || 0).toFixed(2)}
                          </span>
                        </td>
                        <td className="px-4 py-3 text-right">
                          <button
                            onClick={() => handleForceEnd(s.sessionId || s._id)}
                            className="text-xs text-red-400 hover:text-red-300 border border-red-500/30 hover:border-red-400/50 px-2 py-1 rounded-lg transition-colors"
                          >
                            Force End
                          </button>
                        </td>
                      </tr>
                    );
                  })}
                </tbody>
              </table>
            </div>
          )}
        </CardContent>
      </Card>
    </div>
  );
}

// ── Sub-component ──────────────────────────────────────────────────────────
function MetricCard({ title, value, icon, accent }) {
  const accentMap = {
    emerald: 'text-emerald-400 bg-emerald-500/10',
    green: 'text-green-400 bg-green-500/10',
    blue: 'text-blue-400 bg-blue-500/10',
    purple: 'text-purple-400 bg-purple-500/10',
    amber: 'text-amber-400 bg-amber-500/10',
    indigo: 'text-indigo-400 bg-indigo-500/10',
    rose: 'text-rose-400 bg-rose-500/10',
  };

  return (
    <Card className="bg-[#0f172a]/60 border-white/5 backdrop-blur-xl">
      <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
        <CardTitle className="text-sm font-medium text-muted-foreground">{title}</CardTitle>
        <div className={`p-2 rounded-lg ${accentMap[accent] || ''}`}>{icon}</div>
      </CardHeader>
      <CardContent>
        <div className="text-2xl font-bold text-white">{value}</div>
      </CardContent>
    </Card>
  );
}
