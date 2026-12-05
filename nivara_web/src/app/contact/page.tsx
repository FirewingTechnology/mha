"use client";

import React, { useState } from 'react';
import { Mail, MessageSquare, MapPin, PhoneCall, Building, Globe2, CheckCircle2 } from 'lucide-react';
import { Button } from '@/components/ui/Button';

export default function ContactPage() {
  const [firstName, setFirstName] = useState('');
  const [lastName, setLastName] = useState('');
  const [email, setEmail] = useState('');
  const [department, setDepartment] = useState('support');
  const [message, setMessage] = useState('');
  const [submitted, setSubmitted] = useState(false);
  const [error, setError] = useState('');

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    if (!firstName.trim() || !email.trim() || !message.trim()) {
      setError('Please fill in your name, email address, and message.');
      return;
    }
    setError('');
    setSubmitted(true);
  };
  return (
    <div className="min-h-screen pt-32 pb-24 px-6 lg:px-12">
      
      {/* Hero */}
      <div className="max-w-4xl mx-auto text-center mb-24">
        <h1 className="text-4xl md:text-6xl font-heading font-bold mb-6 text-foreground">
          Get in <span className="text-gradient">Touch</span>
        </h1>
        <p className="text-xl text-muted-foreground">
          Whether you have a question about our platform, enterprise solutions, or investment opportunities, we&apos;re here to help.
        </p>
      </div>

      <div className="max-w-7xl mx-auto grid grid-cols-1 lg:grid-cols-2 gap-16 mb-32">
        
        {/* Contact Form */}
        <div className="glass-panel p-8 md:p-12 rounded-3xl border border-foreground/10">
          <h2 className="text-2xl font-bold text-foreground mb-8">Send us a message</h2>
          {submitted ? (
            <div className="p-6 rounded-2xl bg-brand-secondary/10 border border-brand-secondary/30 text-foreground flex items-start gap-3">
              <CheckCircle2 className="w-6 h-6 text-brand-secondary shrink-0 mt-0.5" />
              <div>
                <h3 className="font-semibold mb-1">Inquiry Recorded</h3>
                <p className="text-sm text-muted-foreground">
                  Thank you, {firstName}. Your inquiry for {department} has been logged. For urgent support, email support@nivara.care.
                </p>
              </div>
            </div>
          ) : (
            <form onSubmit={handleSubmit} className="space-y-6">
              {error && (
                <div className="p-3 rounded-xl bg-red-500/10 border border-red-500/30 text-red-400 text-sm">
                  {error}
                </div>
              )}
              <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
                <div className="space-y-2">
                  <label className="text-sm font-medium text-secondary-foreground">First Name</label>
                  <input type="text" value={firstName} onChange={(e) => setFirstName(e.target.value)} className="w-full bg-foreground/5 border border-foreground/10 rounded-xl px-4 py-3 text-foreground focus:outline-none focus:border-brand-secondary transition-colors" placeholder="Jane" />
                </div>
                <div className="space-y-2">
                  <label className="text-sm font-medium text-secondary-foreground">Last Name</label>
                  <input type="text" value={lastName} onChange={(e) => setLastName(e.target.value)} className="w-full bg-foreground/5 border border-foreground/10 rounded-xl px-4 py-3 text-foreground focus:outline-none focus:border-brand-secondary transition-colors" placeholder="Doe" />
                </div>
              </div>
              
              <div className="space-y-2">
                <label className="text-sm font-medium text-secondary-foreground">Email Address</label>
                <input type="email" value={email} onChange={(e) => setEmail(e.target.value)} className="w-full bg-foreground/5 border border-foreground/10 rounded-xl px-4 py-3 text-foreground focus:outline-none focus:border-brand-secondary transition-colors" placeholder="jane@example.com" />
              </div>

              <div className="space-y-2">
                <label className="text-sm font-medium text-secondary-foreground">Department</label>
                <select value={department} onChange={(e) => setDepartment(e.target.value)} className="w-full bg-foreground/5 border border-foreground/10 rounded-xl px-4 py-3 text-foreground focus:outline-none focus:border-brand-secondary transition-colors appearance-none">
                  <option value="support">Customer Support</option>
                  <option value="sales">Enterprise Sales</option>
                  <option value="press">Media & Press</option>
                  <option value="investor">Investor Relations</option>
                  <option value="other">Other</option>
                </select>
              </div>

              <div className="space-y-2">
                <label className="text-sm font-medium text-secondary-foreground">Message</label>
                <textarea rows={4} value={message} onChange={(e) => setMessage(e.target.value)} className="w-full bg-foreground/5 border border-foreground/10 rounded-xl px-4 py-3 text-foreground focus:outline-none focus:border-brand-secondary transition-colors" placeholder="How can we help you?"></textarea>
              </div>

              <Button type="submit" variant="primary" className="w-full py-4 text-lg">Send Message</Button>
            </form>
          )}
        </div>

        {/* Contact Info */}
        <div className="space-y-12">
          
          <div>
            <h2 className="text-2xl font-bold text-foreground mb-6">Contact Departments</h2>
            <div className="grid grid-cols-1 sm:grid-cols-2 gap-6">
              {[
                { title: "User Support", email: "support@nivara.care", icon: MessageSquare, color: "text-blue-400" },
                { title: "Enterprise Sales", email: "sales@nivara.care", icon: Building, color: "text-brand-accent" },
                { title: "Media & Press", email: "press@nivara.care", icon: Globe2, color: "text-green-400" },
                { title: "Investor Relations", email: "investors@nivara.care", icon: PhoneCall, color: "text-yellow-400" }
              ].map((dept, i) => (
                <div key={i} className="glass-panel p-6 rounded-2xl border border-foreground/5">
                  <dept.icon className={`w-6 h-6 mb-4 ${dept.color}`} />
                  <h3 className="font-bold text-foreground mb-1">{dept.title}</h3>
                  <a href={`mailto:${dept.email}`} className="text-sm text-muted-foreground hover:text-foreground transition-colors">{dept.email}</a>
                </div>
              ))}
            </div>
          </div>

          <div>
            <h2 className="text-2xl font-bold text-foreground mb-6">Our Offices</h2>
            <div className="glass-panel p-8 rounded-3xl border border-foreground/10 relative overflow-hidden group cursor-pointer">
              {/* Simulate a Map Background */}
              <div className="absolute inset-0 opacity-20 group-hover:opacity-30 transition-opacity grayscale" style={{ backgroundImage: "url('https://images.unsplash.com/photo-1524661135-423995f22d0b?q=80&w=800&auto=format&fit=crop')", backgroundSize: 'cover', backgroundPosition: 'center' }} />
              <div className="absolute inset-0 bg-background/80" />
              
              <div className="relative z-10 flex items-start gap-4">
                <div className="w-12 h-12 rounded-full bg-brand-secondary/20 flex items-center justify-center shrink-0">
                  <MapPin className="w-6 h-6 text-brand-secondary" />
                </div>
                <div>
                  <h3 className="text-xl font-bold text-foreground mb-2">Global Headquarters</h3>
                  <p className="text-muted-foreground leading-relaxed mb-4">
                    NIVARA Technologies Inc.<br />
                    Bandra Kurla Complex (BKC)<br />
                    Mumbai, Maharashtra 400051<br />
                    India
                  </p>
                  <Button variant="outline" size="sm" className="bg-background/50 backdrop-blur-md">View on Maps</Button>
                </div>
              </div>
            </div>
          </div>

        </div>
      </div>
    </div>
  );
}
