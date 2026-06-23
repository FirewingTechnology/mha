import React, { useEffect, useState } from 'react';
import { io } from 'socket.io-client';
import { Activity, Users, PhoneCall, Calendar } from 'lucide-react';
import { Card, CardContent, CardHeader, CardTitle } from '../components/ui/card';

const SOCKET_URL = import.meta.env.VITE_API_URL || 'http://localhost:8000';

export default function RealtimeCommandCenter() {
  const [liveUsers, setLiveUsers] = useState(0);
  const [activeCalls, setActiveCalls] = useState(0);
  const [connected, setConnected] = useState(false);

  useEffect(() => {
    // Connect to the socket server
    const socket = io(SOCKET_URL, {
      transports: ['websocket'],
      autoConnect: true,
      withCredentials: true
    });

    socket.on('connect', () => {
      setConnected(true);
      // We can emit an admin join event if the backend supports it
      socket.emit('admin_join_realtime');
    });

    socket.on('disconnect', () => {
      setConnected(false);
    });

    // Assume backend emits these events for the admin
    socket.on('live_users_update', (data) => {
      setLiveUsers(data.count || 0);
    });

    socket.on('active_calls_update', (data) => {
      setActiveCalls(data.count || 0);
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
            Realtime Command Center
            <span className={`relative flex h-3 w-3 ml-2`}>
              {connected && <span className="animate-ping absolute inline-flex h-full w-full rounded-full bg-emerald-400 opacity-75"></span>}
              <span className={`relative inline-flex rounded-full h-3 w-3 ${connected ? 'bg-emerald-500' : 'bg-destructive'}`}></span>
            </span>
          </h1>
          <p className="text-muted-foreground mt-1">
            {connected ? 'Connected to live stream' : 'Disconnected from live stream'}
          </p>
        </div>
      </div>

      <div className="grid gap-4 md:grid-cols-2 lg:grid-cols-4">
        <Card>
          <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
            <CardTitle className="text-sm font-medium">Live Users</CardTitle>
            <Users className="h-4 w-4 text-emerald-500" />
          </CardHeader>
          <CardContent>
            <div className="text-2xl font-bold">{liveUsers}</div>
            <p className="text-xs text-muted-foreground mt-1">Users currently online</p>
          </CardContent>
        </Card>

        <Card>
          <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
            <CardTitle className="text-sm font-medium">Active Calls</CardTitle>
            <PhoneCall className="h-4 w-4 text-blue-500" />
          </CardHeader>
          <CardContent>
            <div className="text-2xl font-bold">{activeCalls}</div>
            <p className="text-xs text-muted-foreground mt-1">Ongoing ZegoCloud sessions</p>
          </CardContent>
        </Card>
      </div>
    </div>
  );
}
