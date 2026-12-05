"use client";

import React, { useState, useEffect } from 'react';
import { motion, AnimatePresence } from 'framer-motion';
import { Search, ChevronRight, User, Briefcase, Activity, ShieldCheck, HeartPulse, BookOpen, Globe2, Building2 } from 'lucide-react';
import { useRouter } from 'next/navigation';

type CommandItem = {
  title: string;
  href: string;
  icon: React.ComponentType<{ className?: string }>;
  category: string;
};

const commands: CommandItem[] = [
  { title: "Home", href: "/", icon: Globe2, category: "Pages" },
  { title: "Discover Experts", href: "/experts", icon: Search, category: "Platform" },
  { title: "For Users", href: "/users", icon: User, category: "Platform" },
  { title: "Become an Expert", href: "/become-expert", icon: Briefcase, category: "Platform" },
  { title: "Enterprise Solutions", href: "/enterprise", icon: Building2, category: "Platform" },
  { title: "Mental Health Library", href: "/mental-health", icon: BookOpen, category: "Resources" },
  { title: "Communities", href: "/communities", icon: HeartPulse, category: "Resources" },
  { title: "Trust Center", href: "/trust", icon: ShieldCheck, category: "Legal" },
  { title: "Status Dashboard", href: "/status", icon: Activity, category: "System" },
  // Phase 4 Additions
  { title: "Investor Relations", href: "/investors", icon: Briefcase, category: "Corporate" },
  { title: "FAQ", href: "/faq", icon: BookOpen, category: "Support" },
  { title: "Media Center", href: "/media", icon: Globe2, category: "Corporate" },
  { title: "Press Kit", href: "/press", icon: BookOpen, category: "Corporate" },
  { title: "Product Tour", href: "/product-tour", icon: Activity, category: "Demos" },
  { title: "Expert Dashboard Demo", href: "/expert-demo", icon: User, category: "Demos" },
  { title: "Admin Dashboard Demo", href: "/admin-demo", icon: ShieldCheck, category: "Demos" },
  { title: "Wellness Assessments", href: "/assessments", icon: HeartPulse, category: "Assessments" },
  { title: "Stress & Burnout Test", href: "/assessments", icon: Activity, category: "Assessments" },
];

export function CommandPalette() {
  const [open, setOpen] = useState(false);
  const [search, setSearch] = useState('');
  const router = useRouter();

  useEffect(() => {
    const down = (e: KeyboardEvent) => {
      if (e.key === 'k' && (e.metaKey || e.ctrlKey)) {
        e.preventDefault();
        setOpen((open) => !open);
      }
      if (e.key === 'Escape') {
        setOpen(false);
      }
    };

    document.addEventListener('keydown', down);
    return () => document.removeEventListener('keydown', down);
  }, []);

  const filteredCommands = commands.filter((command) =>
    command.title.toLowerCase().includes(search.toLowerCase()) || 
    command.category.toLowerCase().includes(search.toLowerCase())
  );

  const handleSelect = (href: string) => {
    setOpen(false);
    setSearch('');
    router.push(href);
  };

  return (
    <>
      <AnimatePresence>
        {open && (
          <div className="fixed inset-0 z-[100] flex items-start justify-center pt-32 px-4">
            <motion.div
              initial={{ opacity: 0 }}
              animate={{ opacity: 1 }}
              exit={{ opacity: 0 }}
              onClick={() => setOpen(false)}
              className="absolute inset-0 bg-background/60 backdrop-blur-sm"
            />
            
            <motion.div
              initial={{ opacity: 0, scale: 0.95, y: -20 }}
              animate={{ opacity: 1, scale: 1, y: 0 }}
              exit={{ opacity: 0, scale: 0.95, y: -20 }}
              transition={{ duration: 0.2, ease: "easeOut" }}
              className="relative w-full max-w-2xl bg-[#0a0a14] border border-foreground/10 rounded-2xl shadow-2xl overflow-hidden"
            >
              <div className="flex items-center px-4 border-b border-foreground/10">
                <Search className="w-5 h-5 text-muted-foreground" />
                <input
                  autoFocus
                  placeholder="Type a command or search..."
                  value={search}
                  onChange={(e) => setSearch(e.target.value)}
                  className="w-full bg-transparent border-none text-foreground px-4 py-4 focus:outline-none placeholder:text-muted-foreground"
                />
                <div className="text-xs text-muted-foreground bg-foreground/5 px-2 py-1 rounded border border-foreground/10">ESC</div>
              </div>

              <div className="max-h-[60vh] overflow-y-auto p-2">
                {filteredCommands.length === 0 ? (
                  <div className="p-8 text-center text-muted-foreground">
                    No results found for &ldquo;{search}&rdquo;
                  </div>
                ) : (
                  <div className="space-y-1">
                    {filteredCommands.map((command, idx) => (
                      <button
                        key={idx}
                        onClick={() => handleSelect(command.href)}
                        className="w-full flex items-center justify-between p-3 rounded-xl hover:bg-brand-secondary/20 hover:text-brand-accent text-secondary-foreground transition-colors group"
                      >
                        <div className="flex items-center gap-3">
                          <command.icon className="w-4 h-4 opacity-50 group-hover:opacity-100 group-hover:text-brand-accent transition-colors" />
                          <span className="font-medium">{command.title}</span>
                          <span className="text-xs px-2 py-0.5 rounded-full bg-foreground/5 text-muted-foreground">{command.category}</span>
                        </div>
                        <ChevronRight className="w-4 h-4 opacity-0 group-hover:opacity-100 transition-opacity" />
                      </button>
                    ))}
                  </div>
                )}
              </div>
              
              <div className="p-3 border-t border-foreground/10 bg-background/20 text-xs text-muted-foreground flex justify-between">
                <div className="flex gap-4">
                  <span><kbd className="font-mono bg-foreground/10 px-1 rounded">↑</kbd> <kbd className="font-mono bg-foreground/10 px-1 rounded">↓</kbd> to navigate</span>
                  <span><kbd className="font-mono bg-foreground/10 px-1 rounded">Enter</kbd> to select</span>
                </div>
                <div>NIVARA OS v3.0</div>
              </div>
            </motion.div>
          </div>
        )}
      </AnimatePresence>
    </>
  );
}
