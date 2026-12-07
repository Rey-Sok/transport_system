# Transport Admin Panel

Frontend for the admin side of the Transport Management System.
Built with Next.js (App Router), React, TypeScript, Tailwind CSS, Lucide React, and Axios.

The backend (Gin / Supabase) and the PostgreSQL database are handled by teammates.
This project only talks to the backend through HTTP, using `src/services/`.

## Run it

```bash
npm install
cp .env.example .env.local   # then set NEXT_PUBLIC_API_BASE_URL
npm run dev                  # http://localhost:3000
```

Other commands: `npm run build` (production build), `npm start` (run the build), `npm run lint` (type check).

## Folder guide

| Folder | What goes here |
| --- | --- |
| `src/app/(auth)` | Pages for signed-out users (login). |
| `src/app/(dashboard)` | Pages that use the sidebar layout. One folder per module. |
| `src/components/layout` | Sidebar, Navbar, and the AdminLayout shell. |
| `src/components/<module>` | Components used by one module (buses, drivers, ...). |
| `src/components/ui` | Small reusable pieces (PageHeader, EmptyState, later: Button, Table, Modal). |
| `src/services` | Axios instance and API endpoint paths. |
| `src/types` | TypeScript interfaces. Draft only: align with the backend schema. |
| `src/hooks` | Custom React hooks (empty for now). |
| `src/lib` | Small helper functions. |
| `src/constants` | Fixed values such as the sidebar menu. |

## Current status

- Layout, navigation, and empty module pages are ready.
- Dashboard overview is built from the Figma design using **mock data** in `src/lib/mock/dashboard.ts`. Delete that file and fetch real data through `src/services` when the backend is ready.
- Login is a disabled placeholder. Real authentication must come from the backend.
- No API calls are made yet.

## Adding a new module

1. Add a folder under `src/app/(dashboard)/` with a `page.tsx`.
2. Add an entry to `src/constants/navigation.ts`.
3. Add its type in `src/types/` and its endpoint in `src/services/endpoints.ts`.
