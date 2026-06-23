import React, { useState } from 'react';
import { useQuery } from '@tanstack/react-query';
import { useParams } from 'react-router-dom';
import API from '../api/axios';
import { Card, CardContent, CardHeader, CardTitle, CardDescription } from '../components/ui/card';
import { User, Wallet, Activity, MessageSquare, Phone, BookOpen, Star, AlertCircle } from 'lucide-react';
import { format } from 'date-fns';

export default function Patient360() {
  const { patientId } = useParams();
  const [activeTab, setActiveTab] = useState('overview');

  const { data, isLoading, error } = useQuery({
    queryKey: ['patient360', patientId],
    queryFn: async () => {
      const res = await API.get(`/api/admin/operations/patient-360/${patientId}`);
      return res.data.data;
    },
    enabled: !!patientId
  });

  if (!patientId) {
    return (
      <div className="flex h-[50vh] flex-col items-center justify-center space-y-4">
        <User className="h-12 w-12 text-muted-foreground" />
        <h2 className="text-xl font-medium">Patient 360</h2>
        <p className="text-muted-foreground">Please select a patient from the User Directory.</p>
      </div>
    );
  }

  if (isLoading) return <div className="flex h-[50vh] items-center justify-center text-muted-foreground">Loading Patient 360 view...</div>;
  if (error) return <div className="flex h-[50vh] items-center justify-center text-destructive">Error loading patient data</div>;

  const tabs = [
    { id: 'overview', label: 'Overview', icon: User },
    { id: 'appointments', label: 'Appointments', icon: Activity },
    { id: 'payments', label: 'Payments', icon: Wallet },
    { id: 'reviews', label: 'Reviews', icon: Star },
    { id: 'messages', label: 'Messages', icon: MessageSquare },
    { id: 'calls', label: 'Call History', icon: Phone },
    { id: 'journals', label: 'Journals', icon: BookOpen }
  ];

  const profile = data?.profile || {};
  
  return (
    <div className="space-y-6 animate-in fade-in slide-in-from-bottom-4 duration-500">
      <div className="flex items-center justify-between border-b pb-4">
        <div className="flex items-center gap-4">
          <div className="h-16 w-16 rounded-full bg-primary/10 flex items-center justify-center border-2 border-primary">
            <span className="text-xl font-bold text-primary">
              {(profile.firstName?.[0] || 'U')}{(profile.lastName?.[0] || '')}
            </span>
          </div>
          <div>
            <h1 className="text-3xl font-bold tracking-tight">{profile.firstName} {profile.lastName}</h1>
            <p className="text-muted-foreground mt-1 flex items-center gap-2">
              <span>{profile.email || 'No email provided'}</span>
              <span>•</span>
              <span>{profile.mobileNumber || 'No phone'}</span>
              <span>•</span>
              <span className="bg-muted px-2 py-0.5 rounded-full text-xs">ID: {profile.userId || patientId}</span>
            </p>
          </div>
        </div>
        <div className="flex gap-2">
           <Card className="w-32 bg-primary/5 border-primary/20">
             <CardContent className="p-4 flex flex-col items-center justify-center">
               <span className="text-sm font-medium text-primary">Wallet</span>
               <span className="text-xl font-bold">₹{data?.wallet?.balance || 0}</span>
             </CardContent>
           </Card>
        </div>
      </div>

      <div className="flex gap-2 overflow-x-auto pb-2 border-b">
        {tabs.map(tab => (
          <button
            key={tab.id}
            onClick={() => setActiveTab(tab.id)}
            className={`flex items-center gap-2 px-4 py-2 rounded-md text-sm font-medium transition-colors ${
              activeTab === tab.id 
                ? 'bg-primary text-primary-foreground' 
                : 'hover:bg-muted text-muted-foreground hover:text-foreground'
            }`}
          >
            <tab.icon className="w-4 h-4" />
            {tab.label}
          </button>
        ))}
      </div>

      <div className="mt-6">
        {activeTab === 'overview' && (
          <div className="grid gap-4 md:grid-cols-2">
            <Card>
              <CardHeader>
                <CardTitle>Demographics & Clinical</CardTitle>
              </CardHeader>
              <CardContent className="space-y-2">
                <div className="flex justify-between border-b py-2">
                  <span className="text-muted-foreground text-sm">Age/Gender</span>
                  <span className="font-medium">{profile.age || 'N/A'} / {profile.gender || 'N/A'}</span>
                </div>
                <div className="flex justify-between border-b py-2">
                  <span className="text-muted-foreground text-sm">State/City</span>
                  <span className="font-medium">{profile.state || 'N/A'}, {profile.city || 'N/A'}</span>
                </div>
                <div className="flex justify-between border-b py-2">
                  <span className="text-muted-foreground text-sm">Emergency Contact</span>
                  <span className="font-medium">{profile.emergency_contact || 'None Provided'}</span>
                </div>
              </CardContent>
            </Card>

            <Card>
              <CardHeader>
                <CardTitle>Platform Activity</CardTitle>
              </CardHeader>
              <CardContent className="space-y-2">
                <div className="flex justify-between border-b py-2">
                  <span className="text-muted-foreground text-sm">Total Appointments</span>
                  <span className="font-medium">{data?.appointments?.length || 0}</span>
                </div>
                <div className="flex justify-between border-b py-2">
                  <span className="text-muted-foreground text-sm">Total Payments</span>
                  <span className="font-medium">{data?.payments?.length || 0}</span>
                </div>
                <div className="flex justify-between border-b py-2">
                  <span className="text-muted-foreground text-sm">Joined Platform</span>
                  <span className="font-medium">{profile.createdAt ? format(new Date(profile.createdAt), 'PP') : 'Unknown'}</span>
                </div>
              </CardContent>
            </Card>
          </div>
        )}

        {activeTab === 'appointments' && (
          <Card>
            <CardHeader><CardTitle>Appointment History</CardTitle></CardHeader>
            <CardContent>
              {data?.appointments?.length > 0 ? (
                <div className="space-y-4">
                  {data.appointments.map((apt, i) => (
                    <div key={i} className="flex justify-between items-center p-3 border rounded-lg">
                      <div>
                        <div className="font-medium">{apt.doctorName || apt.counselorName || 'Unknown Provider'}</div>
                        <div className="text-sm text-muted-foreground">{apt.date} • {apt.timeSlot}</div>
                      </div>
                      <div className={`px-2 py-1 rounded text-xs font-bold ${
                        apt.status === 'COMPLETED' ? 'bg-emerald-100 text-emerald-800' : 
                        apt.status === 'CANCELLED' ? 'bg-rose-100 text-rose-800' : 'bg-blue-100 text-blue-800'
                      }`}>
                        {apt.status || 'PENDING'}
                      </div>
                    </div>
                  ))}
                </div>
              ) : <p className="text-muted-foreground text-center py-8">No appointments found.</p>}
            </CardContent>
          </Card>
        )}

        {/* Similar tabs for payments, reviews, etc. can be expanded here */}
        {['payments', 'reviews', 'messages', 'calls', 'journals'].includes(activeTab) && (
          <Card>
            <CardHeader>
              <CardTitle className="capitalize">{activeTab}</CardTitle>
            </CardHeader>
            <CardContent>
              <div className="flex flex-col items-center justify-center py-12 text-muted-foreground">
                <AlertCircle className="w-12 h-12 mb-4 opacity-20" />
                <p>Viewing detailed {activeTab} records</p>
                <p className="text-sm">Total records: {data?.[activeTab]?.length || 0}</p>
              </div>
            </CardContent>
          </Card>
        )}
      </div>
    </div>
  );
}
