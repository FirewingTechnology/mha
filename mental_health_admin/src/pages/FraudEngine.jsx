import { useState } from 'react';
import { useQuery } from '@tanstack/react-query';
import API from '../api/axios';
import { Card, CardContent, CardHeader, CardTitle, CardDescription } from '../components/ui/card';
import { ShieldAlert, Crosshair, Fingerprint, RefreshCcw } from 'lucide-react';

export default function FraudEngine() {
  const [evalUser, setEvalUser] = useState('');
  const [evalResult, setEvalResult] = useState(null);

  const { data, isLoading, isError, refetch } = useQuery({
    queryKey: ['fraudDashboard'],
    queryFn: async () => {
      const res = await API.get('/api/admin/fraud/dashboard');
      return res.data.data;
    }
  });

  const handleEvaluate = async () => {
    if (!evalUser) return;
    try {
      const res = await API.post('/api/admin/fraud/evaluate', { userId: evalUser });
      setEvalResult(res.data.data);
    } catch (err) {
      console.error(err);
    }
  };

  if (isLoading) return <div className="flex h-[50vh] items-center justify-center text-muted-foreground">Initializing Fraud Engine...</div>;
  if (isError) return (
    <div className="flex h-[50vh] flex-col items-center justify-center gap-3 text-destructive">
      <p>Failed to load Fraud Engine dashboard.</p>
      <button onClick={() => refetch()} className="px-4 py-2 rounded-md border text-sm text-foreground">Retry</button>
    </div>
  );

  return (
    <div className="space-y-8 animate-in fade-in slide-in-from-bottom-4 duration-500">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-3xl font-bold tracking-tight">Fraud Detection Engine</h1>
          <p className="text-muted-foreground mt-1">Heuristic-based anomaly and abuse detection.</p>
        </div>
        <button 
          onClick={() => refetch()} 
          className="flex items-center gap-2 px-4 py-2 text-sm font-medium border rounded-xl hover:bg-muted transition-colors"
        >
          <RefreshCcw className="w-4 h-4" /> Refresh Data
        </button>
      </div>

      <div className="grid gap-4 md:grid-cols-4">
        <Card className="border-rose-200 bg-rose-50/50">
          <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
            <CardTitle className="text-sm font-medium text-rose-700">Critical Alerts</CardTitle>
            <ShieldAlert className="h-4 w-4 text-rose-500" />
          </CardHeader>
          <CardContent><div className="text-2xl font-bold text-rose-700">{data?.stats?.criticalAlerts || 0}</div></CardContent>
        </Card>
        <Card className="border-amber-200 bg-amber-50/50">
          <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
            <CardTitle className="text-sm font-medium text-amber-700">High Risk Profiles</CardTitle>
            <Crosshair className="h-4 w-4 text-amber-500" />
          </CardHeader>
          <CardContent><div className="text-2xl font-bold text-amber-700">{data?.stats?.highAlerts || 0}</div></CardContent>
        </Card>
        <Card>
          <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
            <CardTitle className="text-sm font-medium">Duplicate IPs Blocked</CardTitle>
            <Fingerprint className="h-4 w-4 text-blue-500" />
          </CardHeader>
          <CardContent><div className="text-2xl font-bold">{data?.stats?.duplicateIpsBlocked || 0}</div></CardContent>
        </Card>
        <Card>
          <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
            <CardTitle className="text-sm font-medium">Suspicious Refunds</CardTitle>
            <RefreshCcw className="h-4 w-4 text-emerald-500" />
          </CardHeader>
          <CardContent><div className="text-2xl font-bold">{data?.stats?.suspiciousRefunds || 0}</div></CardContent>
        </Card>
      </div>

      <div className="grid gap-6 md:grid-cols-3">
        <Card className="col-span-1 border-primary/20 bg-primary/5">
          <CardHeader>
            <CardTitle>Manual Fraud Evaluation</CardTitle>
            <CardDescription>Run real-time heuristics on a specific user ID.</CardDescription>
          </CardHeader>
          <CardContent className="space-y-4">
            <input 
              type="text" 
              placeholder="Enter User ID..." 
              value={evalUser}
              onChange={(e) => setEvalUser(e.target.value)}
              className="w-full p-2 border rounded bg-background"
            />
            <button onClick={handleEvaluate} className="w-full bg-primary text-primary-foreground p-2 rounded font-medium">
              Run Analysis
            </button>
            
            {evalResult && (
              <div className={`p-4 rounded-lg mt-4 border ${
                evalResult.riskLevel === 'CRITICAL' ? 'bg-rose-100 border-rose-300' : 
                evalResult.riskLevel === 'MEDIUM' ? 'bg-amber-100 border-amber-300' : 'bg-emerald-100 border-emerald-300'
              }`}>
                <div className="text-xs uppercase font-bold tracking-wider mb-1 opacity-70">Risk Level</div>
                <div className="text-xl font-bold mb-2">{evalResult.riskLevel} (Score: {evalResult.riskScore})</div>
                <ul className="list-disc pl-4 text-sm opacity-80 space-y-1">
                  {evalResult.reasons.map((r, i) => <li key={i}>{r}</li>)}
                  {evalResult.reasons.length === 0 && <li>No suspicious activity detected.</li>}
                </ul>
              </div>
            )}
          </CardContent>
        </Card>

        <Card className="col-span-1 md:col-span-2">
          <CardHeader>
            <CardTitle>Recent Anomalies</CardTitle>
          </CardHeader>
          <CardContent>
             <div className="text-center py-12 text-muted-foreground">
               <ShieldAlert className="w-12 h-12 mx-auto mb-4 opacity-20" />
               <p>No new anomalies detected by the rule engine.</p>
             </div>
          </CardContent>
        </Card>
      </div>
    </div>
  );
}
