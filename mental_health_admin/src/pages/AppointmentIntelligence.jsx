import React from 'react';
import { useQuery } from '@tanstack/react-query';
import ReactECharts from 'echarts-for-react';
import API from '../api/axios';
import { Card, CardContent, CardHeader, CardTitle, CardDescription } from '../components/ui/card';
import { Calendar, CalendarCheck, CalendarX, Clock } from 'lucide-react';

export default function AppointmentIntelligence() {
  const { data, isLoading, error } = useQuery({
    queryKey: ['appointmentAnalytics'],
    queryFn: async () => {
      const res = await API.get('/api/admin/v2/analytics/appointments');
      return res.data.data;
    }
  });

  if (isLoading) return <div className="flex h-[50vh] items-center justify-center text-muted-foreground">Loading appointment intelligence...</div>;
  if (error) return <div className="flex h-[50vh] items-center justify-center text-destructive">Error loading data</div>;

  const statusData = data?.statusBreakdown || [];
  const peakHoursData = data?.peakHours || [];

  const getCount = (statusName) => {
    const found = statusData.find(s => (s._id || '').toUpperCase() === statusName.toUpperCase());
    return found ? found.count : 0;
  };

  const total = statusData.reduce((acc, curr) => acc + curr.count, 0);

  const pieOptions = {
    tooltip: { trigger: 'item' },
    legend: { top: '5%', left: 'center' },
    series: [
      {
        name: 'Appointment Status',
        type: 'pie',
        radius: ['40%', '70%'],
        avoidLabelOverlap: false,
        itemStyle: {
          borderRadius: 10,
          borderColor: '#fff',
          borderWidth: 2
        },
        label: { show: false, position: 'center' },
        emphasis: {
          label: { show: true, fontSize: 20, fontWeight: 'bold' }
        },
        labelLine: { show: false },
        data: statusData.map(s => ({ value: s.count, name: s._id || 'UNKNOWN' }))
      }
    ]
  };

  const barOptions = {
    tooltip: { trigger: 'axis', axisPointer: { type: 'shadow' } },
    grid: { left: '3%', right: '4%', bottom: '3%', containLabel: true },
    xAxis: { type: 'value' },
    yAxis: {
      type: 'category',
      data: peakHoursData.map(p => p._id || 'Unknown Time'),
      axisLabel: { interval: 0, rotate: 30 }
    },
    series: [
      {
        name: 'Appointments',
        type: 'bar',
        data: peakHoursData.map(p => p.count),
        itemStyle: { color: '#8b5cf6', borderRadius: [0, 4, 4, 0] }
      }
    ]
  };

  return (
    <div className="space-y-8 animate-in fade-in slide-in-from-bottom-4 duration-500">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-3xl font-bold tracking-tight">Appointment Intelligence</h1>
          <p className="text-muted-foreground mt-1">Booking trends and peak utilization</p>
        </div>
      </div>

      <div className="grid gap-4 md:grid-cols-2 lg:grid-cols-4">
        <Card>
          <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
            <CardTitle className="text-sm font-medium">Total Appointments</CardTitle>
            <Calendar className="h-4 w-4 text-primary" />
          </CardHeader>
          <CardContent>
            <div className="text-2xl font-bold">{total}</div>
          </CardContent>
        </Card>
        
        <Card>
          <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
            <CardTitle className="text-sm font-medium">Completed</CardTitle>
            <CalendarCheck className="h-4 w-4 text-emerald-500" />
          </CardHeader>
          <CardContent>
            <div className="text-2xl font-bold">{getCount('COMPLETED') + getCount('PAID')}</div>
          </CardContent>
        </Card>
        
        <Card>
          <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
            <CardTitle className="text-sm font-medium">Cancelled</CardTitle>
            <CalendarX className="h-4 w-4 text-destructive" />
          </CardHeader>
          <CardContent>
            <div className="text-2xl font-bold">{getCount('CANCELLED')}</div>
          </CardContent>
        </Card>

        <Card>
          <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
            <CardTitle className="text-sm font-medium">Pending</CardTitle>
            <Clock className="h-4 w-4 text-amber-500" />
          </CardHeader>
          <CardContent>
            <div className="text-2xl font-bold">{getCount('PENDING')}</div>
          </CardContent>
        </Card>
      </div>

      <div className="grid gap-4 md:grid-cols-2">
        <Card>
          <CardHeader>
            <CardTitle>Status Breakdown</CardTitle>
            <CardDescription>Ratio of completed vs cancelled appointments</CardDescription>
          </CardHeader>
          <CardContent>
            <ReactECharts option={pieOptions} style={{ height: '350px', width: '100%' }} />
          </CardContent>
        </Card>

        <Card>
          <CardHeader>
            <CardTitle>Peak Booking Hours</CardTitle>
            <CardDescription>Most requested time slots</CardDescription>
          </CardHeader>
          <CardContent>
            <ReactECharts option={barOptions} style={{ height: '350px', width: '100%' }} />
          </CardContent>
        </Card>
      </div>
    </div>
  );
}
