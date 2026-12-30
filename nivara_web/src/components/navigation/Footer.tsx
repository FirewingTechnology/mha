import React from 'react';
import Link from 'next/link';

export function Footer() {
  return (
    <footer className="relative bg-[#080B14] text-slate-200 border-t border-white/10 pt-24 pb-24 overflow-hidden">
      {/* Background Glow */}
      <div className="absolute top-0 left-1/2 -translate-x-1/2 w-full max-w-4xl h-[300px] bg-brand-secondary/20 blur-[120px] rounded-full pointer-events-none" />
      
      <div className="container relative z-10 mx-auto px-6 lg:px-12">
        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-5 gap-12 mb-16">
          <div className="lg:col-span-2">
            <Link href="/" className="inline-flex items-center mb-6">
              <img
                src="/nivara-logo.png"
                alt="NIVARA — Your Mental Wellness Companion"
                className="h-11 w-auto object-contain bg-white/95 px-3 py-1.5 rounded-xl shadow-sm"
              />
            </Link>
            <p className="text-slate-300 text-sm max-w-xs mb-8 leading-relaxed">
              India&apos;s Next-Generation Live Human Expertise Marketplace. Talk to verified professionals across 50+ categories instantly via chat, voice, or video.
            </p>
            <div className="flex items-center gap-4">
              <div className="w-10 h-10 rounded-full bg-white/10 border border-white/15 flex items-center justify-center hover:bg-white/20 transition-colors cursor-pointer text-white text-sm font-medium">X</div>
              <div className="w-10 h-10 rounded-full bg-white/10 border border-white/15 flex items-center justify-center hover:bg-white/20 transition-colors cursor-pointer text-white text-sm font-medium">In</div>
              <div className="w-10 h-10 rounded-full bg-white/10 border border-white/15 flex items-center justify-center hover:bg-white/20 transition-colors cursor-pointer text-white text-sm font-medium">IG</div>
            </div>
          </div>
          
          <div>
            <h4 className="text-white font-semibold mb-6">Platform</h4>
            <ul className="space-y-4 text-sm text-slate-300">
              <li><Link href="/users" className="hover:text-emerald-400 transition-colors">For Users</Link></li>
              <li><Link href="/experts" className="hover:text-emerald-400 transition-colors">For Experts</Link></li>
              <li><Link href="/hospitals" className="hover:text-emerald-400 transition-colors">Hospitals</Link></li>
              <li><Link href="/corporate" className="hover:text-emerald-400 transition-colors">Corporate Wellness</Link></li>
              <li><Link href="/pricing" className="hover:text-emerald-400 transition-colors">Pricing</Link></li>
              <li><Link href="/download" className="hover:text-emerald-400 transition-colors">Download App</Link></li>
            </ul>
          </div>

          <div>
            <h4 className="text-white font-semibold mb-6">Company</h4>
            <ul className="space-y-4 text-sm text-slate-300">
              <li><Link href="/about" className="hover:text-emerald-400 transition-colors">About Us</Link></li>
              <li><Link href="/investors" className="hover:text-emerald-400 transition-colors">Investor Relations</Link></li>
              <li><Link href="/careers" className="hover:text-emerald-400 transition-colors">Careers</Link></li>
              <li><Link href="/press" className="hover:text-emerald-400 transition-colors">Press Kit</Link></li>
              <li><Link href="/blog" className="hover:text-emerald-400 transition-colors">Blog</Link></li>
            </ul>
          </div>

          <div>
            <h4 className="text-white font-semibold mb-6">Legal</h4>
            <ul className="space-y-4 text-sm text-slate-300">
              <li><Link href="/trust" className="hover:text-emerald-400 transition-colors">Security</Link></li>
              <li><Link href="/privacy" className="hover:text-emerald-400 transition-colors">Privacy Policy</Link></li>
              <li><Link href="/terms" className="hover:text-emerald-400 transition-colors">Terms of Service</Link></li>
              <li><Link href="/refund" className="hover:text-emerald-400 transition-colors">Refund Policy</Link></li>
              <li><Link href="/contact" className="hover:text-emerald-400 transition-colors">Contact Us</Link></li>
            </ul>
          </div>
        </div>

        <div className="border-t border-white/15 pt-8 flex flex-col md:flex-row items-center justify-between gap-4">
          <p className="text-slate-300 text-sm">© 2026 NIVARA Technologies. All rights reserved.</p>
          <div className="flex items-center gap-6">
            <Link href="/status" className="flex items-center gap-2 text-sm text-slate-300 hover:text-white transition-colors">
              <span className="w-2 h-2 rounded-full bg-brand-success shadow-[0_0_8px_rgba(16,185,129,0.8)]" />
              All systems operational
            </Link>
          </div>
        </div>
      </div>
    </footer>
  );
}
