"use client";

import React, { useState } from 'react';
import { motion, AnimatePresence } from 'framer-motion';
import { ChevronDown } from 'lucide-react';

const faqs = [
  {
    question: "How is NIVARA different from traditional therapy?",
    answer: "NIVARA provides instant access to verified experts. There are no waiting rooms, no appointments, and no high hourly fees. You pay per minute only for the time you use, via Chat, Voice, or Video call."
  },
  {
    question: "Are the experts verified?",
    answer: "Yes, every expert on NIVARA goes through a rigorous multi-step verification process, including identity checks, educational credential verification, and background checks."
  },
  {
    question: "How does the Pay Per Minute model work?",
    answer: "You add money to your NIVARA wallet. When you connect with an expert, the per-minute rate is deducted from your wallet balance automatically. You only pay for the exact duration of the session."
  },
  {
    question: "Is my data and conversation private?",
    answer: "Absolutely. NIVARA employs end-to-end encryption and enterprise-grade security. We are HIPAA and GDPR ready, ensuring your conversations and personal data remain 100% confidential."
  },
  {
    question: "Can I choose between Chat, Voice, or Video?",
    answer: "Yes, you have full control. Depending on your comfort level, you can initiate a text chat, an audio call, or a high-definition video consultation."
  }
];

export function FaqSection() {
  const [openIndex, setOpenIndex] = useState<number | null>(0);

  return (
    <section className="py-32 relative bg-background border-t border-foreground/5">
      <div className="container mx-auto px-6 lg:px-12">
        <div className="max-w-3xl mx-auto text-center mb-16">
          <h2 className="text-3xl md:text-5xl font-heading font-bold mb-6 text-foreground">
            Frequently Asked <span className="text-gradient">Questions</span>
          </h2>
          <p className="text-muted-foreground">Everything you need to know about the platform and how it works.</p>
        </div>

        <div className="max-w-3xl mx-auto space-y-4">
          {faqs.map((faq, index) => {
            const isOpen = openIndex === index;
            
            return (
              <div 
                key={index} 
                className="glass-panel border border-foreground/10 rounded-2xl overflow-hidden transition-all duration-300"
              >
                <button
                  onClick={() => setOpenIndex(isOpen ? null : index)}
                  className="w-full px-6 py-5 flex items-center justify-between text-left focus:outline-none"
                >
                  <span className="font-semibold text-lg text-foreground">{faq.question}</span>
                  <div className={`w-8 h-8 rounded-full bg-foreground/5 flex items-center justify-center transition-transform duration-300 ${isOpen ? 'rotate-180 bg-brand-secondary/20' : ''}`}>
                    <ChevronDown className={`w-4 h-4 ${isOpen ? 'text-brand-secondary' : 'text-muted-foreground'}`} />
                  </div>
                </button>
                
                <AnimatePresence>
                  {isOpen && (
                    <motion.div
                      initial={{ height: 0, opacity: 0 }}
                      animate={{ height: "auto", opacity: 1 }}
                      exit={{ height: 0, opacity: 0 }}
                      transition={{ duration: 0.3 }}
                    >
                      <div className="px-6 pb-6 text-muted-foreground leading-relaxed border-t border-foreground/5 pt-4">
                        {faq.answer}
                      </div>
                    </motion.div>
                  )}
                </AnimatePresence>
              </div>
            );
          })}
        </div>
      </div>
    </section>
  );
}
