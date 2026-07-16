package com.skilltimebank.servlet;

import com.skilltimebank.dao.UserDAO;
import com.skilltimebank.model.User;

import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet("/profile")
public class ProfileServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private UserDAO userDAO = new UserDAO();

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String username = request.getParameter("username");
        if (username == null || username.trim().isEmpty()) {
            response.sendRedirect("marketplace");
            return;
        }

        User profileUser = userDAO.getUserByUsername(username);
        if (profileUser == null) {
            response.sendRedirect("marketplace");
            return;
        }

        request.setAttribute("profileUser", profileUser);
        request.getRequestDispatcher("profile.jsp").forward(request, response);
    }
}
