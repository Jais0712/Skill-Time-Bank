package com.skilltimebank.servlet;

import com.skilltimebank.dao.TransactionDAO;
import com.skilltimebank.dao.UserDAO;
import com.skilltimebank.model.Transaction;
import com.skilltimebank.model.User;

import java.io.IOException;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/wallet")
public class WalletServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private TransactionDAO transactionDAO = new TransactionDAO();
    private UserDAO userDAO = new UserDAO();

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        User currentUser = (User) session.getAttribute("currentUser");

        if (currentUser == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        // Fetch fresh balance details
        User freshUser = userDAO.getUserById(currentUser.getId());
        session.setAttribute("currentUser", freshUser);

        // Fetch ledger items
        List<Transaction> transactions = transactionDAO.getTransactionsForUser(freshUser.getId());
        request.setAttribute("transactions", transactions);

        request.getRequestDispatcher("wallet.jsp").forward(request, response);
    }
}
