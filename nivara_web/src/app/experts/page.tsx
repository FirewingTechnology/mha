"use client";

import React, { useState, useMemo, useEffect, useCallback } from 'react';
import { motion, AnimatePresence } from 'framer-motion';
import { Search, Filter, Star, MessageSquare, Phone, Video, SlidersHorizontal, ArrowUpDown, RefreshCw, AlertCircle } from 'lucide-react';
import { Button } from '@/components/ui/Button';
import { categories, languages } from '@/lib/data';
import { fetchPublicExperts, PublicExpert } from '@/lib/api';
import Link from 'next/link';

export default function DiscoverExpertsPage() {
  const [experts, setExperts] = useState<PublicExpert[]>([]);
  const [isLoading, setIsLoading] = useState(true);
  const [dataSource, setDataSource] = useState<'live' | 'fallback'>('live');
  const [apiError, setApiError] = useState<string | null>(null);
  const [searchTerm, setSearchTerm] = useState("");
  const [activeCategory, setActiveCategory] = useState<string | null>(null);
  const [showFilters, setShowFilters] = useState(false);
  const [sortBy, setSortBy] = useState("rating");

  const loadExperts = useCallback(async () => {
    setIsLoading(true);
    setApiError(null);
    const res = await fetchPublicExperts();
    setExperts(res.experts);
    setDataSource(res.source);
    if (res.source === 'fallback' && res.errorMessage) {
      setApiError(res.errorMessage);
    }
    setIsLoading(false);
  }, []);

  useEffect(() => {
    let cancelled = false;
    fetchPublicExperts().then((res) => {
      if (cancelled) return;
      setExperts(res.experts);
      setDataSource(res.source);
      if (res.source === 'fallback' && res.errorMessage) {
        setApiError(res.errorMessage);
      }
      setIsLoading(false);
    });
    return () => {
      cancelled = true;
    };
  }, []);

  // Filtering logic
  const filteredExperts = useMemo(() => {
    let result = experts;

    // Search
    if (searchTerm) {
      result = result.filter(e => 
        e.name.toLowerCase().includes(searchTerm.toLowerCase()) || 
        e.role.toLowerCase().includes(searchTerm.toLowerCase())
      );
    }

    // Category
    if (activeCategory) {
      result = result.filter(e => e.categoryId === activeCategory);
    }

    // Sorting
    if (sortBy === "rating") {
      result = [...result].sort((a, b) => b.rating - a.rating);
    } else if (sortBy === "price_low") {
      result = [...result].sort((a, b) => a.pricePerMin - b.pricePerMin);
    } else if (sortBy === "price_high") {
      result = [...result].sort((a, b) => b.pricePerMin - a.pricePerMin);
    } else if (sortBy === "experience") {
      result = [...result].sort((a, b) => b.experience - a.experience);
    }

    return result;
  }, [experts, searchTerm, activeCategory, sortBy]);

  return (
    <div className="min-h-screen pt-32 pb-24 px-6 lg:px-12">
      
      {/* Header */}
      <div className="max-w-4xl mx-auto text-center mb-16">
        <h1 className="text-4xl md:text-6xl font-heading font-bold mb-6 text-foreground">
          Discover <span className="text-gradient">Experts</span>
        </h1>
        <p className="text-lg text-muted-foreground">
          Find the right support instantly. Browse through India&apos;s top verified professionals.
        </p>
        {isLoading && (
          <p className="mt-4 text-sm text-brand-secondary animate-pulse">Loading verified specialists from NIVARA...</p>
        )}
        {!isLoading && apiError && (
          <div className="mt-4 inline-flex items-center gap-3 px-4 py-2 rounded-full bg-amber-500/10 border border-amber-500/30 text-xs text-amber-300">
            <AlertCircle className="w-4 h-4 shrink-0" />
            <span>Offline preview mode ({dataSource}): {apiError}</span>
            <button onClick={loadExperts} className="inline-flex items-center gap-1 underline hover:text-amber-200">
              <RefreshCw className="w-3 h-3" /> Retry
            </button>
          </div>
        )}
      </div>

      {/* Top Action Bar */}
      <div className="max-w-7xl mx-auto mb-10">
        <div className="glass-panel p-4 rounded-2xl flex flex-col md:flex-row gap-4 items-center justify-between">
          <div className="relative w-full md:w-96">
            <Search className="absolute left-4 top-1/2 -translate-y-1/2 w-5 h-5 text-muted-foreground" />
            <input 
              type="text" 
              placeholder="Search by name, role or specialization..."
              value={searchTerm}
              onChange={(e) => setSearchTerm(e.target.value)}
              className="w-full bg-foreground/5 border border-foreground/10 rounded-full py-2.5 pl-12 pr-4 text-foreground focus:outline-none focus:border-brand-secondary transition-colors"
            />
          </div>
          
          <div className="flex w-full md:w-auto items-center gap-3">
            <div className="relative w-full md:w-auto">
              <select 
                value={sortBy}
                onChange={(e) => setSortBy(e.target.value)}
                className="w-full md:w-auto appearance-none bg-foreground/5 border border-foreground/10 rounded-full py-2.5 pl-4 pr-10 text-foreground focus:outline-none focus:border-brand-secondary"
              >
                <option value="rating">Top Rated</option>
                <option value="experience">Experience (High to Low)</option>
                <option value="price_low">Price (Low to High)</option>
                <option value="price_high">Price (High to Low)</option>
              </select>
              <ArrowUpDown className="absolute right-4 top-1/2 -translate-y-1/2 w-4 h-4 text-muted-foreground pointer-events-none" />
            </div>
            
            <Button variant="outline" className="gap-2" onClick={() => setShowFilters(!showFilters)}>
              <SlidersHorizontal className="w-4 h-4" /> Filters
            </Button>
          </div>
        </div>

        {/* Categories Quick Filter */}
        <div className="flex overflow-x-auto hide-scrollbar gap-2 mt-6 pb-2">
          <button 
            onClick={() => setActiveCategory(null)}
            className={`whitespace-nowrap px-4 py-2 rounded-full text-sm font-medium transition-all ${
              activeCategory === null 
                ? 'bg-brand-secondary text-foreground shadow-lg shadow-brand-secondary/30' 
                : 'bg-foreground/5 text-muted-foreground hover:text-foreground hover:bg-foreground/10'
            }`}
          >
            All Categories
          </button>
          {categories.map((cat) => (
            <button 
              key={cat.id}
              onClick={() => setActiveCategory(cat.id)}
              className={`whitespace-nowrap px-4 py-2 rounded-full text-sm font-medium transition-all ${
                activeCategory === cat.id 
                  ? 'bg-brand-secondary text-foreground shadow-lg shadow-brand-secondary/30' 
                  : 'bg-foreground/5 text-muted-foreground hover:text-foreground hover:bg-foreground/10'
              }`}
            >
              {cat.name} <span className="opacity-50 text-xs ml-1">({cat.count})</span>
            </button>
          ))}
        </div>
      </div>

      <div className="max-w-7xl mx-auto flex gap-8 relative items-start">
        
        {/* Advanced Filters Sidebar (Desktop) */}
        <AnimatePresence>
          {showFilters && (
            <motion.div 
              initial={{ opacity: 0, width: 0, scale: 0.95 }}
              animate={{ opacity: 1, width: 300, scale: 1 }}
              exit={{ opacity: 0, width: 0, scale: 0.95 }}
              className="hidden lg:block shrink-0 glass-panel rounded-2xl p-6 h-fit sticky top-32 overflow-hidden"
            >
              <div className="flex items-center justify-between mb-6">
                <h3 className="font-bold text-foreground flex items-center gap-2"><Filter className="w-4 h-4" /> Filters</h3>
                <button onClick={() => setShowFilters(false)} className="text-xs text-brand-accent hover:underline">Clear All</button>
              </div>

              {/* Language Filter */}
              <div className="mb-6">
                <h4 className="text-sm font-semibold text-secondary-foreground mb-3">Languages</h4>
                <div className="flex flex-col gap-2">
                  {languages.slice(0, 5).map(lang => (
                    <label key={lang} className="flex items-center gap-2 cursor-pointer group">
                      <input type="checkbox" className="w-4 h-4 rounded border-foreground/20 bg-foreground/5 checked:bg-brand-secondary checked:border-brand-secondary focus:ring-brand-secondary focus:ring-offset-0" />
                      <span className="text-sm text-muted-foreground group-hover:text-foreground transition-colors">{lang}</span>
                    </label>
                  ))}
                  <button className="text-xs text-brand-secondary text-left mt-1">Show more +</button>
                </div>
              </div>

              {/* Price Filter */}
              <div className="mb-6">
                <h4 className="text-sm font-semibold text-secondary-foreground mb-3">Price Range (per min)</h4>
                <input type="range" min="5" max="100" defaultValue="50" className="w-full accent-brand-secondary mb-2" />
                <div className="flex justify-between text-xs text-muted-foreground">
                  <span>₹5</span>
                  <span>₹100+</span>
                </div>
              </div>

              {/* Availability */}
              <div className="mb-6">
                <h4 className="text-sm font-semibold text-secondary-foreground mb-3">Availability</h4>
                <label className="flex items-center gap-2 cursor-pointer group">
                  <input type="checkbox" className="w-4 h-4 rounded border-foreground/20 bg-foreground/5 checked:bg-brand-secondary" />
                  <span className="text-sm text-muted-foreground group-hover:text-foreground transition-colors">Online Now</span>
                  <span className="w-2 h-2 rounded-full bg-green-500 ml-auto" />
                </label>
              </div>
            </motion.div>
          )}
        </AnimatePresence>

        {/* Expert Grid */}
        <div className="flex-1 w-full">
          <div className="mb-6 flex justify-between items-end">
            <h2 className="text-xl font-bold text-foreground">
              {filteredExperts.length} {filteredExperts.length === 1 ? 'Expert' : 'Experts'} Found
            </h2>
          </div>

          {filteredExperts.length > 0 ? (
            <div className="grid grid-cols-1 md:grid-cols-2 xl:grid-cols-3 gap-6">
              <AnimatePresence>
                {filteredExperts.map((expert, i) => (
                  <motion.div
                    layout
                    initial={{ opacity: 0, scale: 0.9 }}
                    animate={{ opacity: 1, scale: 1 }}
                    exit={{ opacity: 0, scale: 0.9 }}
                    transition={{ duration: 0.3 }}
                    key={expert.id}
                    className="glass-panel p-5 rounded-3xl flex flex-col group relative overflow-hidden"
                  >
                    {/* Status Badge */}
                    <div className="absolute top-8 right-8 z-10">
                      {expert.isOnline ? (
                        <div className="flex items-center gap-1.5 bg-background/50 backdrop-blur-md px-2.5 py-1 rounded-full border border-green-500/30">
                          <span className="w-2 h-2 rounded-full bg-green-500 animate-pulse" />
                          <span className="text-[10px] font-bold text-green-400">ONLINE</span>
                        </div>
                      ) : (
                        <div className="flex items-center gap-1.5 bg-background/50 backdrop-blur-md px-2.5 py-1 rounded-full border border-slate-500/30">
                          <span className="w-2 h-2 rounded-full bg-slate-500" />
                          <span className="text-[10px] font-bold text-secondary-foreground">OFFLINE</span>
                        </div>
                      )}
                    </div>

                    <Link href={`/experts/${expert.id}`} className="block relative w-full aspect-[4/3] rounded-2xl overflow-hidden mb-6">
                      <img 
                        src={expert.image} 
                        alt={expert.name} 
                        className="w-full h-full object-cover group-hover:scale-105 transition-transform duration-500"
                      />
                      <div className="absolute inset-0 bg-gradient-to-t from-black/80 via-transparent to-transparent opacity-0 group-hover:opacity-100 transition-opacity flex items-end p-4">
                        <span className="text-foreground text-sm font-medium underline underline-offset-4 decoration-brand-accent">View Profile</span>
                      </div>
                    </Link>
                    
                    <div className="flex-1">
                      <div className="flex justify-between items-start mb-1">
                        <Link href={`/experts/${expert.id}`} className="hover:text-brand-accent transition-colors">
                          <h3 className="text-xl font-bold text-foreground line-clamp-1">{expert.name}</h3>
                        </Link>
                        <div className="flex items-center gap-1 shrink-0 bg-yellow-500/10 px-2 py-0.5 rounded border border-yellow-500/20">
                          <Star className="w-3 h-3 text-yellow-400 fill-yellow-400" />
                          <span className="text-xs font-bold text-yellow-400">{expert.rating}</span>
                        </div>
                      </div>
                      
                      <p className="text-brand-accent text-sm font-medium mb-4">{expert.role}</p>
                      
                      <div className="flex flex-wrap gap-2 mb-4">
                        <span className="px-2 py-1 rounded-md bg-foreground/5 text-secondary-foreground text-[11px] border border-foreground/10">{expert.experience} Yrs Exp</span>
                        <span className="px-2 py-1 rounded-md bg-foreground/5 text-secondary-foreground text-[11px] border border-foreground/10">{expert.languages.join(", ")}</span>
                      </div>
                      
                      <p className="text-xs text-muted-foreground line-clamp-2 mb-6">
                        {expert.about}
                      </p>
                    </div>

                    <div className="border-t border-foreground/10 pt-4 mt-auto">
                      <div className="flex justify-between items-center mb-4">
                        <span className="text-xs text-muted-foreground">Consultation Fee</span>
                        <span className="font-bold text-lg text-foreground">₹{expert.pricePerMin}<span className="text-xs text-muted-foreground font-normal">/min</span></span>
                      </div>
                      
                      <div className="grid grid-cols-3 gap-2">
                        <Button variant="glass" size="sm" className="w-full !px-0 bg-teal-500/10 hover:bg-teal-500/20 text-teal-400 border-teal-500/20" title="Chat">
                          <MessageSquare className="w-4 h-4" />
                        </Button>
                        <Button variant="glass" size="sm" className="w-full !px-0 bg-blue-500/10 hover:bg-blue-500/20 text-blue-400 border-blue-500/20" title="Voice Call">
                          <Phone className="w-4 h-4" />
                        </Button>
                        <Button variant="glass" size="sm" className="w-full !px-0 bg-purple-500/10 hover:bg-purple-500/20 text-purple-400 border-purple-500/20" title="Video Call">
                          <Video className="w-4 h-4" />
                        </Button>
                      </div>
                    </div>
                  </motion.div>
                ))}
              </AnimatePresence>
            </div>
          ) : (
            <div className="text-center py-20 glass-panel rounded-3xl">
              <div className="w-20 h-20 bg-foreground/5 rounded-full flex items-center justify-center mx-auto mb-4 border border-foreground/10">
                <Search className="w-8 h-8 text-muted-foreground" />
              </div>
              <h3 className="text-xl font-bold text-foreground mb-2">No experts found</h3>
              <p className="text-muted-foreground mb-6">We couldn&apos;t find any experts matching your criteria.</p>
              <Button variant="outline" onClick={() => { setSearchTerm(""); setActiveCategory(null); }}>
                Clear Filters
              </Button>
            </div>
          )}
          
          {filteredExperts.length > 0 && (
            <div className="mt-12 text-center">
              <Button variant="outline" size="lg" className="w-full md:w-auto px-12">
                Load More Experts
              </Button>
            </div>
          )}
        </div>
      </div>
    </div>
  );
}
