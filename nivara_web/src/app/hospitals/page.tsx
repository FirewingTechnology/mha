"use client";

import React from 'react';
import Link from 'next/link';
import { Button } from '@/components/ui/Button';

export default function HospitalsPage() {
  return (
    <div className="min-h-screen pt-32 pb-24 px-6 lg:px-12">
      <div className="max-w-4xl mx-auto space-y-6 text-center">
        <h1 className="text-4xl md:text-5xl font-heading font-bold text-foreground">NIVARA for Hospitals &amp; Clinics</h1>
        <p className="text-lg text-muted-foreground">
          Extend outpatient psychiatric and counseling care with verified telehealth workflows, scheduling, and secure digital records.
        </p>
        <div className="pt-4">
          <Link href="/contact">
            <Button variant="primary">Partner With Us</Button>
          </Link>
        </div>
      </div>
    </div>
  );
}
