export type BookingStatus = "confirmed" | "pending" | "cancelled";

export interface Booking {
  id: string;           // "#BK-20481"
  passengerId: string;
  passengerName: string;
  passengerPhone: string;
  passengerInitials: string;
  avatarColor: string;
  route: string;        // "ភ្នំពេញ → សៀមរាប"
  busType: string;
  seatNumber: string;
  travelDate: string;
  travelTime: string;
  amount: number;
  status: BookingStatus;
  bookedAt: string;
}
