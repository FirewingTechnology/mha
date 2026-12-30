"use client";

import { useState, useRef, useEffect } from "react";
import { motion, AnimatePresence } from "framer-motion";
import { Volume2, VolumeX, CloudRain, Trees, Droplets, Wind, Focus, LucideIcon } from "lucide-react";

type Soundscape = {
  id: string;
  name: string;
  icon: LucideIcon;
  url: string;
};

const soundscapes: Soundscape[] = [
  { id: "rain", name: "Rain", icon: CloudRain, url: "/sounds/rain.ogg" },
  { id: "forest", name: "Forest", icon: Trees, url: "/sounds/forest.ogg" },
  { id: "ocean", name: "Ocean", icon: Droplets, url: "/sounds/ocean.ogg" },
  { id: "wind", name: "Wind", icon: Wind, url: "/sounds/wind.ogg" },
  { id: "meditation", name: "Meditation", icon: Focus, url: "/sounds/meditation.ogg" },
];

export function HealingSoundscape() {
  const [mounted, setMounted] = useState(false);
  const [isOpen, setIsOpen] = useState(false);
  const [activeSound, setActiveSound] = useState<string | null>(null);
  const [isPlaying, setIsPlaying] = useState(false);
  const audioRef = useRef<HTMLAudioElement | null>(null);

  useEffect(() => {
    const t = window.setTimeout(() => setMounted(true), 0);
    return () => window.clearTimeout(t);
  }, []);

  useEffect(() => {
    const audio = audioRef.current;
    return () => {
      if (audio) {
        audio.pause();
      }
    };
  }, []);

  const togglePlay = async (id: string) => {
    const audio = audioRef.current;
    const selected = soundscapes.find((s) => s.id === id);
    if (!audio || !selected) return;

    if (activeSound === id) {
      if (isPlaying) {
        audio.pause();
        setIsPlaying(false);
      } else {
        try {
          await audio.play();
          setIsPlaying(true);
        } catch {
          setIsPlaying(false);
        }
      }
      return;
    }

    audio.pause();
    audio.src = selected.url;
    audio.volume = 0.5;
    audio.currentTime = 0;
    setActiveSound(id);
    try {
      await audio.play();
      setIsPlaying(true);
    } catch {
      setIsPlaying(false);
    }
  };

  if (!mounted) return null;

  return (
    <div className="fixed bottom-6 left-6 z-50">
      <audio ref={audioRef} loop preload="none" />
      <AnimatePresence>
        {isOpen && (
          <motion.div
            initial={{ opacity: 0, y: 20, scale: 0.9 }}
            animate={{ opacity: 1, y: 0, scale: 1 }}
            exit={{ opacity: 0, y: 20, scale: 0.9 }}
            className="absolute bottom-16 left-0 mb-2 p-4 glass-panel flex flex-col gap-3 min-w-[200px]"
          >
            <h4 className="text-sm font-medium text-muted-foreground mb-1 px-2">Healing Soundscapes</h4>
            {soundscapes.map((sound) => {
              const Icon = sound.icon;
              const isActive = activeSound === sound.id;
              
              return (
                <button
                  key={sound.id}
                  onClick={() => togglePlay(sound.id)}
                  className={`flex items-center gap-3 px-3 py-2 rounded-xl transition-colors ${
                    isActive ? 'bg-brand-secondary/10 text-brand-secondary' : 'hover:bg-muted text-foreground'
                  }`}
                >
                  <Icon className="w-4 h-4" />
                  <span className="text-sm font-medium">{sound.name}</span>
                  {isActive && isPlaying && (
                    <div className="ml-auto flex gap-1 items-center h-4">
                      <motion.div animate={{ height: ["4px", "12px", "4px"] }} transition={{ repeat: Infinity, duration: 0.8 }} className="w-1 bg-brand-secondary rounded-full" />
                      <motion.div animate={{ height: ["8px", "4px", "12px"] }} transition={{ repeat: Infinity, duration: 1.0 }} className="w-1 bg-brand-secondary rounded-full" />
                      <motion.div animate={{ height: ["12px", "8px", "4px"] }} transition={{ repeat: Infinity, duration: 0.9 }} className="w-1 bg-brand-secondary rounded-full" />
                    </div>
                  )}
                </button>
              );
            })}
          </motion.div>
        )}
      </AnimatePresence>

      <motion.button
        whileHover={{ scale: 1.05 }}
        whileTap={{ scale: 0.95 }}
        onClick={() => setIsOpen(!isOpen)}
        className="h-12 w-12 rounded-full glass-panel flex items-center justify-center text-foreground hover:text-brand-secondary transition-colors shadow-lg"
      >
        {isPlaying ? <Volume2 className="w-5 h-5 animate-pulse-slow" /> : <VolumeX className="w-5 h-5 opacity-50" />}
      </motion.button>
    </div>
  );
}
