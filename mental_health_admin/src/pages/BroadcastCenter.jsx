import React from 'react';
import { useQuery } from '@tanstack/react-query';
import API from '../api/axios';
import { Card, CardContent, CardHeader, CardTitle, CardDescription } from '../components/ui/card';
import { Send, Mail, Smartphone, Users } from 'lucide-react';

export default function BroadcastCenter() {
  const { data: campaigns, isLoading } = useQuery({
    queryKey: ['broadcastCampaigns'],
    queryFn: async () => {
      const res = await API.get('/api/admin/broadcast/campaigns');
      return res.data.data;
    }
  });

  if (isLoading) return <div className="flex h-[50vh] items-center justify-center text-muted-foreground">Loading Broadcast Center...</div>;

  return (
    <div className="space-y-8 animate-in fade-in slide-in-from-bottom-4 duration-500">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-3xl font-bold tracking-tight">Broadcast Center</h1>
          <p className="text-muted-foreground mt-1">Send bulk Push, SMS, and Emails to segments.</p>
        </div>
        <button className="bg-primary text-primary-foreground px-4 py-2 rounded-md text-sm font-medium flex items-center gap-2">
          <Send className="w-4 h-4" /> New Broadcast
        </button>
      </div>

      <div className="grid gap-4 md:grid-cols-2">
        <Card className="col-span-1 border-primary/20 bg-primary/5">
          <CardHeader>
            <CardTitle>Create Broadcast</CardTitle>
          </CardHeader>
          <CardContent className="space-y-4">
            <div>
              <label className="text-sm font-medium">Target Segment</label>
              <select className="w-full mt-1 p-2 rounded-md border bg-background">
                <option>All Users</option>
                <option>Inactive Users (30+ days)</option>
                <option>Patients Only</option>
                <option>Professionals Only</option>
              </select>
            </div>
            <div>
              <label className="text-sm font-medium">Message Type</label>
              <div className="flex gap-4 mt-2">
                <label className="flex items-center gap-2"><input type="radio" name="type" /> Push Notification</label>
                <label className="flex items-center gap-2"><input type="radio" name="type" /> Email</label>
                <label className="flex items-center gap-2"><input type="radio" name="type" /> SMS</label>
              </div>
            </div>
            <div>
              <label className="text-sm font-medium">Message Body</label>
              <textarea className="w-full mt-1 p-2 rounded-md border bg-background min-h-[100px]" placeholder="Type your message here..."></textarea>
            </div>
            <button className="w-full bg-primary text-primary-foreground p-2 rounded-md font-medium">Send Now</button>
          </CardContent>
        </Card>

        <Card className="col-span-1">
          <CardHeader>
            <CardTitle>Recent Campaigns</CardTitle>
          </CardHeader>
          <CardContent>
            <div className="space-y-4">
              {campaigns?.map((c, i) => (
                <div key={i} className="flex flex-col p-4 border rounded-lg bg-card">
                  <div className="flex justify-between items-start">
                    <div>
                      <h4 className="font-semibold">{c.title || 'Untitled Campaign'}</h4>
                      <p className="text-xs text-muted-foreground mt-1 line-clamp-1">{c.message}</p>
                    </div>
                    <span className="text-xs font-bold px-2 py-1 bg-emerald-100 text-emerald-800 rounded">{c.status}</span>
                  </div>
                  <div className="flex gap-6 mt-4 text-sm text-muted-foreground">
                    <div className="flex items-center gap-1"><Users className="w-4 h-4"/> {c.target}</div>
                    <div className="flex items-center gap-1"><Send className="w-4 h-4 text-blue-500"/> Delivered: {c.metrics?.delivered}</div>
                    <div className="flex items-center gap-1"><Mail className="w-4 h-4 text-emerald-500"/> Opened: {c.metrics?.opened}</div>
                  </div>
                </div>
              ))}
              {!campaigns?.length && <p className="text-muted-foreground py-4 text-center">No recent campaigns sent.</p>}
            </div>
          </CardContent>
        </Card>
      </div>
    </div>
  );
}
