"use client";

import { ReactLenis } from '@studio-freight/react-lenis';
import type { ComponentProps, ReactNode } from 'react';

export default function SmoothScrollProvider({ children }: { children: ReactNode }) {
  return (
    <ReactLenis root options={{ lerp: 0.05, duration: 1.5, smoothWheel: true }}>
      {children as ComponentProps<typeof ReactLenis>['children']}
    </ReactLenis>
  );
}
