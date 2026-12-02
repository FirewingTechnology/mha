import { useState, useEffect } from 'react';
import { io } from 'socket.io-client';
import {
  XAxis,
  YAxis,
  CartesianGrid,
  Tooltip,
  ResponsiveContainer,
  AreaChart,
  Area
} from 'recharts';
import { Users, Video, Wallet, Activity } from 'lucide-react';
import API from '../api/axios';

const SOCKET_URL = import.meta.env.VITE_SOCKET_URL || 'https://mental-health-backend-5mt2.onrender.com';

const FounderOS = () => {
  const [metrics, setMetrics] = useState({
    totalActiveTenants: 0,
    globalMRR: 0,
    runwayMonths: 0,
    burnRate: "0",
    tenantDistribution: []
  });
  
  const [liveData, setLiveData] = useState({
    activeSessions: 0,
    onlineExperts: 0,
    walletLiability: 0,
    queueDepth: 0
  });

  const [revenueHistory, setRevenueHistory] = useState([
    { name: '08:00', amount: 1200 },
    { name: '09:00', amount: 2100 },
    { name: '10:00', amount: 3400 },
    { name: '11:00', amount: 3100 },
    { name: '12:00', amount: 4500 },
    { name: '13:00', amount: 5600 },
  ]);

  useEffect(() => {
    // 1. Fetch Global Metrics using canonical API client (adminToken)
    const fetchGlobalMetrics = async () => {
      try {
        const res = await API.get('/api/founder-os/metrics');
        if (res.data?.success) {
          setMetrics(res.data.metrics);
        }
      } catch (err) {
        console.error("Failed to fetch Founder OS metrics", err);
      }
    };
    fetchGlobalMetrics();

    // 2. Connect to WebSocket using canonical adminToken
    const adminToken = localStorage.getItem('adminToken');
    const socket = io(SOCKET_URL, {
      transports: ['websocket'],
      auth: { token: adminToken }
    });

    socket.on('connect', () => {
      console.log('FounderOS Live Telemetry Connected');
      socket.emit('subscribe_admin_telemetry');
    });

    socket.on('admin.telemetry.update', (data) => {
      setLiveData(prev => ({
        ...prev,
        ...data
      }));
      
      if (data.newRevenueEvent) {
        const timeStr = new Date().toLocaleTimeString([], {hour: '2-digit', minute:'2-digit'});
        setRevenueHistory(prev => {
          const updated = [...prev, { name: timeStr, amount: data.newRevenueEvent }];
          if (updated.length > 10) updated.shift();
          return updated;
        });
      }
    });

    return () => socket.disconnect();
  }, []);

  return (
    <div className="p-6 bg-slate-50 min-h-screen">
      <div className="flex justify-between items-center mb-8">
        <div>
          <h1 className="text-3xl font-bold text-slate-800 tracking-tight">Founder Command Center</h1>
          <p className="text-slate-500 mt-1">Real-time Global Marketplace Telemetry</p>
        </div>
        <div className="flex items-center space-x-2 bg-green-100 text-green-700 px-4 py-2 rounded-full text-sm font-semibold shadow-sm">
          <div className="w-2 h-2 rounded-full bg-green-500 animate-pulse"></div>
          <span>Live WebSocket Active</span>
        </div>
      </div>

      {/* Primary KPIs */}
      <div className="grid grid-cols-1 md:grid-cols-4 gap-6 mb-8">
        <KPICard title="Global MRR" value={`$${metrics.globalMRR.toLocaleString()}`} icon={<Wallet className="text-blue-500" />} trend="+14.2%" trendColor="text-green-500" />
        <KPICard title="Active Tenants" value={metrics.totalActiveTenants} icon={<Users className="text-indigo-500" />} trend="+2" trendColor="text-green-500" />
        <KPICard title="Burn Rate" value={metrics.burnRate} icon={<Activity className="text-red-500" />} trend="Stable" trendColor="text-slate-500" />
        <KPICard title="Runway" value={`${metrics.runwayMonths} mo`} icon={<Activity className="text-purple-500" />} trend="-1 mo" trendColor="text-red-500" />
      </div>

      {/* Live Marketplace Telemetry */}
      <h2 className="text-xl font-bold text-slate-800 mb-4 border-b pb-2">Live Floor Activity</h2>
      <div className="grid grid-cols-1 md:grid-cols-4 gap-6 mb-8">
        <LiveCard title="Active Sessions" value={liveData.activeSessions} icon={<Video />} color="bg-orange-50" textColor="text-orange-600" />
        <LiveCard title="Experts Online" value={liveData.onlineExperts} icon={<Users />} color="bg-green-50" textColor="text-green-600" />
        <LiveCard title="Queue Depth" value={liveData.queueDepth} icon={<Activity />} color="bg-blue-50" textColor="text-blue-600" />
        <LiveCard title="Wallet Liability" value={`₹${liveData.walletLiability}`} icon={<Wallet />} color="bg-red-50" textColor="text-red-600" />
      </div>

      {/* Charts */}
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        <div className="bg-white p-6 rounded-2xl shadow-sm border border-slate-100">
          <h3 className="text-lg font-bold text-slate-800 mb-4">Intraday Revenue Velocity</h3>
          <div className="h-72">
            <ResponsiveContainer width="100%" height="100%">
              <AreaChart data={revenueHistory}>
                <defs>
                  <linearGradient id="colorAmt" x1="0" y1="0" x2="0" y2="1">
                    <stop offset="5%" stopColor="#3b82f6" stopOpacity={0.3}/>
                    <stop offset="95%" stopColor="#3b82f6" stopOpacity={0}/>
                  </linearGradient>
                </defs>
                <CartesianGrid strokeDasharray="3 3" vertical={false} stroke="#e2e8f0" />
                <XAxis dataKey="name" axisLine={false} tickLine={false} tick={{fill: '#64748b', fontSize: 12}} />
                <YAxis axisLine={false} tickLine={false} tick={{fill: '#64748b', fontSize: 12}} />
                <Tooltip 
                  contentStyle={{borderRadius: '12px', border: 'none', boxShadow: '0 4px 6px -1px rgb(0 0 0 / 0.1)'}}
                />
                <Area type="monotone" dataKey="amount" stroke="#3b82f6" strokeWidth={3} fillOpacity={1} fill="url(#colorAmt)" />
              </AreaChart>
            </ResponsiveContainer>
          </div>
        </div>

        <div className="bg-white p-6 rounded-2xl shadow-sm border border-slate-100">
          <h3 className="text-lg font-bold text-slate-800 mb-4">Global Tenant Distribution</h3>
          <div className="space-y-4 mt-8">
            {metrics.tenantDistribution && metrics.tenantDistribution.length > 0 ? (
              metrics.tenantDistribution.map((t, i) => (
                <TenantBar key={i} name={t.name} value={t.value} color={t.color || "bg-blue-500"} />
              ))
            ) : (
              <p className="text-slate-500">Loading distribution data...</p>
            )}
          </div>
        </div>
      </div>
    </div>
  );
};

const KPICard = ({ title, value, icon, trend, trendColor }) => (
  <div className="bg-white p-6 rounded-2xl shadow-sm border border-slate-100 flex items-center justify-between hover:shadow-md transition-shadow">
    <div>
      <p className="text-slate-500 text-sm font-medium">{title}</p>
      <p className="text-2xl font-bold text-slate-800 mt-1">{value}</p>
      <p className={`text-xs font-semibold mt-1 ${trendColor}`}>{trend}</p>
    </div>
    <div className="p-4 bg-slate-50 rounded-xl">
      {icon}
    </div>
  </div>
);

const LiveCard = ({ title, value, icon, color, textColor }) => (
  <div className={`${color} p-5 rounded-2xl border border-white/20 flex flex-col`}>
    <div className={`mb-3 ${textColor}`}>{icon}</div>
    <p className={`text-3xl font-bold ${textColor}`}>{value}</p>
    <p className={`text-sm font-semibold opacity-80 ${textColor}`}>{title}</p>
  </div>
);

const TenantBar = ({ name, value, color }) => (
  <div>
    <div className="flex justify-between text-sm mb-1">
      <span className="font-medium text-slate-700">{name}</span>
      <span className="text-slate-500">{value}%</span>
    </div>
    <div className="w-full bg-slate-100 rounded-full h-2.5">
      <div className={`${color} h-2.5 rounded-full`} style={{ width: `${value}%` }}></div>
    </div>
  </div>
);

export default FounderOS;
