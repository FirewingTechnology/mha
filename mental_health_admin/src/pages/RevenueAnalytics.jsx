import { useQuery } from '@tanstack/react-query';
import ReactECharts from 'echarts-for-react';
import API from '../api/axios';
import { Card, CardContent, CardHeader, CardTitle, CardDescription } from '../components/ui/card';
import { IndianRupee, TrendingDown, AlertCircle } from 'lucide-react';
import { format, isValid, parseISO } from 'date-fns';

export default function RevenueAnalytics() {
  const { data, isLoading, error } = useQuery({
    queryKey: ['revenueAnalytics'],
    queryFn: async () => {
      const res = await API.get('/api/admin/v2/analytics/revenue');
      return res.data.data;
    }
  });

  if (isLoading) return <div className="flex h-[50vh] items-center justify-center text-muted-foreground">Loading revenue analytics...</div>;
  if (error) return <div className="flex h-[50vh] items-center justify-center text-destructive">Error loading data</div>;

  const chartData = data?.dailyRevenue || [];
  
  const options = {
    tooltip: {
      trigger: 'axis',
      axisPointer: { type: 'shadow' }
    },
    grid: { left: '3%', right: '4%', bottom: '3%', containLabel: true },
    xAxis: {
      type: 'category',
      data: chartData.map(d => {
        if (!d?._id) return 'Unknown';
        const parsed = parseISO(String(d._id));
        return isValid(parsed) ? format(parsed, 'MMM dd') : String(d._id);
      }),
      axisLine: { lineStyle: { color: '#888' } }
    },
    yAxis: {
      type: 'value',
      axisLine: { lineStyle: { color: '#888' } },
      splitLine: { lineStyle: { color: '#333', type: 'dashed' } }
    },
    series: [
      {
        name: 'Daily Revenue (₹)',
        type: 'bar',
        data: chartData.map(d => d.revenue),
        itemStyle: { color: '#3b82f6', borderRadius: [4, 4, 0, 0] },
        emphasis: { itemStyle: { color: '#2563eb' } }
      },
      {
        name: 'Trend',
        type: 'line',
        smooth: true,
        data: chartData.map(d => d.revenue),
        itemStyle: { color: '#10b981' },
        lineStyle: { width: 3 }
      }
    ]
  };

  return (
    <div className="space-y-8 animate-in fade-in slide-in-from-bottom-4 duration-500">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-3xl font-bold tracking-tight">Revenue Hub</h1>
          <p className="text-muted-foreground mt-1">Financial intelligence and revenue forecasting</p>
        </div>
      </div>

      <div className="grid gap-4 md:grid-cols-2 lg:grid-cols-3">
        <Card>
          <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
            <CardTitle className="text-sm font-medium">Total Lifetime Revenue</CardTitle>
            <IndianRupee className="h-4 w-4 text-emerald-500" />
          </CardHeader>
          <CardContent>
            <div className="text-2xl font-bold">₹{data?.totalRevenue?.toLocaleString('en-IN') || 0}</div>
            <p className="text-xs text-muted-foreground mt-1">All captured payments</p>
          </CardContent>
        </Card>
        
        <Card>
          <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
            <CardTitle className="text-sm font-medium">Total Refunds</CardTitle>
            <TrendingDown className="h-4 w-4 text-rose-500" />
          </CardHeader>
          <CardContent>
            <div className="text-2xl font-bold">₹{data?.refundStats?.totalRefunded?.toLocaleString('en-IN') || 0}</div>
            <p className="text-xs text-muted-foreground mt-1">{data?.refundStats?.count} refunded transactions</p>
          </CardContent>
        </Card>
        
        <Card>
          <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
            <CardTitle className="text-sm font-medium">Failed Payments</CardTitle>
            <AlertCircle className="h-4 w-4 text-amber-500" />
          </CardHeader>
          <CardContent>
            <div className="text-2xl font-bold">{data?.failedPaymentRate !== undefined ? `${data.failedPaymentRate}%` : 'N/A'}</div>
            <p className="text-xs text-muted-foreground mt-1">{data?.failedPaymentRate !== undefined ? 'Failure rate in last 30 days' : 'Not reported by current API'}</p>
          </CardContent>
        </Card>
      </div>

      <Card>
        <CardHeader>
          <CardTitle>Daily Revenue (Last 30 Days)</CardTitle>
          <CardDescription>Visualizing revenue trends over the past month</CardDescription>
        </CardHeader>
        <CardContent>
          <ReactECharts option={options} style={{ height: '400px', width: '100%' }} />
        </CardContent>
      </Card>
    </div>
  );
}
