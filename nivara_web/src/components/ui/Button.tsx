import React, { ButtonHTMLAttributes, forwardRef } from 'react';
import { motion, HTMLMotionProps } from 'framer-motion';
import { clsx, type ClassValue } from 'clsx';
import { twMerge } from 'tailwind-merge';

export function cn(...inputs: ClassValue[]) {
  return twMerge(clsx(inputs));
}

interface ButtonProps extends Omit<HTMLMotionProps<"button">, "children"> {
  variant?: 'primary' | 'secondary' | 'glass' | 'outline' | 'ghost';
  size?: 'sm' | 'md' | 'lg';
  children?: React.ReactNode;
}

const Button = forwardRef<HTMLButtonElement, ButtonProps>(
  ({ className, variant = 'primary', size = 'md', children, ...props }, ref) => {
    
    const baseStyles = "relative inline-flex items-center justify-center font-medium transition-all duration-300 focus:outline-none focus:ring-2 focus:ring-brand-secondary focus:ring-offset-2 disabled:opacity-50 disabled:pointer-events-none rounded-full overflow-hidden group";
    
    const variants = {
      primary: "bg-gradient-to-r from-emerald-600 via-teal-600 to-emerald-700 text-white hover:from-emerald-500 hover:to-teal-500 shadow-[0_4px_20px_rgba(16,185,129,0.25)] hover:shadow-[0_6px_25px_rgba(16,185,129,0.4)]",
      secondary: "bg-emerald-700 text-white hover:bg-emerald-800 shadow-md shadow-emerald-900/10",
      glass: "bg-white/80 dark:bg-white/10 backdrop-blur-md border border-emerald-900/10 dark:border-white/15 text-foreground hover:bg-white dark:hover:bg-white/20 shadow-sm",
      outline: "bg-card text-foreground border border-emerald-900/15 dark:border-white/15 shadow-sm hover:bg-muted",
      ghost: "text-muted-foreground hover:text-foreground hover:bg-emerald-500/10"
    };

    const sizes = {
      sm: "h-9 px-4 text-xs",
      md: "h-11 px-6 text-sm",
      lg: "h-14 px-8 text-base"
    };

    return (
      <motion.button
        ref={ref}
        suppressHydrationWarning
        whileHover={{ scale: 1.02 }}
        whileTap={{ scale: 0.98 }}
        className={cn(baseStyles, variants[variant], sizes[size], className)}
        {...props}
      >
        <span className="relative z-10 flex items-center gap-2">{children}</span>
        {/* Glow effect on hover */}
        {variant === 'primary' && (
          <div className="absolute inset-0 -translate-x-full group-hover:animate-[shimmer_1.5s_infinite] bg-gradient-to-r from-transparent via-white/20 to-transparent z-0" />
        )}
      </motion.button>
    );
  }
);
Button.displayName = 'Button';

export { Button };
