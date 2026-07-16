<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="com.skilltimebank.model.User" %>
<%@ page import="com.skilltimebank.model.Transaction" %>

<%
    User currentUser = (User) session.getAttribute("currentUser");
    if (currentUser == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    List<Transaction> transactions = (List<Transaction>) request.getAttribute("transactions");
    
    SimpleDateFormat sdf = new SimpleDateFormat("MMM dd, yyyy");
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Skill Time Bank | Wallet</title>
    <link class="style" rel="stylesheet" href="css/style.css">
</head>
<body>

    <!-- Header bar -->
    <header>
        <div class="nav-container">
            <a href="index.html" class="logo">Skill Time Bank</a>
            <div class="nav-actions">
                <a href="dashboard" class="btn btn-secondary">Dashboard</a>
                <a href="marketplace" class="btn btn-secondary">Marketplace</a>
                <a href="wallet" class="btn btn-outline" style="border-color: var(--secondary);">Wallet</a>
                <a href="leaderboard" class="btn btn-secondary">Leaderboard</a>
                <button class="btn btn-primary" onclick="window.location.href='wallet'"><%= currentUser.getFullName() %> (<%= String.format("%.0f", currentUser.getCredits()) %> Credits)</button>
            </div>
        </div>
    </header>

    <!-- Main Content -->
    <main class="main-content">
        <div class="container-app">
            
            <div style="margin-bottom: 2rem;">
                <h1 style="font-family: var(--font-heading); font-size: 2rem;">Your virtual Time Wallet</h1>
                <p style="color: var(--text-secondary);">Manage your Time Credits and review transactional ledger history.</p>
            </div>

            <div class="dashboard-grid">

                <!-- Left Column: Transactions Ledger -->
                <div class="main-board-panel">
                    <div class="table-panel">
                        <div class="panel-header">
                            <h2>Transaction history</h2>
                        </div>
                        <div class="table-wrapper">
                            <table>
                                <thead>
                                    <tr>
                                        <th>Transaction ID</th>
                                        <th>Subject/Activity</th>
                                        <th>Sender / Receiver</th>
                                        <th>Date</th>
                                        <th>Amount</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <% 
                                        if (transactions == null || transactions.isEmpty()) {
                                    %>
                                        <tr>
                                            <td colspan="5" style="text-align: center; color: var(--text-secondary); padding: 2rem 0;">No transaction ledger records found.</td>
                                        </tr>
                                    <% 
                                        } else {
                                            for (Transaction t : transactions) {
                                                boolean isSender = (t.getSenderId() != null && t.getSenderId() == currentUser.getId());
                                                String amountStyle = isSender ? "color: var(--danger); font-weight: bold;" : "color: var(--success); font-weight: bold;";
                                                String amountSign = isSender ? "-" : "+";
                                    %>
                                        <tr>
                                            <td><%= t.getId() %></td>
                                            <td><%= t.getSubject() %></td>
                                            <td>
                                                <span>Student: <strong><%= t.getSenderId() == null ? "System (Welcome)" : t.getSenderName() %></strong></span><br>
                                                <span>Teacher: <strong><%= t.getReceiverName() %></strong></span>
                                            </td>
                                            <td><%= sdf.format(t.getTxnDate()) %></td>
                                            <td style="<%= amountStyle %>"><%= amountSign %><%= String.format("%.0f", t.getAmount()) %> Credit<%= t.getAmount() > 1 ? "s" : "" %></td>
                                        </tr>
                                    <% 
                                            }
                                        } 
                                    %>
                                </tbody>
                            </table>
                        </div>
                    </div>
                </div>

                <!-- Right Column: Wallet Card Widget info -->
                <div class="list-sidebar">
                    
                    <div class="sidebar-panel">
                        <h3>Wallet Summary</h3>
                        <div style="display: flex; flex-direction: column; gap: 1rem;">
                            
                            <div style="border-bottom: 1px solid var(--border-color); padding-bottom: 0.75rem;">
                                <small style="color: var(--text-secondary); text-transform: uppercase; font-size: 0.75rem;">Spendable Balance</small>
                                <div style="font-family: var(--font-heading); font-size: 2.2rem; font-weight: 700; color: var(--warning);"><%= String.format("%.1f", currentUser.getCredits()) %> <span style="font-size: 1.2rem;">Credits</span></div>
                            </div>

                            <div style="border-bottom: 1px solid var(--border-color); padding-bottom: 0.75rem;">
                                <small style="color: var(--text-secondary); text-transform: uppercase; font-size: 0.75rem;">Account Status</small>
                                <div style="font-family: var(--font-heading); font-size: 1.5rem; font-weight: 600; color: var(--accent);">Active Member</div>
                            </div>
                            
                            <div>
                                <small style="color: var(--text-secondary); text-transform: uppercase; font-size: 0.75rem;">Equivalent Hours</small>
                                <div style="font-size: 1rem; font-weight: 500; margin-top: 0.25rem;"><%= String.format("%.0f", currentUser.getCredits()) %> Hours of Learning sessions</div>
                            </div>

                        </div>
                    </div>

                </div>

            </div>

        </div>
    </main>

    <!-- Footer -->
    <footer style="border-top: 1px solid var(--border-color); padding: 2rem 0; text-align: center; color: var(--text-secondary); font-size: 0.9rem; margin-top: 4rem;">
        <div class="container-app">
            &copy; 2026 Skill Time Bank. Designed for P2P Community Development.
        </div>
    </footer>

    <script src="js/main.js"></script>
</body>
</html>
