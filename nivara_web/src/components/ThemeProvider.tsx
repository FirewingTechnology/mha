"use client";

import * as React from "react";
import { ThemeProvider as NextThemesProvider } from "next-themes";
import type { ThemeProviderProps } from "next-themes";

export type BrandThemeId = "default" | "violet" | "lotus" | "amber" | "teal";

export interface BrandThemeOption {
  id: BrandThemeId;
  label: string;
  source: string;
  primary: string;
  secondary: string;
  accent: string;
}

export const BRAND_THEMES: BrandThemeOption[] = [
  {
    id: "default",
    label: "Emerald (Default)",
    source: "Current theme",
    primary: "#1C3B30",
    secondary: "#2E7D63",
    accent: "#5E81AC",
  },
  {
    id: "violet",
    label: "Royal Violet",
    source: "NIVARA wordmark",
    primary: "#4B1D95",
    secondary: "#7C3AED",
    accent: "#A855F7",
  },
  {
    id: "lotus",
    label: "Lotus Blossom",
    source: "Pink petals & Connect",
    primary: "#9D174D",
    secondary: "#EC4899",
    accent: "#F472B6",
  },
  {
    id: "amber",
    label: "Sunlit Amber",
    source: "Halo, leaf & Thrive",
    primary: "#B45309",
    secondary: "#F59E0B",
    accent: "#FB923C",
  },
  {
    id: "teal",
    label: "Teal Leaf",
    source: "Teal petal & Heal",
    primary: "#0F766E",
    secondary: "#14B8A6",
    accent: "#38BDF8",
  },
];

interface BrandThemeContextValue {
  brandTheme: BrandThemeId;
  setBrandTheme: (id: BrandThemeId) => void;
}

const BrandThemeContext = React.createContext<BrandThemeContextValue>({
  brandTheme: "default",
  setBrandTheme: () => {},
});

export function useBrandTheme() {
  return React.useContext(BrandThemeContext);
}

const STORAGE_KEY = "nivara-brand-theme";

export function ThemeProvider({ children, ...props }: ThemeProviderProps) {
  const [brandTheme, setBrandThemeState] = React.useState<BrandThemeId>("default");

  React.useEffect(() => {
    const timer = window.setTimeout(() => {
      try {
        const saved = localStorage.getItem(STORAGE_KEY) as BrandThemeId | null;
        if (saved && BRAND_THEMES.some((t) => t.id === saved)) {
          setBrandThemeState(saved);
          document.documentElement.setAttribute("data-brand-theme", saved);
        }
      } catch {
        // Ignore storage errors
      }
    }, 0);
    return () => window.clearTimeout(timer);
  }, []);

  const setBrandTheme = React.useCallback((id: BrandThemeId) => {
    setBrandThemeState(id);
    if (id === "default") {
      document.documentElement.removeAttribute("data-brand-theme");
    } else {
      document.documentElement.setAttribute("data-brand-theme", id);
    }
    try {
      localStorage.setItem(STORAGE_KEY, id);
    } catch {
      // Ignore storage errors
    }
  }, []);

  return (
    <BrandThemeContext.Provider value={{ brandTheme, setBrandTheme }}>
      <NextThemesProvider {...props}>{children}</NextThemesProvider>
    </BrandThemeContext.Provider>
  );
}
