import React from 'react';
import { useQuery } from '@tanstack/react-query';
import ReactECharts from 'echarts-for-react';
import API from '../api/axios';
import { Card, CardContent, CardHeader, CardTitle, CardDescription } from '../components/ui/card';
import { MapPin } from 'lucide-react';

export default function GeographicIntelligence() {
  const { data, isLoading, error } = useQuery({
    queryKey: ['geographyAnalytics'],
    queryFn: async () => {
      const res = await API.get('/api/admin/v2/analytics/geography');
      return res.data.data;
    }
  });

  if (isLoading) return <div className="flex h-[50vh] items-center justify-center text-muted-foreground">Loading geographic data...</div>;
  if (error) return <div className="flex h-[50vh] items-center justify-center text-destructive">Error loading data</div>;

  const stateData = data?.usersByState || [];

  const mapOptions = {
    tooltip: { trigger: 'item' },
    series: [
      {
        name: 'Users',
        type: 'treemap',
        visibleMin: 300,
        label: { show: true, formatter: '{b}' },
        itemStyle: { borderColor: '#fff' },
        data: stateData.map(s => ({
          name: s._id || 'Unknown',
          value: s.count
        }))
      }
    ]
  };

  return (
    <div className="space-y-8 animate-in fade-in slide-in-from-bottom-4 duration-500">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-3xl font-bold tracking-tight">Geographic Intelligence</h1>
          <p className="text-muted-foreground mt-1">User distribution and regional revenue</p>
        </div>
      </div>

      <Card>
        <CardHeader>
          <CardTitle className="flex items-center gap-2">
            <MapPin className="w-5 h-5 text-primary" /> Users by State
          </CardTitle>
          <CardDescription>Relative concentration of registered users across states</CardDescription>
        </CardHeader>
        <CardContent>
          <ReactECharts option={mapOptions} style={{ height: '500px', width: '100%' }} />
        </CardContent>
      </Card>
    </div>
  );
}
