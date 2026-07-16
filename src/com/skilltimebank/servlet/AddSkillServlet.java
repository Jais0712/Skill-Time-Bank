package com.skilltimebank.servlet;

import com.skilltimebank.dao.UserDAO;
import com.skilltimebank.model.User;

import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/addSkill")
public class AddSkillServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private UserDAO userDAO = new UserDAO();

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        User currentUser = (User) session.getAttribute("currentUser");

        if (currentUser == null) {
            response.sendRedirect("login");
            return;
        }

        String skillName = request.getParameter("skillName");
        String skillType = request.getParameter("skillType");

        if (skillName != null && !skillName.trim().isEmpty() && skillType != null) {
            boolean success = userDAO.addUserSkill(currentUser.getId(), skillName, skillType);
            if (success) {
                // Fetch fresh user object from DB containing the newly added skill
                User freshUser = userDAO.getUserById(currentUser.getId());
                if (freshUser != null) {
                    session.setAttribute("currentUser", freshUser);
                }
            }
        }

        response.sendRedirect("dashboard");
    }
}
