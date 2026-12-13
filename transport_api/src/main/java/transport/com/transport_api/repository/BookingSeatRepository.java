package transport.com.transport_api.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import transport.com.transport_api.entity.Booking;

import java.util.List;

public interface BookingSeatRepository extends JpaRepository<Booking.BookingSeat, Integer> {

    @Query("""
            SELECT bs FROM BookingSeat bs
            JOIN FETCH bs.tripSeat ts
            JOIN FETCH ts.seat s
            WHERE bs.booking.bookingId = :bookingId
              AND bs.isActive = true
            ORDER BY s.seatRow ASC, s.seatColumn ASC
            """)
    List<Booking.BookingSeat> findActiveByBookingId(@Param("bookingId") Integer bookingId);

    @Query("""
            SELECT bs FROM BookingSeat bs
            JOIN FETCH bs.tripSeat ts
            JOIN FETCH ts.seat s
            WHERE bs.booking.bookingId IN :bookingIds
              AND bs.isActive = true
            ORDER BY s.seatRow ASC, s.seatColumn ASC
            """)
    List<Booking.BookingSeat> findActiveByBookingIds(@Param("bookingIds") List<Integer> bookingIds);
}
