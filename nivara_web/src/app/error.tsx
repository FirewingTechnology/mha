"use client";

import React from 'react';
import { Button } from '@/components/ui/Button';

export default function GlobalError({
  error,
  reset,
}: {
  error: Error & { digest?: string };
  reset: () => void;
}) {
  return (
    <div className="min-h-screen flex flex-col items-center justify-center px-6 text-center gap-4">
      <h2 className="text-2xl font-bold text-foreground">Something went wrong</h2>
      <p className="text-sm text-muted-foreground max-w-md">{error.message || 'An unexpected error occurred.'}</p>
      <Button variant="primary" onClick={() => reset()}>
        Try again
      </Button>
    </div>
  );
}
