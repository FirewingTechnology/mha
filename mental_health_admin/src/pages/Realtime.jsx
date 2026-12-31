import { useEffect, useState } from 'react';
import { io } from 'socket.io-client';
import { Activity, Users, Headphones, Clock } from 'lucide-react';
import { Card, CardContent, CardHeader, CardTitle } from '../components/ui/card';

const SOCKET_URL = import.meta.env.VITE_SOCKET_URL || import.meta.env.VITE_API_URL || (typeof window !== 'undefined' ? window.location.origin : '');

export default function RealtimeCommandCenter() {
  const [liveUsers, setLiveUsers] = useState(0);
  const [activeSessions, setActiveSessions] = useState(0);
  const [queueLength, setQueueLength] = useState(0);
  const [onlineExperts, setOnlineExperts] = useState(0);
  const [connected, setConnected] = useState(false);

  useEffect(() => {
    // Connect to the socket server
    const token = localStorage.getItem('adminToken');
    const socket = io(SOCKET_URL, {
      transports: ['websocket'],
      autoConnect: true,
      withCredentials: true,
      auth: token ? { token } : undefined,
    });

    socket.on('connect', () => {
      setConnected(true);
      socket.emit('admin_join_realtime');
    });

    socket.on('disconnect', () => {
      setConnected(false);
    });

    socket.on('live_users_update', (data) => {
      setLiveUsers(data.count || 0);
    });

    socket.on('active_sessions_update', (data) => {
      setActiveSessions(data.count || 0);
    });

    socket.on('queue_length_update', (data) => {
      setQueueLength(data.count || 0);
    });

    socket.on('online_experts_update', (data) => {
      setOnlineExperts(data.count || 0);
    });

    return () => {
      socket.disconnect();
    };
  }, []);

  return (
    <div className="space-y-8 animate-in fade-in slide-in-from-bottom-4 duration-500">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-3xl font-bold tracking-tight flex items-center gap-2">
            Live Ecosystem Map
            <span className={`relative flex h-3 w-3 ml-2`}>
              {connected && <span className="animate-ping absolute inline-flex h-full w-full rounded-full bg-emerald-400 opacity-75"></span>}
              <span className={`relative inline-flex rounded-full h-3 w-3 ${connected ? 'bg-emerald-500' : 'bg-destructive'}`}></span>
            </span>
          </h1>
          <p className="text-muted-foreground mt-1">
            {connected ? 'Monitoring NIVARA V2 Network...' : 'Reconnecting to network...'}
          </p>
        </div>
      </div>

      <div className="grid gap-4 md:grid-cols-2 lg:grid-cols-4">
        <Card>
          <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
            <CardTitle className="text-sm font-medium">Online Users</CardTitle>
            <Users className="h-4 w-4 text-blue-500" />
          </CardHeader>
          <CardContent>
            <div className="text-2xl font-bold">{liveUsers}</div>
            <p className="text-xs text-muted-foreground mt-1">Total connected clients</p>
          </CardContent>
        </Card>

        <Card className="bg-primary/5 border-primary/20">
          <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
            <CardTitle className="text-sm font-medium">Active Live Sessions</CardTitle>
            <Activity className="h-4 w-4 text-emerald-500" />
          </CardHeader>
          <CardContent>
            <div className="text-2xl font-bold text-emerald-600">{activeSessions}</div>
            <p className="text-xs text-muted-foreground mt-1">Chat / Voice / Video</p>
          </CardContent>
        </Card>

        <Card>
          <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
            <CardTitle className="text-sm font-medium">Waitlist / Queues</CardTitle>
            <Clock className="h-4 w-4 text-amber-500" />
          </CardHeader>
          <CardContent>
            <div className="text-2xl font-bold text-amber-600">{queueLength}</div>
            <p className="text-xs text-muted-foreground mt-1">Users waiting for experts</p>
          </CardContent>
        </Card>

        <Card>
          <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
            <CardTitle className="text-sm font-medium">Available Experts</CardTitle>
            <Headphones className="h-4 w-4 text-purple-500" />
          </CardHeader>
          <CardContent>
            <div className="text-2xl font-bold">{onlineExperts}</div>
            <p className="text-xs text-muted-foreground mt-1">Ready to accept requests</p>
          </CardContent>
        </Card>
      </div>
    </div>
  );
}
