import { useState } from 'react';
import { toast } from 'react-toastify';
import API from '../api/axios';
import { ShieldCheck, User, KeyRound, ArrowRight, Loader2 } from 'lucide-react';
import { cn } from '../lib/utils';

export default function SignIn() {
  const [username, setUsername] = useState('');
  const [password, setPassword] = useState('');
  const [loading, setLoading] = useState(false);

  const handleLogin = async (e) => {
    e.preventDefault();
    setLoading(true);
    try {
      const res = await API.post('/api/login', {
        username,
        password,
        role: 'admin'
      });
      if (res.data.success) {
        localStorage.setItem('adminToken', res.data.data.accessToken);
        if (res.data.data.refreshToken) {
            localStorage.setItem('adminRefreshToken', res.data.data.refreshToken);
        }
        localStorage.setItem('adminUser', JSON.stringify({ userId: res.data.data.userId, role: res.data.data.role }));
        toast.success('Welcome back, Commander!');
        window.location.href = '/dashboard';
      } else {
        toast.error(res.data.message || 'Access Denied');
      }
    } catch (err) {
      if (err.response?.data?.error) {
          toast.error(err.response.data.error);
      } else {
          toast.error('Invalid credentials. Access Denied.');
      }
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="relative min-h-screen flex items-center justify-center bg-slate-950 overflow-hidden font-sans">
      {/* Animated Background Elements */}
      <div className="absolute top-[10%] -left-[10%] w-[800px] h-[800px] bg-indigo-600/10 rounded-full mix-blend-screen filter blur-[100px] opacity-70 animate-pulse duration-1000"></div>
      <div className="absolute -bottom-[10%] -right-[10%] w-[600px] h-[600px] bg-emerald-600/10 rounded-full mix-blend-screen filter blur-[100px] opacity-70 animate-pulse duration-[2000ms]"></div>
      
      {/* Grid Pattern overlay */}
      <div className="absolute inset-0 bg-[linear-gradient(to_right,#8080800a_1px,transparent_1px),linear-gradient(to_bottom,#8080800a_1px,transparent_1px)] bg-[size:32px_32px]"></div>

      <div className="relative z-10 w-full max-w-md px-4">
        <div className="group overflow-hidden rounded-[2rem] border border-white/10 bg-[#0f172a]/80 p-8 sm:p-10 shadow-2xl backdrop-blur-2xl animate-in fade-in zoom-in-95 duration-700">
          
          {/* Card internal glow */}
          <div className="absolute -top-32 -left-32 w-64 h-64 bg-indigo-500/20 rounded-full blur-[80px] opacity-50 group-hover:opacity-100 transition-opacity duration-700"></div>
          
          <div className="relative text-center mb-10">
            <div className="mx-auto flex h-24 w-24 items-center justify-center rounded-[2rem] bg-gradient-to-br from-indigo-500/10 to-emerald-500/10 border border-white/10 mb-6 shadow-inner ring-1 ring-inset ring-white/5 relative overflow-hidden transition-transform hover:scale-105 duration-500">
              <div className="absolute inset-0 rounded-[2rem] border-t-2 border-indigo-400/50 animate-[spin_4s_linear_infinite]"></div>
              <ShieldCheck className="h-12 w-12 text-indigo-400 drop-shadow-[0_0_15px_rgba(99,102,241,0.5)]" />
            </div>
            <h2 className="text-3xl font-black text-transparent bg-clip-text bg-gradient-to-r from-white to-slate-400 tracking-tight mb-2 drop-shadow-sm">
              Command Portal
            </h2>
            <p className="text-slate-400 text-sm font-medium tracking-wide">
              Secure access required for telemetry
            </p>
          </div>

          <form onSubmit={handleLogin} className="relative space-y-6">
            <div className="space-y-5">
              <div className="group/input relative">
                <div className="absolute inset-y-0 left-0 pl-4 flex items-center pointer-events-none">
                  <User className="h-5 w-5 text-slate-500 group-focus-within/input:text-indigo-400 transition-colors duration-300" />
                </div>
                <input 
                  type="text" 
                  value={username} 
                  onChange={(e) => setUsername(e.target.value)} 
                  required
                  placeholder="Username / Identifier"
                  className="block w-full rounded-2xl border border-white/5 bg-slate-900/50 py-4 pl-12 pr-4 text-white placeholder-slate-500 focus:border-indigo-500/50 focus:bg-slate-900/80 focus:outline-none focus:ring-4 focus:ring-indigo-500/10 transition-all sm:text-sm font-medium"
                />
              </div>

              <div className="group/input relative">
                <div className="absolute inset-y-0 left-0 pl-4 flex items-center pointer-events-none">
                  <KeyRound className="h-5 w-5 text-slate-500 group-focus-within/input:text-emerald-400 transition-colors duration-300" />
                </div>
                <input 
                  type="password" 
                  value={password} 
                  onChange={(e) => setPassword(e.target.value)} 
                  required
                  placeholder="Security Passphrase"
                  className="block w-full rounded-2xl border border-white/5 bg-slate-900/50 py-4 pl-12 pr-4 text-white placeholder-slate-500 focus:border-emerald-500/50 focus:bg-slate-900/80 focus:outline-none focus:ring-4 focus:ring-emerald-500/10 transition-all sm:text-sm font-medium"
                />
              </div>
            </div>

            <button 
              type="submit" 
              disabled={loading} 
              className={cn(
                "group relative flex w-full justify-center items-center rounded-2xl border border-white/10 bg-gradient-to-r from-indigo-600 to-emerald-600 py-4 px-4 text-base font-bold text-white shadow-lg shadow-indigo-500/25 hover:shadow-indigo-500/40 hover:from-indigo-500 hover:to-emerald-500 focus:outline-none focus:ring-4 focus:ring-indigo-500/20 active:scale-[0.98] transition-all overflow-hidden",
                loading && "opacity-80 cursor-not-allowed"
              )}
            >
              {/* Shimmer effect */}
              <div className="absolute inset-0 w-[200%] -translate-x-full bg-gradient-to-r from-transparent via-white/20 to-transparent group-hover:translate-x-full transition-transform duration-[1500ms] ease-in-out" />
              
              <div className="relative flex items-center">
                {loading ? (
                  <>
                    <Loader2 className="mr-3 h-5 w-5 animate-spin" />
                    Authenticating...
                  </>
                ) : (
                  <>
                    Initialize Session
                    <ArrowRight className="ml-2 h-5 w-5 group-hover:translate-x-1 transition-transform" />
                  </>
                )}
              </div>
            </button>
          </form>

          <div className="mt-10 text-center flex items-center justify-center gap-2 text-xs font-bold tracking-widest text-slate-600 uppercase">
            <span className="w-8 h-px bg-slate-700"></span>
            Secure System
            <span className="w-8 h-px bg-slate-700"></span>
          </div>
        </div>
      </div>
    </div>
  );
}
