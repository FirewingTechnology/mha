import type { Metadata } from "next";
import { Inter, Outfit } from "next/font/google";
import "./globals.css";
import SmoothScrollProvider from "@/components/providers/SmoothScrollProvider";
import { ThemeProvider } from "@/components/ThemeProvider";
import { Navbar } from "@/components/navigation/Navbar";
import { AIAssistant } from "@/components/ui/AIAssistant";
import { CommandPalette } from "@/components/CommandPalette";
import { HealingSoundscape } from "@/components/widgets/HealingSoundscape";
import { Footer } from "@/components/navigation/Footer";

const inter = Inter({ subsets: ["latin"], variable: "--font-sans" });
const outfit = Outfit({ subsets: ["latin"], variable: "--font-heading" });

export const metadata: Metadata = {
  title: "NIVARA | Live Human Expertise Marketplace",
  description: "Talk. Heal. Grow. India's Next-Generation Live Human Expertise Marketplace.",
  manifest: "/manifest.json",
  openGraph: {
    title: "NIVARA | Live Human Expertise Marketplace",
    description: "Talk. Heal. Grow. India's Next-Generation Live Human Expertise Marketplace.",
    type: "website",
    siteName: "NIVARA",
  },
};

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <html lang="en" suppressHydrationWarning>
      <body className={`${inter.variable} ${outfit.variable} antialiased`} suppressHydrationWarning>
        <ThemeProvider attribute="class" defaultTheme="dark" enableSystem>
          <SmoothScrollProvider>
            <Navbar />
            <main className="min-h-screen">
              {children}
            </main>
            
            <AIAssistant />
            <Footer />
            <CommandPalette />
            <HealingSoundscape />
            
            {/* SEO Structured Data */}
            <script
              type="application/ld+json"
              dangerouslySetInnerHTML={{
                __html: JSON.stringify({
                  "@context": "https://schema.org",
                  "@type": "MedicalOrganization",
                  "name": "NIVARA",
                  "url": "https://nivara.in",
                  "logo": "https://nivara.in/nivara-logo.png",
                  "description": "India's Next-Generation Live Human Expertise Marketplace.",
                  "sameAs": [
                    "https://twitter.com/nivara"
                  ]
                })
              }}
            />
          </SmoothScrollProvider>
        </ThemeProvider>
      </body>
    </html>
  );
}
