import {
  Bus,
  Building2,
  CalendarCheck,
  CalendarClock,
  LayoutDashboard,
  MapPin,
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
      { label: "កាលវិភាគជើងដំណើរ", href: "/trips", icon: CalendarClock },
      { label: "ការគ្រប់គ្រងដំណើរ", href: "/routes", icon: Route },
      { label: "ទីតាំង", href: "/locations", icon: MapPin },
      { label: "ស្ថានីយ៍", href: "/stations", icon: Building2 },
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
    groupLabel: "រដ្ឋបាល",
    items: [
      { label: "របាយការណ៍ & វិភាគ", href: "/reports", icon: BarChart2 },
      { label: "ការជូនដំណឹង", href: "/notifications", icon: Bell },
      { label: "ការកំណត់ប្រព័ន្ធ", href: "/settings", icon: Settings },
    ],
  },
];

/** Flat list (kept for backwards compat) */
export const NAV_ITEMS: NavItem[] = NAV_GROUPS.flatMap((g) => g.items);

export interface PageMeta {
  title: string;
  description: string;
}

export const PAGE_META: Array<{ prefix: string; meta: PageMeta }> = [
  {
    prefix: "/dashboard",
    meta: {
      title: "ផ្ទាំងគ្រប់គ្រង",
      description: "ទិដ្ឋភាពទូទៅនៃប្រតិបត្តិការ អ្នកដំណើរ និងចំណូលរបស់ក្រុមហ៊ុន",
    },
  },
  {
    prefix: "/bookings",
    meta: {
      title: "ការកក់សំបុត្រ",
      description: "គ្រប់គ្រង និងតាមដានការកក់សំបុត្រ និងការទូទាត់ ABA KHQR",
    },
  },
  {
    prefix: "/trips",
    meta: {
      title: "កាលវិភាគជើងដំណើរ",
      description: "បង្កើត កែប្រែ និងតាមដានកាលវិភាគចេញដំណើរ និងកៅអីទំនេរ",
    },
  },
  {
    prefix: "/routes",
    meta: {
      title: "ការគ្រប់គ្រងដំណើរ",
      description: "គ្រប់គ្រងផ្លូវធ្វើដំណើរ ចម្ងាយ រយៈពេល និងស្ថានីយ៍តាមផ្លូវ",
    },
  },
  {
    prefix: "/locations",
    meta: {
      title: "ទីតាំង",
      description: "គ្រប់គ្រងទីតាំង ខេត្ត-ក្រុង និងចំណុចចេញដំណើរ-គោលដៅ",
    },
  },
  {
    prefix: "/stations",
    meta: {
      title: "ស្ថានីយ៍",
      description: "គ្រប់គ្រងស្ថានីយ៍ឡើង-ចុះតាមទីតាំង និងការកំណត់ចំណតតាមផ្លូវ",
    },
  },
  {
    prefix: "/buses",
    meta: {
      title: "គ្រប់គ្រងយានជំនិះ",
      description: "គ្រប់គ្រង និងតាមដានស្ថានភាព ប្រភេទយានជំនិះ និងប្លង់កៅអី",
    },
  },
  {
    prefix: "/drivers",
    meta: {
      title: "គ្រប់គ្រងបុគ្គលិក",
      description: "គ្រប់គ្រងអ្នកបើកបរ បុគ្គលិក ប្រវត្តិដំណើរ និងស្ថានភាព",
    },
  },
  {
    prefix: "/passengers/",
    meta: {
      title: "ព័ត៌មានលម្អិតអ្នកដំណើរ",
      description: "ពិនិត្យ និងកែប្រែព័ត៌មានលម្អិតរបស់អ្នកដំណើរ",
    },
  },
  {
    prefix: "/passengers",
    meta: {
      title: "ការគ្រប់គ្រងអ្នកដំណើរ",
      description: "គ្រប់គ្រង និងតាមដានព័ត៌មានអ្នកដំណើរ និងស្ថានភាពគណនី",
    },
  },
  {
    prefix: "/reports",
    meta: {
      title: "របាយការណ៍ & វិភាគ",
      description: "ទិន្នន័យស្ថិតិ ចំណូល និងការវិភាគប្រតិបត្តិការប្រចាំខែ",
    },
  },
  {
    prefix: "/notifications",
    meta: {
      title: "ការជូនដំណឹង",
      description: "តាមដានព្រឹត្តិការណ៍ ការជូនដំណឹង និងសកម្មភាពប្រព័ន្ធ",
    },
  },
  {
    prefix: "/settings",
    meta: {
      title: "ការកំណត់ប្រព័ន្ធ",
      description: "គ្រប់គ្រងតួនាទី សិទ្ធិប្រើប្រាស់ វិធីទូទាត់ និងរូបរាងប្រព័ន្ធ",
    },
  },
  {
    prefix: "/profile",
    meta: {
      title: "ព័ត៌មានផ្ទាល់ខ្លួន",
      description: "គ្រប់គ្រងព័ត៌មានគណនី និងការផ្លាស់ប្តូរលេខសម្ងាត់",
    },
  },
];

export function getPageMeta(pathname: string): PageMeta {
  const match = PAGE_META.find((item) => pathname.startsWith(item.prefix));
  return (
    match?.meta ?? {
      title: "CamRide Admin",
      description: "ប្រព័ន្ធគ្រប់គ្រងប្រតិបត្តិការដឹកជញ្ជូន",
    }
  );
}
