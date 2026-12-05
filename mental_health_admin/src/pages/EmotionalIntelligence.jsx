import { useQuery } from '@tanstack/react-query';
import API from '../api/axios';
import { 
  BrainCircuit, 
  Smile, 
  RefreshCw, 
  BookOpen, 
  ShieldCheck
} from 'lucide-react';
import { 
  PieChart, 
  Pie, 
  Cell, 
  ResponsiveContainer, 
  BarChart, 
  Bar, 
  XAxis, 
  YAxis, 
  Tooltip 
} from 'recharts';

const MOOD_COLORS = ['#10b981', '#6366f1', '#f59e0b', '#ec4899', '#8b5cf6', '#06b6d4'];

export default function EmotionalIntelligence() {
  const { data, isFetching, isError, refetch } = useQuery({
    queryKey: ['emotionTrends'],
    queryFn: async () => {
      const res = await API.get('/api/admin/ai/emotion-trends');
      return res.data.data;
    }
  });

  const moodDistribution = data?.moodDistribution || [];
  const riskTiers = data?.riskTiers || [];
  const avgWellness = data?.avgWellnessScore;
  const activeJournals = data?.activeJournalsCount ?? 0;

  return (
    <div className="space-y-8 animate-in fade-in duration-300">
      {/* Header */}
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4 border-b border-border pb-5">
        <div>
          <h1 className="text-3xl font-black tracking-tight text-foreground flex items-center gap-3">
            <BrainCircuit className="h-8 w-8 text-primary" />
            Emotional Intelligence & AI Telemetry
          </h1>
          <p className="text-sm text-muted-foreground mt-1">
            Aggregated cohort mental wellness metrics, mood distribution trends, and clinical risk evaluation patterns.
          </p>
        </div>
        <button
          onClick={() => refetch()}
          className="flex items-center gap-2 px-3.5 py-2 rounded-xl border border-input bg-card text-sm font-semibold hover:bg-muted transition-colors shadow-sm"
        >
          <RefreshCw className={`h-4 w-4 ${isFetching ? 'animate-spin' : ''}`} />
          Refresh Trends
        </button>
      </div>

      {/* Error Banner */}
      {isError && (
        <div className="rounded-xl border border-destructive/40 bg-destructive/10 p-4 text-sm text-destructive flex items-center justify-between">
          <span>Failed to load AI emotion trends.</span>
          <button onClick={() => refetch()} className="underline font-semibold">Retry</button>
        </div>
      )}

      {/* KPI Cards */}
      <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
        <div className="rounded-3xl border border-border bg-card p-6 shadow-sm">
          <div className="flex justify-between items-start">
            <span className="text-xs font-bold uppercase tracking-wider text-muted-foreground">Average Wellness Index</span>
            <div className="p-2 rounded-xl bg-emerald-500/10 text-emerald-600">
              <Smile className="h-5 w-5" />
            </div>
          </div>
          <div className="text-3xl font-black text-foreground mt-2">{avgWellness !== undefined && avgWellness !== null ? `${avgWellness} / 100` : 'N/A'}</div>
          <div className="text-xs text-muted-foreground mt-1">Calculated across active emotional check-ins</div>
        </div>

        <div className="rounded-3xl border border-border bg-card p-6 shadow-sm">
          <div className="flex justify-between items-start">
            <span className="text-xs font-bold uppercase tracking-wider text-muted-foreground">Active AI Journals</span>
            <div className="p-2 rounded-xl bg-indigo-500/10 text-indigo-600">
              <BookOpen className="h-5 w-5" />
            </div>
          </div>
          <div className="text-3xl font-black text-foreground mt-2">{activeJournals}</div>
          <div className="text-xs text-muted-foreground mt-1">Privacy-preserved reflective logs</div>
        </div>

        <div className="rounded-3xl border border-border bg-card p-6 shadow-sm">
          <div className="flex justify-between items-start">
            <span className="text-xs font-bold uppercase tracking-wider text-muted-foreground">Safety Scan Coverage</span>
            <div className="p-2 rounded-xl bg-primary/10 text-primary">
              <ShieldCheck className="h-5 w-5" />
            </div>
          </div>
          <div className="text-3xl font-black text-foreground mt-2">{data?.safetyScanCoverage ?? 'Active'}</div>
          <div className="text-xs text-muted-foreground mt-1">Real-time keyword & sentiment guardian</div>
        </div>
      </div>

      {/* Visual Analytics */}
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        {/* Mood Distribution */}
        <div className="rounded-3xl border border-border bg-card p-6 shadow-sm">
          <h3 className="font-bold text-base text-foreground mb-1">Cohort Mood Distribution</h3>
          <p className="text-xs text-muted-foreground mb-4">Aggregated primary emotion tags</p>
          <div className="h-64 w-full">
            <ResponsiveContainer width="100%" height="100%">
              <PieChart>
                <Pie
                  data={moodDistribution}
                  dataKey="count"
                  nameKey="mood"
                  cx="50%"
                  cy="50%"
                  outerRadius={80}
                  label={({ mood, count }) => `${mood}: ${count}`}
                >
                  {moodDistribution.map((entry, index) => (
                    <Cell key={`cell-${index}`} fill={MOOD_COLORS[index % MOOD_COLORS.length]} />
                  ))}
                </Pie>
                <Tooltip />
              </PieChart>
            </ResponsiveContainer>
          </div>
        </div>

        {/* Clinical Assessment Risk Tiers */}
        <div className="rounded-3xl border border-border bg-card p-6 shadow-sm">
          <h3 className="font-bold text-base text-foreground mb-1">Assessment Risk Tiers</h3>
          <p className="text-xs text-muted-foreground mb-4">PHQ-9 and GAD-7 clinical tier categorization</p>
          <div className="h-64 w-full">
            <ResponsiveContainer width="100%" height="100%">
              <BarChart data={riskTiers}>
                <XAxis dataKey="tier" stroke="#888888" fontSize={12} tickLine={false} axisLine={false} />
                <YAxis stroke="#888888" fontSize={12} tickLine={false} axisLine={false} />
                <Tooltip />
                <Bar dataKey="count" fill="#8b5cf6" radius={[6, 6, 0, 0]} />
              </BarChart>
            </ResponsiveContainer>
          </div>
        </div>
      </div>
    </div>
  );
}
