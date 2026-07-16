package com.skilltimebank.servlet;

import com.skilltimebank.dao.BookingDAO;
import com.skilltimebank.dao.UserDAO;
import com.skilltimebank.model.Booking;
import com.skilltimebank.model.User;

import java.io.IOException;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/dashboard")
public class DashboardServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private BookingDAO bookingDAO = new BookingDAO();
    private UserDAO userDAO = new UserDAO();

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        User currentUser = (User) session.getAttribute("currentUser");

        if (currentUser == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        // Check for error in query parameter
        String errorParam = request.getParameter("error");
        if (errorParam != null) {
            request.setAttribute("errorMessage", errorParam);
        }

        // Check for actions (Accept/Decline/Complete booking status requests)
        String bookingIdParam = request.getParameter("bookingId");
        String action = request.getParameter("action");

        if (bookingIdParam != null && action != null) {
            try {
                int bookingId = Integer.parseInt(bookingIdParam);
                String status = "";
                if ("accept".equalsIgnoreCase(action)) {
                    status = "ACCEPTED"; // Teacher accepts session request
                } else if ("decline".equalsIgnoreCase(action)) {
                    status = "DECLINED"; // Teacher declines session request
                } else if ("complete".equalsIgnoreCase(action)) {
                    String pin = request.getParameter("pin");
                    if (!bookingDAO.verifyBookingPin(bookingId, pin)) {
                        response.sendRedirect("dashboard?error=Invalid%20Verification%20PIN");
                        return;
                    }
                    status = "COMPLETED"; // Teacher/Student marks session as complete (triggers points transfer)
                }

                if (!status.isEmpty()) {
                    bookingDAO.updateBookingStatus(bookingId, status);
                }
            } catch (NumberFormatException e) {
                e.printStackTrace();
            }

            // Redirect to prevent form submission loop
            response.sendRedirect("dashboard");
            return;
        }

        // Load fresh user profile data (specifically credits & escrow)
        User freshUser = userDAO.getUserById(currentUser.getId());
        session.setAttribute("currentUser", freshUser); // Update session

        // Load active booking sets
        List<Booking> incoming = bookingDAO.getIncomingBookings(freshUser.getId());
        List<Booking> outgoing = bookingDAO.getOutgoingBookings(freshUser.getId());

        request.setAttribute("incomingBookings", incoming);
        request.setAttribute("outgoingBookings", outgoing);

        request.getRequestDispatcher("dashboard.jsp").forward(request, response);
    }
}
