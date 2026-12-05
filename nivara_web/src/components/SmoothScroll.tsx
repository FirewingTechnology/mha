"use client";

import { ReactLenis } from "@studio-freight/react-lenis";
import type { ComponentProps } from "react";

export function SmoothScroll({ children }: { children: React.ReactNode }) {
  return (
    <ReactLenis root options={{ lerp: 0.1, duration: 1.5, smoothWheel: true }}>
      {children as ComponentProps<typeof ReactLenis>["children"]}
    </ReactLenis>
  );
}
