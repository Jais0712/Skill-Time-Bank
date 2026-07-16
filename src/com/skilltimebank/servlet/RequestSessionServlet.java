package com.skilltimebank.servlet;

import com.skilltimebank.dao.BookingDAO;
import com.skilltimebank.dao.UserDAO;
import com.skilltimebank.model.Booking;
import com.skilltimebank.model.User;

import java.io.IOException;
import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.util.Date;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/requestSession")
public class RequestSessionServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private BookingDAO bookingDAO = new BookingDAO();
    private UserDAO userDAO = new UserDAO();

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        User currentUser = (User) session.getAttribute("currentUser");

        if (currentUser == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        String skillTitle = request.getParameter("skillTitle");
        String providerName = request.getParameter("teacherName"); // Retrieve provider username
        String rateParam = request.getParameter("skillRate");
        String dateParam = request.getParameter("bookingDate");
        String hoursParam = request.getParameter("durationHours");
        String notes = request.getParameter("notes");

        if (skillTitle == null || providerName == null || rateParam == null || dateParam == null
                || hoursParam == null) {
            response.sendRedirect("marketplace");
            return;
        }

        try {
            double rate = Double.parseDouble(rateParam);
            int hours = Integer.parseInt(hoursParam);
            double totalCost = rate * hours;

            // Fetch provider User by username
            User provider = userDAO.getUserByUsername(providerName);
            if (provider == null) {
                response.sendRedirect("marketplace");
                return;
            }

            // Parse Date
            SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
            Date bookingDate = sdf.parse(dateParam);

            // Construct Booking
            Booking booking = new Booking();
            booking.setRequesterId(currentUser.getId());
            booking.setProviderId(provider.getId());
            booking.setSkillTitle(skillTitle);
            booking.setBookingDate(bookingDate);
            booking.setDurationHours(hours);
            booking.setCreditsCost(totalCost);
            booking.setStatus("PENDING");
            booking.setNotes(notes != null ? notes : "");

            boolean success = bookingDAO.createBooking(booking);
            if (success) {
                // Refresh local session user stats
                User freshUser = userDAO.getUserById(currentUser.getId());
                session.setAttribute("currentUser", freshUser);
            }
        } catch (NumberFormatException | ParseException e) {
            e.printStackTrace();
        }

        response.sendRedirect("dashboard");
    }
}
