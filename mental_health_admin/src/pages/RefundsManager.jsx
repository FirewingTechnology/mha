import { useState } from 'react';
import { useQuery, useQueryClient } from '@tanstack/react-query';
import API from '../api/axios';
import {
  RefreshCcw,
  PlusCircle,
  CheckCircle
} from 'lucide-react';
import { toast } from 'react-toastify';

export default function RefundsManager() {
  const queryClient = useQueryClient();
  const [statusFilter, setStatusFilter] = useState('');
  const [page, setPage] = useState(1);
  const [isNewRefundModalOpen, setIsNewRefundModalOpen] = useState(false);

  // New refund form state
  const [targetUserId, setTargetUserId] = useState('');
  const [refundAmount, setRefundAmount] = useState('');
  const [refundReason, setRefundReason] = useState('Consultation quality issue');
  const [refundType, setRefundType] = useState('WALLET_CREDIT');
  const [isSubmitting, setIsSubmitting] = useState(false);

  const { data, isLoading, isError, isFetching, refetch } = useQuery({
    queryKey: ['refunds', statusFilter, page],
    queryFn: async () => {
      const res = await API.get('/api/admin/refunds', {
        params: {
          status_filter: statusFilter || undefined,
          page,
          limit: 15
        }
      });
      return res.data;
    }
  });

  const handleProcessRefund = async (e) => {
    e.preventDefault();
    if (!targetUserId || !refundAmount || Number(refundAmount) <= 0) {
      toast.error('Please provide a valid user ID and positive refund amount.');
      return;
    }

    setIsSubmitting(true);
    try {
      const res = await API.post('/api/admin/refunds', {
        userId: targetUserId,
        amount: Number(refundAmount),
        reason: refundReason,
        type: refundType
      });

      if (res.data.success) {
        toast.success(res.data.message || 'Refund successfully processed!');
        setIsNewRefundModalOpen(false);
        setTargetUserId('');
        setRefundAmount('');
        queryClient.invalidateQueries(['refunds']);
      }
    } catch (err) {
      console.error('Refund processing error:', err);
      toast.error(err.response?.data?.detail || 'Failed to process refund');
    } finally {
      setIsSubmitting(false);
    }
  };

  const refunds = data?.data || [];

  return (
    <div className="space-y-6 animate-in fade-in duration-300">
      {/* Header */}
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4 border-b border-border pb-5">
        <div>
          <h1 className="text-3xl font-black tracking-tight text-foreground flex items-center gap-3">
            <RefreshCcw className="h-8 w-8 text-primary" />
            Refund Management Center
          </h1>
          <p className="text-sm text-muted-foreground mt-1">
            Authoritative refund ledger, dispute resolution, and double-entry wallet adjustments.
          </p>
        </div>
        <div className="flex items-center gap-3">
          <button
            onClick={() => refetch()}
            className="flex items-center gap-2 px-3.5 py-2 rounded-xl border border-input bg-card text-sm font-medium hover:bg-muted transition-colors shadow-sm"
          >
            <RefreshCcw className={`h-4 w-4 ${isFetching ? 'animate-spin' : ''}`} />
            Refresh
          </button>
          <button
            onClick={() => setIsNewRefundModalOpen(true)}
            className="px-4 py-2 rounded-xl bg-primary text-primary-foreground hover:bg-primary/90 text-sm font-bold shadow-md transition-all flex items-center gap-2"
          >
            <PlusCircle className="h-4 w-4" />
            + Initiate Refund
          </button>
        </div>
      </div>

      {/* Filter Bar */}
      <div className="flex justify-end">
        <select
          value={statusFilter}
          onChange={(e) => {
            setStatusFilter(e.target.value);
            setPage(1);
          }}
          className="rounded-xl border border-input bg-card px-3.5 py-2 text-sm font-medium focus:outline-none focus:ring-2 focus:ring-primary shadow-sm"
        >
          <option value="">All Refund Statuses</option>
          <option value="COMPLETED">Completed</option>
          <option value="REQUESTED">Requested / Pending</option>
          <option value="PROCESSING">Processing</option>
          <option value="FAILED">Failed</option>
        </select>
      </div>

      {/* Refunds Table */}
      <div className="rounded-2xl border border-border bg-card shadow-sm overflow-hidden">
        <div className="overflow-x-auto">
          <table className="w-full text-left text-sm">
            <thead className="border-b border-border bg-muted/40 text-xs uppercase text-muted-foreground font-semibold tracking-wider">
              <tr>
                <th className="px-6 py-4">Refund ID</th>
                <th className="px-6 py-4">User ID</th>
                <th className="px-6 py-4">Amount</th>
                <th className="px-6 py-4">Destination</th>
                <th className="px-6 py-4">Reason</th>
                <th className="px-6 py-4">Status</th>
                <th className="px-6 py-4 text-right">Processed Date</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-border">
              {isLoading ? (
                <tr>
                  <td colSpan={7} className="px-6 py-12 text-center text-muted-foreground">
                    <div className="flex items-center justify-center gap-2">
                      <RefreshCcw className="h-4 w-4 animate-spin text-primary" />
                      Loading refund records...
                    </div>
                  </td>
                </tr>
              ) : refunds.length === 0 ? (
                <tr>
                  <td colSpan={7} className="px-6 py-12 text-center text-muted-foreground">
                    No refunds recorded.
                  </td>
                </tr>
              ) : isError ? (
                <tr>
                  <td colSpan={7} className="px-6 py-12 text-center text-destructive font-medium">
                    Failed to load refunds. <button onClick={() => refetch()} className="underline ml-2">Retry</button>
                  </td>
                </tr>
              ) : (
                refunds.map((r) => (
                  <tr key={r.id || r.refundId} className="hover:bg-muted/30 transition-colors">
                    <td className="px-6 py-4 font-mono text-xs font-bold text-foreground">
                      {r.refundId || r.id}
                    </td>

                    <td className="px-6 py-4">
                      <div className="font-mono text-xs text-foreground font-semibold">{r.userId}</div>
                    </td>

                    <td className="px-6 py-4">
                      <div className="font-black text-emerald-600 dark:text-emerald-400 text-sm">
                        ₹{Number(r.amount || 0).toFixed(2)}
                      </div>
                    </td>

                    <td className="px-6 py-4 text-xs font-semibold text-muted-foreground">
                      {r.refundType === 'WALLET_CREDIT' ? 'Virtual Wallet Credit' : 'Original Payment Gateway'}
                    </td>

                    <td className="px-6 py-4 text-xs text-muted-foreground max-w-xs truncate">
                      {r.reason || 'Manual refund'}
                    </td>

                    <td className="px-6 py-4">
                      <span className="inline-flex items-center gap-1 px-2.5 py-1 rounded-full text-xs font-bold bg-emerald-500/10 text-emerald-600 dark:text-emerald-400 border border-emerald-500/20">
                        <CheckCircle className="h-3 w-3" />
                        {r.status || 'COMPLETED'}
                      </span>
                    </td>

                    <td className="px-6 py-4 text-right text-xs text-muted-foreground">
                      {r.createdAt ? new Date(r.createdAt).toLocaleString() : 'N/A'}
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
        {(() => {
          const totalPages = data?.totalPages ?? (data?.pagination?.total ? Math.max(1, Math.ceil(data.pagination.total / (data.pagination.limit || 20))) : null);
          return <span>Page {page}{totalPages ? ` of ${totalPages}` : ''}</span>;
        })()}
        <div className="flex items-center gap-2">
          <button
            disabled={page <= 1 || isFetching}
            onClick={() => setPage((p) => Math.max(1, p - 1))}
            className="px-3 py-1.5 rounded-lg border border-border bg-card font-semibold disabled:opacity-40 hover:bg-muted transition-colors"
          >
            Previous
          </button>
          <button
            disabled={refunds.length < 15 || isFetching}
            onClick={() => setPage((p) => p + 1)}
            className="px-3 py-1.5 rounded-lg border border-border bg-card font-semibold disabled:opacity-40 hover:bg-muted transition-colors"
          >
            Next
          </button>
        </div>
      </div>

      {/* New Refund Modal */}
      {isNewRefundModalOpen && (
        <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/60 backdrop-blur-sm p-4 animate-in fade-in duration-200">
          <div className="w-full max-w-lg rounded-2xl border border-border bg-card p-6 shadow-2xl text-card-foreground">
            <h3 className="text-xl font-bold flex items-center gap-2">
              <RefreshCcw className="h-5 w-5 text-primary" />
              Initiate Customer Refund
            </h3>
            <p className="text-xs text-muted-foreground mt-1">
              Process full or partial refund to user's virtual wallet or original payment source.
            </p>

            <form onSubmit={handleProcessRefund} className="mt-5 space-y-4">
              <div>
                <label className="block text-xs font-semibold uppercase tracking-wider text-muted-foreground mb-1.5">
                  User ID / Patient ID <span className="text-destructive">*</span>
                </label>
                <input
                  type="text"
                  required
                  value={targetUserId}
                  onChange={(e) => setTargetUserId(e.target.value)}
                  placeholder="e.g. 68a4d29... or patientId"
                  className="w-full rounded-xl border border-input bg-background p-2.5 text-sm font-mono"
                />
              </div>

              <div>
                <label className="block text-xs font-semibold uppercase tracking-wider text-muted-foreground mb-1.5">
                  Refund Amount (₹) <span className="text-destructive">*</span>
                </label>
                <input
                  type="number"
                  min="1"
                  step="1"
                  required
                  value={refundAmount}
                  onChange={(e) => setRefundAmount(e.target.value)}
                  placeholder="250"
                  className="w-full rounded-xl border border-input bg-background p-2.5 text-sm font-semibold"
                />
              </div>

              <div>
                <label className="block text-xs font-semibold uppercase tracking-wider text-muted-foreground mb-1.5">
                  Refund Destination
                </label>
                <select
                  value={refundType}
                  onChange={(e) => setRefundType(e.target.value)}
                  className="w-full rounded-xl border border-input bg-background px-3 py-2.5 text-sm font-medium"
                >
                  <option value="WALLET_CREDIT">Virtual Wallet Credit (Instant)</option>
                  <option value="RAZORPAY_SOURCE">Original Payment Source (Razorpay)</option>
                </select>
              </div>

              <div>
                <label className="block text-xs font-semibold uppercase tracking-wider text-muted-foreground mb-1.5">
                  Mandatory Refund Reason <span className="text-destructive">*</span>
                </label>
                <select
                  value={refundReason}
                  onChange={(e) => setRefundReason(e.target.value)}
                  className="w-full rounded-xl border border-input bg-background px-3 py-2.5 text-sm font-medium"
                >
                  <option value="Consultation quality issue">Consultation quality issue</option>
                  <option value="Doctor technical disconnect">Doctor technical disconnect</option>
                  <option value="Double billing correction">Double billing correction</option>
                  <option value="User requested cancellation">User requested cancellation</option>
                  <option value="Administrative goodwill refund">Administrative goodwill refund</option>
                </select>
              </div>

              <div className="flex justify-end gap-3 pt-3 border-t">
                <button
                  type="button"
                  onClick={() => setIsNewRefundModalOpen(false)}
                  className="px-4 py-2 rounded-xl text-sm font-medium hover:bg-muted"
                >
                  Cancel
                </button>
                <button
                  type="submit"
                  disabled={isSubmitting}
                  className="px-5 py-2 rounded-xl bg-primary text-primary-foreground text-sm font-bold shadow-md hover:bg-primary/90 disabled:opacity-50"
                >
                  {isSubmitting ? 'Processing...' : 'Confirm & Process Refund'}
                </button>
              </div>
            </form>
          </div>
        </div>
      )}
    </div>
  );
}
