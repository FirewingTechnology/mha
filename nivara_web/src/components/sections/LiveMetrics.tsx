"use client";

import React from 'react';
import { motion, useInView } from 'framer-motion';
import { Users, Activity, Heart, IndianRupee, Clock, ShieldCheck, Divide } from 'lucide-react';

export function LiveMetrics() {
  const ref = React.useRef(null);
  const isInView = useInView(ref, { once: true, margin: "-100px" });

  const metrics = [
    { label: "Experts Online", value: "2,847+", icon: <Users className="w-5 h-5 text-green-400" />, bg: "bg-green-500/20" },
    { label: "Sessions Today", value: "15,689+", icon: <Activity className="w-5 h-5 text-blue-400" />, bg: "bg-blue-500/20" },
    { label: "Happy Users", value: "32,741+", icon: <Heart className="w-5 h-5 text-purple-400" />, bg: "bg-purple-500/20" },
    { label: "Consultations Today", value: "₹28.7L+", icon: <IndianRupee className="w-5 h-5 text-orange-400" />, bg: "bg-orange-500/20" },
    { label: "Always Available", value: "24/7", icon: <Clock className="w-5 h-5 text-red-400" />, bg: "bg-red-500/20" },
    { label: "Secure & Private", value: "100%", icon: <ShieldCheck className="w-5 h-5 text-blue-400" />, bg: "bg-blue-600/20" },
  ];

  return (
    <section className="py-12 relative z-10" ref={ref}>
      <div className="container mx-auto px-6 lg:px-12">
        {/* Stats Bar */}
        <motion.div 
          initial={{ opacity: 0, y: 20 }}
          animate={isInView ? { opacity: 1, y: 0 } : {}}
          transition={{ duration: 0.6 }}
          className="glass-panel rounded-2xl border-foreground/10 p-6 flex flex-wrap lg:flex-nowrap items-center justify-between gap-6 mb-16 shadow-[0_10px_40px_rgba(0,0,0,0.5)]"
        >
          {metrics.map((metric, index) => (
            <div key={metric.label} className="flex items-center gap-4 flex-1 min-w-[150px]">
              <div className={`w-12 h-12 rounded-full ${metric.bg} flex items-center justify-center`}>
                {metric.icon}
              </div>
              <div className="flex flex-col">
                <span className="text-xl md:text-2xl font-bold text-foreground">{metric.value}</span>
                <span className="text-xs md:text-sm text-muted-foreground">{metric.label}</span>
              </div>
              {/* Divider for all except last */}
              {index !== metrics.length - 1 && (
                <div className="hidden lg:block h-10 w-px bg-foreground/10 ml-auto" />
              )}
            </div>
          ))}
        </motion.div>

        {/* Partners Marquee/Row */}
        <motion.div
          initial={{ opacity: 0 }}
          animate={isInView ? { opacity: 1 } : {}}
          transition={{ duration: 0.8, delay: 0.4 }}
          className="flex flex-wrap items-center justify-center gap-8 md:gap-16 opacity-60 grayscale hover:grayscale-0 transition-all duration-500"
        >
          <div className="text-xl font-heading font-bold text-secondary-foreground">Apollo<span className="text-xs align-top"> HOSPITALS</span></div>
          <div className="text-xl font-heading font-bold text-secondary-foreground">Fortis</div>
          <div className="text-xl font-heading font-bold text-secondary-foreground">Manipal<span className="text-xs align-top">Hospitals</span></div>
          <div className="text-xl font-heading font-bold text-secondary-foreground">TATA</div>
          <div className="text-xl font-heading font-bold text-secondary-foreground tracking-wider">wipro</div>
          <div className="text-lg font-sans font-medium text-secondary-foreground flex items-center gap-1">Google <span className="text-xs">for Startups</span></div>
          <div className="text-lg font-sans font-bold text-secondary-foreground flex items-center gap-1">aws <span className="font-normal text-xs">startups</span></div>
          <div className="text-lg font-sans font-medium text-secondary-foreground flex items-center gap-1">Microsoft <span className="text-xs">for Startups</span></div>
        </motion.div>
      </div>
    </section>
  );
}
