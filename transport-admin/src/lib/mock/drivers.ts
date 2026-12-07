import type { Driver } from "@/types/driver";

export const MOCK_DRIVERS: Driver[] = [
  { id: "DR-001", initials: "ហស", avatarColor: "bg-blue-500", fullName: "ហេង សំរិទ្ធ", phone: "+855 85 654 321", email: "heng.samrith@camride.com", licenseNumber: "KH-DL-2019-001", licenseExpiry: "15 មិថុនា 2027", status: "active", assignedBus: "BUS-001", totalTrips: 1842, rating: 4.9, joinDate: "1 មករា 2020", experience: "6 ឆ្នាំ" },
  { id: "DR-002", initials: "នច", avatarColor: "bg-purple-500", fullName: "ណុប ចន្ទ", phone: "+855 93 456 789", email: "nob.chan@camride.com", licenseNumber: "KH-DL-2020-002", licenseExpiry: "20 ធ្នូ 2026", status: "active", assignedBus: "BUS-002", totalTrips: 1256, rating: 4.7, joinDate: "15 មីនា 2021", experience: "5 ឆ្នាំ" },
  { id: "DR-003", initials: "វភ", avatarColor: "bg-emerald-500", fullName: "វ៉ន ភ័ក្ត", phone: "+855 17 012 345", email: "von.pheak@camride.com", licenseNumber: "KH-DL-2018-003", licenseExpiry: "30 មីនា 2028", status: "active", assignedBus: "BUS-003", totalTrips: 2341, rating: 4.8, joinDate: "10 ឧសភា 2018", experience: "8 ឆ្នាំ" },
  { id: "DR-004", initials: "ភស", avatarColor: "bg-amber-500", fullName: "ភីរ៉ូ សំអាង", phone: "+855 69 321 654", email: "phirou.samang@camride.com", licenseNumber: "KH-DL-2017-004", licenseExpiry: "5 សីហា 2025", status: "on_leave", assignedBus: "BUS-007", totalTrips: 2987, rating: 4.6, joinDate: "20 កក្កដា 2017", experience: "9 ឆ្នាំ" },
  { id: "DR-005", initials: "បហ", avatarColor: "bg-rose-500", fullName: "ប្រាក់ ហ៊ុន", phone: "+855 97 901 234", email: "prak.hun@camride.com", licenseNumber: "KH-DL-2021-005", licenseExpiry: "12 ឧសភា 2028", status: "active", assignedBus: "BUS-005", totalTrips: 879, rating: 4.5, joinDate: "1 មិថុនា 2021", experience: "5 ឆ្នាំ" },
  { id: "DR-006", initials: "ដណ", avatarColor: "bg-cyan-500", fullName: "ដែន ណារ៉ូ", phone: "+855 60 234 567", email: "den.narou@camride.com", licenseNumber: "KH-DL-2022-006", licenseExpiry: "18 វិច្ឆិកា 2027", status: "active", assignedBus: "BUS-006", totalTrips: 654, rating: 4.7, joinDate: "1 មីនា 2022", experience: "4 ឆ្នាំ" },
  { id: "DR-007", initials: "មរ", avatarColor: "bg-indigo-500", fullName: "មាស រ​ត្ន", phone: "+855 70 345 678", email: "meas.ratna@camride.com", licenseNumber: "KH-DL-2019-007", licenseExpiry: "25 ធ្នូ 2026", status: "active", assignedBus: "BUS-008", totalTrips: 1543, rating: 4.8, joinDate: "15 សីហា 2019", experience: "7 ឆ្នាំ" },
  { id: "DR-008", initials: "អត", avatarColor: "bg-teal-500", fullName: "អ៊ូ តារ៉ា", phone: "+855 76 567 890", email: "ou.tara@camride.com", licenseNumber: "KH-DL-2020-008", licenseExpiry: "10 កុម្ភៈ 2028", status: "active", assignedBus: "BUS-010", totalTrips: 1123, rating: 4.6, joinDate: "1 ធ្នូ 2020", experience: "6 ឆ្នាំ" },
  { id: "DR-009", initials: "បវ", avatarColor: "bg-blue-600", fullName: "ប៉ែន វុទ្ធ", phone: "+855 61 123 456", email: "pen.vuth@camride.com", licenseNumber: "KH-DL-2016-009", licenseExpiry: "30 ឧសភា 2026", status: "inactive", assignedBus: "—", totalTrips: 3214, rating: 4.4, joinDate: "5 មករា 2016", experience: "10 ឆ្នាំ" },
  { id: "DR-010", initials: "ទណ", avatarColor: "bg-purple-600", fullName: "ទូច ណារ", phone: "+855 12 789 012", email: "touch.nar@camride.com", licenseNumber: "KH-DL-2023-010", licenseExpiry: "22 មិថុនា 2029", status: "active", assignedBus: "—", totalTrips: 342, rating: 4.9, joinDate: "1 កុម្ភៈ 2023", experience: "3 ឆ្នាំ" },
];

export const DRIVER_STATS = {
  total: 45,
  active: 38,
  onLeave: 4,
  inactive: 3,
  avgRating: 4.7,
};
