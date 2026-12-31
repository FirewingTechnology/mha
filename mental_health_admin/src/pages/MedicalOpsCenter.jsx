import { useEffect, useState } from 'react';
import { Card, CardContent, CardHeader, CardTitle } from '../components/ui/card';
import { Calendar, Clock, Video, XCircle } from 'lucide-react';
import io from 'socket.io-client';

const SOCKET_URL = import.meta.env.VITE_SOCKET_URL || import.meta.env.VITE_API_URL || (typeof window !== 'undefined' ? window.location.origin : '');

export default function MedicalOpsCenter() {
  const [liveSessions, setLiveSessions] = useState([]);
  const [socketConnected, setSocketConnected] = useState(false);

  useEffect(() => {
    const token = localStorage.getItem('adminToken');
    const socket = io(SOCKET_URL, {
      path: '/socket.io',
      auth: token ? { token } : undefined,
    });

    socket.on('connect', () => {
      setSocketConnected(true);
      socket.emit('admin_join', { adminId: 'founder' });
    });

    socket.on('disconnect', () => {
      setSocketConnected(false);
    });
    
    socket.on('live_session_started', (data) => {
      setLiveSessions(prev => [data, ...prev]);
    });

    socket.on('live_session_ended', (data) => {
      setLiveSessions(prev => prev.filter(s => s.sessionId !== data.sessionId));
    });

    return () => socket.disconnect();
  }, []);

  return (
    <div className="space-y-8 animate-in fade-in slide-in-from-bottom-4 duration-500">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-3xl font-bold tracking-tight">Medical Operations Center</h1>
          <p className="text-muted-foreground mt-1">Real-time Socket.IO Live Telemetry</p>
        </div>
        <div className={`flex items-center gap-2 text-sm px-3 py-1 rounded-full font-medium ${socketConnected ? 'bg-emerald-100 text-emerald-800' : 'bg-amber-100 text-amber-800'}`}>
          <span className={`w-2 h-2 rounded-full ${socketConnected ? 'bg-emerald-500 animate-pulse' : 'bg-amber-500'}`}></span>
          {socketConnected ? 'Live Stream Active' : 'Connecting Telemetry...'}
        </div>
      </div>

      <div className="grid gap-4 md:grid-cols-4">
        <Card>
          <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
            <CardTitle className="text-sm font-medium">Today's Appointments</CardTitle>
            <Calendar className="h-4 w-4 text-blue-500" />
          </CardHeader>
          <CardContent><div className="text-2xl font-bold text-muted-foreground">—</div></CardContent>
        </Card>
        <Card className="border-emerald-200 bg-emerald-50">
          <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
            <CardTitle className="text-sm font-medium text-emerald-700">Active Live Sessions</CardTitle>
            <Video className="h-4 w-4 text-emerald-500" />
          </CardHeader>
          <CardContent><div className="text-2xl font-bold text-emerald-700">{liveSessions.length}</div></CardContent>
        </Card>
        <Card className="border-amber-200">
          <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
            <CardTitle className="text-sm font-medium text-amber-700">Missed Sessions</CardTitle>
            <Clock className="h-4 w-4 text-amber-500" />
          </CardHeader>
          <CardContent><div className="text-2xl font-bold text-muted-foreground">—</div></CardContent>
        </Card>
        <Card className="border-rose-200">
          <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
            <CardTitle className="text-sm font-medium text-rose-700">Cancelled Today</CardTitle>
            <XCircle className="h-4 w-4 text-rose-500" />
          </CardHeader>
          <CardContent><div className="text-2xl font-bold text-muted-foreground">—</div></CardContent>
        </Card>
      </div>
      
      <Card>
        <CardHeader>
          <CardTitle>Active Telemedicine Sessions</CardTitle>
        </CardHeader>
        <CardContent>
          <div className="min-h-[200px] flex items-center justify-center border-2 border-dashed rounded-lg bg-muted/20">
            {liveSessions.length === 0 ? (
              <p className="text-muted-foreground flex flex-col items-center">
                <Video className="w-8 h-8 mb-2 opacity-20" />
                No active sessions currently streaming.
              </p>
            ) : (
              <div className="w-full grid grid-cols-2 gap-4 p-4">
                {liveSessions.map((session, i) => (
                  <div key={i} className="p-4 border rounded-lg flex justify-between items-center bg-background">
                    <div>
                      <p className="font-bold text-sm">Session #{session.sessionId}</p>
                      <p className="text-xs text-muted-foreground">Provider: {session.providerName}</p>
                    </div>
                    <span className="text-xs bg-emerald-100 text-emerald-800 px-2 py-1 rounded font-bold animate-pulse">LIVE</span>
                  </div>
                ))}
              </div>
            )}
          </div>
        </CardContent>
      </Card>
    </div>
  );
}
