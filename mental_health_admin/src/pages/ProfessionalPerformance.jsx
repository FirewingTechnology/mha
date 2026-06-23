import React from 'react';
import { useQuery } from '@tanstack/react-query';
import API from '../api/axios';
import { Card, CardContent, CardHeader, CardTitle, CardDescription } from '../components/ui/card';
import { Award, Star } from 'lucide-react';

export default function ProfessionalPerformance() {
  const { data, isLoading, error } = useQuery({
    queryKey: ['professionalAnalytics'],
    queryFn: async () => {
      const res = await API.get('/api/admin/v2/analytics/professionals');
      return res.data.data;
    }
  });

  if (isLoading) return <div className="flex h-[50vh] items-center justify-center text-muted-foreground">Loading performance data...</div>;
  if (error) return <div className="flex h-[50vh] items-center justify-center text-destructive">Error loading data</div>;

  const topPerformers = data?.topPerformers || [];

  return (
    <div className="space-y-8 animate-in fade-in slide-in-from-bottom-4 duration-500">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-3xl font-bold tracking-tight">Professional Performance</h1>
          <p className="text-muted-foreground mt-1">Leaderboards and retention metrics</p>
        </div>
      </div>

      <Card>
        <CardHeader>
          <CardTitle className="flex items-center gap-2">
            <Award className="w-5 h-5 text-amber-500" /> Top Performers Leaderboard
          </CardTitle>
          <CardDescription>Ranked by total completed appointments</CardDescription>
        </CardHeader>
        <CardContent>
          <div className="relative w-full overflow-auto">
            <table className="w-full caption-bottom text-sm">
              <thead className="[&_tr]:border-b">
                <tr className="border-b transition-colors hover:bg-muted/50 data-[state=selected]:bg-muted">
                  <th className="h-12 px-4 text-left align-middle font-medium text-muted-foreground">Rank</th>
                  <th className="h-12 px-4 text-left align-middle font-medium text-muted-foreground">Professional</th>
                  <th className="h-12 px-4 text-center align-middle font-medium text-muted-foreground">Appointments</th>
                  <th className="h-12 px-4 text-center align-middle font-medium text-muted-foreground">Rating</th>
                </tr>
              </thead>
              <tbody className="[&_tr:last-child]:border-0">
                {topPerformers.map((prof, index) => (
                  <tr key={prof._id} className="border-b transition-colors hover:bg-muted/50 data-[state=selected]:bg-muted">
                    <td className="p-4 align-middle font-medium">#{index + 1}</td>
                    <td className="p-4 align-middle">
                      <div className="font-medium">{prof.name || 'Unknown Provider'}</div>
                      <div className="text-xs text-muted-foreground">ID: {prof._id}</div>
                    </td>
                    <td className="p-4 align-middle text-center font-bold">{prof.appointments}</td>
                    <td className="p-4 align-middle text-center">
                      <div className="flex items-center justify-center gap-1">
                        {prof.rating || 'N/A'} <Star className="w-4 h-4 text-amber-400 fill-amber-400" />
                      </div>
                    </td>
                  </tr>
                ))}
                {topPerformers.length === 0 && (
                  <tr>
                    <td colSpan={4} className="p-4 text-center text-muted-foreground">No performance data available</td>
                  </tr>
                )}
              </tbody>
            </table>
          </div>
        </CardContent>
      </Card>
    </div>
  );
}
