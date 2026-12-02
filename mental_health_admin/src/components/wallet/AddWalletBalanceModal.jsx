import React, { useState } from 'react';
import { Wallet, AlertTriangle, CheckCircle, X, ShieldAlert } from 'lucide-react';
import API from '../../api/axios';
import { toast } from 'react-toastify';

export default function AddWalletBalanceModal({ isOpen, onClose, user, onCreditSuccess }) {
  const [amount, setAmount] = useState('');
  const [reason, setReason] = useState('Promotional credit');
  const [note, setNote] = useState('');
  const [isSubmitting, setIsSubmitting] = useState(false);
  const [isConfirmed, setIsConfirmed] = useState(false);

  if (!isOpen || !user) return null;

  const currentBalance = Number(user.walletBalance || user.balance || 0);
  const creditAmount = Number(amount) || 0;
  const newBalance = currentBalance + creditAmount;

  const handleSubmit = async (e) => {
    e.preventDefault();
    if (creditAmount <= 0) {
      toast.error('Please enter a valid positive amount.');
      return;
    }
    if (!isConfirmed) {
      toast.error('Please check the confirmation box to proceed.');
      return;
    }

    setIsSubmitting(true);
    try {
      const res = await API.post('/api/admin/wallet/credit', {
        userId: user.userId || user.id || user.patientId,
        amount: creditAmount,
        reason: reason,
        note: note
      });

      if (res.data.success) {
        toast.success(`Successfully credited ₹${creditAmount} to ${user.fullName || 'User'}'s wallet!`);
        if (onCreditSuccess) {
          onCreditSuccess(res.data.data);
        }
        onClose();
      } else {
        toast.error(res.data.message || 'Failed to credit wallet');
      }
    } catch (err) {
      console.error('Direct wallet credit error:', err);
      toast.error(err.response?.data?.detail || 'Failed to credit wallet balance');
    } finally {
      setIsSubmitting(false);
    }
  };

  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/60 backdrop-blur-sm p-4 animate-in fade-in duration-200">
      <div className="w-full max-w-lg rounded-2xl border border-border bg-card p-6 shadow-2xl text-card-foreground">
        <div className="flex items-center justify-between border-b pb-4">
          <div className="flex items-center gap-3">
            <div className="p-2.5 rounded-xl bg-primary/10 text-primary">
              <Wallet className="h-6 w-6" />
            </div>
            <div>
              <h2 className="text-xl font-bold">Add Wallet Balance</h2>
              <p className="text-xs text-muted-foreground">Direct manual credit without Razorpay gateway</p>
            </div>
          </div>
          <button
            onClick={onClose}
            className="rounded-lg p-1 text-muted-foreground hover:bg-muted hover:text-foreground transition-colors"
          >
            <X className="h-5 w-5" />
          </button>
        </div>

        {/* User Summary */}
        <div className="mt-4 rounded-xl bg-muted/40 p-4 border border-border/60">
          <div className="flex items-center justify-between text-sm">
            <span className="text-muted-foreground">Target User:</span>
            <span className="font-semibold text-foreground">{user.fullName || `${user.firstName || ''} ${user.lastName || ''}`}</span>
          </div>
          <div className="flex items-center justify-between text-sm mt-1">
            <span className="text-muted-foreground">Email:</span>
            <span className="font-mono text-xs text-muted-foreground">{user.email || 'N/A'}</span>
          </div>
        </div>

        {/* Balance Preview Card */}
        <div className="mt-4 grid grid-cols-2 gap-3">
          <div className="rounded-xl border border-border/70 bg-background/50 p-3.5">
            <div className="text-xs text-muted-foreground font-medium">Current Balance</div>
            <div className="text-2xl font-black text-foreground mt-0.5">₹{currentBalance.toFixed(2)}</div>
          </div>
          <div className="rounded-xl border border-emerald-500/30 bg-emerald-500/5 p-3.5">
            <div className="text-xs text-emerald-600 dark:text-emerald-400 font-medium">New Balance (After Credit)</div>
            <div className="text-2xl font-black text-emerald-600 dark:text-emerald-400 mt-0.5">
              ₹{newBalance.toFixed(2)}
            </div>
          </div>
        </div>

        <form onSubmit={handleSubmit} className="mt-5 space-y-4">
          <div>
            <label className="block text-xs font-semibold uppercase tracking-wider text-muted-foreground mb-1.5">
              Amount to Credit (₹) <span className="text-destructive">*</span>
            </label>
            <div className="relative">
              <span className="absolute left-3.5 top-2.5 text-muted-foreground font-bold">₹</span>
              <input
                type="number"
                min="1"
                step="1"
                required
                value={amount}
                onChange={(e) => setAmount(e.target.value)}
                placeholder="500"
                className="w-full rounded-xl border border-input bg-background pl-8 pr-4 py-2.5 text-sm font-semibold focus:outline-none focus:ring-2 focus:ring-primary"
              />
            </div>
          </div>

          <div>
            <label className="block text-xs font-semibold uppercase tracking-wider text-muted-foreground mb-1.5">
              Mandatory Reason <span className="text-destructive">*</span>
            </label>
            <select
              value={reason}
              onChange={(e) => setReason(e.target.value)}
              className="w-full rounded-xl border border-input bg-background px-3.5 py-2.5 text-sm font-medium focus:outline-none focus:ring-2 focus:ring-primary"
            >
              <option value="Promotional credit">Promotional credit</option>
              <option value="Refund adjustment">Refund adjustment</option>
              <option value="Support compensation">Support compensation</option>
              <option value="Manual correction">Manual correction</option>
              <option value="Other">Other</option>
            </select>
          </div>

          <div>
            <label className="block text-xs font-semibold uppercase tracking-wider text-muted-foreground mb-1.5">
              Admin Reference Note (Optional)
            </label>
            <textarea
              rows={2}
              value={note}
              onChange={(e) => setNote(e.target.value)}
              placeholder="e.g. Ticket #4928 compensation approved by Support Lead"
              className="w-full rounded-xl border border-input bg-background p-3 text-sm focus:outline-none focus:ring-2 focus:ring-primary"
            />
          </div>

          {/* Audit Notice */}
          <div className="rounded-xl border border-amber-500/30 bg-amber-500/10 p-3 text-xs text-amber-700 dark:text-amber-300 flex items-start gap-2.5">
            <ShieldAlert className="h-4 w-4 shrink-0 mt-0.5" />
            <div>
              <p className="font-semibold">Authoritative Ledger & Audit Trail Action</p>
              <p className="mt-0.5 text-amber-600/90 dark:text-amber-300/90">
                This will manually credit ₹{creditAmount || 0} to the user's virtual wallet without Razorpay. An immutable ledger entry and administrative audit log will be created.
              </p>
            </div>
          </div>

          {/* Mandatory Checkbox */}
          <label className="flex items-center gap-2.5 cursor-pointer text-xs font-medium text-foreground">
            <input
              type="checkbox"
              checked={isConfirmed}
              onChange={(e) => setIsConfirmed(e.target.checked)}
              className="h-4 w-4 rounded border-input text-primary focus:ring-primary"
            />
            <span>I confirm this direct wallet credit and assume administrative responsibility.</span>
          </label>

          <div className="flex justify-end gap-3 pt-3 border-t">
            <button
              type="button"
              onClick={onClose}
              disabled={isSubmitting}
              className="px-4 py-2 rounded-xl text-sm font-medium text-muted-foreground hover:bg-muted transition-colors"
            >
              Cancel
            </button>
            <button
              type="submit"
              disabled={isSubmitting || creditAmount <= 0 || !isConfirmed}
              className="px-5 py-2 rounded-xl text-sm font-bold bg-primary text-primary-foreground hover:bg-primary/90 disabled:opacity-50 transition-all shadow-md flex items-center gap-2"
            >
              {isSubmitting ? (
                <>Processing...</>
              ) : (
                <>
                  <CheckCircle className="h-4 w-4" />
                  Confirm Credit ₹{creditAmount || 0}
                </>
              )}
            </button>
          </div>
        </form>
      </div>
    </div>
  );
}
