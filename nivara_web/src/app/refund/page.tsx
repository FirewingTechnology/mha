import React from 'react';
import Link from 'next/link';

export default function RefundPolicyPage() {
  return (
    <div className="min-h-screen pt-32 pb-24 px-6 lg:px-12">
      <div className="max-w-4xl mx-auto space-y-8">
        <div className="p-4 rounded-2xl bg-amber-500/10 border border-amber-500/30 text-amber-300 text-sm">
          <strong>DRAFT — PENDING LEGAL &amp; OWNER REVIEW:</strong> This draft refund policy is provided for staging review and requires owner/legal approval before production.
        </div>
        <h1 className="text-4xl font-heading font-bold text-foreground">Refund Policy (Draft)</h1>
        <p className="text-muted-foreground leading-relaxed">
          Unused wallet holds are automatically released when a session fails to connect. Verified billing discrepancies are reviewed by NIVARA administrators and processed back to the original payment method.
        </p>
        <p className="text-muted-foreground">
          For assistance with a transaction, please reach out via our <Link href="/contact" className="text-brand-secondary underline">Contact page</Link>.
        </p>
      </div>
    </div>
  );
}
