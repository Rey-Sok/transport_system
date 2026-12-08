"use client";

import { useEffect, useState } from "react";
import { useRouter } from "next/navigation";
import Navbar from "./Navbar";
import Sidebar from "./Sidebar";
import { getAccessToken, getStoredUser } from "@/services/api";
import { getMe } from "@/services/auth";
import type { StaffUser } from "@/types/api";

/**
 * The shell around every dashboard page: sidebar + top bar + content area.
 * Verifies authentication token and fetches the logged-in user's profile.
 */
export default function AdminLayout({ children }: { children: React.ReactNode }) {
  const router = useRouter();
  const [sidebarOpen, setSidebarOpen] = useState(false);
  const [authorized, setAuthorized] = useState(false);
  const [user, setUser] = useState<StaffUser | null>(null);

  useEffect(() => {
    const token = getAccessToken();
    if (!token) {
      router.replace("/login");
      return;
    }

    setAuthorized(true);
    const cached = getStoredUser();
    if (cached) setUser(cached);

    getMe()
      .then((profile) => {
        if (profile) setUser(profile);
      })
      .catch(() => {
        // 401 is handled by Axios interceptor (refresh or redirect to /login)
      });
  }, [router]);

  if (!authorized) {
    return (
      <div className="flex min-h-screen items-center justify-center bg-surface text-sm text-muted">
        កំពុងផ្ទៀងផ្ទាត់ការចូលប្រើ...
      </div>
    );
  }

  return (
    <div className="min-h-screen">
      <Sidebar open={sidebarOpen} onClose={() => setSidebarOpen(false)} />
      <div className="lg:pl-64">
        <Navbar onMenuClick={() => setSidebarOpen(true)} user={user} />
        <main className="p-4 sm:p-6">{children}</main>
      </div>
    </div>
  );
}
