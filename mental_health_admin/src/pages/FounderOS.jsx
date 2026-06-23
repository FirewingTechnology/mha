import React from 'react';
import { useQuery } from '@tanstack/react-query';
import API from '../api/axios';
import { Card, CardContent, CardHeader, CardTitle, CardDescription } from '../components/ui/card';
import { Target, TrendingUp, ShieldAlert, Heart, Activity, DollarSign, BrainCircuit } from 'lucide-react';
import ReactECharts from 'echarts-for-react';

export default function FounderOS() {
  const { data, isLoading } = useQuery({
    queryKey: ['founderOS'],
    queryFn: async () => {
      const res = await API.get('/api/admin/ai/business-health');
      return res.data.data;
    }
  });

  if (isLoading) return <div className="flex h-[50vh] items-center justify-center text-muted-foreground">Running Founder OS Intelligence...</div>;

  const createGauge = (value, name, color) => ({
    series: [{
      type: 'gauge', startAngle: 180, endAngle: 0, min: 0, max: 100,
      itemStyle: { color: color }, progress: { show: true, width: 8 },
      pointer: { show: false }, axisLine: { lineStyle: { width: 8 } },
      axisTick: { show: false }, splitLine: { show: false }, axisLabel: { show: false },
      detail: { formatter: '{value}', fontSize: 24, fontWeight: 'bold', offsetCenter: [0, '20%'] },
      data: [{ value }]
    }]
  });

  return (
    <div className="space-y-8 animate-in fade-in slide-in-from-bottom-4 duration-500">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-3xl font-bold tracking-tight">Founder OS</h1>
          <p className="text-muted-foreground mt-1 flex items-center gap-2">
            <BrainCircuit className="w-4 h-4 text-primary" /> Multi-dimensional AI Health Scoring
          </p>
        </div>
      </div>

      <div className="grid gap-4 md:grid-cols-2 lg:grid-cols-3">
        <Card>
          <CardHeader className="pb-0 text-center"><CardTitle className="text-sm text-muted-foreground uppercase tracking-wider">Business Health</CardTitle></CardHeader>
          <CardContent className="h-[150px]"><ReactECharts option={createGauge(data?.healthScore || 0, '', '#10b981')} style={{ height: '100%', width: '100%' }} /></CardContent>
        </Card>
        <Card>
          <CardHeader className="pb-0 text-center"><CardTitle className="text-sm text-muted-foreground uppercase tracking-wider">Revenue Performance</CardTitle></CardHeader>
          <CardContent className="h-[150px]"><ReactECharts option={createGauge(data?.revenueScore || 0, '', '#3b82f6')} style={{ height: '100%', width: '100%' }} /></CardContent>
        </Card>
        <Card>
          <CardHeader className="pb-0 text-center"><CardTitle className="text-sm text-muted-foreground uppercase tracking-wider">Growth & Acquisition</CardTitle></CardHeader>
          <CardContent className="h-[150px]"><ReactECharts option={createGauge(data?.growthScore || 0, '', '#8b5cf6')} style={{ height: '100%', width: '100%' }} /></CardContent>
        </Card>
        <Card>
          <CardHeader className="pb-0 text-center"><CardTitle className="text-sm text-muted-foreground uppercase tracking-wider">Retention</CardTitle></CardHeader>
          <CardContent className="h-[150px]"><ReactECharts option={createGauge(data?.retentionScore || 0, '', '#f59e0b')} style={{ height: '100%', width: '100%' }} /></CardContent>
        </Card>
        <Card>
          <CardHeader className="pb-0 text-center"><CardTitle className="text-sm text-muted-foreground uppercase tracking-wider">Operations Efficiency</CardTitle></CardHeader>
          <CardContent className="h-[150px]"><ReactECharts option={createGauge(data?.operationsScore || 0, '', '#06b6d4')} style={{ height: '100%', width: '100%' }} /></CardContent>
        </Card>
        <Card>
          <CardHeader className="pb-0 text-center"><CardTitle className="text-sm text-muted-foreground uppercase tracking-wider">Support Satisfaction</CardTitle></CardHeader>
          <CardContent className="h-[150px]"><ReactECharts option={createGauge(data?.supportScore || 0, '', '#ec4899')} style={{ height: '100%', width: '100%' }} /></CardContent>
        </Card>
      </div>

      <Card className="border-primary/20 bg-primary/5">
        <CardHeader>
          <CardTitle>AI Strategic Summary</CardTitle>
        </CardHeader>
        <CardContent>
          <p className="text-lg font-medium text-foreground/90">{data?.summary || 'No AI summary available.'}</p>
          <div className="grid grid-cols-2 md:grid-cols-4 gap-4 mt-6">
            <div className="bg-background border p-4 rounded-lg">
              <span className="text-xs text-muted-foreground block mb-1">30-Day Revenue Forecast</span>
              <span className="text-xl font-bold text-primary">₹{data?.revenueForecast30Days?.toLocaleString('en-IN') || 0}</span>
            </div>
          </div>
        </CardContent>
      </Card>
    </div>
  );
}
