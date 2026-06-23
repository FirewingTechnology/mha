import React from 'react';
import { useQuery } from '@tanstack/react-query';
import API from '../api/axios';
import { Card, CardContent, CardHeader, CardTitle, CardDescription } from '../components/ui/card';
import { LifeBuoy, AlertCircle, Clock, CheckCircle2 } from 'lucide-react';

export default function TicketDashboard() {
  const { data, isLoading } = useQuery({
    queryKey: ['supportTickets'],
    queryFn: async () => {
      const res = await API.get('/api/admin/support/tickets');
      return res.data.data;
    }
  });

  const tickets = data || [];
  const openCount = tickets.filter(t => t.status === 'OPEN').length;
  const criticalCount = tickets.filter(t => t.priority === 'CRITICAL').length;

  if (isLoading) return <div className="flex h-[50vh] items-center justify-center text-muted-foreground">Loading support tickets...</div>;

  return (
    <div className="space-y-8 animate-in fade-in slide-in-from-bottom-4 duration-500">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-3xl font-bold tracking-tight">Support Center</h1>
          <p className="text-muted-foreground mt-1">Manage platform issues, complaints, and requests.</p>
        </div>
      </div>

      <div className="grid gap-4 md:grid-cols-4">
        <Card>
          <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
            <CardTitle className="text-sm font-medium">Open Tickets</CardTitle>
            <LifeBuoy className="h-4 w-4 text-blue-500" />
          </CardHeader>
          <CardContent><div className="text-2xl font-bold">{openCount}</div></CardContent>
        </Card>
        <Card className="border-rose-200 bg-rose-50/50">
          <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
            <CardTitle className="text-sm font-medium text-rose-700">Critical Priority</CardTitle>
            <AlertCircle className="h-4 w-4 text-rose-500" />
          </CardHeader>
          <CardContent><div className="text-2xl font-bold text-rose-700">{criticalCount}</div></CardContent>
        </Card>
        <Card>
          <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
            <CardTitle className="text-sm font-medium">Avg Resolution</CardTitle>
            <Clock className="h-4 w-4 text-amber-500" />
          </CardHeader>
          <CardContent><div className="text-2xl font-bold">4.2 hrs</div></CardContent>
        </Card>
        <Card>
          <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
            <CardTitle className="text-sm font-medium">Resolved (30d)</CardTitle>
            <CheckCircle2 className="h-4 w-4 text-emerald-500" />
          </CardHeader>
          <CardContent><div className="text-2xl font-bold">142</div></CardContent>
        </Card>
      </div>

      <Card>
        <CardHeader>
          <CardTitle>Recent Tickets</CardTitle>
          <CardDescription>Click a ticket to reply or escalate</CardDescription>
        </CardHeader>
        <CardContent>
          <div className="relative w-full overflow-auto">
            <table className="w-full caption-bottom text-sm">
              <thead className="[&_tr]:border-b">
                <tr className="border-b transition-colors hover:bg-muted/50 data-[state=selected]:bg-muted">
                  <th className="h-12 px-4 text-left font-medium text-muted-foreground">Subject</th>
                  <th className="h-12 px-4 text-left font-medium text-muted-foreground">Category</th>
                  <th className="h-12 px-4 text-left font-medium text-muted-foreground">Status</th>
                  <th className="h-12 px-4 text-left font-medium text-muted-foreground">Priority</th>
                </tr>
              </thead>
              <tbody>
                {tickets.map((t, i) => (
                  <tr key={i} className="border-b transition-colors hover:bg-muted/50 cursor-pointer">
                    <td className="p-4 align-middle font-medium">{t.subject}</td>
                    <td className="p-4 align-middle">{t.category}</td>
                    <td className="p-4 align-middle">
                      <span className={`px-2 py-1 rounded text-xs font-bold ${
                        t.status === 'OPEN' ? 'bg-blue-100 text-blue-800' :
                        t.status === 'RESOLVED' ? 'bg-emerald-100 text-emerald-800' : 'bg-gray-100 text-gray-800'
                      }`}>{t.status}</span>
                    </td>
                    <td className="p-4 align-middle">
                      <span className={`px-2 py-1 rounded text-xs font-bold ${
                        t.priority === 'CRITICAL' ? 'bg-rose-100 text-rose-800' :
                        t.priority === 'HIGH' ? 'bg-amber-100 text-amber-800' : 'bg-green-100 text-green-800'
                      }`}>{t.priority}</span>
                    </td>
                  </tr>
                ))}
                {tickets.length === 0 && (
                  <tr><td colSpan="4" className="p-4 text-center text-muted-foreground">No tickets in the system.</td></tr>
                )}
              </tbody>
            </table>
          </div>
        </CardContent>
      </Card>
    </div>
  );
}
