import React from 'react';
import { useQuery } from '@tanstack/react-query';
import ReactECharts from 'echarts-for-react';
import API from '../api/axios';
import { Card, CardContent, CardHeader, CardTitle, CardDescription } from '../components/ui/card';
import { Users, UserPlus, ActivitySquare } from 'lucide-react';

export default function UserAnalytics() {
  const { data, isLoading, error } = useQuery({
    queryKey: ['userAnalytics'],
    queryFn: async () => {
      const res = await API.get('/api/admin/v2/analytics/users');
      return res.data.data;
    }
  });

  if (isLoading) return <div className="flex h-[50vh] items-center justify-center text-muted-foreground">Loading user analytics...</div>;
  if (error) return <div className="flex h-[50vh] items-center justify-center text-destructive">Error loading data</div>;

  const funnelOptions = {
    tooltip: { trigger: 'item', formatter: '{a} <br/>{b} : {c}%' },
    toolbox: { feature: { saveAsImage: {} } },
    series: [
      {
        name: 'Funnel',
        type: 'funnel',
        left: '10%',
        top: 60,
        bottom: 60,
        width: '80%',
        min: 0,
        max: data?.funnel?.registered || 100,
        minSize: '0%',
        maxSize: '100%',
        sort: 'descending',
        gap: 2,
        label: { show: true, position: 'inside' },
        labelLine: { length: 10, lineStyle: { width: 1, type: 'solid' } },
        itemStyle: { borderColor: '#fff', borderWidth: 1 },
        emphasis: { label: { fontSize: 20 } },
        data: [
          { value: data?.funnel?.registered || 0, name: 'Registered' },
          { value: data?.funnel?.bookedAppointment || 0, name: 'Booked Appointment' },
          { value: data?.funnel?.madePayment || 0, name: 'Made Payment' }
        ]
      }
    ]
  };

  return (
    <div className="space-y-8 animate-in fade-in slide-in-from-bottom-4 duration-500">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-3xl font-bold tracking-tight">User Analytics Hub</h1>
          <p className="text-muted-foreground mt-1">Growth tracking and funnel analysis</p>
        </div>
      </div>

      <div className="grid gap-4 md:grid-cols-2 lg:grid-cols-3">
        <Card>
          <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
            <CardTitle className="text-sm font-medium">Daily Active Users (DAU)</CardTitle>
            <ActivitySquare className="h-4 w-4 text-emerald-500" />
          </CardHeader>
          <CardContent>
            <div className="text-2xl font-bold">{data?.activeUsers?.DAU || 0}</div>
            <p className="text-xs text-muted-foreground mt-1">Users active today</p>
          </CardContent>
        </Card>
        
        <Card>
          <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
            <CardTitle className="text-sm font-medium">Weekly Active Users (WAU)</CardTitle>
            <Users className="h-4 w-4 text-blue-500" />
          </CardHeader>
          <CardContent>
            <div className="text-2xl font-bold">{data?.activeUsers?.WAU || 0}</div>
            <p className="text-xs text-muted-foreground mt-1">Users active this week</p>
          </CardContent>
        </Card>
        
        <Card>
          <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
            <CardTitle className="text-sm font-medium">Monthly Active Users (MAU)</CardTitle>
            <UserPlus className="h-4 w-4 text-violet-500" />
          </CardHeader>
          <CardContent>
            <div className="text-2xl font-bold">{data?.activeUsers?.MAU || 0}</div>
            <p className="text-xs text-muted-foreground mt-1">Users active this month</p>
          </CardContent>
        </Card>
      </div>

      <Card>
        <CardHeader>
          <CardTitle>User Conversion Funnel</CardTitle>
          <CardDescription>Drop-off analysis from registration to consultation payment</CardDescription>
        </CardHeader>
        <CardContent>
          <ReactECharts option={funnelOptions} style={{ height: '400px', width: '100%' }} />
        </CardContent>
      </Card>
    </div>
  );
}
