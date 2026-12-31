import { useState } from 'react';
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import API from '../api/axios';
import { 
  ShieldCheck, 
  Search, 
  RefreshCw, 
  CheckCircle, 
  XCircle, 
  DollarSign,
  Eye,
  FileText,
  ExternalLink,
  X
} from 'lucide-react';
import { toast } from 'react-toastify';

export default function ProfessionalsHub({ role = 'psychiatrist', title = 'Psychiatrists' }) {
  const queryClient = useQueryClient();
  const [searchTerm, setSearchTerm] = useState('');
  const [statusFilter, setStatusFilter] = useState('all');
  const [page, setPage] = useState(1);
  const [reviewingProf, setReviewingProf] = useState(null);
  const [editingRatesProf, setEditingRatesProf] = useState(null);
  const [newChatRate, setNewChatRate] = useState('');
  const [newCallRate, setNewCallRate] = useState('');
  const [newVideoRate, setNewVideoRate] = useState('');

  const { data, isLoading, isFetching, refetch } = useQuery({
    queryKey: ['professionals', role, searchTerm, statusFilter, page],
    queryFn: async () => {
      const res = await API.get(`/api/admin/professionals/${role}`, {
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

  const approveMutation = useMutation({
    mutationFn: async ({ profId, isApproved }) => {
      const res = await API.put(`/api/admin/professionals/${role}/${profId}/approve`, {
        isApproved
      });
      return res.data;
    },
    onSuccess: (res) => {
      toast.success(res.message || 'Professional verification updated');
      queryClient.invalidateQueries(['professionals', role]);
    },
    onError: (err) => {
      toast.error(err.response?.data?.detail || 'Failed to update approval');
    }
  });

  const updateRatesMutation = useMutation({
    mutationFn: async ({ profId, chatRate, callRate, videoRate }) => {
      const res = await API.put(`/api/admin/professionals/${role}/${profId}/rates`, {
        chatRatePerMin: chatRate,
        callRatePerMin: callRate,
        videoRatePerMin: videoRate
      });
      return res.data;
    },
    onSuccess: (res) => {
      toast.success(res.message || 'Rates updated successfully');
      setEditingRatesProf(null);
      queryClient.invalidateQueries(['professionals', role]);
    },
    onError: (err) => {
      toast.error(err.response?.data?.detail || 'Failed to update rates');
    }
  });

  const pros = data?.data || [];
  const pagination = data?.pagination || { page: 1, total: 0, pages: 1 };

  return (
    <div className="space-y-6 animate-in fade-in duration-300">
      {/* Header */}
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4 border-b border-border pb-5">
        <div>
          <h1 className="text-3xl font-black tracking-tight text-foreground flex items-center gap-3">
            <ShieldCheck className="h-8 w-8 text-primary" />
            {title} Management
          </h1>
          <p className="text-sm text-muted-foreground mt-1">
            Review qualifications, verify licenses & KYC, set per-minute consultation rates, and manage operational status.
          </p>
        </div>
        <button
          onClick={() => refetch()}
          className="flex items-center gap-2 px-3.5 py-2 rounded-xl border border-input bg-card text-sm font-medium hover:bg-muted transition-colors shadow-sm self-start sm:self-auto"
        >
          <RefreshCw className={`h-4 w-4 ${isFetching ? 'animate-spin' : ''}`} />
          Refresh
        </button>
      </div>

      {/* Filter Bar */}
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
            placeholder={`Search ${title.toLowerCase()} by name, email, specialization...`}
            className="w-full pl-10 pr-4 py-2.5 rounded-xl border border-input bg-card text-sm focus:outline-none focus:ring-2 focus:ring-primary shadow-sm"
          />
        </div>
        <div className="md:col-span-4">
          <select
            value={statusFilter}
            onChange={(e) => {
              setStatusFilter(e.target.value);
              setPage(1);
            }}
            className="w-full rounded-xl border border-input bg-card px-3.5 py-2.5 text-sm font-medium focus:outline-none focus:ring-2 focus:ring-primary shadow-sm"
          >
            <option value="all">All Verification Statuses</option>
            <option value="approved">Approved & Verified</option>
            <option value="pending">Pending KYC / Review</option>
            <option value="online">Currently Online</option>
          </select>
        </div>
      </div>

      {/* Table */}
      <div className="rounded-2xl border border-border bg-card shadow-sm overflow-hidden">
        <div className="overflow-x-auto">
          <table className="w-full text-left text-sm">
            <thead className="border-b border-border bg-muted/40 text-xs uppercase text-muted-foreground font-semibold tracking-wider">
              <tr>
                <th className="px-6 py-4">Professional & License</th>
                <th className="px-6 py-4">Specialization</th>
                <th className="px-6 py-4">Per-Minute Rates</th>
                <th className="px-6 py-4">Live Status</th>
                <th className="px-6 py-4">KYC / Verification</th>
                <th className="px-6 py-4 text-right">Actions</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-border">
              {isLoading ? (
                <tr>
                  <td colSpan={6} className="px-6 py-12 text-center text-muted-foreground">
                    <div className="flex items-center justify-center gap-2">
                      <RefreshCw className="h-4 w-4 animate-spin text-primary" />
                      Loading records...
                    </div>
                  </td>
                </tr>
              ) : pros.length === 0 ? (
                <tr>
                  <td colSpan={6} className="px-6 py-12 text-center text-muted-foreground">
                    No {title.toLowerCase()} found matching your criteria.
                  </td>
                </tr>
              ) : (
                pros.map((p) => (
                  <tr key={p.id} className="hover:bg-muted/30 transition-colors">
                    <td className="px-6 py-4">
                      <div className="flex items-center gap-3">
                        <div className="h-10 w-10 rounded-full bg-primary/10 text-primary flex items-center justify-center font-bold text-sm border border-primary/20">
                          {(p.fullName?.[0] || 'D').toUpperCase()}
                        </div>
                        <div>
                          <div className="font-bold text-foreground">{p.fullName}</div>
                          <div className="text-xs text-muted-foreground font-mono">{p.email || 'N/A'}</div>
                          {p.licenseNumber && (
                            <div className="text-[11px] text-muted-foreground font-mono">Lic: {p.licenseNumber}</div>
                          )}
                        </div>
                      </div>
                    </td>

                    <td className="px-6 py-4">
                      <div className="font-semibold text-foreground">{p.specialization}</div>
                      <div className="text-xs text-muted-foreground">{p.experienceYears || 5} yrs exp</div>
                    </td>

                    <td className="px-6 py-4">
                      <div className="flex flex-col gap-1 text-xs">
                        <span className="font-bold text-foreground">Chat: ₹{p.chatRatePerMin}/min</span>
                        <span className="text-muted-foreground">Call: ₹{p.callRatePerMin}/min</span>
                      </div>
                    </td>

                    <td className="px-6 py-4">
                      {p.liveStatus === 'online' ? (
                        <span className="inline-flex items-center gap-1.5 px-2.5 py-0.5 rounded-full text-xs font-bold bg-emerald-500/10 text-emerald-600 dark:text-emerald-400 border border-emerald-500/20 animate-pulse">
                          <span className="h-2 w-2 rounded-full bg-emerald-500" />
                          Online
                        </span>
                      ) : (
                        <span className="inline-flex items-center gap-1.5 px-2.5 py-0.5 rounded-full text-xs font-medium text-muted-foreground bg-muted">
                          <span className="h-2 w-2 rounded-full bg-muted-foreground/50" />
                          Offline
                        </span>
                      )}
                    </td>

                    <td className="px-6 py-4">
                      {p.isApproved ? (
                        <span className="inline-flex items-center gap-1 px-2.5 py-1 rounded-full text-xs font-bold bg-emerald-500/10 text-emerald-600 border border-emerald-500/20">
                          <CheckCircle className="h-3.5 w-3.5" />
                          Approved
                        </span>
                      ) : (
                        <span className="inline-flex items-center gap-1 px-2.5 py-1 rounded-full text-xs font-bold bg-amber-500/10 text-amber-600 border border-amber-500/20">
                          <XCircle className="h-3.5 w-3.5" />
                          Pending Review
                        </span>
                      )}
                    </td>

                    <td className="px-6 py-4 text-right">
                      <div className="flex items-center justify-end gap-2">
                        {/* View Profile & Submitted Docs Button */}
                        <button
                          onClick={() => setReviewingProf(p)}
                          title="View Profile & Submitted Documents"
                          className="p-1.5 rounded-lg border border-border hover:bg-muted text-muted-foreground hover:text-foreground transition-colors"
                        >
                          <Eye className="h-4 w-4" />
                        </button>

                        {/* Edit Rates Button */}
                        <button
                          onClick={() => {
                            setEditingRatesProf(p);
                            setNewChatRate(p.chatRatePerMin);
                            setNewCallRate(p.callRatePerMin);
                            setNewVideoRate(p.videoRatePerMin);
                          }}
                          title="Edit Consultation Rates"
                          className="p-1.5 rounded-lg border border-border hover:bg-muted text-muted-foreground hover:text-foreground transition-colors"
                        >
                          <DollarSign className="h-4 w-4" />
                        </button>

                        {/* Approve / Reject Button */}
                        <button
                          disabled={approveMutation.isPending}
                          onClick={() => approveMutation.mutate({ profId: p.id || p.doctorId, isApproved: !p.isApproved })}
                          title={p.isApproved ? "Unapprove Professional" : "Approve Professional"}
                          className={`px-3 py-1.5 rounded-lg text-xs font-bold transition-all shadow-sm flex items-center gap-1 disabled:opacity-50 ${
                            p.isApproved
                              ? 'border border-rose-500/20 bg-rose-500/5 text-rose-600 hover:bg-rose-500/10'
                              : 'border border-emerald-500/30 bg-emerald-500/10 text-emerald-600 hover:bg-emerald-500/20'
                          }`}
                        >
                          {p.isApproved ? 'Unapprove' : 'Approve'}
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

      {/* Profile & KYC Documents Review Modal */}
      {reviewingProf && (
        <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/60 backdrop-blur-sm p-4 animate-in fade-in duration-200">
          <div className="w-full max-w-2xl max-h-[90vh] overflow-y-auto rounded-2xl border border-border bg-card p-6 shadow-2xl text-card-foreground">
            <div className="flex items-start justify-between gap-4 border-b border-border pb-4">
              <div className="flex items-center gap-3">
                {reviewingProf.profilePhoto ? (
                  <img
                    src={reviewingProf.profilePhoto}
                    alt={reviewingProf.fullName}
                    className="h-12 w-12 rounded-full object-cover border border-border"
                  />
                ) : (
                  <div className="h-12 w-12 rounded-full bg-primary/10 text-primary flex items-center justify-center font-bold text-lg">
                    {(reviewingProf.fullName?.[0] || 'P').toUpperCase()}
                  </div>
                )}
                <div>
                  <h3 className="text-lg font-bold">{reviewingProf.fullName}</h3>
                  <p className="text-xs text-muted-foreground font-mono">
                    {reviewingProf.email || 'N/A'} {reviewingProf.phoneNumber ? `• ${reviewingProf.phoneNumber}` : ''}
                  </p>
                </div>
              </div>
              <button
                onClick={() => setReviewingProf(null)}
                className="p-1.5 rounded-lg hover:bg-muted text-muted-foreground"
              >
                <X className="h-4 w-4" />
              </button>
            </div>

            <div className="mt-4 grid grid-cols-1 sm:grid-cols-2 gap-3 text-xs">
              <div className="p-3 rounded-xl bg-muted/40 border border-border">
                <div className="text-muted-foreground">Specialization</div>
                <div className="font-semibold text-sm mt-0.5">{reviewingProf.specialization || 'General'}</div>
              </div>
              <div className="p-3 rounded-xl bg-muted/40 border border-border">
                <div className="text-muted-foreground">Qualification & License</div>
                <div className="font-semibold text-sm mt-0.5">
                  {reviewingProf.qualification || 'N/A'} {reviewingProf.licenseNumber ? `(${reviewingProf.licenseNumber})` : ''}
                </div>
              </div>
              <div className="p-3 rounded-xl bg-muted/40 border border-border">
                <div className="text-muted-foreground">Experience & Languages</div>
                <div className="font-semibold text-sm mt-0.5">
                  {reviewingProf.experienceYears || 0} yrs • {Array.isArray(reviewingProf.languages) ? reviewingProf.languages.join(', ') : (reviewingProf.languages || 'English')}
                </div>
              </div>
              <div className="p-3 rounded-xl bg-muted/40 border border-border">
                <div className="text-muted-foreground">Consultation Rates</div>
                <div className="font-semibold text-sm mt-0.5">
                  Chat ₹{reviewingProf.chatRatePerMin} • Call ₹{reviewingProf.callRatePerMin} • Video ₹{reviewingProf.videoRatePerMin}
                </div>
              </div>
            </div>

            {reviewingProf.shortBio && (
              <div className="mt-3 p-3 rounded-xl bg-muted/40 border border-border text-xs">
                <div className="text-muted-foreground mb-1">Bio / About</div>
                <p className="text-foreground leading-relaxed">{reviewingProf.shortBio}</p>
              </div>
            )}

            <div className="mt-4">
              <h4 className="text-xs font-bold uppercase tracking-wider text-muted-foreground mb-2">
                Submitted KYC Documents
              </h4>
              <div className="space-y-2">
                {[
                  { label: 'Profile Photo', url: reviewingProf.profilePhoto },
                  { label: 'Government ID (Aadhaar / PAN / Passport)', url: reviewingProf.governmentIdUrl },
                  { label: 'Professional Degree / License Certificate', url: reviewingProf.certificateUrl },
                ].map((doc) => (
                  <div
                    key={doc.label}
                    className="flex items-center justify-between p-3 rounded-xl border border-border bg-background text-xs"
                  >
                    <div className="flex items-center gap-2 font-medium">
                      <FileText className="h-4 w-4 text-primary" />
                      <span>{doc.label}</span>
                    </div>
                    {doc.url ? (
                      <a
                        href={doc.url}
                        target="_blank"
                        rel="noopener noreferrer"
                        className="inline-flex items-center gap-1 px-2.5 py-1 rounded-lg bg-primary/10 text-primary font-semibold hover:bg-primary/20"
                      >
                        View Document <ExternalLink className="h-3 w-3" />
                      </a>
                    ) : (
                      <span className="text-muted-foreground italic">Not submitted</span>
                    )}
                  </div>
                ))}
              </div>
            </div>

            <div className="mt-6 flex items-center justify-end gap-3 border-t border-border pt-4">
              <button
                onClick={() => setReviewingProf(null)}
                className="px-4 py-2 rounded-xl border border-input text-xs font-semibold hover:bg-muted"
              >
                Close
              </button>
              <button
                disabled={approveMutation.isPending}
                onClick={() => {
                  approveMutation.mutate(
                    { profId: reviewingProf.id || reviewingProf.doctorId, isApproved: !reviewingProf.isApproved },
                    { onSuccess: () => setReviewingProf(null) }
                  );
                }}
                className={`px-4 py-2 rounded-xl text-xs font-bold shadow-sm ${
                  reviewingProf.isApproved
                    ? 'bg-rose-600 text-white hover:bg-rose-700'
                    : 'bg-emerald-600 text-white hover:bg-emerald-700'
                }`}
              >
                {reviewingProf.isApproved ? 'Unapprove Professional' : 'Approve Professional'}
              </button>
            </div>
          </div>
        </div>
      )}

      {/* Edit Rates Modal */}
      {editingRatesProf && (
        <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/60 backdrop-blur-sm p-4 animate-in fade-in duration-200">
          <div className="w-full max-w-md rounded-2xl border border-border bg-card p-6 shadow-2xl text-card-foreground">
            <h3 className="text-lg font-bold">Edit Rates for {editingRatesProf.fullName}</h3>
            <p className="text-xs text-muted-foreground mt-0.5">Update per-minute charges across consultation modes.</p>

            <div className="mt-4 space-y-3">
              <div>
                <label className="block text-xs font-semibold text-muted-foreground mb-1">Chat Rate (₹/min)</label>
                <input
                  type="number"
                  value={newChatRate}
                  onChange={(e) => setNewChatRate(e.target.value)}
                  className="w-full rounded-xl border border-input bg-background p-2.5 text-sm font-semibold"
                />
              </div>
              <div>
                <label className="block text-xs font-semibold text-muted-foreground mb-1">Call Rate (₹/min)</label>
                <input
                  type="number"
                  value={newCallRate}
                  onChange={(e) => setNewCallRate(e.target.value)}
                  className="w-full rounded-xl border border-input bg-background p-2.5 text-sm font-semibold"
                />
              </div>
              <div>
                <label className="block text-xs font-semibold text-muted-foreground mb-1">Video Rate (₹/min)</label>
                <input
                  type="number"
                  value={newVideoRate}
                  onChange={(e) => setNewVideoRate(e.target.value)}
                  className="w-full rounded-xl border border-input bg-background p-2.5 text-sm font-semibold"
                />
              </div>
            </div>

            <div className="mt-6 flex justify-end gap-3">
              <button
                onClick={() => setEditingRatesProf(null)}
                className="px-4 py-2 rounded-xl text-sm font-medium hover:bg-muted"
              >
                Cancel
              </button>
              <button
                onClick={() => {
                  updateRatesMutation.mutate({
                    profId: editingRatesProf.doctorId || editingRatesProf.id,
                    chatRate: parseFloat(newChatRate) || 15,
                    callRate: parseFloat(newCallRate) || 25,
                    videoRate: parseFloat(newVideoRate) || 35
                  });
                }}
                className="px-4 py-2 rounded-xl bg-primary text-primary-foreground text-sm font-bold shadow-md hover:bg-primary/90"
              >
                Save Rates
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
