import React from 'react';
import { useQuery } from '@tanstack/react-query';
import API from '../api/axios';
import { Card, CardContent, CardHeader, CardTitle } from '../components/ui/card';
import { BrainCircuit, Lightbulb, Sparkles } from 'lucide-react';

export default function FounderAI() {
  const { data, isLoading, error } = useQuery({
    queryKey: ['aiAnalytics'],
    queryFn: async () => {
      const res = await API.get('/api/admin/v2/analytics/ai-summary');
      return res.data.data;
    }
  });

  if (isLoading) return <div className="flex h-[50vh] items-center justify-center text-muted-foreground">Generating AI insights...</div>;
  if (error) return <div className="flex h-[50vh] items-center justify-center text-destructive">Error generating insights</div>;

  return (
    <div className="space-y-8 animate-in fade-in slide-in-from-bottom-4 duration-500">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-3xl font-bold tracking-tight">Founder AI Insights</h1>
          <p className="text-muted-foreground mt-1">Auto-generated business intelligence and growth suggestions</p>
        </div>
      </div>

      <Card className="border-primary/20 bg-primary/5">
        <CardHeader>
          <CardTitle className="flex items-center gap-2 text-primary">
            <BrainCircuit className="w-5 h-5" /> Executive Summary
          </CardTitle>
        </CardHeader>
        <CardContent>
          <p className="text-lg leading-relaxed">{data?.summary}</p>
        </CardContent>
      </Card>

      <div className="grid gap-6 md:grid-cols-2">
        <Card>
          <CardHeader>
            <CardTitle className="flex items-center gap-2">
              <Sparkles className="w-5 h-5 text-emerald-500" /> Key Insights
            </CardTitle>
          </CardHeader>
          <CardContent>
            <ul className="space-y-4">
              {data?.insights?.map((insight, idx) => (
                <li key={idx} className="flex items-start gap-3">
                  <div className="w-1.5 h-1.5 rounded-full bg-emerald-500 mt-2 shrink-0" />
                  <span className="text-muted-foreground">{insight}</span>
                </li>
              ))}
            </ul>
          </CardContent>
        </Card>

        <Card>
          <CardHeader>
            <CardTitle className="flex items-center gap-2">
              <Lightbulb className="w-5 h-5 text-amber-500" /> Growth Suggestions
            </CardTitle>
          </CardHeader>
          <CardContent>
            <ul className="space-y-4">
              {data?.suggestions?.map((suggestion, idx) => (
                <li key={idx} className="flex items-start gap-3">
                  <div className="w-1.5 h-1.5 rounded-full bg-amber-500 mt-2 shrink-0" />
                  <span className="text-muted-foreground">{suggestion}</span>
                </li>
              ))}
            </ul>
          </CardContent>
        </Card>
      </div>
    </div>
  );
}
