import AdminLayout from "@/components/layout/AdminLayout";

// Every page inside the (dashboard) folder is wrapped by this layout.
// TODO: protect these routes once the backend defines authentication.
export default function DashboardGroupLayout({ children }: { children: React.ReactNode }) {
  return <AdminLayout>{children}</AdminLayout>;
}
