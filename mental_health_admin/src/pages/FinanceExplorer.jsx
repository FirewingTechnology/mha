import React, { useState } from 'react';
import { useQuery } from '@tanstack/react-query';
import API from '../api/axios';
import { 
  IndianRupee, 
  CreditCard, 
  Banknote, 
  Landmark, 
  ShieldAlert, 
  RefreshCw, 
  Download, 
  Filter, 
  Search,
  CheckCircle,
  ArrowUpRight,
  ArrowDownRight
} from 'lucide-react';

export default function FinanceExplorer() {
  const [typeFilter, setTypeFilter] = useState('');
  const [page, setPage] = useState(1);

  // Overview metrics
  const { data: overviewData } = useQuery({
    queryKey: ['financeOverview'],
    queryFn: async () => {
      const res = await API.get('/api/admin/operations/finance-overview');
      return res.data.data;
    }
  });

  // Transactions ledger
  const { data: txData, isLoading: isTxLoading, refetch: refetchTx } = useQuery({
    queryKey: ['adminTransactions', typeFilter, page],
    queryFn: async () => {
      const res = await API.get('/api/admin/transactions', {
        params: {
          type_filter: typeFilter || undefined,
          page,
          limit: 25
        }
      });
      return res.data;
    }
  });

  const transactions = txData?.data || [];
  const pagination = txData?.pagination || { page: 1, total: 0, pages: 1 };

  const exportCSV = () => {
    if (!transactions.length) return;
    const headers = ["Transaction ID", "From", "To", "Amount (INR)", "Type", "Reason", "Status", "Timestamp"];
    const rows = transactions.map(t => [
      t.transactionId,
      t.fromUserId,
      t.toUserId,
      t.amount,
      t.type,
      `"${t.reason || ''}"`,
      t.status,
      t.timestamp
    ]);
    const csvContent = "data:text/csv;charset=utf-8," + [headers.join(","), ...rows.map(e => e.join(","))].join("\n");
    const encodedUri = encodeURI(csvContent);
    const link = document.createElement("a");
    link.setAttribute("href", encodedUri);
    link.setAttribute("download", `nivara_transactions_${new Date().toISOString().slice(0,10)}.csv`);
    document.body.appendChild(link);
    link.click();
    document.body.removeChild(link);
  };

  return (
    <div className="space-y-8 animate-in fade-in duration-300">
      {/* Header */}
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4 border-b border-border pb-5">
        <div>
          <h1 className="text-3xl font-black tracking-tight text-foreground flex items-center gap-3">
            <Landmark className="h-8 w-8 text-primary" />
            Finance & Transaction Explorer
          </h1>
          <p className="text-sm text-muted-foreground mt-1">
            Authoritative platform ledger, wallet liability tracking, and settlement auditing.
          </p>
        </div>
        <div className="flex items-center gap-3">
          <button
            onClick={exportCSV}
            className="flex items-center gap-2 px-3.5 py-2 rounded-xl border border-input bg-card text-sm font-semibold hover:bg-muted transition-colors shadow-sm"
          >
            <Download className="h-4 w-4 text-muted-foreground" />
            Export CSV
          </button>
          <button
            onClick={() => refetchTx()}
            className="flex items-center gap-2 px-3.5 py-2 rounded-xl bg-primary text-primary-foreground text-sm font-bold hover:bg-primary/90 transition-colors shadow-sm"
          >
            <RefreshCw className="h-4 w-4" />
            Refresh
          </button>
        </div>
      </div>

      {/* KPI Cards */}
      <div className="grid gap-4 md:grid-cols-2 lg:grid-cols-4">
        <div className="rounded-3xl border border-border bg-card p-6 shadow-sm">
          <div className="flex justify-between items-start">
            <span className="text-xs font-bold uppercase tracking-wider text-muted-foreground">Today's Revenue</span>
            <div className="p-2 rounded-xl bg-emerald-500/10 text-emerald-600">
              <IndianRupee className="h-4 w-4" />
            </div>
          </div>
          <div className="text-2xl font-black text-foreground mt-2">
            ₹{Number(overviewData?.todayRevenue || 0).toLocaleString('en-IN')}
          </div>
        </div>

        <div className="rounded-3xl border border-border bg-card p-6 shadow-sm">
          <div className="flex justify-between items-start">
            <span className="text-xs font-bold uppercase tracking-wider text-muted-foreground">Weekly Revenue</span>
            <div className="p-2 rounded-xl bg-blue-500/10 text-blue-600">
              <Banknote className="h-4 w-4" />
            </div>
          </div>
          <div className="text-2xl font-black text-foreground mt-2">
            ₹{Number(overviewData?.weeklyRevenue || 0).toLocaleString('en-IN')}
          </div>
        </div>

        <div className="rounded-3xl border border-border bg-card p-6 shadow-sm">
          <div className="flex justify-between items-start">
            <span className="text-xs font-bold uppercase tracking-wider text-muted-foreground">Platform Wallet Liability</span>
            <div className="p-2 rounded-xl bg-amber-500/10 text-amber-600">
              <Landmark className="h-4 w-4" />
            </div>
          </div>
          <div className="text-2xl font-black text-foreground mt-2">
            ₹{Number(overviewData?.walletLiability || 0).toLocaleString('en-IN')}
          </div>
        </div>

        <div className="rounded-3xl border border-border bg-card p-6 shadow-sm">
          <div className="flex justify-between items-start">
            <span className="text-xs font-bold uppercase tracking-wider text-muted-foreground">Total Refund Amount</span>
            <div className="p-2 rounded-xl bg-rose-500/10 text-rose-600">
              <ShieldAlert className="h-4 w-4" />
            </div>
          </div>
          <div className="text-2xl font-black text-foreground mt-2">
            ₹{Number(overviewData?.refundAmount || 0).toLocaleString('en-IN')}
          </div>
        </div>
      </div>

      {/* Transaction Explorer Ledger Table */}
      <div className="space-y-4">
        <div className="flex items-center justify-between">
          <h2 className="text-lg font-bold text-foreground">Complete Ledger Transactions</h2>
          <select
            value={typeFilter}
            onChange={(e) => {
              setTypeFilter(e.target.value);
              setPage(1);
            }}
            className="rounded-xl border border-input bg-card px-3.5 py-2 text-sm font-medium focus:outline-none focus:ring-2 focus:ring-primary shadow-sm"
          >
            <option value="">All Transaction Types</option>
            <option value="ADMIN_CREDIT">ADMIN_CREDIT (Direct Credit)</option>
            <option value="ADMIN_DEBIT">ADMIN_DEBIT (Manual Adjustment)</option>
            <option value="RAZORPAY_TOPUP">RAZORPAY_TOPUP</option>
            <option value="credit">credit</option>
            <option value="debit">debit</option>
            <option value="REFUND">REFUND</option>
          </select>
        </div>

        <div className="rounded-2xl border border-border bg-card shadow-sm overflow-hidden">
          <div className="overflow-x-auto">
            <table className="w-full text-left text-sm">
              <thead className="border-b border-border bg-muted/40 text-xs uppercase text-muted-foreground font-semibold tracking-wider">
                <tr>
                  <th className="px-6 py-4">Transaction ID</th>
                  <th className="px-6 py-4">Source / Method</th>
                  <th className="px-6 py-4">Type</th>
                  <th className="px-6 py-4">Amount</th>
                  <th className="px-6 py-4">Reason / Note</th>
                  <th className="px-6 py-4">Status</th>
                  <th className="px-6 py-4 text-right">Timestamp</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-border">
                {isTxLoading ? (
                  <tr>
                    <td colSpan={7} className="px-6 py-12 text-center text-muted-foreground">
                      <div className="flex items-center justify-center gap-2">
                        <RefreshCw className="h-4 w-4 animate-spin text-primary" />
                        Loading ledger transactions...
                      </div>
                    </td>
                  </tr>
                ) : transactions.length === 0 ? (
                  <tr>
                    <td colSpan={7} className="px-6 py-12 text-center text-muted-foreground">
                      No transactions found.
                    </td>
                  </tr>
                ) : (
                  transactions.map((t) => (
                    <tr key={t.id} className="hover:bg-muted/30 transition-colors">
                      <td className="px-6 py-4 font-mono text-xs font-bold text-foreground">
                        {t.transactionId}
                      </td>

                      <td className="px-6 py-4 text-xs">
                        <span className="font-semibold text-foreground">{t.paymentMethod}</span>
                        <div className="text-[11px] text-muted-foreground">{t.paymentGateway}</div>
                      </td>

                      <td className="px-6 py-4">
                        <span className={`px-2.5 py-0.5 rounded-full text-xs font-bold ${
                          t.type?.includes('credit') || t.type === 'ADMIN_CREDIT' || t.type === 'RAZORPAY_TOPUP'
                            ? 'bg-emerald-500/10 text-emerald-600 dark:text-emerald-400 border border-emerald-500/20'
                            : 'bg-rose-500/10 text-rose-600 dark:text-rose-400 border border-rose-500/20'
                        }`}>
                          {t.type}
                        </span>
                      </td>

                      <td className="px-6 py-4 font-black text-foreground">
                        ₹{Number(t.amount || 0).toFixed(2)}
                      </td>

                      <td className="px-6 py-4 text-xs text-muted-foreground max-w-xs truncate">
                        {t.reason || t.note || '-'}
                      </td>

                      <td className="px-6 py-4">
                        <span className="inline-flex items-center gap-1 px-2.5 py-0.5 rounded-full text-xs font-bold bg-emerald-500/10 text-emerald-600 border border-emerald-500/20">
                          <CheckCircle className="h-3 w-3" />
                          {t.status}
                        </span>
                      </td>

                      <td className="px-6 py-4 text-right text-xs text-muted-foreground">
                        {t.timestamp ? new Date(t.timestamp).toLocaleString() : 'N/A'}
                      </td>
                    </tr>
                  ))
                )}
              </tbody>
            </table>
          </div>

          {/* Pagination */}
          {pagination.pages > 1 && (
            <div className="flex items-center justify-between px-6 py-4 border-t border-border bg-muted/20">
              <div className="text-xs text-muted-foreground">
                Page <span className="font-semibold">{pagination.page}</span> of <span className="font-semibold">{pagination.pages}</span> ({pagination.total} total)
              </div>
              <div className="flex gap-2">
                <button
                  disabled={page <= 1}
                  onClick={() => setPage((p) => Math.max(1, p - 1))}
                  className="px-3 py-1.5 rounded-lg border border-input text-xs font-medium hover:bg-muted disabled:opacity-40"
                >
                  Previous
                </button>
                <button
                  disabled={page >= pagination.pages}
                  onClick={() => setPage((p) => p + 1)}
                  className="px-3 py-1.5 rounded-lg border border-input text-xs font-medium hover:bg-muted disabled:opacity-40"
                >
                  Next
                </button>
              </div>
            </div>
          )}
        </div>
      </div>
    </div>
  );
}
