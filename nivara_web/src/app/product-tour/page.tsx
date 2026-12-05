'use client';

import { useState } from 'react';
import { motion, AnimatePresence } from 'framer-motion';
import { MessageSquare, Phone, Video, Wallet, ChevronRight, Star, ShieldCheck } from 'lucide-react';
import { Button } from '@/components/ui/Button';

const STEPS = [
  { id: 'wallet', title: 'Add Funds', icon: Wallet },
  { id: 'search', title: 'Find Expert', icon: SearchIcon },
  { id: 'connect', title: 'Live Session', icon: Video },
  { id: 'review', title: 'Summary', icon: Star },
];

function SearchIcon(props: React.SVGProps<SVGSVGElement>) {
  return (
    <svg {...props} xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"><circle cx="11" cy="11" r="8"/><path d="m21 21-4.3-4.3"/></svg>
  );
}

export default function ProductTourPage() {
  const [activeStep, setActiveStep] = useState(0);

  return (
    <main className="min-h-screen pt-24 pb-16 px-6 lg:px-12 bg-[#05050A]">
      <div className="max-w-7xl mx-auto">
        <div className="text-center mb-16">
          <h1 className="text-4xl md:text-5xl font-heading font-bold mb-6 text-foreground">
            Interactive <span className="text-gradient">Product Tour</span>
          </h1>
          <p className="text-xl text-muted-foreground max-w-2xl mx-auto">
            Experience the seamless flow of booking and attending a live session on NIVARA.
          </p>
        </div>

        <div className="grid lg:grid-cols-2 gap-12 items-center">
          {/* Steps List */}
          <div className="space-y-4">
            {STEPS.map((step, index) => {
              const isActive = index === activeStep;
              return (
                <button
                  key={step.id}
                  onClick={() => setActiveStep(index)}
                  className={`w-full text-left p-6 rounded-2xl border transition-all ${
                    isActive
                      ? 'bg-brand-primary/20 border-brand-accent shadow-[0_0_30px_rgba(45,212,191,0.15)]'
                      : 'bg-foreground/5 border-foreground/10 hover:bg-foreground/10'
                  }`}
                >
                  <div className="flex items-center gap-4">
                    <div className={`w-12 h-12 rounded-xl flex items-center justify-center ${isActive ? 'bg-brand-accent text-slate-900' : 'bg-foreground/10 text-foreground'}`}>
                      <step.icon className="w-6 h-6" />
                    </div>
                    <div className="flex-1">
                      <h3 className={`text-lg font-bold ${isActive ? 'text-brand-accent' : 'text-foreground'}`}>{step.title}</h3>
                      <p className="text-muted-foreground text-sm mt-1">
                        {index === 0 && 'Recharge your secure digital wallet.'}
                        {index === 1 && 'Browse experts and check live status.'}
                        {index === 2 && 'Connect instantly via Chat, Audio, or Video.'}
                        {index === 3 && 'Get a detailed session summary and receipt.'}
                      </p>
                    </div>
                    <ChevronRight className={`w-5 h-5 ${isActive ? 'text-brand-accent' : 'text-muted-foreground'}`} />
                  </div>
                </button>
              );
            })}
          </div>

          {/* Interactive Phone Frame */}
          <div className="relative mx-auto w-full max-w-[320px] aspect-[9/19.5] bg-background rounded-[3rem] border-8 border-slate-800 shadow-2xl overflow-hidden ring-1 ring-white/10">
            {/* Notch */}
            <div className="absolute top-0 inset-x-0 h-6 bg-slate-800 rounded-b-3xl mx-20 z-50"></div>
            
            <div className="relative w-full h-full bg-slate-950 overflow-hidden">
              <AnimatePresence mode="wait">
                <motion.div
                  key={activeStep}
                  initial={{ x: 20, opacity: 0 }}
                  animate={{ x: 0, opacity: 1 }}
                  exit={{ x: -20, opacity: 0 }}
                  transition={{ duration: 0.3 }}
                  className="absolute inset-0 p-6 flex flex-col"
                >
                  {/* Mock Screens based on activeStep */}
                  {activeStep === 0 && (
                    <div className="flex-1 flex flex-col justify-center gap-6 mt-8">
                      <div className="text-center space-y-2">
                        <Wallet className="w-12 h-12 text-teal-400 mx-auto" />
                        <h2 className="text-foreground font-bold text-xl">Current Balance</h2>
                        <div className="text-4xl font-bold text-teal-400">₹0</div>
                      </div>
                      <div className="bg-foreground/5 p-4 rounded-2xl border border-foreground/10 space-y-3">
                        <div className="text-secondary-foreground text-sm">Select Amount</div>
                        <div className="grid grid-cols-2 gap-2">
                          {['₹500', '₹1000', '₹2000', '₹5000'].map(amt => (
                            <div key={amt} className="bg-foreground/5 py-2 text-center rounded-lg text-foreground font-medium hover:bg-brand-primary cursor-pointer transition-colors border border-foreground/5">
                              {amt}
                            </div>
                          ))}
                        </div>
                      </div>
                      <Button className="w-full mt-auto" onClick={() => setActiveStep(1)}>Recharge Wallet</Button>
                    </div>
                  )}

                  {activeStep === 1 && (
                    <div className="flex-1 flex flex-col gap-4 mt-8">
                      <div className="relative">
                        <SearchIcon className="absolute left-3 top-3 w-4 h-4 text-muted-foreground" />
                        <input type="text" placeholder="Search experts..." className="w-full bg-foreground/5 border border-foreground/10 rounded-xl py-2 pl-10 pr-4 text-foreground text-sm" />
                      </div>
                      <div className="space-y-3">
                        {[1, 2, 3].map(i => (
                          <div key={i} className="bg-foreground/5 p-3 rounded-xl border border-foreground/10 flex items-center gap-3">
                            <div className="w-10 h-10 rounded-full bg-gradient-to-br from-purple-500 to-indigo-500 flex items-center justify-center">
                              <span className="text-foreground font-bold">DR</span>
                            </div>
                            <div className="flex-1">
                              <div className="text-foreground text-sm font-bold flex items-center gap-2">
                                Dr. Sarah Smith
                                <span className="w-2 h-2 rounded-full bg-emerald-500"></span>
                              </div>
                              <div className="text-xs text-muted-foreground">Psychiatrist • ₹25/min</div>
                            </div>
                          </div>
                        ))}
                      </div>
                      <Button className="w-full mt-auto" onClick={() => setActiveStep(2)}>Connect Now</Button>
                    </div>
                  )}

                  {activeStep === 2 && (
                    <div className="flex-1 flex flex-col justify-between mt-8 relative">
                      <div className="absolute inset-0 bg-gradient-to-b from-transparent to-black/80 z-10 rounded-2xl pointer-events-none"></div>
                      
                      {/* Fake video feed background */}
                      <div className="absolute inset-0 bg-slate-800 rounded-2xl overflow-hidden flex items-center justify-center">
                        <UserIcon className="w-24 h-24 text-slate-700" />
                      </div>

                      <div className="relative z-20 flex justify-between p-4">
                        <div className="bg-background/50 backdrop-blur-md px-3 py-1 rounded-full text-xs text-foreground border border-foreground/10">04:23</div>
                        <div className="bg-emerald-500/20 text-emerald-400 border border-emerald-500/30 px-3 py-1 rounded-full text-xs font-medium backdrop-blur-md flex items-center gap-1">
                          <ShieldCheck className="w-3 h-3" /> Secure
                        </div>
                      </div>

                      <div className="relative z-20 p-6 flex justify-center gap-4 mb-4">
                        <button className="w-12 h-12 rounded-full bg-foreground/10 backdrop-blur-md flex items-center justify-center text-foreground"><Video className="w-5 h-5" /></button>
                        <button className="w-12 h-12 rounded-full bg-red-500 flex items-center justify-center text-foreground hover:bg-red-600 transition-colors" onClick={() => setActiveStep(3)}>
                          <Phone className="w-5 h-5" style={{ transform: 'rotate(135deg)' }} />
                        </button>
                        <button className="w-12 h-12 rounded-full bg-foreground/10 backdrop-blur-md flex items-center justify-center text-foreground"><MessageSquare className="w-5 h-5" /></button>
                      </div>
                    </div>
                  )}

                  {activeStep === 3 && (
                    <div className="flex-1 flex flex-col items-center justify-center gap-6 mt-8">
                      <div className="w-16 h-16 rounded-full bg-emerald-500/20 text-emerald-400 flex items-center justify-center border border-emerald-500/30">
                        <ShieldCheck className="w-8 h-8" />
                      </div>
                      <div className="text-center">
                        <h2 className="text-foreground font-bold text-xl">Session Complete</h2>
                        <p className="text-muted-foreground text-sm mt-1">15 mins with Dr. Sarah Smith</p>
                      </div>
                      
                      <div className="w-full bg-foreground/5 p-4 rounded-2xl border border-foreground/10 space-y-3">
                        <div className="flex justify-between text-sm">
                          <span className="text-muted-foreground">Duration</span>
                          <span className="text-foreground">15:00</span>
                        </div>
                        <div className="flex justify-between text-sm">
                          <span className="text-muted-foreground">Rate</span>
                          <span className="text-foreground">₹25/min</span>
                        </div>
                        <div className="h-px bg-foreground/10 my-2"></div>
                        <div className="flex justify-between font-bold">
                          <span className="text-secondary-foreground">Total Deducted</span>
                          <span className="text-brand-accent">₹375</span>
                        </div>
                      </div>

                      <div className="w-full mt-auto space-y-2">
                        <Button className="w-full" variant="outline" onClick={() => setActiveStep(0)}>Leave Review</Button>
                        <Button className="w-full" onClick={() => setActiveStep(0)}>Back to Home</Button>
                      </div>
                    </div>
                  )}

                </motion.div>
              </AnimatePresence>
            </div>
          </div>
        </div>
      </div>
    </main>
  );
}

function UserIcon(props: React.SVGProps<SVGSVGElement>) {
  return (
    <svg {...props} xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"><path d="M19 21v-2a4 4 0 0 0-4-4H9a4 4 0 0 0-4 4v2"/><circle cx="12" cy="7" r="4"/></svg>
  );
}
