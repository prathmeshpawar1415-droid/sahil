#!/bin/bash

echo "🚀 Bootstrapping AI-KYAM Next.js project..."

# 1. Create Next.js app (auto-accepts defaults)
npx create-next-app@latest ai-kyam --typescript --tailwind --eslint --app --src-dir --import-alias "@/*" --use-npm --yes

# Navigate into project
cd ai-kyam

echo "📦 Installing premium UI dependencies..."
npm install framer-motion gsap @studio-freight/react-lenis swiper react-icons clsx tailwind-merge lucide-react

echo "📂 Creating luxury folder structure..."
mkdir -p src/app/\(auth\)/login src/app/\(auth\)/signup \
src/app/dashboard src/app/spaces src/app/meeting-rooms \
src/app/day-pass src/app/events \
src/components/layout src/components/ui src/components/sections \
src/lib src/data

echo "✍️ Writing configuration and utility files..."

cat << 'EOF' > tailwind.config.ts
import type { Config } from "tailwindcss";

const config: Config = {
  content: [
    "./src/pages/**/*.{js,ts,jsx,tsx,mdx}",
    "./src/components/**/*.{js,ts,jsx,tsx,mdx}",
    "./src/app/**/*.{js,ts,jsx,tsx,mdx}",
  ],
  theme: {
    extend: {
      colors: {
        background: "#050505",
        surface: "#0f0f13",
        accent: "#FF6B3D",
        purpleGlow: "#8A2BE2",
      },
      backgroundImage: {
        'glass-gradient': 'linear-gradient(180deg, rgba(255, 255, 255, 0.08) 0%, rgba(255, 255, 255, 0.03) 100%)',
        'glow-gradient': 'radial-gradient(circle at center, rgba(255,107,61,0.15) 0%, rgba(0,0,0,0) 70%)',
      },
    },
  },
  plugins: [require("tailwind-scrollbar-hide")],
};
export default config;
EOF

cat << 'EOF' > src/app/globals.css
@tailwind base;
@tailwind components;
@tailwind utilities;

:root {
  background-color: #050505;
  color: #ffffff;
}

html.lenis { height: auto; }
.lenis.lenis-smooth { scroll-behavior: auto; }
.lenis.lenis-smooth [data-lenis-prevent] { overscroll-behavior: contain; }
.lenis.lenis-stopped { overflow: hidden; }

.no-scrollbar::-webkit-scrollbar { display: none; }
.no-scrollbar { -ms-overflow-style: none; scrollbar-width: none; }

.glass-panel {
  @apply bg-white/5 backdrop-blur-xl border border-white/10 shadow-[0_4px_30px_rgba(0,0,0,0.1)];
}

.text-gradient {
  @apply bg-clip-text text-transparent bg-gradient-to-r from-white via-gray-300 to-gray-500;
}
.text-accent-gradient {
  @apply bg-clip-text text-transparent bg-gradient-to-r from-[#FF6B3D] to-[#ff9b7a];
}
EOF

cat << 'EOF' > src/lib/utils.ts
import { type ClassValue, clsx } from "clsx";
import { twMerge } from "tailwind-merge";

export function cn(...inputs: ClassValue[]) {
  return twMerge(clsx(inputs));
}
EOF

echo "🏗️ Writing React Components..."

cat << 'EOF' > src/components/layout/SmoothScrollProvider.tsx
"use client";
import { ReactLenis } from "@studio-freight/react-lenis";

export default function SmoothScrollProvider({ children }: { children: React.ReactNode }) {
  return (
    <ReactLenis root options={{ lerp: 0.05, duration: 1.5, smoothWheel: true }}>
      {children}
    </ReactLenis>
  );
}
EOF

cat << 'EOF' > src/components/layout/BottomNav.tsx
"use client";
import { Home, Calendar, Briefcase, User } from "lucide-react";
import Link from "next/link";
import { usePathname } from "next/navigation";
import { motion } from "framer-motion";

export default function BottomNav() {
  const pathname = usePathname();
  const navItems = [
    { name: "Home", path: "/", icon: Home },
    { name: "Events", path: "/events", icon: Calendar },
    { name: "Bookings", path: "/meeting-rooms", icon: Briefcase },
    { name: "Profile", path: "/dashboard", icon: User },
  ];

  return (
    <div className="fixed bottom-0 left-0 right-0 z-50 md:hidden glass-panel border-t border-white/10 pb-safe pt-2 px-6 pb-6">
      <div className="flex justify-between items-center max-w-md mx-auto">
        {navItems.map((item) => {
          const isActive = pathname === item.path;
          return (
            <Link key={item.name} href={item.path} className="relative flex flex-col items-center p-2 text-xs">
              <item.icon className={`w-6 h-6 mb-1 transition-colors ${isActive ? "text-accent" : "text-gray-400"}`} />
              <span className={isActive ? "text-accent" : "text-gray-400"}>{item.name}</span>
              {isActive && (
                <motion.div layoutId="nav-indicator" className="absolute -bottom-2 w-1 h-1 rounded-full bg-accent" />
              )}
            </Link>
          );
        })}
      </div>
    </div>
  );
}
EOF

cat << 'EOF' > src/components/ui/GlassCard.tsx
"use client";
import { cn } from "@/lib/utils";
import { motion } from "framer-motion";

interface GlassCardProps {
  children: React.ReactNode;
  className?: string;
  delay?: number;
}

export default function GlassCard({ children, className, delay = 0 }: GlassCardProps) {
  return (
    <motion.div
      initial={{ opacity: 0, y: 20 }}
      whileInView={{ opacity: 1, y: 0 }}
      viewport={{ once: true }}
      transition={{ duration: 0.6, delay, ease: [0.22, 1, 0.36, 1] }}
      whileHover={{ scale: 0.98 }}
      className={cn("glass-panel rounded-2xl overflow-hidden relative group", className)}
    >
      <div className="absolute inset-0 bg-gradient-to-b from-white/5 to-transparent opacity-0 group-hover:opacity-100 transition-opacity duration-500" />
      {children}
    </motion.div>
  );
}
EOF

echo "📄 Writing Application Pages..."

cat << 'EOF' > src/app/layout.tsx
import "./globals.css";
import SmoothScrollProvider from "@/components/layout/SmoothScrollProvider";
import BottomNav from "@/components/layout/BottomNav";
import { Inter } from "next/font/google";

const inter = Inter({ subsets: ["latin"] });

export const metadata = {
  title: "AI-KYAM | Intelligent Workspaces",
  description: "Future-ready intelligent workspaces for creators, architects, innovators, and startups.",
};

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="en" className="dark">
      <body className={`${inter.className} bg-background text-white antialiased selection:bg-accent/30`}>
        <SmoothScrollProvider>
          <main className="min-h-screen pb-24 md:pb-0">{children}</main>
          <BottomNav />
        </SmoothScrollProvider>
      </body>
    </html>
  );
}
EOF

cat << 'EOF' > src/app/page.tsx
"use client";
import { useEffect, useRef } from "react";
import { motion } from "framer-motion";
import gsap from "gsap";
import { MapPin, Search, Bell, UserCircle, Monitor, Wifi, Coffee, Zap } from "lucide-react";
import GlassCard from "@/components/ui/GlassCard";

const QUICK_ACTIONS = [
  { title: "Day Pass", icon: Zap, color: "text-orange-400" },
  { title: "Meeting Rooms", icon: Monitor, color: "text-purple-400" },
  { title: "AI Pass Plus", icon: Wifi, color: "text-blue-400" },
  { title: "Bundles", icon: Coffee, color: "text-green-400" },
];

const SPACES = [
  { name: "AI-KYAM Futura", loc: "Sector 45, Pune", distance: "2.4 km", rating: "4.9", img: "https://images.unsplash.com/photo-1497366216548-37526070297c?auto=format&fit=crop&q=80" },
  { name: "AI-KYAM Nexus", loc: "Cyber City, Delhi", distance: "5.1 km", rating: "4.8", img: "https://images.unsplash.com/photo-1524758631624-e2822e304c36?auto=format&fit=crop&q=80" },
];

export default function Home() {
  return (
    <div className="relative">
      <header className="fixed top-0 w-full z-40 bg-background/80 backdrop-blur-md border-b border-white/5 pt-safe">
        <div className="flex items-center justify-between px-6 py-4">
          <div className="flex items-center gap-2">
            <UserCircle className="w-8 h-8 text-white/80" />
            <div className="flex flex-col">
              <span className="text-[10px] text-gray-400 uppercase tracking-wider">Current Location</span>
              <div className="flex items-center text-sm font-medium">
                <MapPin className="w-3 h-3 text-accent mr-1" /> Pune, IN
              </div>
            </div>
          </div>
          <div className="flex items-center gap-4">
            <Search className="w-6 h-6 text-white/80" />
            <Bell className="w-6 h-6 text-white/80" />
          </div>
        </div>
      </header>

      <section className="pt-32 pb-12 px-6 relative overflow-hidden bg-glow-gradient">
        <motion.div initial={{ opacity: 0, y: 30 }} animate={{ opacity: 1, y: 0 }} transition={{ duration: 0.8 }} className="relative z-10">
          <h1 className="text-5xl md:text-7xl font-bold tracking-tighter mb-4 text-gradient">Intelligent <br /> Workspaces.</h1>
          <p className="text-gray-400 text-lg max-w-md mb-8">Architected for creators, founders, and innovators.</p>
        </motion.div>
      </section>

      <section className="px-6 py-8">
        <div className="grid grid-cols-4 gap-4">
          {QUICK_ACTIONS.map((action, idx) => (
            <motion.div key={idx} initial={{ opacity: 0, scale: 0.9 }} animate={{ opacity: 1, scale: 1 }} transition={{ delay: idx * 0.1 }} className="flex flex-col items-center gap-2 cursor-pointer group">
              <div className="w-16 h-16 rounded-2xl glass-panel flex items-center justify-center group-hover:bg-white/10 transition-all duration-300">
                <action.icon className={`w-7 h-7 ${action.color}`} />
              </div>
              <span className="text-[11px] font-medium text-center text-gray-300">{action.title}</span>
            </motion.div>
          ))}
        </div>
      </section>

      <section className="py-8">
        <div className="px-6 mb-4 flex justify-between items-end">
          <h2 className="text-2xl font-semibold">Near You</h2>
          <span className="text-accent text-sm font-medium">See all</span>
        </div>
        <div className="flex overflow-x-auto gap-6 px-6 pb-8 no-scrollbar snap-x snap-mandatory">
          {SPACES.map((space, idx) => (
            <GlassCard key={idx} className="min-w-[280px] md:min-w-[340px] snap-center">
              <div className="h-48 relative overflow-hidden">
                <img src={space.img} alt={space.name} className="w-full h-full object-cover transition-transform duration-700 hover:scale-110" />
                <div className="absolute top-3 right-3 bg-black/50 backdrop-blur-md px-2 py-1 rounded-md text-xs font-bold flex items-center gap-1">⭐ {space.rating}</div>
              </div>
              <div className="p-5">
                <h3 className="text-lg font-bold mb-1">{space.name}</h3>
                <p className="text-sm text-gray-400 flex items-center gap-1 mb-4"><MapPin className="w-3 h-3" /> {space.loc} • {space.distance}</p>
                <button className="w-full py-2 rounded-xl border border-white/10 hover:bg-white/5 transition-colors text-sm font-medium">View Details</button>
              </div>
            </GlassCard>
          ))}
        </div>
      </section>
    </div>
  );
}
EOF

cat << 'EOF' > src/app/dashboard/page.tsx
"use client";
import GlassCard from "@/components/ui/GlassCard";
import { Activity, Ticket } from "lucide-react";

export default function Dashboard() {
  return (
    <div className="pt-24 px-6 min-h-screen bg-glow-gradient">
      <div className="flex items-center gap-4 mb-8">
        <div className="w-16 h-16 rounded-full bg-gradient-to-tr from-accent to-purple-600 p-1">
          <img src="https://i.pravatar.cc/150?img=11" alt="User" className="w-full h-full rounded-full object-cover border-2 border-background" />
        </div>
        <div>
          <h1 className="text-2xl font-bold">Welcome back.</h1>
          <p className="text-gray-400 text-sm">AI Pass Plus • Active</p>
        </div>
      </div>
      <div className="grid grid-cols-2 gap-4 mb-8">
        <GlassCard className="p-4 flex flex-col justify-center items-center">
          <Ticket className="text-accent mb-2 w-6 h-6" />
          <span className="text-2xl font-bold">12</span>
          <span className="text-xs text-gray-400">Passes Left</span>
        </GlassCard>
        <GlassCard className="p-4 flex flex-col justify-center items-center">
          <Activity className="text-purple-400 mb-2 w-6 h-6" />
          <span className="text-2xl font-bold">84%</span>
          <span className="text-xs text-gray-400">Productivity Score</span>
        </GlassCard>
      </div>
    </div>
  );
}
EOF

cat << 'EOF' > src/app/meeting-rooms/page.tsx
"use client";
import GlassCard from "@/components/ui/GlassCard";
import { Monitor, Users, CalendarDays, Clock } from "lucide-react";

export default function MeetingRooms() {
  return (
    <div className="pt-24 px-6 min-h-screen">
      <h1 className="text-3xl font-bold mb-2">Meeting Rooms</h1>
      <p className="text-gray-400 text-sm mb-8">Intelligent spaces for high-focus collaboration.</p>

      <div className="glass-panel p-4 rounded-2xl mb-8 flex gap-4 overflow-x-auto no-scrollbar">
        <div className="flex-shrink-0 bg-white/10 rounded-xl px-4 py-2 flex items-center gap-2">
          <CalendarDays className="w-4 h-4 text-accent" />
          <span className="text-sm">Today, 12 May</span>
        </div>
      </div>

      <GlassCard className="flex flex-col p-4 gap-4">
        <div className="w-full h-40 bg-gray-800 rounded-xl overflow-hidden relative">
           <img src="https://images.unsplash.com/photo-1517502884422-41eaead166d4?auto=format&fit=crop&q=80" className="w-full h-full object-cover opacity-70" alt="room" />
        </div>
        <div className="flex-1 flex flex-col justify-between">
          <div className="flex justify-between items-start">
            <h3 className="text-xl font-bold">Quantum Boardroom</h3>
            <span className="text-accent font-semibold">₹1,200/hr</span>
          </div>
          <div className="flex gap-3 mt-2 text-xs text-gray-400">
            <span className="flex items-center gap-1"><Users className="w-3 h-3" /> 12 Seats</span>
          </div>
          <button className="mt-4 bg-white/10 hover:bg-accent hover:text-white transition-all w-full py-2 rounded-xl text-sm font-medium">Book Now</button>
        </div>
      </GlassCard>
    </div>
  );
}
EOF

echo "✅ AI-KYAM setup complete!"
echo "➡️ Run the following commands to start the dev server:"
echo ""
echo "cd ai-kyam"
echo "npm run dev"
