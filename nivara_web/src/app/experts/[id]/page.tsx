"use client";

import React, { useEffect, useState } from 'react';
import { useParams } from 'next/navigation';
import { motion } from 'framer-motion';
import { Star, MessageSquare, Phone, Video, Share2, Heart, ShieldCheck, Clock, Award, GraduationCap, Languages, CheckCircle2 } from 'lucide-react';
import { Button } from '@/components/ui/Button';
import { expertsData } from '@/lib/data';
import { fetchPublicExperts, PublicExpert } from '@/lib/api';
import Link from 'next/link';

export default function ExpertProfilePage() {
  const params = useParams<{ id: string }>();
  const expertId = params?.id ?? '';
  const fallbackExpert = expertsData.find((e) => e.id === expertId) || null;
  const [expert, setExpert] = useState<PublicExpert | null>(fallbackExpert);
  const [loading, setLoading] = useState(!fallbackExpert);
  const [activeTab, setActiveTab] = useState("about");

  useEffect(() => {
    let active = true;
    fetchPublicExperts()
      .then((res) => {
        if (!active) return;
        const matched = res.experts.find((e) => e.id === expertId);
        if (matched) setExpert(matched);
      })
      .finally(() => {
        if (active) setLoading(false);
      });
    return () => {
      active = false;
    };
  }, [expertId]);

  if (loading) {
    return (
      <div className="min-h-screen pt-36 pb-24 px-6 flex items-center justify-center text-muted-foreground">
        Loading expert profile...
      </div>
    );
  }

  if (!expert) {
    return (
      <div className="min-h-screen pt-36 pb-24 px-6 flex flex-col items-center justify-center text-center gap-4">
        <h1 className="text-3xl font-bold text-foreground">Expert not found</h1>
        <p className="text-muted-foreground">This profile may have been updated or is currently unavailable.</p>
        <Link href="/experts">
          <Button variant="primary">Browse Experts</Button>
        </Link>
      </div>
    );
  }

  return (
    <div className="min-h-screen pt-32 pb-24 px-6 lg:px-12">
      <div className="max-w-6xl mx-auto">
        
        {/* Breadcrumb */}
        <div className="flex items-center gap-2 text-sm text-muted-foreground mb-8">
          <Link href="/" className="hover:text-foreground transition-colors">Home</Link>
          <span>/</span>
          <Link href="/experts" className="hover:text-foreground transition-colors">Experts</Link>
          <span>/</span>
          <span className="text-foreground">{expert.name}</span>
        </div>

        <div className="grid grid-cols-1 lg:grid-cols-3 gap-10">
          
          {/* Main Content (Left 2/3) */}
          <div className="lg:col-span-2 space-y-8">
            
            {/* Hero Profile Card */}
            <div className="glass-panel p-8 rounded-3xl relative overflow-hidden">
              <div className="absolute top-0 right-0 p-6 flex gap-3 z-10">
                <button className="w-10 h-10 rounded-full bg-foreground/5 border border-foreground/10 flex items-center justify-center text-secondary-foreground hover:text-red-400 hover:border-red-400/50 hover:bg-red-400/10 transition-all">
                  <Heart className="w-5 h-5" />
                </button>
                <button className="w-10 h-10 rounded-full bg-foreground/5 border border-foreground/10 flex items-center justify-center text-secondary-foreground hover:text-foreground hover:bg-foreground/10 transition-all">
                  <Share2 className="w-5 h-5" />
                </button>
              </div>

              <div className="flex flex-col md:flex-row gap-8 items-start relative z-10">
                <div className="relative shrink-0">
                  <div className="w-32 h-32 md:w-48 md:h-48 rounded-full overflow-hidden border-4 border-foreground/10">
                    <img src={expert.image} alt={expert.name} className="w-full h-full object-cover" />
                  </div>
                  {expert.isOnline && (
                    <div className="absolute bottom-4 right-4 w-6 h-6 bg-green-500 rounded-full border-4 border-background shadow-[0_0_15px_rgba(34,197,94,0.5)] animate-pulse" />
                  )}
                </div>

                <div className="flex-1 pt-2">
                  <div className="flex items-center gap-2 mb-2">
                    <h1 className="text-3xl md:text-4xl font-bold text-foreground">{expert.name}</h1>
                    <ShieldCheck className="w-6 h-6 text-brand-accent" />
                  </div>
                  <p className="text-xl text-secondary-foreground mb-4">{expert.role}</p>
                  
                  <div className="flex flex-wrap gap-4 mb-6">
                    <div className="flex items-center gap-1.5 bg-yellow-500/10 px-3 py-1 rounded-full border border-yellow-500/20">
                      <Star className="w-4 h-4 text-yellow-400 fill-yellow-400" />
                      <span className="font-bold text-yellow-400">{expert.rating}</span>
                      <span className="text-xs text-yellow-400/70">({expert.reviews} reviews)</span>
                    </div>
                    <div className="flex items-center gap-1.5 bg-foreground/5 px-3 py-1 rounded-full border border-foreground/10 text-secondary-foreground text-sm">
                      <Award className="w-4 h-4 text-brand-accent" /> {expert.experience} Yrs Exp
                    </div>
                  </div>

                  <div className="grid grid-cols-2 gap-4 text-sm text-muted-foreground">
                    <div className="flex items-center gap-2">
                      <Clock className="w-4 h-4 text-muted-foreground" /> Reply: {expert.responseTime}
                    </div>
                    <div className="flex items-center gap-2">
                      <CheckCircle2 className="w-4 h-4 text-green-500" /> Success: {expert.successRate}
                    </div>
                    <div className="flex items-center gap-2 col-span-2">
                      <Languages className="w-4 h-4 text-muted-foreground" /> {expert.languages.join(", ")}
                    </div>
                  </div>
                </div>
              </div>
            </div>

            {/* Tabs */}
            <div className="flex border-b border-foreground/10 hide-scrollbar overflow-x-auto">
              {['about', 'education', 'reviews', 'content'].map((tab) => (
                <button
                  key={tab}
                  onClick={() => setActiveTab(tab)}
                  className={`px-6 py-4 text-sm font-medium transition-colors border-b-2 whitespace-nowrap ${
                    activeTab === tab 
                      ? 'border-brand-secondary text-brand-secondary' 
                      : 'border-transparent text-muted-foreground hover:text-foreground'
                  }`}
                >
                  {tab.charAt(0).toUpperCase() + tab.slice(1)}
                </button>
              ))}
            </div>

            {/* Tab Content */}
            <div className="min-h-[300px]">
              {activeTab === 'about' && (
                <motion.div initial={{ opacity: 0, y: 10 }} animate={{ opacity: 1, y: 0 }} className="space-y-6 text-secondary-foreground leading-relaxed">
                  <h3 className="text-xl font-bold text-foreground mb-4">About Me</h3>
                  <p>{expert.about}</p>
                  <p>I believe in creating a safe, non-judgmental space where my clients can explore their thoughts and feelings. My approach is highly personalized, drawing from evidence-based practices to suit your unique needs.</p>
                  
                  <h3 className="text-xl font-bold text-foreground mt-8 mb-4">Specialties</h3>
                  <div className="flex flex-wrap gap-2">
                    {["Anxiety", "Depression", "Stress Management", "Relationship Issues", "Career Growth"].map(s => (
                      <span key={s} className="px-4 py-2 rounded-full bg-foreground/5 border border-foreground/10 text-sm">{s}</span>
                    ))}
                  </div>
                </motion.div>
              )}

              {activeTab === 'education' && (
                <motion.div initial={{ opacity: 0, y: 10 }} animate={{ opacity: 1, y: 0 }} className="space-y-8">
                  <div>
                    <h3 className="text-xl font-bold text-foreground mb-4 flex items-center gap-2"><GraduationCap className="w-5 h-5 text-brand-accent"/> Education</h3>
                    <div className="glass-panel p-5 rounded-2xl border border-foreground/5">
                      <p className="font-bold text-foreground">{expert.education}</p>
                      <p className="text-sm text-muted-foreground mt-1">Completed with Honors</p>
                    </div>
                  </div>
                  <div>
                    <h3 className="text-xl font-bold text-foreground mb-4 flex items-center gap-2"><Award className="w-5 h-5 text-brand-accent"/> Certifications</h3>
                    <div className="space-y-3">
                      <div className="glass-panel p-5 rounded-2xl border border-foreground/5">
                        <p className="font-bold text-foreground">Certified Cognitive Behavioral Therapist (CBT)</p>
                        <p className="text-sm text-muted-foreground mt-1">Beck Institute</p>
                      </div>
                      <div className="glass-panel p-5 rounded-2xl border border-foreground/5">
                        <p className="font-bold text-foreground">Advanced Mindfulness Training</p>
                        <p className="text-sm text-muted-foreground mt-1">Mindful Schools</p>
                      </div>
                    </div>
                  </div>
                </motion.div>
              )}
              
              {activeTab === 'reviews' && (
                <motion.div initial={{ opacity: 0, y: 10 }} animate={{ opacity: 1, y: 0 }} className="space-y-6">
                  <div className="flex items-center justify-between mb-6">
                    <h3 className="text-xl font-bold text-foreground">Patient Reviews</h3>
                    <div className="text-right">
                      <div className="text-3xl font-bold text-yellow-400">{expert.rating}</div>
                      <div className="text-xs text-muted-foreground">Based on {expert.reviews} reviews</div>
                    </div>
                  </div>
                  {[1, 2, 3].map((_, i) => (
                    <div key={i} className="glass-panel p-6 rounded-2xl border border-foreground/5">
                      <div className="flex items-center gap-1 mb-3">
                        {[1,2,3,4,5].map(star => <Star key={star} className="w-4 h-4 text-yellow-400 fill-yellow-400" />)}
                      </div>
                      <p className="text-secondary-foreground mb-4 text-sm leading-relaxed">&ldquo;Absolutely life-changing. I was struggling for months and within just a few sessions I gained so much clarity. Highly recommend!&rdquo;</p>
                      <div className="text-xs text-muted-foreground font-medium">— Anonymous User • 2 weeks ago</div>
                    </div>
                  ))}
                </motion.div>
              )}
            </div>

          </div>

          {/* Sticky Action Sidebar (Right 1/3) */}
          <div className="lg:col-span-1">
            <div className="glass-panel p-6 rounded-3xl sticky top-32 border border-foreground/10">
              <h3 className="text-lg font-bold text-foreground mb-6">Connect with {expert.name.split(' ')[0]}</h3>
              
              <div className="p-4 rounded-2xl bg-foreground/5 border border-foreground/10 mb-6 flex justify-between items-center">
                <div>
                  <p className="text-xs text-muted-foreground uppercase tracking-wider font-bold mb-1">Session Rate</p>
                  <p className="text-2xl font-bold text-foreground">₹{expert.pricePerMin}<span className="text-sm text-muted-foreground font-normal">/min</span></p>
                </div>
                <div className="text-right">
                  <p className="text-xs text-muted-foreground uppercase tracking-wider font-bold mb-1">Est. 30min</p>
                  <p className="text-lg font-medium text-secondary-foreground">₹{expert.pricePerMin * 30}</p>
                </div>
              </div>

              <div className="space-y-3 mb-6">
                <Button className="w-full justify-between group bg-teal-500 hover:bg-teal-600 text-foreground" size="lg">
                  <span className="flex items-center gap-3"><MessageSquare className="w-5 h-5" /> Start Chat</span>
                  <span className="bg-background/20 px-2 py-1 rounded text-xs">Instantly</span>
                </Button>
                <Button className="w-full justify-between group bg-blue-500 hover:bg-blue-600 text-foreground" size="lg">
                  <span className="flex items-center gap-3"><Phone className="w-5 h-5" /> Voice Call</span>
                  <span className="bg-background/20 px-2 py-1 rounded text-xs">Instantly</span>
                </Button>
                <Button className="w-full justify-between group bg-purple-500 hover:bg-purple-600 text-foreground" size="lg">
                  <span className="flex items-center gap-3"><Video className="w-5 h-5" /> Video Call</span>
                  <span className="bg-background/20 px-2 py-1 rounded text-xs">Wait 5m</span>
                </Button>
              </div>
              
              <p className="text-xs text-muted-foreground text-center mb-6">
                You will only be charged for the exact minutes you talk. Wallet balance required.
              </p>

              <div className="border-t border-foreground/10 pt-6">
                <div className="flex items-center justify-between mb-4">
                  <span className="text-sm font-medium text-secondary-foreground">Wallet Balance</span>
                  <span className="font-bold text-foreground">₹0</span>
                </div>
                <Button variant="outline" className="w-full text-brand-accent border-brand-accent/30 hover:bg-brand-accent/10">
                  Recharge Wallet
                </Button>
              </div>
            </div>
          </div>

        </div>
      </div>
    </div>
  );
}
