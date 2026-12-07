export type PassengerStatus = "active" | "inactive";

export interface Passenger {
  id: string;           // "#PAX-10493"
  initials: string;     // "CL"
  avatarColor: string;  // tailwind bg color class e.g. "bg-blue-500"
  fullName: string;     // Khmer name
  phone: string;        // "+855 98 765 432"
  email: string;
  trips: number;
  totalSpend: number;   // USD
  status: PassengerStatus;
  gender: string;
  dob: string;
  firstTrip: string;
  lastActive: string;
  nationalId?: string;
  passport?: string;
}
