"use client";

import { useState } from "react";
import { motion, AnimatePresence } from "framer-motion";
import { Heart } from "lucide-react";

export function GratitudeJournal() {
  const [items, setItems] = useState<string[]>(["", "", ""]);
  const [submitted, setSubmitted] = useState(false);

  const allFilled = items.every(item => item.trim().length > 0);

  const handleSubmit = () => {
    if (allFilled) setSubmitted(true);
  };

  return (
    <div className="glass-panel p-8 rounded-3xl h-[400px] flex flex-col justify-center relative overflow-hidden">
      <div className="flex items-center gap-3 mb-6">
        <div className="w-10 h-10 rounded-full bg-brand-danger/10 flex items-center justify-center">
          <Heart className="w-5 h-5 text-brand-danger" />
        </div>
        <h3 className="text-xl font-bold">Gratitude Journal</h3>
      </div>
      
      <AnimatePresence mode="wait">
        {!submitted ? (
          <motion.div key="form" exit={{ opacity: 0, x: -20 }} className="flex flex-col gap-4">
            <p className="text-sm text-muted-foreground mb-2">Write three good things that happened today.</p>
            {items.map((item, idx) => (
              <input
                key={idx}
                type="text"
                placeholder={`${idx + 1}. I am grateful for...`}
                value={item}
                onChange={(e) => {
                  const newItems = [...items];
                  newItems[idx] = e.target.value;
                  setItems(newItems);
                }}
                className="w-full bg-background/50 border border-border rounded-xl px-4 py-3 text-sm focus:outline-none focus:ring-2 focus:ring-brand-danger/50 transition-all"
              />
            ))}
            <button
              suppressHydrationWarning
              disabled={!allFilled}
              onClick={handleSubmit}
              className="mt-4 px-6 py-3 rounded-xl bg-foreground text-background font-medium disabled:opacity-50 disabled:cursor-not-allowed hover:bg-foreground/90 transition-all"
            >
              Save Gratitude
            </button>
          </motion.div>
        ) : (
          <motion.div key="success" initial={{ opacity: 0, scale: 0.9 }} animate={{ opacity: 1, scale: 1 }} className="flex flex-col items-center justify-center text-center h-full">
            <motion.div
              animate={{ scale: [1, 1.2, 1] }}
              transition={{ repeat: Infinity, duration: 1.5 }}
              className="w-20 h-20 bg-brand-danger/20 rounded-full flex items-center justify-center mb-6"
            >
              <Heart className="w-10 h-10 text-brand-danger fill-brand-danger" />
            </motion.div>
            <h4 className="text-2xl font-bold mb-2">Thank you!</h4>
            <p className="text-muted-foreground">Taking a moment to appreciate the good things rewires your brain for happiness.</p>
            <button suppressHydrationWarning onClick={() => { setItems(["","",""]); setSubmitted(false); }} className="mt-8 text-sm underline text-muted-foreground hover:text-foreground">
              Write another entry
            </button>
          </motion.div>
        )}
      </AnimatePresence>
    </div>
  );
}
