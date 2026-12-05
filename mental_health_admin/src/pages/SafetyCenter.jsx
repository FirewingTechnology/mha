import { useState } from 'react';
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import API from '../api/axios';
import { 
  ShieldAlert, 
  RefreshCw, 
  AlertTriangle, 
  PhoneCall
} from 'lucide-react';
import { toast } from 'react-toastify';

export default function SafetyCenter() {
  const queryClient = useQueryClient();
  const [riskFilter, setRiskFilter] = useState('');
  const [statusFilter, setStatusFilter] = useState('');
  const [page, setPage] = useState(1);
  const [selectedEvent, setSelectedEvent] = useState(null);
  const [newStatus, setNewStatus] = useState('REVIEWING');
  const [actionNote, setActionNote] = useState('');

  const { data, isLoading, isError, isFetching, refetch } = useQuery({
    queryKey: ['safetyEvents', riskFilter, statusFilter, page],
    queryFn: async () => {
      const res = await API.get('/api/admin/safety/events', {
        params: {
          risk_level: riskFilter || undefined,
          status_filter: statusFilter || undefined,
          page,
          limit: 15
        }
      });
      return res.data;
    }
  });

  const updateStatusMutation = useMutation({
    mutationFn: async ({ eventId, status, actionTaken }) => {
      const res = await API.put(`/api/admin/safety/events/${eventId}/status`, {
        status,
        actionTaken
      });
      return res.data;
    },
    onSuccess: (res) => {
      toast.success(res.message || 'Safety event updated');
      setSelectedEvent(null);
      setActionNote('');
      queryClient.invalidateQueries(['safetyEvents']);
    },
    onError: (err) => {
      toast.error(err.response?.data?.detail || 'Failed to update safety status');
    }
  });

  const events = data?.data || [];

  return (
    <div className="space-y-6 animate-in fade-in duration-300">
      {/* Header */}
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4 border-b border-border pb-5">
        <div>
          <h1 className="text-3xl font-black tracking-tight text-foreground flex items-center gap-3">
            <ShieldAlert className="h-8 w-8 text-rose-500" />
            Crisis & Safety Control Center
          </h1>
          <p className="text-sm text-muted-foreground mt-1">
            Real-time crisis telemetry, automated risk evaluation alerts, and clinical safety escalation protocols.
          </p>
        </div>
        <button
          onClick={() => refetch()}
          className="flex items-center gap-2 px-3.5 py-2 rounded-xl border border-input bg-card text-sm font-semibold hover:bg-muted transition-colors shadow-sm"
        >
          <RefreshCw className={`h-4 w-4 ${isFetching ? 'animate-spin' : ''}`} />
          Refresh
        </button>
      </div>

      {/* Helplines Alert Banner */}
      <div className="rounded-2xl border border-rose-500/30 bg-rose-500/10 p-4 flex flex-col md:flex-row items-start md:items-center justify-between gap-4">
        <div className="flex items-center gap-3">
          <div className="p-2 rounded-xl bg-rose-500 text-white font-bold">
            <PhoneCall className="h-5 w-5" />
          </div>
          <div>
            <h4 className="font-bold text-sm text-rose-700 dark:text-rose-300">Emergency Crisis Protocol Active</h4>
            <p className="text-xs text-rose-600 dark:text-rose-300/80">Tele-MANAS: 14416 (24/7 Toll Free) • KIRAN Helpline: 1800-599-0019</p>
          </div>
        </div>
        <span className="text-xs font-mono font-bold bg-rose-500/20 text-rose-700 dark:text-rose-300 px-3 py-1 rounded-full border border-rose-500/30">
          Least-Privilege Audited
        </span>
      </div>

      {/* Filters */}
      <div className="flex flex-wrap gap-3 justify-end">
        <select
          value={riskFilter}
          onChange={(e) => {
            setRiskFilter(e.target.value);
            setPage(1);
          }}
          className="rounded-xl border border-input bg-card px-3.5 py-2 text-sm font-medium focus:outline-none focus:ring-2 focus:ring-primary shadow-sm"
        >
          <option value="">All Risk Tiers</option>
          <option value="HIGH">High Risk</option>
          <option value="MEDIUM">Medium Risk</option>
          <option value="LOW">Low Risk</option>
        </select>

        <select
          value={statusFilter}
          onChange={(e) => {
            setStatusFilter(e.target.value);
            setPage(1);
          }}
          className="rounded-xl border border-input bg-card px-3.5 py-2 text-sm font-medium focus:outline-none focus:ring-2 focus:ring-primary shadow-sm"
        >
          <option value="">All Event Statuses</option>
          <option value="NEW">New Alert</option>
          <option value="REVIEWING">Under Review</option>
          <option value="RESOLVED">Resolved</option>
          <option value="ESCALATED">Escalated to Clinical Lead</option>
        </select>
      </div>

      {/* Safety Table */}
      <div className="rounded-2xl border border-border bg-card shadow-sm overflow-hidden">
        <div className="overflow-x-auto">
          <table className="w-full text-left text-sm">
            <thead className="border-b border-border bg-muted/40 text-xs uppercase text-muted-foreground font-semibold tracking-wider">
              <tr>
                <th className="px-6 py-4">Risk Tier</th>
                <th className="px-6 py-4">User ID</th>
                <th className="px-6 py-4">Source</th>
                <th className="px-6 py-4">Trigger Category</th>
                <th className="px-6 py-4">Status</th>
                <th className="px-6 py-4 text-right">Timestamp</th>
                <th className="px-6 py-4 text-right">Action</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-border">
              {isLoading ? (
                <tr>
                  <td colSpan={7} className="px-6 py-12 text-center text-muted-foreground">
                    <div className="flex items-center justify-center gap-2">
                      <RefreshCw className="h-4 w-4 animate-spin text-primary" />
                      Loading safety events...
                    </div>
                  </td>
                </tr>
              ) : events.length === 0 ? (
                <tr>
                  <td colSpan={7} className="px-6 py-12 text-center text-muted-foreground">
                    No active crisis or safety events detected. All systems calm.
                  </td>
                </tr>
              ) : isError ? (
                <tr>
                  <td colSpan={6} className="px-6 py-12 text-center text-destructive font-medium">
                    Failed to load safety events. <button onClick={() => refetch()} className="underline ml-2">Retry</button>
                  </td>
                </tr>
              ) : (
                events.map((ev) => (
                  <tr key={ev.id} className="hover:bg-muted/30 transition-colors">
                    <td className="px-6 py-4">
                      {ev.riskLevel === 'HIGH' ? (
                        <span className="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full text-xs font-black bg-rose-500/10 text-rose-600 dark:text-rose-400 border border-rose-500/30 animate-pulse">
                          <AlertTriangle className="h-3.5 w-3.5" />
                          HIGH RISK ({ev.riskScore})
                        </span>
                      ) : ev.riskLevel === 'MEDIUM' ? (
                        <span className="inline-flex items-center gap-1 px-2.5 py-1 rounded-full text-xs font-bold bg-amber-500/10 text-amber-600 dark:text-amber-400 border border-amber-500/30">
                          MEDIUM RISK ({ev.riskScore})
                        </span>
                      ) : isError ? (
                <tr>
                  <td colSpan={6} className="px-6 py-12 text-center text-destructive font-medium">
                    Failed to load safety events. <button onClick={() => refetch()} className="underline ml-2">Retry</button>
                  </td>
                </tr>
              ) : (
                        <span className="inline-flex items-center gap-1 px-2.5 py-1 rounded-full text-xs font-medium bg-emerald-500/10 text-emerald-600">
                          LOW RISK
                        </span>
                      )}
                    </td>

                    <td className="px-6 py-4 font-mono text-xs font-bold text-foreground">
                      {ev.userId}
                    </td>

                    <td className="px-6 py-4 uppercase text-xs font-semibold text-muted-foreground">
                      {ev.source}
                    </td>

                    <td className="px-6 py-4 text-xs">
                      {ev.detectedTriggers?.length > 0 ? (
                        <div className="flex flex-wrap gap-1">
                          {ev.detectedTriggers.map((t, idx) => (
                            <span key={idx} className="px-2 py-0.5 rounded-md bg-muted text-foreground font-mono text-[11px]">
                              {t}
                            </span>
                          ))}
                        </div>
                      ) : isError ? (
                <tr>
                  <td colSpan={6} className="px-6 py-12 text-center text-destructive font-medium">
                    Failed to load safety events. <button onClick={() => refetch()} className="underline ml-2">Retry</button>
                  </td>
                </tr>
              ) : (
                        <span className="text-muted-foreground">General screening</span>
                      )}
                    </td>

                    <td className="px-6 py-4">
                      <span className={`px-2.5 py-1 rounded-full text-xs font-bold ${
                        ev.status === 'RESOLVED'
                          ? 'bg-emerald-500/10 text-emerald-600'
                          : ev.status === 'ESCALATED'
                          ? 'bg-rose-500/10 text-rose-600'
                          : 'bg-amber-500/10 text-amber-600'
                      }`}>
                        {ev.status}
                      </span>
                    </td>

                    <td className="px-6 py-4 text-right text-xs text-muted-foreground">
                      {ev.timestamp ? new Date(ev.timestamp).toLocaleString() : 'N/A'}
                    </td>

                    <td className="px-6 py-4 text-right">
                      <button
                        onClick={() => {
                          setSelectedEvent(ev);
                          setNewStatus(ev.status || 'REVIEWING');
                        }}
                        className="px-3 py-1 rounded-lg border border-border bg-card text-xs font-bold hover:bg-muted transition-colors shadow-sm"
                      >
                        Manage
                      </button>
                    </td>
                  </tr>
                ))
              )}
            </tbody>
          </table>
        </div>
      </div>

      {/* Pagination */}
      <div className="flex items-center justify-between text-xs text-muted-foreground">
        <span>Page {page}{data?.totalPages ? ` of ${data.totalPages}` : ''}</span>
        <div className="flex items-center gap-2">
          <button
            disabled={page <= 1 || isFetching}
            onClick={() => setPage((p) => Math.max(1, p - 1))}
            className="px-3 py-1.5 rounded-lg border border-border bg-card font-semibold disabled:opacity-40 hover:bg-muted transition-colors"
          >
            Previous
          </button>
          <button
            disabled={events.length < 15 || isFetching}
            onClick={() => setPage((p) => p + 1)}
            className="px-3 py-1.5 rounded-lg border border-border bg-card font-semibold disabled:opacity-40 hover:bg-muted transition-colors"
          >
            Next
          </button>
        </div>
      </div>

      {/* Manage Status Modal */}
      {selectedEvent && (
        <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/60 backdrop-blur-sm p-4 animate-in fade-in duration-200">
          <div className="w-full max-w-md rounded-2xl border border-border bg-card p-6 shadow-2xl text-card-foreground">
            <h3 className="text-lg font-bold flex items-center gap-2">
              <ShieldAlert className="h-5 w-5 text-rose-500" />
              Manage Safety Event
            </h3>
            <p className="text-xs text-muted-foreground mt-0.5">
              User ID: <span className="font-mono">{selectedEvent.userId}</span> • Risk: <span className="font-bold">{selectedEvent.riskLevel}</span>
            </p>

            <div className="mt-4 space-y-4">
              <div>
                <label className="block text-xs font-semibold uppercase tracking-wider text-muted-foreground mb-1.5">
                  Update Resolution Status
                </label>
                <select
                  value={newStatus}
                  onChange={(e) => setNewStatus(e.target.value)}
                  className="w-full rounded-xl border border-input bg-background px-3.5 py-2.5 text-sm font-medium"
                >
                  <option value="REVIEWING">REVIEWING (Under Investigation)</option>
                  <option value="RESOLVED">RESOLVED (Outreach Completed / Safe)</option>
                  <option value="ESCALATED">ESCALATED (Immediate Helpline / Lead Referral)</option>
                </select>
              </div>

              <div>
                <label className="block text-xs font-semibold uppercase tracking-wider text-muted-foreground mb-1.5">
                  Action Taken / Clinical Audit Note
                </label>
                <textarea
                  rows={3}
                  value={actionNote}
                  onChange={(e) => setActionNote(e.target.value)}
                  placeholder="e.g. Tele-MANAS helpline shared, patient confirmed safe."
                  className="w-full rounded-xl border border-input bg-background p-3 text-sm"
                />
              </div>
            </div>

            <div className="mt-6 flex justify-end gap-3">
              <button
                onClick={() => setSelectedEvent(null)}
                className="px-4 py-2 rounded-xl text-sm font-medium hover:bg-muted"
              >
                Cancel
              </button>
              <button
                onClick={() => {
                  updateStatusMutation.mutate({
                    eventId: selectedEvent.id,
                    status: newStatus,
                    actionTaken: actionNote || `Status updated to ${newStatus}`
                  });
                }}
                className="px-4 py-2 rounded-xl bg-primary text-primary-foreground text-sm font-bold shadow-md hover:bg-primary/90"
              >
                Save Action
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
