"use client";

import React from 'react';
import Link from 'next/link';
import { Button } from '@/components/ui/Button';

export default function CorporateWellnessPage() {
  return (
    <div className="min-h-screen pt-32 pb-24 px-6 lg:px-12">
      <div className="max-w-4xl mx-auto space-y-6 text-center">
        <h1 className="text-4xl md:text-5xl font-heading font-bold text-foreground">Corporate Mental Wellness</h1>
        <p className="text-lg text-muted-foreground">
          Confidential 24/7 access to psychologists, counselors, and burnout recovery programs tailored for modern teams.
        </p>
        <div className="pt-4 flex justify-center gap-4">
          <Link href="/enterprise"><Button variant="primary">Explore Enterprise</Button></Link>
          <Link href="/roi-calculator"><Button variant="outline">Calculate ROI</Button></Link>
        </div>
      </div>
    </div>
  );
}
