import {
  Bus,
  CalendarCheck,
  LayoutDashboard,
  Route,
  Settings,
  UserRound,
  Users,
  BarChart2,
  Bell,
  type LucideIcon,
} from "lucide-react";

export interface NavItem {
  label: string;
  href: string;
  icon: LucideIcon;
}

export interface NavGroup {
  groupLabel: string;
  items: NavItem[];
}

/** Grouped navigation for the sidebar */
export const NAV_GROUPS: NavGroup[] = [
  {
    groupLabel: "គ្រប់គ្រង",
    items: [
      { label: "ផ្ទាំងគ្រប់គ្រង", href: "/dashboard", icon: LayoutDashboard },
      { label: "ការកក់សំបុត្រ", href: "/bookings", icon: CalendarCheck },
      { label: "ការគ្រប់គ្រងដំណើរ", href: "/routes", icon: Route },
    ],
  },
  {
    groupLabel: "យានជំនិះ & បុគ្គលិក",
    items: [
      { label: "យានជំនិះ", href: "/buses", icon: Bus },
      { label: "បុគ្គលិក", href: "/drivers", icon: UserRound },
      { label: "អ្នកដំណើរ", href: "/passengers", icon: Users },
    ],
  },
  {
    groupLabel: "រចនា",
    items: [
      { label: "របាយការណ៍ & វិភាគ", href: "/reports", icon: BarChart2 },
      { label: "ការជូនដំណឹង", href: "/notifications", icon: Bell },
      { label: "ការកំណត់ប្រព័ន្ធ", href: "/settings", icon: Settings },
    ],
  },
];

/** Flat list (kept for backwards compat) */
export const NAV_ITEMS: NavItem[] = NAV_GROUPS.flatMap((g) => g.items);
