package com.skilltimebank.servlet;

import com.skilltimebank.dao.UserDAO;
import com.skilltimebank.model.User;

import java.io.IOException;
import java.util.Arrays;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/signup")
public class SignupServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private UserDAO userDAO = new UserDAO();

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.getRequestDispatcher("signup.jsp").forward(request, response);
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String fullName = request.getParameter("fullName");
        String email = request.getParameter("email");
        String password = request.getParameter("password");
        String skillsOfferedRaw = request.getParameter("skillsOffered");
        String skillsWantedRaw = request.getParameter("skillsWanted");

        if (fullName == null || email == null || password == null) {
            request.setAttribute("errorMessage", "Required fields are missing.");
            request.getRequestDispatcher("signup.jsp").forward(request, response);
            return;
        }

        // Generate username
        String username = fullName.toLowerCase().replaceAll("[^a-z0-9]", "");
        if (username.isEmpty()) {
            username = "user" + System.currentTimeMillis() % 10000;
        }

        User newUser = new User();
        newUser.setUsername(username);
        newUser.setFullName(fullName);
        newUser.setEmail(email);
        newUser.setPassword(password);
        newUser.setCredits(5.00); // System Bounty initial reward
        newUser.setEscrow(0.00);
        newUser.setRating(0.00); // Fresh profile rating start
        newUser.setStatus("Available");

        // Parse skills offered
        if (skillsOfferedRaw != null && !skillsOfferedRaw.trim().isEmpty()) {
            String[] offeredArray = skillsOfferedRaw.split(",");
            for (String val : offeredArray) {
                newUser.addOfferedSkill(val.trim());
            }
        }

        // Parse skills wanted
        if (skillsWantedRaw != null && !skillsWantedRaw.trim().isEmpty()) {
            String[] wantedArray = skillsWantedRaw.split(",");
            for (String val : wantedArray) {
                newUser.addWantedSkill(val.trim());
            }
        }

        boolean success = userDAO.createUser(newUser);

        if (success) {
            HttpSession session = request.getSession();
            session.setAttribute("currentUser", newUser);
            response.sendRedirect("dashboard");
        } else {
            request.setAttribute("errorMessage", "Email already registered or registration failed.");
            request.getRequestDispatcher("signup.jsp").forward(request, response);
        }
    }
}
