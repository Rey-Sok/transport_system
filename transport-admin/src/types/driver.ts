export type DriverStatus = "active" | "on_leave" | "inactive";

export interface Driver {
  id: string;           // "DR-001"
  initials: string;
  avatarColor: string;
  fullName: string;
  phone: string;
  email: string;
  licenseNumber: string;
  licenseExpiry: string;
  status: DriverStatus;
  assignedBus: string;
  totalTrips: number;
  rating: number;       // 1-5
  joinDate: string;
  experience: string;
}
