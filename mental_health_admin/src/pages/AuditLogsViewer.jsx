import { useState } from 'react';
import { useQuery } from '@tanstack/react-query';
import API from '../api/axios';
import { 
  ShieldAlert, 
  RefreshCw 
} from 'lucide-react';

export default function AuditLogsViewer() {
  const [actionFilter, setActionFilter] = useState('');
  const [page, setPage] = useState(1);

  const { data, isLoading, isError, isFetching, refetch } = useQuery({
    queryKey: ['auditLogs', actionFilter, page],
    queryFn: async () => {
      const res = await API.get('/api/admin/audit-logs', {
        params: {
          action: actionFilter || undefined,
          page,
          limit: 25
        }
      });
      return res.data;
    }
  });

  const logs = data?.data || [];

  return (
    <div className="space-y-6 animate-in fade-in duration-300">
      {/* Header */}
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4 border-b border-border pb-5">
        <div>
          <h1 className="text-3xl font-black tracking-tight text-foreground flex items-center gap-3">
            <ShieldAlert className="h-8 w-8 text-primary" />
            Administrative Audit Trail
          </h1>
          <p className="text-sm text-muted-foreground mt-1">
            Immutable log of all financial credits, session terminations, credential changes, and role modifications.
          </p>
        </div>
        <button
          onClick={() => refetch()}
          className="flex items-center gap-2 px-3.5 py-2 rounded-xl border border-input bg-card text-sm font-medium hover:bg-muted transition-colors shadow-sm"
        >
          <RefreshCw className={`h-4 w-4 ${isFetching ? 'animate-spin' : ''}`} />
          Refresh
        </button>
      </div>

      {/* Filter Bar */}
      <div className="flex justify-end">
        <select
          value={actionFilter}
          onChange={(e) => {
            setActionFilter(e.target.value);
            setPage(1);
          }}
          className="rounded-xl border border-input bg-card px-3.5 py-2 text-sm font-medium focus:outline-none focus:ring-2 focus:ring-primary shadow-sm"
        >
          <option value="">All Action Types</option>
          <option value="ADMIN_CREDIT_WALLET">ADMIN_CREDIT_WALLET</option>
          <option value="ADMIN_DEBIT_WALLET">ADMIN_DEBIT_WALLET</option>
          <option value="REFUND_PROCESSED">REFUND_PROCESSED</option>
          <option value="PROFESSIONAL_APPROVED">PROFESSIONAL_APPROVED</option>
          <option value="PROFESSIONAL_REJECTED">PROFESSIONAL_REJECTED</option>
          <option value="USER_SUSPENDED">USER_SUSPENDED</option>
          <option value="USER_REACTIVATED">USER_REACTIVATED</option>
          <option value="SESSION_TERMINATED">SESSION_TERMINATED</option>
          <option value="RATE_CHANGED">RATE_CHANGED</option>
        </select>
      </div>

      {/* Audit Log Table */}
      <div className="rounded-2xl border border-border bg-card shadow-sm overflow-hidden">
        <div className="overflow-x-auto">
          <table className="w-full text-left text-sm">
            <thead className="border-b border-border bg-muted/40 text-xs uppercase text-muted-foreground font-semibold tracking-wider">
              <tr>
                <th className="px-6 py-4">Action</th>
                <th className="px-6 py-4">Admin ID / Role</th>
                <th className="px-6 py-4">Target & ID</th>
                <th className="px-6 py-4">Amount / Details</th>
                <th className="px-6 py-4">Reason / Notes</th>
                <th className="px-6 py-4 text-right">Timestamp</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-border font-mono text-xs">
              {isLoading ? (
                <tr>
                  <td colSpan={6} className="px-6 py-12 text-center text-muted-foreground font-sans">
                    <div className="flex items-center justify-center gap-2">
                      <RefreshCw className="h-4 w-4 animate-spin text-primary" />
                      Loading audit records...
                    </div>
                  </td>
                </tr>
              ) : logs.length === 0 ? (
                <tr>
                  <td colSpan={6} className="px-6 py-12 text-center text-muted-foreground font-sans">
                    No audit records found.
                  </td>
                </tr>
              ) : isError ? (
                <tr>
                  <td colSpan={6} className="px-6 py-12 text-center text-destructive font-sans font-medium">
                    Failed to load audit logs. <button onClick={() => refetch()} className="underline ml-2">Retry</button>
                  </td>
                </tr>
              ) : (
                logs.map((l) => (
                  <tr key={l.id} className="hover:bg-muted/30 transition-colors">
                    <td className="px-6 py-4">
                      <span className="px-2.5 py-1 rounded-md text-xs font-bold bg-primary/10 text-primary border border-primary/20">
                        {l.action}
                      </span>
                    </td>

                    <td className="px-6 py-4">
                      <div className="font-bold text-foreground">{l.adminRole || 'admin'}</div>
                      <div className="text-[11px] text-muted-foreground truncate max-w-[120px]">{l.adminId}</div>
                    </td>

                    <td className="px-6 py-4">
                      <div className="font-semibold text-foreground">{l.targetType}</div>
                      <div className="text-[11px] text-muted-foreground truncate max-w-[140px]">{l.targetId}</div>
                    </td>

                    <td className="px-6 py-4 font-sans font-bold text-foreground">
                      {l.amount !== undefined && l.amount !== null ? `₹${l.amount}` : '-'}
                    </td>

                    <td className="px-6 py-4 font-sans text-muted-foreground max-w-xs truncate">
                      {l.reason || l.note || '-'}
                    </td>

                    <td className="px-6 py-4 text-right text-muted-foreground font-sans">
                      {l.timestamp ? new Date(l.timestamp).toLocaleString() : 'N/A'}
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
            disabled={logs.length < 25 || isFetching}
            onClick={() => setPage((p) => p + 1)}
            className="px-3 py-1.5 rounded-lg border border-border bg-card font-semibold disabled:opacity-40 hover:bg-muted transition-colors"
          >
            Next
          </button>
        </div>
      </div>
    </div>
  );
}
