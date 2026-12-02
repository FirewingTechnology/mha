"use client";

import { Users, Calendar, Trophy, MessageCircle } from "lucide-react";
import { GlassCard } from "@/components/ui/GlassCard";
import { Button } from "@/components/ui/Button";

export default function CommunityPage() {
  return (
    <main className="min-h-screen pt-24 pb-16 px-6 lg:px-12 bg-[#05050A]">
      <div className="max-w-7xl mx-auto">
        <div className="text-center mb-16">
          <h1 className="text-4xl md:text-5xl font-heading font-bold mb-6 text-foreground">
            NIVARA <span className="text-gradient">Community</span>
          </h1>
          <p className="text-xl text-muted-foreground max-w-2xl mx-auto">
            Join thousands of individuals on their journey to better mental health and personal growth.
          </p>
        </div>

        <div className="grid md:grid-cols-2 lg:grid-cols-4 gap-6 mb-16">
          <GlassCard className="p-6 text-center">
            <Users className="w-8 h-8 text-brand-accent mx-auto mb-4" />
            <h3 className="text-2xl font-bold text-foreground">10K+</h3>
            <p className="text-muted-foreground text-sm">Active Members</p>
          </GlassCard>
          <GlassCard className="p-6 text-center">
            <Calendar className="w-8 h-8 text-purple-400 mx-auto mb-4" />
            <h3 className="text-2xl font-bold text-foreground">50+</h3>
            <p className="text-muted-foreground text-sm">Weekly Events</p>
          </GlassCard>
          <GlassCard className="p-6 text-center">
            <MessageCircle className="w-8 h-8 text-blue-400 mx-auto mb-4" />
            <h3 className="text-2xl font-bold text-foreground">5K+</h3>
            <p className="text-muted-foreground text-sm">Daily Discussions</p>
          </GlassCard>
          <GlassCard className="p-6 text-center">
            <Trophy className="w-8 h-8 text-amber-400 mx-auto mb-4" />
            <h3 className="text-2xl font-bold text-foreground">Top 1%</h3>
            <p className="text-muted-foreground text-sm">Wellness Experts</p>
          </GlassCard>
        </div>

        <div className="grid lg:grid-cols-3 gap-8">
          <div className="lg:col-span-2 space-y-6">
            <h2 className="text-2xl font-bold text-foreground mb-6">Upcoming Live Events</h2>
            {[
              { title: "Managing Anxiety in the Workplace", host: "Dr. Sarah Smith", time: "Today, 7:00 PM IST", attendees: 245 },
              { title: "Building Healthy Boundaries", host: "Rahul Desai (Counselor)", time: "Tomorrow, 6:30 PM IST", attendees: 120 },
              { title: "Mindfulness Meditation Session", host: "Priya Sharma", time: "Friday, 8:00 AM IST", attendees: 310 },
            ].map((event, i) => (
              <GlassCard key={i} className="p-6 flex flex-col sm:flex-row justify-between items-start sm:items-center gap-4 hover:border-brand-accent/30 transition-colors">
                <div>
                  <h3 className="text-lg font-bold text-foreground">{event.title}</h3>
                  <div className="text-sm text-muted-foreground mt-1">Hosted by {event.host}</div>
                  <div className="flex items-center gap-4 mt-3">
                    <span className="text-xs font-medium text-brand-accent bg-brand-primary/20 px-2 py-1 rounded">{event.time}</span>
                    <span className="text-xs text-muted-foreground">{event.attendees} attending</span>
                  </div>
                </div>
                <Button variant="secondary" className="w-full sm:w-auto">RSVP</Button>
              </GlassCard>
            ))}
          </div>

          <div>
            <h2 className="text-2xl font-bold text-foreground mb-6">Weekly Leaderboard</h2>
            <GlassCard className="p-6">
              <div className="space-y-4">
                {[
                  { name: "Ananya V.", points: "2,450", rank: 1, color: "text-amber-400" },
                  { name: "Karthik N.", points: "2,120", rank: 2, color: "text-secondary-foreground" },
                  { name: "Meera S.", points: "1,980", rank: 3, color: "text-amber-700" },
                  { name: "Vikram R.", points: "1,850", rank: 4, color: "text-brand-accent" },
                  { name: "Riya M.", points: "1,720", rank: 5, color: "text-brand-accent" },
                ].map((user, i) => (
                  <div key={i} className="flex items-center justify-between pb-3 border-b border-foreground/5 last:border-0 last:pb-0">
                    <div className="flex items-center gap-3">
                      <div className={`font-bold w-6 text-center ${user.color}`}>#{user.rank}</div>
                      <div className="w-8 h-8 rounded-full bg-foreground/10 flex items-center justify-center text-xs font-bold text-foreground">{user.name.charAt(0)}</div>
                      <div className="text-foreground text-sm font-medium">{user.name}</div>
                    </div>
                    <div className="text-brand-accent text-sm font-bold">{user.points} pts</div>
                  </div>
                ))}
              </div>
              <Button className="w-full mt-6">View Full Rankings</Button>
            </GlassCard>
          </div>
        </div>
      </div>
    </main>
  );
}
