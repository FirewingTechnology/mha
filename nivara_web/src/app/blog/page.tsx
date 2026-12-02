"use client";

import React from 'react';
import { motion } from 'framer-motion';
import { Search, Calendar, Clock, ArrowRight } from 'lucide-react';
import { Button } from '@/components/ui/Button';
import Link from 'next/link';

const blogPosts = [
  {
    id: 1,
    title: "The Future of Digital Mental Health Interventions",
    category: "Technology",
    author: "Dr. Sarah Jenkins",
    date: "Oct 12, 2025",
    readTime: "5 min read",
    img: "https://images.unsplash.com/photo-1576091160550-2173ff9e5eb4?q=80&w=800&auto=format&fit=crop",
    featured: true
  },
  {
    id: 2,
    title: "Understanding High-Functioning Anxiety in the Workplace",
    category: "Anxiety",
    author: "Amol Londhe",
    date: "Oct 10, 2025",
    readTime: "7 min read",
    img: "https://images.unsplash.com/photo-1493836512294-502baa1986e2?q=80&w=600&auto=format&fit=crop",
    featured: false
  },
  {
    id: 3,
    title: "5 Mindfulness Practices for Busy Executives",
    category: "Wellness",
    author: "David Chen",
    date: "Oct 08, 2025",
    readTime: "4 min read",
    img: "https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?q=80&w=600&auto=format&fit=crop",
    featured: false
  },
  {
    id: 4,
    title: "How to Navigate Career Burnout",
    category: "Career",
    author: "Priya Desai",
    date: "Oct 05, 2025",
    readTime: "6 min read",
    img: "https://images.unsplash.com/photo-1522071820081-009f0129c71c?q=80&w=600&auto=format&fit=crop",
    featured: false
  }
];

const categories = ["All", "Technology", "Anxiety", "Wellness", "Career", "Relationships", "Clinical Insights"];

export default function BlogPage() {
  const featuredPost = blogPosts.find(p => p.featured);
  const regularPosts = blogPosts.filter(p => !p.featured);

  return (
    <div className="min-h-screen pt-32 pb-24 px-6 lg:px-12">
      
      {/* Header */}
      <div className="max-w-7xl mx-auto flex flex-col md:flex-row md:items-end justify-between gap-8 mb-16">
        <div className="max-w-2xl">
          <h1 className="text-4xl md:text-6xl font-heading font-bold mb-6 text-foreground">
            Insights & <span className="text-gradient">Stories</span>
          </h1>
          <p className="text-lg text-muted-foreground">
            Expert perspectives on mental health, product updates, and stories of healing from the NIVARA community.
          </p>
        </div>
        
        <div className="relative w-full md:w-72 shrink-0">
          <Search className="absolute left-4 top-1/2 -translate-y-1/2 w-5 h-5 text-muted-foreground" />
          <input 
            type="text" 
            placeholder="Search articles..."
            className="w-full bg-foreground/5 border border-foreground/10 rounded-full py-3 pl-12 pr-4 text-foreground focus:outline-none focus:border-brand-secondary transition-colors"
          />
        </div>
      </div>

      {/* Categories */}
      <div className="max-w-7xl mx-auto flex overflow-x-auto hide-scrollbar gap-2 mb-16 pb-2">
        {categories.map((cat, i) => (
          <button 
            key={i}
            className={`whitespace-nowrap px-6 py-2.5 rounded-full text-sm font-medium transition-all ${
              i === 0 
                ? 'bg-brand-secondary text-foreground shadow-lg shadow-brand-secondary/30' 
                : 'bg-foreground/5 text-muted-foreground hover:text-foreground hover:bg-foreground/10'
            }`}
          >
            {cat}
          </button>
        ))}
      </div>

      {/* Featured Post */}
      {featuredPost && (
        <div className="max-w-7xl mx-auto mb-20">
          <div className="glass-panel p-2 rounded-[2rem] md:rounded-[3rem] border border-foreground/10 group cursor-pointer overflow-hidden relative">
            <div className="flex flex-col md:flex-row gap-0">
              <div className="w-full md:w-3/5 aspect-video md:aspect-auto md:min-h-[400px] relative rounded-[1.5rem] md:rounded-[2.5rem] overflow-hidden">
                <img src={featuredPost.img} alt={featuredPost.title} className="w-full h-full object-cover group-hover:scale-105 transition-transform duration-700" />
              </div>
              <div className="w-full md:w-2/5 p-8 md:p-12 flex flex-col justify-center">
                <span className="inline-block px-3 py-1 rounded-full bg-brand-accent/20 text-brand-accent text-xs font-bold uppercase tracking-wider mb-6 w-fit">
                  {featuredPost.category}
                </span>
                <h2 className="text-3xl md:text-4xl font-bold text-foreground mb-6 leading-tight group-hover:text-brand-secondary transition-colors">
                  {featuredPost.title}
                </h2>
                <div className="flex flex-wrap items-center gap-4 text-sm text-muted-foreground mb-8">
                  <span className="font-bold text-secondary-foreground">{featuredPost.author}</span>
                  <div className="w-1 h-1 rounded-full bg-foreground/20" />
                  <span className="flex items-center gap-1"><Calendar className="w-4 h-4" /> {featuredPost.date}</span>
                  <div className="w-1 h-1 rounded-full bg-foreground/20" />
                  <span className="flex items-center gap-1"><Clock className="w-4 h-4" /> {featuredPost.readTime}</span>
                </div>
                <Button variant="outline" className="w-fit gap-2">Read Article <ArrowRight className="w-4 h-4" /></Button>
              </div>
            </div>
          </div>
        </div>
      )}

      {/* Recent Posts Grid */}
      <div className="max-w-7xl mx-auto">
        <h2 className="text-2xl font-bold text-foreground mb-10">Latest Articles</h2>
        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-8">
          {regularPosts.map((post) => (
            <div key={post.id} className="glass-panel p-4 rounded-3xl border border-foreground/5 group cursor-pointer flex flex-col">
              <div className="relative aspect-[4/3] rounded-2xl overflow-hidden mb-6">
                <img src={post.img} alt={post.title} className="w-full h-full object-cover group-hover:scale-105 transition-transform duration-500" />
                <div className="absolute top-4 left-4">
                  <span className="px-3 py-1 rounded-full bg-background/50 backdrop-blur-md border border-foreground/10 text-foreground text-xs font-bold">
                    {post.category}
                  </span>
                </div>
              </div>
              <div className="flex-1 flex flex-col">
                <h3 className="text-xl font-bold text-foreground mb-4 leading-snug group-hover:text-brand-accent transition-colors">
                  {post.title}
                </h3>
                <div className="mt-auto flex items-center justify-between text-xs text-muted-foreground border-t border-foreground/5 pt-4">
                  <span>{post.author}</span>
                  <span>{post.readTime}</span>
                </div>
              </div>
            </div>
          ))}
        </div>
        
        <div className="mt-16 text-center">
          <Button variant="outline" size="lg">Load More Articles</Button>
        </div>
      </div>

    </div>
  );
}
