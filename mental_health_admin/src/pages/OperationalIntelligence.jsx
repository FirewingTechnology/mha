import React from 'react';
import { useQuery } from '@tanstack/react-query';
import API from '../api/axios';
import { Card, CardContent, CardHeader, CardTitle, CardDescription } from '../components/ui/card';
import { AlertTriangle, UserMinus, Activity, ShieldAlert } from 'lucide-react';

export default function OperationalIntelligence() {
  const { data, isLoading, error } = useQuery({
    queryKey: ['opsIntelligence'],
    queryFn: async () => {
      const res = await API.get('/api/admin/operations/operational-intelligence');
      return res.data.data;
    }
  });

  if (isLoading) return <div className="flex h-[50vh] items-center justify-center text-muted-foreground">Analyzing operational intelligence...</div>;
  if (error) return <div className="flex h-[50vh] items-center justify-center text-destructive">Error loading data</div>;

  const highChurnUsers = data?.highChurnUsers || [];

  return (
    <div className="space-y-8 animate-in fade-in slide-in-from-bottom-4 duration-500">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-3xl font-bold tracking-tight">Operational Intelligence</h1>
          <p className="text-muted-foreground mt-1">Churn prediction and actionable insights</p>
        </div>
      </div>

      <div className="grid gap-4 md:grid-cols-2 lg:grid-cols-3">
        <Card className="border-rose-200 bg-rose-50/50">
          <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
            <CardTitle className="text-sm font-medium text-rose-700">High Churn Risk Users</CardTitle>
            <UserMinus className="h-4 w-4 text-rose-500" />
          </CardHeader>
          <CardContent>
            <div className="text-2xl font-bold text-rose-700">{data?.inactiveUsersCount || 0}</div>
            <p className="text-xs text-rose-600/70 mt-1">Registered &gt; 30 days, 0 bookings</p>
          </CardContent>
        </Card>
        
        <Card className="border-amber-200 bg-amber-50/50">
          <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
            <CardTitle className="text-sm font-medium text-amber-700">Inactive Professionals</CardTitle>
            <Activity className="h-4 w-4 text-amber-500" />
          </CardHeader>
          <CardContent>
            <div className="text-2xl font-bold text-amber-700">0</div>
            <p className="text-xs text-amber-600/70 mt-1">No sessions in 14 days</p>
          </CardContent>
        </Card>
      </div>

      <Card>
        <CardHeader>
          <CardTitle className="flex items-center gap-2">
            <ShieldAlert className="w-5 h-5 text-amber-500" /> Recommended Interventions
          </CardTitle>
        </CardHeader>
        <CardContent>
          <ul className="space-y-4">
            {data?.recommendedActions?.map((action, idx) => (
              <li key={idx} className="flex items-start gap-3">
                <div className="w-1.5 h-1.5 rounded-full bg-amber-500 mt-2 shrink-0" />
                <span className="text-muted-foreground">{action}</span>
              </li>
            ))}
            {(!data?.recommendedActions || data.recommendedActions.length === 0) && (
              <li className="text-muted-foreground">No immediate actions recommended.</li>
            )}
          </ul>
        </CardContent>
      </Card>

      <Card>
        <CardHeader>
          <CardTitle>At-Risk User Directory (Top 100)</CardTitle>
          <CardDescription>Users needing re-engagement</CardDescription>
        </CardHeader>
        <CardContent>
          <div className="relative w-full overflow-auto">
            <table className="w-full caption-bottom text-sm">
              <thead className="[&_tr]:border-b">
                <tr className="border-b transition-colors hover:bg-muted/50 data-[state=selected]:bg-muted">
                  <th className="h-12 px-4 text-left align-middle font-medium text-muted-foreground">Name</th>
                  <th className="h-12 px-4 text-left align-middle font-medium text-muted-foreground">Email</th>
                  <th className="h-12 px-4 text-left align-middle font-medium text-muted-foreground">Phone</th>
                  <th className="h-12 px-4 text-center align-middle font-medium text-muted-foreground">Action</th>
                </tr>
              </thead>
              <tbody className="[&_tr:last-child]:border-0">
                {highChurnUsers.map((u, i) => (
                  <tr key={i} className="border-b transition-colors hover:bg-muted/50 data-[state=selected]:bg-muted">
                    <td className="p-4 align-middle">{u.firstName} {u.lastName}</td>
                    <td className="p-4 align-middle">{u.email}</td>
                    <td className="p-4 align-middle">{u.mobileNumber}</td>
                    <td className="p-4 align-middle text-center">
                      <button className="text-xs bg-primary text-primary-foreground px-2 py-1 rounded">Send Promo</button>
                    </td>
                  </tr>
                ))}
                {highChurnUsers.length === 0 && (
                  <tr><td colSpan={4} className="p-4 text-center text-muted-foreground">No at-risk users found</td></tr>
                )}
              </tbody>
            </table>
          </div>
        </CardContent>
      </Card>
    </div>
  );
}
