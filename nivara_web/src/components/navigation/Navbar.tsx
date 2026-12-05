"use client";

import React, { useState, useEffect } from 'react';
import { motion, useScroll, useMotionValueEvent, AnimatePresence } from 'framer-motion';
import { Button } from '../ui/Button';
import Link from 'next/link';
import { Search, Globe, Menu, X, ChevronDown, User, HeartPulse, LogIn, Sun, Moon, Palette, Check } from 'lucide-react';
import { useTheme } from 'next-themes';
import { BRAND_THEMES, useBrandTheme } from '../ThemeProvider';

const megaMenuData = {
  platform: [
    { title: "For Users", desc: "Find experts and start healing", href: "/users" },
    { title: "For Experts", desc: "Join our network and grow", href: "/become-expert" },
    { title: "Enterprise", desc: "Solutions for organizations", href: "/enterprise" },
    { title: "Investors", desc: "Financials & Roadmap", href: "/investors" },
  ],
  categories: [
    { title: "Psychiatrists", href: "/categories/psychiatrist" },
    { title: "Counselors", href: "/categories/counselor" },
    { title: "Mentors", href: "/categories/mentor" },
    { title: "Coaches", href: "/categories/business-coach" },
  ],
  resources: [
    { title: "Mental Health Library", href: "/mental-health" },
    { title: "Communities", href: "/communities" },
    { title: "Courses", href: "/courses" },
    { title: "Blog", href: "/blog" },
  ]
};

export function Navbar() {
  const { scrollY } = useScroll();
  const [hidden, setHidden] = useState(false);
  const [scrolled, setScrolled] = useState(false);
  
  const [activeMenu, setActiveMenu] = useState<string | null>(null);
  const [mobileMenuOpen, setMobileMenuOpen] = useState(false);
  
  const { theme, setTheme } = useTheme();
  const { brandTheme, setBrandTheme } = useBrandTheme();
  const [mounted, setMounted] = useState(false);
  const [language, setLanguage] = useState('English (US)');

  useEffect(() => {
    const t = window.setTimeout(() => setMounted(true), 0);
    return () => window.clearTimeout(t);
  }, []);

  useMotionValueEvent(scrollY, "change", (latest) => {
    const previous = scrollY.getPrevious() ?? 0;
    if (latest > previous && latest > 150) {
      setHidden(true);
      setActiveMenu(null);
    } else {
      setHidden(false);
    }
    setScrolled(latest > 50);
  });

  // Handle escape key to close menus
  useEffect(() => {
    const handleEsc = (e: KeyboardEvent) => {
      if (e.key === 'Escape') {
        setActiveMenu(null);
        setMobileMenuOpen(false);
      }
    };
    window.addEventListener('keydown', handleEsc);
    return () => window.removeEventListener('keydown', handleEsc);
  }, []);

  if (!mounted) {
    return (
      <header className="fixed top-0 inset-x-0 z-50 py-6">
        <div className="container mx-auto px-6 lg:px-12">
          <div className="relative flex items-center justify-between rounded-full px-6 py-3 bg-white/90 dark:bg-[#112019]/90 backdrop-blur-xl border border-emerald-900/10 dark:border-emerald-500/20 shadow-[0_8px_30px_rgba(16,185,129,0.08)] dark:shadow-[0_12px_36px_rgba(0,0,0,0.5)]">
            <Link href="/" className="flex items-center gap-3">
              <img
                src="/nivara-logo.png"
                alt="NIVARA — Your Mental Wellness Companion"
                className="h-9 sm:h-10 w-auto object-contain dark:bg-white/95 dark:px-2.5 dark:py-1 dark:rounded-xl"
              />
            </Link>
            <div className="hidden lg:flex items-center gap-4 text-sm font-medium text-foreground/80">
              <span className="px-3 py-1">Home</span>
              <span className="px-3 py-1">Discover Experts</span>
              <span className="px-3 py-1">Platform</span>
              <span className="px-3 py-1">Resources</span>
              <span className="px-3 py-1">Pricing</span>
            </div>
          </div>
        </div>
      </header>
    );
  }

  return (
    <motion.header
      variants={{ visible: { y: 0 }, hidden: { y: "-100%" } }}
      animate={hidden ? "hidden" : "visible"}
      transition={{ duration: 0.35, ease: "easeInOut" }}
      className={`fixed top-0 inset-x-0 z-50 transition-all duration-300 ${scrolled ? "py-4" : "py-6"}`}
    >
      <div className="container mx-auto px-6 lg:px-12">
        <div className="relative flex items-center justify-between rounded-full transition-all duration-300 px-6 py-3 bg-white/90 dark:bg-[#112019]/90 backdrop-blur-xl border border-emerald-900/10 dark:border-emerald-500/20 shadow-[0_8px_30px_rgba(16,185,129,0.08)] dark:shadow-[0_12px_36px_rgba(0,0,0,0.5)]">
          
          {/* Logo */}
          <Link href="/" className="flex items-center gap-3 group z-20">
            <img
              src="/nivara-logo.png"
              alt="NIVARA — Your Mental Wellness Companion"
              className="h-9 sm:h-10 w-auto object-contain group-hover:scale-[1.02] transition-transform dark:bg-white/95 dark:px-2.5 dark:py-1 dark:rounded-xl"
            />
          </Link>

          {/* Desktop Nav */}
          <nav className="hidden lg:flex items-center gap-1 z-20">
            <Link href="/" className="px-4 py-2 text-sm font-medium text-foreground/80 hover:text-brand-secondary transition-colors rounded-full hover:bg-emerald-500/10">
              Home
            </Link>
            <Link href="/experts" className="px-4 py-2 text-sm font-medium text-foreground/80 hover:text-brand-secondary transition-colors rounded-full hover:bg-emerald-500/10">
              Discover Experts
            </Link>
            
            {/* Platform Dropdown */}
            <div className="relative group" onMouseEnter={() => setActiveMenu('platform')} onMouseLeave={() => setActiveMenu(null)}>
              <button suppressHydrationWarning className={`px-4 py-2 text-sm font-medium flex items-center gap-1 rounded-full transition-colors ${activeMenu === 'platform' ? 'text-brand-secondary bg-emerald-500/10' : 'text-foreground/80 hover:text-brand-secondary hover:bg-emerald-500/10'}`}>
                Platform <ChevronDown className="w-3 h-3" />
              </button>
              
              <AnimatePresence>
                {activeMenu === 'platform' && (
                  <motion.div
                    initial={{ opacity: 0, y: 10, scale: 0.95 }}
                    animate={{ opacity: 1, y: 0, scale: 1 }}
                    exit={{ opacity: 0, y: 10, scale: 0.95 }}
                    transition={{ duration: 0.2 }}
                    className="absolute top-full left-0 mt-4 w-[600px] glass-panel rounded-2xl p-6 grid grid-cols-2 gap-8 before:absolute before:-top-4 before:left-0 before:w-full before:h-4"
                  >
                    <div>
                      <h4 className="text-xs font-bold text-muted-foreground uppercase tracking-wider mb-4">Solutions</h4>
                      <div className="space-y-4">
                        {megaMenuData.platform.map((item, i) => (
                          <Link key={i} href={item.href} className="block group/item">
                            <h5 className="text-foreground font-medium group-hover/item:text-brand-accent transition-colors">{item.title}</h5>
                            <p className="text-xs text-muted-foreground mt-1">{item.desc}</p>
                          </Link>
                        ))}
                      </div>
                    </div>
                    <div>
                      <h4 className="text-xs font-bold text-muted-foreground uppercase tracking-wider mb-4">Featured</h4>
                      <div className="rounded-xl overflow-hidden relative aspect-video group/feature cursor-pointer">
                        <img src="https://images.unsplash.com/photo-1573497019940-1c28c88b4f3e?q=80&w=400&auto=format&fit=crop" alt="Enterprise" className="w-full h-full object-cover group-hover/feature:scale-105 transition-transform duration-500" />
                        <div className="absolute inset-0 bg-gradient-to-t from-black/80 to-transparent p-4 flex flex-col justify-end">
                          <p className="text-foreground font-bold text-sm">NIVARA for Enterprise</p>
                          <p className="text-brand-accent text-xs">Transform your workforce</p>
                        </div>
                      </div>
                    </div>
                  </motion.div>
                )}
              </AnimatePresence>
            </div>

            {/* Resources Dropdown */}
            <div className="relative group" onMouseEnter={() => setActiveMenu('resources')} onMouseLeave={() => setActiveMenu(null)}>
              <button suppressHydrationWarning className={`px-4 py-2 text-sm font-medium flex items-center gap-1 rounded-full transition-colors ${activeMenu === 'resources' ? 'text-brand-secondary bg-emerald-500/10' : 'text-foreground/80 hover:text-brand-secondary hover:bg-emerald-500/10'}`}>
                Resources <ChevronDown className="w-3 h-3" />
              </button>
              
              <AnimatePresence>
                {activeMenu === 'resources' && (
                  <motion.div
                    initial={{ opacity: 0, y: 10, scale: 0.95 }}
                    animate={{ opacity: 1, y: 0, scale: 1 }}
                    exit={{ opacity: 0, y: 10, scale: 0.95 }}
                    transition={{ duration: 0.2 }}
                    className="absolute top-full -left-20 mt-4 w-[400px] glass-panel rounded-2xl p-6 before:absolute before:-top-4 before:left-0 before:w-full before:h-4"
                  >
                    <div className="grid grid-cols-2 gap-6">
                      <div>
                        <h4 className="text-xs font-bold text-muted-foreground uppercase tracking-wider mb-4">Explore</h4>
                        <div className="space-y-3">
                          {megaMenuData.resources.map((item, i) => (
                            <Link key={i} href={item.href} className="block text-sm text-foreground/80 hover:text-brand-secondary hover:translate-x-1 transition-all">
                              {item.title}
                            </Link>
                          ))}
                        </div>
                      </div>
                      <div>
                        <h4 className="text-xs font-bold text-muted-foreground uppercase tracking-wider mb-4">Categories</h4>
                        <div className="space-y-3">
                          {megaMenuData.categories.map((item, i) => (
                            <Link key={i} href={item.href} className="block text-sm text-foreground/80 hover:text-brand-secondary hover:translate-x-1 transition-all">
                              {item.title}
                            </Link>
                          ))}
                        </div>
                      </div>
                    </div>
                  </motion.div>
                )}
              </AnimatePresence>
            </div>
            
            <Link href="/pricing" className="px-4 py-2 text-sm font-medium text-foreground/80 hover:text-brand-secondary transition-colors rounded-full hover:bg-emerald-500/10">
              Pricing
            </Link>
          </nav>

          {/* Desktop Actions */}
          <div className="hidden lg:flex items-center gap-2 z-20">
            <button suppressHydrationWarning className="text-foreground/75 hover:text-brand-secondary transition-colors p-2 rounded-full hover:bg-emerald-500/10" aria-label="Search">
              <Search className="w-5 h-5" />
            </button>
            <div className="relative group">
              <button suppressHydrationWarning className="text-foreground/75 hover:text-brand-secondary transition-colors p-2 rounded-full hover:bg-emerald-500/10 flex items-center gap-1" aria-label="Select Language">
                <Globe className="w-5 h-5" />
                <span className="text-xs hidden xl:block font-medium">{language.split(' ')[0]}</span>
              </button>
              <div className="absolute top-full right-0 mt-2 w-48 glass-panel rounded-xl p-2 opacity-0 invisible group-hover:opacity-100 group-hover:visible transition-all duration-200 shadow-xl border border-foreground/10 before:absolute before:-top-2 before:right-0 before:w-full before:h-2">
                {['English (US)', 'Hindi (India)', 'Spanish (ES)'].map((lang) => (
                  <button 
                    suppressHydrationWarning
                    key={lang}
                    onClick={() => setLanguage(lang)}
                    className={`w-full text-left px-3 py-2 text-sm rounded-lg flex items-center justify-between transition-colors mt-1 ${language === lang ? 'text-brand-secondary bg-emerald-500/10 font-medium' : 'text-foreground/75 hover:text-brand-secondary hover:bg-emerald-500/10'}`}
                  >
                    {lang}
                    {language === lang && <span className="w-2 h-2 rounded-full bg-brand-secondary"></span>}
                  </button>
                ))}
              </div>
            </div>
            
            {/* Brand Color Theme Switcher (Logo Colors) */}
            <div className="relative group">
              <button
                suppressHydrationWarning
                className="text-foreground/75 hover:text-brand-secondary transition-colors p-2 rounded-full hover:bg-foreground/5 flex items-center gap-1.5"
                aria-label="Change Brand Color Theme"
                title="Logo Color Themes"
              >
                <Palette className="w-5 h-5" />
                <span
                  className="w-2.5 h-2.5 rounded-full border border-foreground/20"
                  style={{
                    backgroundColor:
                      BRAND_THEMES.find((t) => t.id === brandTheme)?.secondary || '#2E7D63',
                  }}
                />
              </button>
              <div className="absolute top-full right-0 mt-2 w-60 bg-card/95 backdrop-blur-xl rounded-xl p-2 opacity-0 invisible group-hover:opacity-100 group-hover:visible transition-all duration-200 shadow-2xl border border-border before:absolute before:-top-2 before:right-0 before:w-full before:h-2 z-50">
                <div className="px-3 py-1.5 text-[11px] font-bold uppercase tracking-wider text-muted-foreground">
                  Logo Color Theme
                </div>
                {BRAND_THEMES.map((t) => (
                  <button
                    suppressHydrationWarning
                    key={t.id}
                    onClick={() => setBrandTheme(t.id)}
                    className={`w-full text-left px-3 py-2 text-sm rounded-lg flex items-center justify-between transition-colors mt-0.5 ${
                      brandTheme === t.id
                        ? 'bg-foreground/10 text-foreground font-medium'
                        : 'text-foreground/80 hover:bg-foreground/5'
                    }`}
                  >
                    <div className="flex items-center gap-2.5">
                      <span
                        className="w-3.5 h-3.5 rounded-full shrink-0 border border-white/20"
                        style={{
                          background: `linear-gradient(135deg, ${t.primary}, ${t.secondary})`,
                        }}
                      />
                      <div>
                        <div className="leading-tight">{t.label}</div>
                        <div className="text-[10px] text-muted-foreground">{t.source}</div>
                      </div>
                    </div>
                    {brandTheme === t.id && <Check className="w-4 h-4 text-brand-secondary shrink-0" />}
                  </button>
                ))}
              </div>
            </div>

            {/* Theme Toggle */}
            <button
              suppressHydrationWarning
              onClick={() => setTheme(theme === 'dark' ? 'light' : 'dark')}
              className="text-foreground/75 hover:text-brand-secondary transition-colors p-2 rounded-full hover:bg-emerald-500/10"
              aria-label="Toggle Theme"
            >
              {mounted && theme === 'dark' ? <Sun className="w-5 h-5 text-amber-400" /> : <Moon className="w-5 h-5 text-emerald-700" />}
            </button>

            <div className="w-px h-6 bg-border mx-1"></div>
            <Link href="/become-expert">
              <Button variant="primary" size="sm" className="ml-2 font-medium">
                Apply as Expert
              </Button>
            </Link>
          </div>

          {/* Mobile Menu Toggle */}
          <button 
            suppressHydrationWarning
            className="lg:hidden z-50 p-2 text-foreground"
            onClick={() => setMobileMenuOpen(!mobileMenuOpen)}
          >
            {mobileMenuOpen ? <X className="w-6 h-6" /> : <Menu className="w-6 h-6" />}
          </button>

          {/* Mobile Drawer */}
          <AnimatePresence>
            {mobileMenuOpen && (
              <motion.div
                initial={{ opacity: 0, x: "100%" }}
                animate={{ opacity: 1, x: 0 }}
                exit={{ opacity: 0, x: "100%" }}
                transition={{ duration: 0.4, ease: "circInOut" }}
                className="fixed inset-0 z-40 bg-background pt-24 pb-6 px-6 flex flex-col h-screen overflow-y-auto"
              >
                <div className="relative w-full mb-8">
                  <Search className="absolute left-4 top-1/2 -translate-y-1/2 w-5 h-5 text-muted-foreground" />
                  <input 
                    type="text" 
                    placeholder="Search experts, categories..." 
                    className="w-full bg-foreground/5 border border-foreground/10 rounded-full py-3 pl-12 pr-4 text-foreground focus:outline-none focus:border-brand-secondary transition-colors"
                  />
                </div>

                <div className="flex flex-col gap-6 text-lg font-medium">
                  <Link href="/" className="text-foreground" onClick={() => setMobileMenuOpen(false)}>Home</Link>
                  <Link href="/experts" className="text-secondary-foreground hover:text-foreground" onClick={() => setMobileMenuOpen(false)}>Discover Experts</Link>
                  
                  <div className="pt-4 border-t border-foreground/10">
                    <h4 className="text-xs font-bold text-muted-foreground uppercase tracking-wider mb-4">Platform</h4>
                    <div className="flex flex-col gap-3 pl-2">
                      {megaMenuData.platform.map((item, i) => (
                        <Link key={i} href={item.href} className="text-secondary-foreground text-base" onClick={() => setMobileMenuOpen(false)}>{item.title}</Link>
                      ))}
                    </div>
                  </div>

                  <div className="pt-4 border-t border-foreground/10">
                    <h4 className="text-xs font-bold text-muted-foreground uppercase tracking-wider mb-4">Resources</h4>
                    <div className="flex flex-col gap-3 pl-2">
                      {megaMenuData.resources.map((item, i) => (
                        <Link key={i} href={item.href} className="text-secondary-foreground text-base" onClick={() => setMobileMenuOpen(false)}>{item.title}</Link>
                      ))}
                    </div>
                  </div>
                  <div className="pt-4 border-t border-foreground/10">
                    <h4 className="text-xs font-bold text-muted-foreground uppercase tracking-wider mb-3">Logo Color Theme</h4>
                    <div className="flex flex-wrap gap-2">
                      {BRAND_THEMES.map((t) => (
                        <button
                          key={t.id}
                          onClick={() => setBrandTheme(t.id)}
                          className={`px-3 py-1.5 rounded-full text-xs flex items-center gap-1.5 border transition-colors ${
                            brandTheme === t.id
                              ? 'border-brand-secondary bg-foreground/10 text-foreground font-medium'
                              : 'border-foreground/10 text-muted-foreground'
                          }`}
                        >
                          <span
                            className="w-2.5 h-2.5 rounded-full"
                            style={{ backgroundColor: t.secondary }}
                          />
                          {t.label}
                        </button>
                      ))}
                    </div>
                  </div>
                </div>

                <div className="mt-auto pt-8 flex flex-col gap-4">
                  <div className="flex gap-4">
                    <Link href="/become-expert" className="w-full flex-1" onClick={() => setMobileMenuOpen(false)}>
                      <Button variant="primary" className="w-full gap-2 justify-center">
                        <User className="w-4 h-4" /> Apply as Expert
                      </Button>
                    </Link>
                  </div>
                  <div className="flex justify-between items-center text-sm text-muted-foreground px-2 border-t border-foreground/5 pt-4">
                    <span className="flex items-center gap-2"><Globe className="w-4 h-4" /> English (IN)</span>
                  </div>
                </div>
              </motion.div>
            )}
          </AnimatePresence>

        </div>
      </div>
    </motion.header>
  );
}
