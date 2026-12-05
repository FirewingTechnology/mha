import React from 'react';
import Link from 'next/link';

export default function TermsPage() {
  return (
    <div className="min-h-screen pt-32 pb-24 px-6 lg:px-12">
      <div className="max-w-4xl mx-auto space-y-8">
        <div className="p-4 rounded-2xl bg-amber-500/10 border border-amber-500/30 text-amber-300 text-sm">
          <strong>DRAFT — PENDING LEGAL &amp; OWNER REVIEW:</strong> This draft terms outline is provided for staging review and requires legal sign-off prior to production.
        </div>
        <h1 className="text-4xl font-heading font-bold text-foreground">Terms of Service (Draft)</h1>
        <p className="text-muted-foreground leading-relaxed">
          NIVARA connects users with independent mental health professionals, counselors, and wellness coaches. NIVARA does not replace emergency medical care.
        </p>
        <section className="space-y-3">
          <h2 className="text-xl font-semibold text-foreground">1. Emergency Disclaimer</h2>
          <p className="text-muted-foreground">If you are in immediate crisis or danger, please contact your local emergency services or national crisis helpline immediately.</p>
        </section>
        <section className="space-y-3">
          <h2 className="text-xl font-semibold text-foreground">2. Consultations &amp; Wallet Billing</h2>
          <p className="text-muted-foreground">Live consultations are billed per minute from your NIVARA wallet balance. Review our <Link href="/refund" className="text-brand-secondary underline">Refund Policy</Link> for cancellation terms.</p>
        </section>
      </div>
    </div>
  );
}
