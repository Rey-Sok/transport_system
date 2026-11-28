import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: "CamRide Admin",
  description: "Admin panel for the Transport Management System",
};

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="km" className="font-kantumruy">
      <head>
        <link rel="preconnect" href="https://fonts.googleapis.com" />
        <link rel="preconnect" href="https://fonts.gstatic.com" crossOrigin="anonymous" />
        <link
          href="https://fonts.googleapis.com/css2?family=Kantumruy+Pro:ital,wght@0,100..700;1,100..700&display=swap"
          rel="stylesheet"
        />
      </head>
      <body>{children}</body>
    </html>
  );
}
