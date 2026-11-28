import { Bus } from "lucide-react";

// Layout only. There is intentionally NO working login yet:
// real authentication must come from the backend (Gin / Supabase).
export default function LoginPage() {
  return (
    <main className="flex min-h-screen items-center justify-center p-4">
      <div className="w-full max-w-sm rounded-lg border border-line bg-white p-6">
        <div className="mb-6 flex items-center gap-2 font-semibold">
          <Bus className="h-5 w-5 text-accent-dark" />
          CamRide Admin
        </div>

        <form className="space-y-4">
          <div>
            <label htmlFor="email" className="mb-1 block text-sm font-medium">
              Email
            </label>
            <input
              id="email"
              type="email"
              disabled
              className="w-full rounded-md border border-line px-3 py-2 text-sm disabled:bg-surface"
            />
          </div>
          <div>
            <label htmlFor="password" className="mb-1 block text-sm font-medium">
              Password
            </label>
            <input
              id="password"
              type="password"
              disabled
              className="w-full rounded-md border border-line px-3 py-2 text-sm disabled:bg-surface"
            />
          </div>
          <button
            type="button"
            disabled
            className="w-full rounded-md bg-accent px-3 py-2 text-sm font-medium text-white disabled:opacity-50"
          >
            Sign in
          </button>
        </form>

        <p className="mt-4 text-xs text-muted">
          Sign-in is not available yet. It will be connected to the backend when the
          authentication API is ready.
        </p>
      </div>
    </main>
  );
}
