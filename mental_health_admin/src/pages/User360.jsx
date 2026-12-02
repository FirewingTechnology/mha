import React, { useState } from 'react';
import { useParams, useNavigate } from 'react-router-dom';
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import API from '../api/axios';
import { 
  User, 
  Wallet, 
  Receipt, 
  Phone, 
  CalendarDays, 
  Activity, 
  LifeBuoy, 
  ShieldAlert, 
  Lock, 
  RefreshCcw,
  ArrowLeft,
  PlusCircle,
  AlertCircle,
  CheckCircle,
  Clock,
  ExternalLink,
  MessageSquare
} from 'lucide-react';
import { toast } from 'react-toastify';
import AddWalletBalanceModal from '../components/wallet/AddWalletBalanceModal';

export default function User360() {
  const { userId } = useParams();
  const navigate = useNavigate();
  const queryClient = useQueryClient();
  const [activeTab, setActiveTab] = useState('overview');
  const [isCreditModalOpen, setIsCreditModalOpen] = useState(false);

  const { data, isLoading, error, refetch } = useQuery({
    queryKey: ['user360', userId],
    queryFn: async () => {
      const res = await API.get(`/api/admin/users/${userId}/360`);
      return res.data.data;
    },
    enabled: !!userId
  });

  const toggleStatusMutation = useMutation({
    mutationFn: async ({ is_active }) => {
      const res = await API.put(`/api/admin/users/${userId}/status`, {
        isActive: is_active,
        reason: `Admin toggle on User 360`
      });
      return res.data;
    },
    onSuccess: (res) => {
      toast.success(res.message || 'Status updated');
      queryClient.invalidateQueries(['user360', userId]);
    },
    onError: (err) => {
      toast.error(err.response?.data?.detail || 'Failed to update user status');
    }
  });

  if (!userId) {
    return (
      <div className="flex h-[60vh] flex-col items-center justify-center space-y-4 text-center">
        <User className="h-16 w-16 text-muted-foreground" />
        <h2 className="text-2xl font-bold">No User Selected</h2>
        <p className="text-muted-foreground">Please select a user from the User Directory.</p>
        <button
          onClick={() => navigate('/users')}
          className="px-4 py-2 bg-primary text-primary-foreground rounded-xl text-sm font-semibold"
        >
          Go to User Directory
        </button>
      </div>
    );
  }

  if (isLoading) {
    return (
      <div className="flex h-[60vh] items-center justify-center gap-3 text-muted-foreground">
        <div className="h-6 w-6 border-2 border-primary border-t-transparent rounded-full animate-spin" />
        Loading complete User 360 profile...
      </div>
    );
  }

  if (error || !data) {
    return (
      <div className="flex h-[60vh] flex-col items-center justify-center space-y-4 text-destructive">
        <AlertCircle className="h-12 w-12" />
        <p className="text-lg font-semibold">Failed to load User 360 profile.</p>
        <button
          onClick={() => navigate('/users')}
          className="px-4 py-2 border border-border rounded-xl text-sm font-medium hover:bg-muted text-foreground"
        >
          Back to Directory
        </button>
      </div>
    );
  }

  const { profile, wallet, transactions = [], consultations = [], appointments = [], assessments = [], support = [], activity = [], refunds = [] } = data;

  const tabs = [
    { id: 'overview', label: 'Overview', icon: User },
    { id: 'wallet', label: 'Wallet', icon: Wallet },
    { id: 'transactions', label: `Transactions (${transactions.length})`, icon: Receipt },
    { id: 'consultations', label: `Consultations (${consultations.length})`, icon: Phone },
    { id: 'appointments', label: `Appointments (${appointments.length})`, icon: CalendarDays },
    { id: 'assessments', label: `Assessments (${assessments.length})`, icon: Activity },
    { id: 'support', label: `Support (${support.length})`, icon: LifeBuoy },
    { id: 'activity', label: 'Activity & Devices', icon: Clock },
    { id: 'security', label: 'Security & Access', icon: Lock },
    { id: 'refunds', label: `Refunds (${refunds.length})`, icon: RefreshCcw }
  ];

  return (
    <div className="space-y-6 animate-in fade-in duration-300">
      {/* Top Breadcrumb */}
      <div className="flex items-center justify-between">
        <button
          onClick={() => navigate('/users')}
          className="inline-flex items-center gap-2 text-sm font-medium text-muted-foreground hover:text-foreground transition-colors"
        >
          <ArrowLeft className="h-4 w-4" /> Back to User Directory
        </button>
        <div className="flex items-center gap-3">
          <button
            onClick={() => setIsCreditModalOpen(true)}
            className="px-4 py-2 rounded-xl bg-primary text-primary-foreground hover:bg-primary/90 text-sm font-bold shadow-md transition-all flex items-center gap-2"
          >
            <PlusCircle className="h-4 w-4" />
            + Add Wallet Balance
          </button>
        </div>
      </div>

      {/* User Header Profile Card */}
      <div className="rounded-3xl border border-border bg-card p-6 shadow-sm flex flex-col md:flex-row md:items-center justify-between gap-6">
        <div className="flex items-center gap-5">
          <div className="h-20 w-20 rounded-full bg-primary/10 text-primary border-2 border-primary/20 flex items-center justify-center text-2xl font-black shadow-inner">
            {(profile.firstName?.[0] || 'U').toUpperCase()}{(profile.lastName?.[0] || '')}
          </div>
          <div>
            <div className="flex items-center gap-3">
              <h1 className="text-2xl md:text-3xl font-black tracking-tight text-foreground">
                {profile.fullName}
              </h1>
              {profile.isActive ? (
                <span className="px-2.5 py-0.5 rounded-full text-xs font-bold bg-emerald-500/10 text-emerald-600 dark:text-emerald-400 border border-emerald-500/20">
                  Active
                </span>
              ) : (
                <span className="px-2.5 py-0.5 rounded-full text-xs font-bold bg-rose-500/10 text-rose-600 dark:text-rose-400 border border-rose-500/20">
                  Suspended
                </span>
              )}
            </div>
            <p className="text-sm text-muted-foreground mt-1 flex flex-wrap items-center gap-x-3 gap-y-1">
              <span>{profile.email || 'No email'}</span>
              <span>•</span>
              <span>{profile.phoneNumber || 'No phone'}</span>
              <span>•</span>
              <span className="font-mono text-xs bg-muted px-2 py-0.5 rounded-md">ID: {profile.userId}</span>
            </p>
          </div>
        </div>

        {/* Quick KPI summary */}
        <div className="flex items-center gap-3">
          <div className="rounded-2xl border border-border/80 bg-muted/20 px-5 py-3 text-right">
            <div className="text-xs font-medium text-muted-foreground uppercase tracking-wider">Wallet Balance</div>
            <div className="text-2xl font-black text-emerald-600 dark:text-emerald-400">
              ₹{Number(wallet.balance || 0).toFixed(2)}
            </div>
          </div>
          <div className="rounded-2xl border border-border/80 bg-muted/20 px-5 py-3 text-right">
            <div className="text-xs font-medium text-muted-foreground uppercase tracking-wider">Total Spent</div>
            <div className="text-2xl font-black text-foreground">
              ₹{Number(wallet.totalSpent || 0).toFixed(2)}
            </div>
          </div>
        </div>
      </div>

      {/* Navigation Tabs (10 Tabs) */}
      <div className="flex gap-1.5 overflow-x-auto pb-2 border-b border-border scrollbar-thin">
        {tabs.map((t) => (
          <button
            key={t.id}
            onClick={() => setActiveTab(t.id)}
            className={`flex items-center gap-2 px-4 py-2.5 rounded-xl text-xs font-bold tracking-tight whitespace-nowrap transition-all ${
              activeTab === t.id
                ? 'bg-primary text-primary-foreground shadow-md'
                : 'text-muted-foreground hover:bg-muted hover:text-foreground'
            }`}
          >
            <t.icon className="h-3.5 w-3.5" />
            {t.label}
          </button>
        ))}
      </div>

      {/* Tab Contents */}
      <div className="mt-4">
        {/* 1. OVERVIEW */}
        {activeTab === 'overview' && (
          <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
            <div className="rounded-2xl border border-border bg-card p-6 shadow-sm">
              <h3 className="text-base font-bold text-foreground mb-4">Demographics & Identity</h3>
              <div className="space-y-3 text-sm">
                <div className="flex justify-between py-1.5 border-b border-border/60">
                  <span className="text-muted-foreground">Full Name:</span>
                  <span className="font-semibold text-foreground">{profile.fullName}</span>
                </div>
                <div className="flex justify-between py-1.5 border-b border-border/60">
                  <span className="text-muted-foreground">Email:</span>
                  <span className="font-semibold text-foreground">{profile.email || 'N/A'}</span>
                </div>
                <div className="flex justify-between py-1.5 border-b border-border/60">
                  <span className="text-muted-foreground">Phone Number:</span>
                  <span className="font-semibold text-foreground">{profile.phoneNumber || 'N/A'}</span>
                </div>
                <div className="flex justify-between py-1.5 border-b border-border/60">
                  <span className="text-muted-foreground">Gender:</span>
                  <span className="font-semibold text-foreground capitalize">{profile.gender || 'Not specified'}</span>
                </div>
                <div className="flex justify-between py-1.5 border-b border-border/60">
                  <span className="text-muted-foreground">Joined At:</span>
                  <span className="font-semibold text-foreground">{new Date(profile.createdAt).toLocaleString()}</span>
                </div>
              </div>
            </div>

            <div className="rounded-2xl border border-border bg-card p-6 shadow-sm">
              <h3 className="text-base font-bold text-foreground mb-4">Engagement & Usage Summary</h3>
              <div className="grid grid-cols-2 gap-3">
                <div className="rounded-xl border border-border p-4 bg-muted/20">
                  <div className="text-xs text-muted-foreground">Consultations</div>
                  <div className="text-2xl font-black text-foreground mt-1">{consultations.length}</div>
                </div>
                <div className="rounded-xl border border-border p-4 bg-muted/20">
                  <div className="text-xs text-muted-foreground">Appointments</div>
                  <div className="text-2xl font-black text-foreground mt-1">{appointments.length}</div>
                </div>
                <div className="rounded-xl border border-border p-4 bg-muted/20">
                  <div className="text-xs text-muted-foreground">Assessments Taken</div>
                  <div className="text-2xl font-black text-foreground mt-1">{assessments.length}</div>
                </div>
                <div className="rounded-xl border border-border p-4 bg-muted/20">
                  <div className="text-xs text-muted-foreground">Support Tickets</div>
                  <div className="text-2xl font-black text-foreground mt-1">{support.length}</div>
                </div>
              </div>
            </div>
          </div>
        )}

        {/* 2. WALLET */}
        {activeTab === 'wallet' && (
          <div className="space-y-6">
            <div className="grid grid-cols-1 md:grid-cols-4 gap-4">
              <div className="rounded-2xl border border-emerald-500/30 bg-emerald-500/5 p-5">
                <div className="text-xs font-semibold uppercase text-emerald-600 dark:text-emerald-400">Current Balance</div>
                <div className="text-3xl font-black text-emerald-600 dark:text-emerald-400 mt-1">₹{Number(wallet.balance || 0).toFixed(2)}</div>
              </div>
              <div className="rounded-2xl border border-border bg-card p-5">
                <div className="text-xs font-semibold uppercase text-muted-foreground">Total Added</div>
                <div className="text-3xl font-black text-foreground mt-1">₹{Number(wallet.totalAdded || 0).toFixed(2)}</div>
              </div>
              <div className="rounded-2xl border border-border bg-card p-5">
                <div className="text-xs font-semibold uppercase text-muted-foreground">Total Spent</div>
                <div className="text-3xl font-black text-foreground mt-1">₹{Number(wallet.totalSpent || 0).toFixed(2)}</div>
              </div>
              <div className="rounded-2xl border border-border bg-card p-5">
                <div className="text-xs font-semibold uppercase text-muted-foreground">Total Refunds</div>
                <div className="text-3xl font-black text-foreground mt-1">₹{Number(wallet.totalRefunds || 0).toFixed(2)}</div>
              </div>
            </div>

            <div className="rounded-2xl border border-border bg-card p-6 flex items-center justify-between">
              <div>
                <h4 className="font-bold text-foreground">Direct Administrative Wallet Credit</h4>
                <p className="text-xs text-muted-foreground mt-0.5">Fund user wallet for promotional credits, support compensation, or manual adjustments.</p>
              </div>
              <button
                onClick={() => setIsCreditModalOpen(true)}
                className="px-4 py-2.5 rounded-xl bg-primary text-primary-foreground font-bold text-sm shadow-md hover:bg-primary/90 transition-all flex items-center gap-2"
              >
                <PlusCircle className="h-4 w-4" />
                + Direct Credit
              </button>
            </div>
          </div>
        )}

        {/* 3. TRANSACTIONS */}
        {activeTab === 'transactions' && (
          <div className="rounded-2xl border border-border bg-card shadow-sm overflow-hidden">
            <div className="overflow-x-auto">
              <table className="w-full text-left text-sm">
                <thead className="bg-muted/40 text-xs uppercase text-muted-foreground font-semibold border-b border-border">
                  <tr>
                    <th className="px-5 py-3.5">Transaction ID</th>
                    <th className="px-5 py-3.5">Type & Source</th>
                    <th className="px-5 py-3.5">Amount</th>
                    <th className="px-5 py-3.5">Reason / Note</th>
                    <th className="px-5 py-3.5">Status</th>
                    <th className="px-5 py-3.5">Timestamp</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-border">
                  {transactions.length === 0 ? (
                    <tr>
                      <td colSpan={6} className="px-5 py-8 text-center text-muted-foreground">No transactions found for this user.</td>
                    </tr>
                  ) : (
                    transactions.map((tx) => (
                      <tr key={tx.id || tx.transactionId} className="hover:bg-muted/20">
                        <td className="px-5 py-3.5 font-mono text-xs font-bold text-foreground">
                          {tx.transactionId || tx.id}
                        </td>
                        <td className="px-5 py-3.5">
                          <span className={`px-2 py-0.5 rounded-md text-xs font-bold ${
                            tx.type?.includes('credit') || tx.type === 'ADMIN_CREDIT' || tx.type === 'RAZORPAY_TOPUP'
                              ? 'bg-emerald-500/10 text-emerald-600 dark:text-emerald-400'
                              : 'bg-rose-500/10 text-rose-600 dark:text-rose-400'
                          }`}>
                            {tx.type}
                          </span>
                          <div className="text-[11px] text-muted-foreground mt-0.5">{tx.paymentMethod || 'WALLET'}</div>
                        </td>
                        <td className="px-5 py-3.5 font-bold text-foreground">
                          ₹{Number(tx.amount || 0).toFixed(2)}
                        </td>
                        <td className="px-5 py-3.5 text-xs text-muted-foreground">
                          {tx.reason || tx.note || 'Consultation deduction'}
                        </td>
                        <td className="px-5 py-3.5">
                          <span className="px-2 py-0.5 rounded-full text-[11px] font-semibold bg-emerald-500/10 text-emerald-600">
                            {tx.status || 'COMPLETED'}
                          </span>
                        </td>
                        <td className="px-5 py-3.5 text-xs text-muted-foreground">
                          {tx.timestamp ? new Date(tx.timestamp).toLocaleString() : 'N/A'}
                        </td>
                      </tr>
                    ))
                  )}
                </tbody>
              </table>
            </div>
          </div>
        )}

        {/* 4. CONSULTATIONS */}
        {activeTab === 'consultations' && (
          <div className="rounded-2xl border border-border bg-card shadow-sm overflow-hidden">
            <div className="overflow-x-auto">
              <table className="w-full text-left text-sm">
                <thead className="bg-muted/40 text-xs uppercase text-muted-foreground font-semibold border-b border-border">
                  <tr>
                    <th className="px-5 py-3.5">Session ID</th>
                    <th className="px-5 py-3.5">Professional</th>
                    <th className="px-5 py-3.5">Type</th>
                    <th className="px-5 py-3.5">Rate / Min</th>
                    <th className="px-5 py-3.5">Status</th>
                    <th className="px-5 py-3.5">Started At</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-border">
                  {consultations.length === 0 ? (
                    <tr>
                      <td colSpan={6} className="px-5 py-8 text-center text-muted-foreground">No consultations recorded.</td>
                    </tr>
                  ) : (
                    consultations.map((c) => (
                      <tr key={c.id || c.sessionId} className="hover:bg-muted/20">
                        <td className="px-5 py-3.5 font-mono text-xs">{c.sessionId || c.id}</td>
                        <td className="px-5 py-3.5 font-semibold">{c.expertName || c.expertId || 'Professional'}</td>
                        <td className="px-5 py-3.5 uppercase text-xs font-bold text-primary">{c.sessionType || 'chat'}</td>
                        <td className="px-5 py-3.5 font-bold">₹{c.ratePerMinute || 15}/min</td>
                        <td className="px-5 py-3.5">
                          <span className="px-2 py-0.5 rounded-full text-xs font-semibold bg-muted text-foreground">
                            {c.status || 'COMPLETED'}
                          </span>
                        </td>
                        <td className="px-5 py-3.5 text-xs text-muted-foreground">
                          {c.createdAt ? new Date(c.createdAt).toLocaleString() : 'N/A'}
                        </td>
                      </tr>
                    ))
                  )}
                </tbody>
              </table>
            </div>
          </div>
        )}

        {/* 5. APPOINTMENTS */}
        {activeTab === 'appointments' && (
          <div className="rounded-2xl border border-border bg-card p-6">
            <h3 className="font-bold text-foreground mb-4">Booked Appointments ({appointments.length})</h3>
            {appointments.length === 0 ? (
              <p className="text-sm text-muted-foreground">No appointments booked.</p>
            ) : (
              <div className="space-y-3">
                {appointments.map((a) => (
                  <div key={a.id} className="p-4 rounded-xl border border-border bg-muted/10 flex justify-between items-center">
                    <div>
                      <div className="font-bold text-sm text-foreground">Doctor ID: {a.doctorId || a.counselorId || 'N/A'}</div>
                      <div className="text-xs text-muted-foreground">Status: {a.status} • Mode: {a.mode || 'Online'}</div>
                    </div>
                    <div className="text-right">
                      <div className="text-sm font-bold text-foreground">₹{a.consultationFee || 0}</div>
                      <div className="text-xs text-muted-foreground">{a.appointmentDate || 'N/A'}</div>
                    </div>
                  </div>
                ))}
              </div>
            )}
          </div>
        )}

        {/* 6. ASSESSMENTS */}
        {activeTab === 'assessments' && (
          <div className="rounded-2xl border border-border bg-card p-6">
            <h3 className="font-bold text-foreground mb-4">Clinical Assessments</h3>
            {assessments.length === 0 ? (
              <p className="text-sm text-muted-foreground">No mental health assessments taken yet.</p>
            ) : (
              <div className="space-y-3">
                {assessments.map((ass) => (
                  <div key={ass.id} className="p-4 rounded-xl border border-border bg-muted/10 flex justify-between items-center">
                    <div>
                      <div className="font-bold text-sm text-foreground">{ass.assessmentType || 'General Mood Assessment'}</div>
                      <div className="text-xs text-muted-foreground">Score: {ass.score || 'N/A'} • Risk: {ass.riskLevel || 'Normal'}</div>
                    </div>
                    <div className="text-xs text-muted-foreground">
                      {ass.createdAt ? new Date(ass.createdAt).toLocaleDateString() : 'N/A'}
                    </div>
                  </div>
                ))}
              </div>
            )}
          </div>
        )}

        {/* 7. SUPPORT */}
        {activeTab === 'support' && (
          <div className="rounded-2xl border border-border bg-card p-6">
            <h3 className="font-bold text-foreground mb-4">Helpdesk Support Tickets</h3>
            {support.length === 0 ? (
              <p className="text-sm text-muted-foreground">No support tickets filed by this user.</p>
            ) : (
              <div className="space-y-3">
                {support.map((t) => (
                  <div key={t.id} className="p-4 rounded-xl border border-border bg-muted/10 flex justify-between items-center">
                    <div>
                      <div className="font-bold text-sm text-foreground">{t.subject || 'Support Inquiry'}</div>
                      <div className="text-xs text-muted-foreground">Status: {t.status || 'OPEN'} • Category: {t.category || 'General'}</div>
                    </div>
                  </div>
                ))}
              </div>
            )}
          </div>
        )}

        {/* 8. ACTIVITY & DEVICES */}
        {activeTab === 'activity' && (
          <div className="rounded-2xl border border-border bg-card p-6">
            <h3 className="font-bold text-foreground mb-4">Active Login Sessions & Devices</h3>
            {activity.length === 0 ? (
              <p className="text-sm text-muted-foreground">No device session history available.</p>
            ) : (
              <div className="space-y-3">
                {activity.map((s) => (
                  <div key={s.id} className="p-4 rounded-xl border border-border bg-muted/10 flex justify-between items-center">
                    <div>
                      <div className="font-mono text-xs font-bold text-foreground">{s.userAgent || 'Unknown Browser / Device'}</div>
                      <div className="text-xs text-muted-foreground">IP: {s.ipAddress || '127.0.0.1'}</div>
                    </div>
                    <div className="text-xs text-muted-foreground">
                      {s.createdAt ? new Date(s.createdAt).toLocaleString() : 'N/A'}
                    </div>
                  </div>
                ))}
              </div>
            )}
          </div>
        )}

        {/* 9. SECURITY & ACCESS */}
        {activeTab === 'security' && (
          <div className="rounded-2xl border border-border bg-card p-6 space-y-6">
            <div>
              <h3 className="font-bold text-foreground">Account Access Control</h3>
              <p className="text-xs text-muted-foreground mt-0.5">Control whether this user can log into the platform or start consultations.</p>
            </div>

            <div className="flex items-center justify-between p-4 rounded-xl border border-border bg-muted/10">
              <div>
                <div className="font-bold text-sm text-foreground">Account Status</div>
                <div className="text-xs text-muted-foreground">
                  Current state: <span className="font-semibold">{profile.isActive ? 'Active' : 'Suspended'}</span>
                </div>
              </div>
              <button
                onClick={() => toggleStatusMutation.mutate({ is_active: !profile.isActive })}
                className={`px-4 py-2 rounded-xl text-sm font-bold transition-colors ${
                  profile.isActive
                    ? 'bg-rose-500/10 text-rose-600 hover:bg-rose-500/20'
                    : 'bg-emerald-500/10 text-emerald-600 hover:bg-emerald-500/20'
                }`}
              >
                {profile.isActive ? 'Suspend Account' : 'Reactivate Account'}
              </button>
            </div>
          </div>
        )}

        {/* 10. REFUNDS */}
        {activeTab === 'refunds' && (
          <div className="rounded-2xl border border-border bg-card shadow-sm overflow-hidden">
            <div className="overflow-x-auto">
              <table className="w-full text-left text-sm">
                <thead className="bg-muted/40 text-xs uppercase text-muted-foreground font-semibold border-b border-border">
                  <tr>
                    <th className="px-5 py-3.5">Refund ID</th>
                    <th className="px-5 py-3.5">Amount</th>
                    <th className="px-5 py-3.5">Reason</th>
                    <th className="px-5 py-3.5">Status</th>
                    <th className="px-5 py-3.5">Date</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-border">
                  {refunds.length === 0 ? (
                    <tr>
                      <td colSpan={5} className="px-5 py-8 text-center text-muted-foreground">No refunds requested or processed for this user.</td>
                    </tr>
                  ) : (
                    refunds.map((r) => (
                      <tr key={r.id || r.refundId} className="hover:bg-muted/20">
                        <td className="px-5 py-3.5 font-mono text-xs font-bold">{r.refundId || r.id}</td>
                        <td className="px-5 py-3.5 font-bold text-foreground">₹{r.amount}</td>
                        <td className="px-5 py-3.5 text-xs text-muted-foreground">{r.reason}</td>
                        <td className="px-5 py-3.5">
                          <span className="px-2.5 py-0.5 rounded-full text-xs font-bold bg-emerald-500/10 text-emerald-600">
                            {r.status || 'COMPLETED'}
                          </span>
                        </td>
                        <td className="px-5 py-3.5 text-xs text-muted-foreground">
                          {r.createdAt ? new Date(r.createdAt).toLocaleDateString() : 'N/A'}
                        </td>
                      </tr>
                    ))
                  )}
                </tbody>
              </table>
            </div>
          </div>
        )}
      </div>

      {/* Add Wallet Balance Modal */}
      {isCreditModalOpen && (
        <AddWalletBalanceModal
          isOpen={isCreditModalOpen}
          user={{ ...profile, walletBalance: wallet.balance }}
          onClose={() => setIsCreditModalOpen(false)}
          onCreditSuccess={() => {
            queryClient.invalidateQueries(['user360', userId]);
          }}
        />
      )}
    </div>
  );
}
