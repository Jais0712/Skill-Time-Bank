package com.skilltimebank.db;

import com.skilltimebank.dao.BookingDAO;
import com.skilltimebank.dao.UserDAO;
import com.skilltimebank.model.Booking;
import com.skilltimebank.model.User;
import java.text.SimpleDateFormat;
import java.util.Date;

public class TestBookings {
    public static void main(String[] args) {
        BookingDAO bookingDAO = new BookingDAO();
        UserDAO userDAO = new UserDAO();

        try {
            String skillTitle = "Tailwind css";
            String providerName = "pooja";
            String rateParam = "1";
            String dateParam = "2026-07-16";
            String hoursParam = "2";
            String notes = "Test notes";

            double rate = Double.parseDouble(rateParam);
            int hours = Integer.parseInt(hoursParam);
            double totalCost = rate * hours;

            // Assuming Ajay is requester (ID 1)
            User currentUser = userDAO.getUserById(1);
            System.out
                    .println("Requester (Ajay) Credits: " + (currentUser != null ? currentUser.getCredits() : "null"));

            User provider = userDAO.getUserByUsername(providerName);
            if (provider == null) {
                System.out.println("Error: Provider not found!");
                return;
            }
            System.out.println("Provider found: " + provider.getFullName());

            SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
            Date bookingDate = sdf.parse(dateParam);

            Booking booking = new Booking();
            booking.setRequesterId(currentUser.getId());
            booking.setProviderId(provider.getId());
            booking.setSkillTitle(skillTitle);
            booking.setBookingDate(bookingDate);
            booking.setDurationHours(hours);
            booking.setCreditsCost(totalCost);
            booking.setStatus("PENDING");
            booking.setNotes(notes);

            boolean success = bookingDAO.createBooking(booking);
            System.out.println("Booking creation success: " + success);

        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}
