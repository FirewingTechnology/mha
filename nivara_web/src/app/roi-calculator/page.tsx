"use client";

import React, { useState } from 'react';
import { motion } from 'framer-motion';
import { Calculator, TrendingUp, Users, DollarSign, Building } from 'lucide-react';
import { Button } from '@/components/ui/Button';

export default function ROICalculatorPage() {
  const [employees, setEmployees] = useState(1000);
  const [avgSalary, setAvgSalary] = useState(500000); // INR per year
  const [absenteeismRate, setAbsenteeismRate] = useState(5); // %
  const [turnoverRate, setTurnoverRate] = useState(15); // %

  // Calculations (Simplified standard metrics for ROI)
  // Cost of absenteeism: (Avg Salary / 250 working days) * (Employees * Absenteeism Rate/100 * 250)
  const currentAbsenteeismCost = (employees * (absenteeismRate / 100)) * avgSalary;
  // Cost of turnover: Usually 30% of salary to replace an employee
  const currentTurnoverCost = (employees * (turnoverRate / 100)) * (avgSalary * 0.3);
  
  const totalCurrentCost = currentAbsenteeismCost + currentTurnoverCost;

  // Assume NIVARA reduces absenteeism by 20% and turnover by 15%
  const projectedAbsenteeismCost = currentAbsenteeismCost * 0.80;
  const projectedTurnoverCost = currentTurnoverCost * 0.85;
  const totalProjectedCost = projectedAbsenteeismCost + projectedTurnoverCost;

  const totalSavings = totalCurrentCost - totalProjectedCost;
  const nivaraEstimatedCost = employees * 1200; // Rs 1200 per employee per year
  const finalROI = ((totalSavings - nivaraEstimatedCost) / nivaraEstimatedCost) * 100;

  const formatCurrency = (val: number) => {
    return new Intl.NumberFormat('en-IN', {
      style: 'currency',
      currency: 'INR',
      maximumFractionDigits: 0,
    }).format(val);
  };

  return (
    <div className="min-h-screen pt-32 pb-24 px-6 lg:px-12 relative overflow-hidden">
      
      <div className="max-w-4xl mx-auto text-center mb-16 relative z-10">
        <div className="inline-flex items-center gap-2 px-3 py-1 rounded-full bg-brand-secondary/10 border border-brand-secondary/20 text-brand-accent text-sm font-semibold mb-6">
          <Building className="w-4 h-4" /> For Enterprise
        </div>
        <h1 className="text-4xl md:text-6xl font-heading font-bold mb-6 text-foreground leading-tight">
          Calculate your <span className="text-gradient">ROI.</span>
        </h1>
        <p className="text-xl text-muted-foreground">
          See how investing in your employees&apos; mental health with NIVARA directly impacts your bottom line.
        </p>
      </div>

      <div className="max-w-7xl mx-auto grid grid-cols-1 lg:grid-cols-12 gap-12 relative z-10">
        
        {/* Sliders */}
        <div className="lg:col-span-5 glass-panel p-8 md:p-10 rounded-[3rem] border border-foreground/10 shadow-2xl space-y-10">
          <div>
            <div className="flex justify-between mb-4">
              <label className="text-foreground font-bold flex items-center gap-2"><Users className="w-4 h-4 text-brand-secondary" /> Number of Employees</label>
              <span className="text-brand-accent font-bold">{employees.toLocaleString()}</span>
            </div>
            <input 
              type="range" 
              min="100" max="10000" step="100" 
              value={employees} 
              onChange={(e) => setEmployees(Number(e.target.value))}
              className="w-full accent-brand-secondary h-2 bg-foreground/10 rounded-lg appearance-none cursor-pointer" 
            />
          </div>

          <div>
            <div className="flex justify-between mb-4">
              <label className="text-foreground font-bold flex items-center gap-2"><DollarSign className="w-4 h-4 text-brand-secondary" /> Avg. Annual Salary</label>
              <span className="text-brand-accent font-bold">{formatCurrency(avgSalary)}</span>
            </div>
            <input 
              type="range" 
              min="200000" max="3000000" step="50000" 
              value={avgSalary} 
              onChange={(e) => setAvgSalary(Number(e.target.value))}
              className="w-full accent-brand-secondary h-2 bg-foreground/10 rounded-lg appearance-none cursor-pointer" 
            />
          </div>

          <div>
            <div className="flex justify-between mb-4">
              <label className="text-foreground font-bold">Absenteeism Rate</label>
              <span className="text-brand-accent font-bold">{absenteeismRate}%</span>
            </div>
            <input 
              type="range" 
              min="1" max="15" step="0.5" 
              value={absenteeismRate} 
              onChange={(e) => setAbsenteeismRate(Number(e.target.value))}
              className="w-full accent-brand-secondary h-2 bg-foreground/10 rounded-lg appearance-none cursor-pointer" 
            />
          </div>

          <div>
            <div className="flex justify-between mb-4">
              <label className="text-foreground font-bold">Annual Turnover Rate</label>
              <span className="text-brand-accent font-bold">{turnoverRate}%</span>
            </div>
            <input 
              type="range" 
              min="5" max="40" step="1" 
              value={turnoverRate} 
              onChange={(e) => setTurnoverRate(Number(e.target.value))}
              className="w-full accent-brand-secondary h-2 bg-foreground/10 rounded-lg appearance-none cursor-pointer" 
            />
          </div>

          <div className="p-4 bg-foreground/5 border border-foreground/10 rounded-xl text-sm text-muted-foreground">
            * Assumptions: NIVARA reduces absenteeism by 20% and turnover by 15% through preventative care.
          </div>
        </div>

        {/* Results */}
        <div className="lg:col-span-7 space-y-6">
          <div className="grid grid-cols-1 sm:grid-cols-2 gap-6">
            <div className="glass-panel p-8 rounded-[2rem] border border-foreground/5">
              <h3 className="text-muted-foreground mb-2">Estimated Annual Savings</h3>
              <div className="text-4xl font-bold text-green-400 mb-2">{formatCurrency(totalSavings)}</div>
              <p className="text-sm text-muted-foreground">From reduced turnover and absent days</p>
            </div>
            
            <div className="glass-panel p-8 rounded-[2rem] border border-foreground/5">
              <h3 className="text-muted-foreground mb-2">NIVARA Investment</h3>
              <div className="text-4xl font-bold text-foreground mb-2">{formatCurrency(nivaraEstimatedCost)}</div>
              <p className="text-sm text-muted-foreground">Estimated cost for {employees} employees</p>
            </div>
          </div>

          <div className="glass-panel p-10 rounded-[3rem] border border-brand-accent/30 relative overflow-hidden">
            <div className="absolute inset-0 bg-brand-accent/5" />
            <div className="relative z-10 flex flex-col md:flex-row items-center justify-between gap-8">
              <div>
                <h3 className="text-2xl font-bold text-foreground mb-2">Projected ROI</h3>
                <p className="text-muted-foreground">Return on Investment over 12 months</p>
              </div>
              <div className="flex items-center gap-4">
                <TrendingUp className="w-12 h-12 text-brand-accent" />
                <div className="text-6xl font-black text-brand-accent tracking-tighter">
                  {Math.round(finalROI)}%
                </div>
              </div>
            </div>
            <div className="relative z-10 mt-10">
              <Button variant="primary" size="lg" className="w-full py-6 text-lg shadow-[0_0_20px_rgba(88,59,191,0.4)]">
                Book Enterprise Demo
              </Button>
            </div>
          </div>

        </div>

      </div>
    </div>
  );
}
