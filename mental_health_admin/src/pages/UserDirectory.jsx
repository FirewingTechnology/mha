import React, { useState } from 'react';
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import { useNavigate } from 'react-router-dom';
import API from '../api/axios';
import { 
  Users, 
  Search, 
  Wallet, 
  UserCheck, 
  UserX, 
  Eye, 
  PlusCircle, 
  Filter, 
  RefreshCw,
  ShieldCheck,
  ShieldAlert,
  ArrowUpDown
} from 'lucide-react';
import { toast } from 'react-toastify';
import AddWalletBalanceModal from '../components/wallet/AddWalletBalanceModal';

export default function UserDirectory() {
  const navigate = useNavigate();
  const queryClient = useQueryClient();
  const [searchTerm, setSearchTerm] = useState('');
  const [statusFilter, setStatusFilter] = useState('all');
  const [page, setPage] = useState(1);
  const [selectedUserForCredit, setSelectedUserForCredit] = useState(null);

  const { data, isLoading, isFetching, refetch } = useQuery({
    queryKey: ['adminUsers', searchTerm, statusFilter, page],
    queryFn: async () => {
      const res = await API.get('/api/admin/users', {
        params: {
          query: searchTerm || undefined,
          status_filter: statusFilter !== 'all' ? statusFilter : undefined,
          page,
          limit: 15
        }
      });
      return res.data;
    }
  });

  const toggleStatusMutation = useMutation({
    mutationFn: async ({ userId, isActive }) => {
      const res = await API.put(`/api/admin/users/${userId}/status`, {
        isActive: !isActive,
        reason: `Administrator status toggle to ${!isActive ? 'Active' : 'Suspended'}`
      });
      return res.data;
    },
    onSuccess: (res) => {
      toast.success(res.message || 'User status updated');
      queryClient.invalidateQueries(['adminUsers']);
    },
    onError: (err) => {
      toast.error(err.response?.data?.detail || 'Failed to update user status');
    }
  });

  const users = data?.data || [];
  const pagination = data?.pagination || { page: 1, total: 0, pages: 1 };

  return (
    <div className="space-y-6 animate-in fade-in duration-300">
      {/* Header */}
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4 border-b border-border pb-5">
        <div>
          <h1 className="text-3xl font-black tracking-tight text-foreground flex items-center gap-3">
            <Users className="h-8 w-8 text-primary" />
            User Management Directory
          </h1>
          <p className="text-sm text-muted-foreground mt-1">
            Complete operational oversight, wallet inspection, account verification, and direct ledger credits.
          </p>
        </div>
        <div className="flex items-center gap-3">
          <button
            onClick={() => refetch()}
            className="flex items-center gap-2 px-3.5 py-2 rounded-xl border border-input bg-card text-sm font-medium hover:bg-muted transition-colors shadow-sm"
          >
            <RefreshCw className={`h-4 w-4 ${isFetching ? 'animate-spin' : ''}`} />
            Refresh
          </button>
        </div>
      </div>

      {/* Filter & Search Bar */}
      <div className="grid grid-cols-1 md:grid-cols-12 gap-3">
        <div className="md:col-span-8 relative">
          <Search className="absolute left-3.5 top-3 h-4 w-4 text-muted-foreground" />
          <input
            type="text"
            value={searchTerm}
            onChange={(e) => {
              setSearchTerm(e.target.value);
              setPage(1);
            }}
            placeholder="Search by name, email, phone number, or patient ID..."
            className="w-full pl-10 pr-4 py-2.5 rounded-xl border border-input bg-card text-sm focus:outline-none focus:ring-2 focus:ring-primary shadow-sm"
          />
        </div>
        <div className="md:col-span-4 flex gap-2">
          <select
            value={statusFilter}
            onChange={(e) => {
              setStatusFilter(e.target.value);
              setPage(1);
            }}
            className="w-full rounded-xl border border-input bg-card px-3.5 py-2.5 text-sm font-medium focus:outline-none focus:ring-2 focus:ring-primary shadow-sm"
          >
            <option value="all">All Statuses</option>
            <option value="active">Active Only</option>
            <option value="suspended">Suspended Only</option>
          </select>
        </div>
      </div>

      {/* Users Table */}
      <div className="rounded-2xl border border-border bg-card shadow-sm overflow-hidden">
        <div className="overflow-x-auto">
          <table className="w-full text-left text-sm">
            <thead className="border-b border-border bg-muted/40 text-xs uppercase text-muted-foreground font-semibold tracking-wider">
              <tr>
                <th className="px-6 py-4">User & Identity</th>
                <th className="px-6 py-4">Contact Info</th>
                <th className="px-6 py-4">Wallet Balance</th>
                <th className="px-6 py-4">Account Status</th>
                <th className="px-6 py-4">Joined Date</th>
                <th className="px-6 py-4 text-right">Actions</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-border">
              {isLoading ? (
                <tr>
                  <td colSpan={6} className="px-6 py-12 text-center text-muted-foreground">
                    <div className="flex items-center justify-center gap-2">
                      <RefreshCw className="h-4 w-4 animate-spin text-primary" />
                      Loading user records...
                    </div>
                  </td>
                </tr>
              ) : users.length === 0 ? (
                <tr>
                  <td colSpan={6} className="px-6 py-12 text-center text-muted-foreground">
                    No users found matching your criteria.
                  </td>
                </tr>
              ) : (
                users.map((u) => (
                  <tr key={u.id} className="hover:bg-muted/30 transition-colors">
                    <td className="px-6 py-4">
                      <div className="flex items-center gap-3">
                        <div className="h-10 w-10 rounded-full bg-primary/10 text-primary flex items-center justify-center font-bold text-sm border border-primary/20">
                          {(u.firstName?.[0] || 'U').toUpperCase()}
                        </div>
                        <div>
                          <div className="font-bold text-foreground hover:underline cursor-pointer" onClick={() => navigate(`/users/${u.userId}`)}>
                            {u.fullName}
                          </div>
                          <div className="text-xs text-muted-foreground font-mono">
                            ID: {u.patientId || u.userId}
                          </div>
                        </div>
                      </div>
                    </td>

                    <td className="px-6 py-4">
                      <div className="text-sm font-medium text-foreground">{u.email || 'N/A'}</div>
                      <div className="text-xs text-muted-foreground">{u.phoneNumber || 'No phone'}</div>
                    </td>

                    <td className="px-6 py-4">
                      <div className="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-lg bg-emerald-500/10 text-emerald-600 dark:text-emerald-400 font-bold text-sm border border-emerald-500/20">
                        <Wallet className="h-3.5 w-3.5" />
                        ₹{Number(u.walletBalance || 0).toFixed(2)}
                      </div>
                    </td>

                    <td className="px-6 py-4">
                      {u.isActive ? (
                        <span className="inline-flex items-center gap-1 px-2.5 py-1 rounded-full text-xs font-semibold bg-emerald-500/10 text-emerald-600 dark:text-emerald-400 border border-emerald-500/20">
                          <span className="h-1.5 w-1.5 rounded-full bg-emerald-500" />
                          Active
                        </span>
                      ) : (
                        <span className="inline-flex items-center gap-1 px-2.5 py-1 rounded-full text-xs font-semibold bg-rose-500/10 text-rose-600 dark:text-rose-400 border border-rose-500/20">
                          <span className="h-1.5 w-1.5 rounded-full bg-rose-500" />
                          Suspended
                        </span>
                      )}
                    </td>

                    <td className="px-6 py-4 text-xs text-muted-foreground">
                      {u.createdAt ? new Date(u.createdAt).toLocaleDateString() : 'N/A'}
                    </td>

                    <td className="px-6 py-4 text-right">
                      <div className="flex items-center justify-end gap-2">
                        {/* Direct Add Wallet Credit Button */}
                        <button
                          onClick={() => setSelectedUserForCredit(u)}
                          title="Direct Add Wallet Balance"
                          className="px-2.5 py-1.5 rounded-lg border border-emerald-500/30 bg-emerald-500/5 text-emerald-600 dark:text-emerald-400 hover:bg-emerald-500/10 text-xs font-bold transition-all flex items-center gap-1 shadow-sm"
                        >
                          <PlusCircle className="h-3.5 w-3.5" />
                          +Credit
                        </button>

                        {/* View User 360 */}
                        <button
                          onClick={() => navigate(`/users/${u.userId}`)}
                          title="View User 360 Profile"
                          className="p-1.5 rounded-lg border border-border hover:bg-muted text-muted-foreground hover:text-foreground transition-colors"
                        >
                          <Eye className="h-4 w-4" />
                        </button>

                        {/* Suspend / Activate toggle */}
                        <button
                          onClick={() => toggleStatusMutation.mutate({ userId: u.userId, isActive: u.isActive })}
                          title={u.isActive ? "Suspend User" : "Reactivate User"}
                          className={`p-1.5 rounded-lg border transition-colors ${
                            u.isActive 
                              ? 'border-rose-500/20 text-rose-500 hover:bg-rose-500/10' 
                              : 'border-emerald-500/20 text-emerald-500 hover:bg-emerald-500/10'
                          }`}
                        >
                          {u.isActive ? <UserX className="h-4 w-4" /> : <UserCheck className="h-4 w-4" />}
                        </button>
                      </div>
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
              Showing page <span className="font-semibold">{pagination.page}</span> of{' '}
              <span className="font-semibold">{pagination.pages}</span> ({pagination.total} total users)
            </div>
            <div className="flex gap-2">
              <button
                disabled={page <= 1}
                onClick={() => setPage((p) => Math.max(1, p - 1))}
                className="px-3 py-1.5 rounded-lg border border-input text-xs font-medium hover:bg-muted disabled:opacity-40 transition-colors"
              >
                Previous
              </button>
              <button
                disabled={page >= pagination.pages}
                onClick={() => setPage((p) => p + 1)}
                className="px-3 py-1.5 rounded-lg border border-input text-xs font-medium hover:bg-muted disabled:opacity-40 transition-colors"
              >
                Next
              </button>
            </div>
          </div>
        )}
      </div>

      {/* Direct Add Wallet Balance Modal */}
      {selectedUserForCredit && (
        <AddWalletBalanceModal
          isOpen={!!selectedUserForCredit}
          user={selectedUserForCredit}
          onClose={() => setSelectedUserForCredit(null)}
          onCreditSuccess={() => {
            queryClient.invalidateQueries(['adminUsers']);
          }}
        />
      )}
    </div>
  );
}
