import React from 'react';
import { useQuery } from '@tanstack/react-query';
import API from '../api/axios';
import { Card, CardContent, CardHeader, CardTitle, CardDescription } from '../components/ui/card';
import { BrainCircuit, TrendingUp, AlertTriangle, Activity, Target } from 'lucide-react';
import ReactECharts from 'echarts-for-react';

export default function CommandCenter() {
  const { data: aiData, isLoading: aiLoading } = useQuery({
    queryKey: ['founderAiHealth'],
    queryFn: async () => {
      const res = await API.get('/api/admin/ai/business-health');
      return res.data.data;
    }
  });

  const { data: churnData, isLoading: churnLoading } = useQuery({
    queryKey: ['founderAiChurn'],
    queryFn: async () => {
      const res = await API.get('/api/admin/ai/churn-analysis');
      return res.data.data;
    }
  });

  if (aiLoading || churnLoading) return <div className="flex h-[50vh] items-center justify-center text-muted-foreground">Running AI Business Analysis...</div>;

  const healthScore = aiData?.healthScore || 0;
  
  const gaugeOption = {
    series: [
      {
        type: 'gauge',
        startAngle: 180,
        endAngle: 0,
        min: 0,
        max: 100,
        splitNumber: 10,
        itemStyle: {
          color: healthScore >= 80 ? '#10b981' : healthScore >= 50 ? '#f59e0b' : '#ef4444'
        },
        progress: { show: true, width: 18 },
        pointer: { show: false },
        axisLine: { lineStyle: { width: 18 } },
        axisTick: { show: false },
        splitLine: { show: false },
        axisLabel: { show: false },
        detail: {
          valueAnimation: true,
          formatter: '{value}',
          fontSize: 40,
          fontWeight: 'bold',
          offsetCenter: [0, '20%']
        },
        data: [{ value: healthScore, name: 'Health Score' }]
      }
    ]
  };

  return (
    <div className="space-y-8 animate-in fade-in slide-in-from-bottom-4 duration-500">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-3xl font-bold tracking-tight">Founder Command Center</h1>
          <p className="text-muted-foreground mt-1 flex items-center gap-2">
            <BrainCircuit className="w-4 h-4 text-primary" /> Powered by Real AI Intelligence
          </p>
        </div>
      </div>

      <div className="grid gap-6 md:grid-cols-3">
        <Card className="col-span-1 md:col-span-2 bg-gradient-to-br from-primary/5 to-transparent border-primary/20">
          <CardHeader>
            <CardTitle>Executive Summary</CardTitle>
          </CardHeader>
          <CardContent className="space-y-6">
            <p className="text-lg leading-relaxed font-medium text-foreground/90">
              {aiData?.summary || "No AI summary available. Ensure OPENAI_API_KEY is configured in backend."}
            </p>
            
            <div className="grid grid-cols-2 gap-4">
              <div className="p-4 rounded-lg bg-background border">
                <div className="flex items-center gap-2 text-sm text-muted-foreground mb-1"><Target className="w-4 h-4" /> 30-Day Revenue Forecast</div>
                <div className="text-2xl font-bold text-primary">
                  ₹{aiData?.revenueForecast30Days?.toLocaleString('en-IN') || 0}
                </div>
              </div>
              <div className="p-4 rounded-lg bg-background border">
                <div className="flex items-center gap-2 text-sm text-muted-foreground mb-1"><TrendingUp className="w-4 h-4" /> Recommended Recovery Strategy</div>
                <div className="text-sm font-medium text-foreground">
                  {churnData?.strategy || "Review AI insights."}
                </div>
              </div>
            </div>
          </CardContent>
        </Card>

        <Card className="col-span-1 flex flex-col justify-center items-center">
          <CardHeader className="text-center w-full pb-0">
            <CardTitle>Business Health</CardTitle>
          </CardHeader>
          <CardContent className="w-full flex justify-center mt-[-20px]">
             <ReactECharts option={gaugeOption} style={{ height: '250px', width: '100%' }} />
          </CardContent>
        </Card>
      </div>

      <div className="grid gap-6 md:grid-cols-2">
        <Card>
          <CardHeader>
            <CardTitle className="flex items-center gap-2"><Activity className="w-5 h-5 text-blue-500"/> Key Strategic Insights</CardTitle>
          </CardHeader>
          <CardContent>
            <ul className="space-y-4">
              {aiData?.insights?.map((insight, idx) => (
                <li key={idx} className="flex items-start gap-3 p-3 rounded-lg bg-muted/50">
                  <div className="w-1.5 h-1.5 rounded-full bg-blue-500 mt-2 shrink-0" />
                  <span className="text-sm font-medium">{insight}</span>
                </li>
              ))}
            </ul>
          </CardContent>
        </Card>
        
        <Card className="border-rose-200">
          <CardHeader>
            <CardTitle className="flex items-center gap-2 text-rose-700"><AlertTriangle className="w-5 h-5"/> AI Churn Diagnosis</CardTitle>
          </CardHeader>
          <CardContent className="space-y-4">
            <div className="p-4 bg-rose-50 rounded-lg border border-rose-100">
              <p className="text-sm font-bold text-rose-800 mb-1">Root Cause Hypothesis:</p>
              <p className="text-sm text-rose-700/80">{churnData?.churnReason || "Insufficient data."}</p>
            </div>
            
            <div className="p-4 bg-muted/50 rounded-lg border">
              <p className="text-xs font-bold text-muted-foreground mb-2 uppercase tracking-wider">Generated Email Template</p>
              <pre className="text-sm whitespace-pre-wrap font-sans text-foreground/80">
                {typeof churnData?.emailTemplate === 'object' 
                  ? `Subject: ${churnData?.emailTemplate?.subject}\n\n${churnData?.emailTemplate?.body}` 
                  : churnData?.emailTemplate || "No template generated."}
              </pre>
              <button className="mt-4 bg-primary text-primary-foreground text-xs px-3 py-1.5 rounded font-medium">Send to Inactive Segment</button>
            </div>
          </CardContent>
        </Card>
      </div>
    </div>
  );
}
