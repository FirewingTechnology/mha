"use client";

import { useRef, useEffect } from "react";
import { motion, useScroll, useTransform } from "framer-motion";

export function HeroCinematicVideo() {
  const videoRef = useRef<HTMLVideoElement>(null);
  
  // Parallax effect on scroll
  const { scrollYProgress } = useScroll();
  const y = useTransform(scrollYProgress, [0, 1], ["0%", "30%"]);
  const opacity = useTransform(scrollYProgress, [0, 0.3], [1, 0]);

  useEffect(() => {
    if (videoRef.current) {
      videoRef.current.playbackRate = 0.8; // Slow down slightly for a calmer feel
    }
  }, []);

  return (
    <motion.div 
      style={{ y, opacity }} 
      className="absolute inset-0 w-full h-full overflow-hidden z-0 pointer-events-none"
    >
      {/* High-quality cinematic placeholder video (Ocean/Nature) */}
      <video
        ref={videoRef}
        autoPlay
        loop
        muted
        playsInline
        className="absolute top-1/2 left-1/2 min-w-full min-h-full w-auto h-auto object-cover -translate-x-1/2 -translate-y-1/2"
        poster="https://images.unsplash.com/photo-1518182170546-076616fdfa32?q=80&w=1920&auto=format&fit=crop"
      >
        <source src="https://assets.mixkit.co/videos/preview/mixkit-aerial-view-of-a-calm-beach-with-waves-crashing-4103-large.mp4" type="video/mp4" />
      </video>

      {/* Dark Overlay & Glass Blur */}
      <div className="absolute inset-0 bg-background/60 dark:bg-background/80 backdrop-blur-[2px]" />
      
      {/* Soft Vignette Gradient */}
      <div className="absolute inset-0 bg-[radial-gradient(ellipse_at_center,transparent_0%,rgba(0,0,0,0.5)_100%)] mix-blend-multiply" />
    </motion.div>
  );
}
