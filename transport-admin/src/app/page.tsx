import { redirect } from "next/navigation";

// "/" has no content of its own. Send people to the dashboard.
export default function HomePage() {
  redirect("/dashboard");
}
