import React from 'react';
import Link from 'next/link';

export default function PrivacyPolicyPage() {
  return (
    <div className="min-h-screen pt-32 pb-24 px-6 lg:px-12">
      <div className="max-w-4xl mx-auto space-y-8">
        <div className="p-4 rounded-2xl bg-amber-500/10 border border-amber-500/30 text-amber-300 text-sm">
          <strong>DRAFT — PENDING LEGAL &amp; OWNER REVIEW:</strong> This draft summary is provided for staging review and must be approved by qualified DPDP/clinical legal counsel before production launch.
        </div>
        <h1 className="text-4xl font-heading font-bold text-foreground">Privacy Policy (Draft)</h1>
        <p className="text-muted-foreground leading-relaxed">
          NIVARA is committed to protecting personal and health-related information in accordance with applicable Indian data protection standards (including the Digital Personal Data Protection Act, 2023).
        </p>
        <section className="space-y-3">
          <h2 className="text-xl font-semibold text-foreground">1. Information We Process</h2>
          <p className="text-muted-foreground">Account profile details, appointment metadata, encrypted session tokens, and payment transaction references processed via authorized payment gateways.</p>
        </section>
        <section className="space-y-3">
          <h2 className="text-xl font-semibold text-foreground">2. Confidentiality &amp; Security</h2>
          <p className="text-muted-foreground">Sensitive fields are protected using transport encryption (TLS) and server-side cryptographic controls. Contact <Link href="/contact" className="text-brand-secondary underline">support@nivara.care</Link> for data requests.</p>
        </section>
      </div>
    </div>
  );
}
