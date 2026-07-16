<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="com.skilltimebank.model.User" %>
<%@ page import="com.skilltimebank.model.Booking" %>

<%
    User currentUser = (User) session.getAttribute("currentUser");
    if (currentUser == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    List<Booking> incoming = (List<Booking>) request.getAttribute("incomingBookings");
    List<Booking> outgoing = (List<Booking>) request.getAttribute("outgoingBookings");
    
    SimpleDateFormat sdf = new SimpleDateFormat("MMM dd, yyyy");
    
    // Count hosted classes
    int hostedCount = 0;
    if (incoming != null) {
        for (Booking b : incoming) {
            if ("COMPLETED".equalsIgnoreCase(b.getStatus())) {
                hostedCount++;
            }
        }
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Skill Time Bank | Dashboard</title>
    <link rel="stylesheet" href="css/style.css">
</head>
<body>

    <!-- Header bar -->
    <header>
        <div class="nav-container">
            <a href="index.html" class="logo">Skill Time Bank</a>
            <div class="nav-actions">
                <a href="dashboard" class="btn btn-outline" style="border-color: var(--secondary);">Dashboard</a>
                <a href="marketplace" class="btn btn-secondary">Marketplace</a>
                <a href="wallet" class="btn btn-secondary">Wallet</a>
                <a href="leaderboard" class="btn btn-secondary">Leaderboard</a>
                <a href="logout" class="btn btn-secondary" style="opacity: 0.8;">Logout</a>
            </div>
        </div>
    </header>

    <!-- Main Content -->
    <main class="main-content">
        <div class="container-app">
            
            <!-- Welcome Header -->
            <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 2rem;">
                <div>
                    <h1 style="font-family: var(--font-heading); font-size: 2rem;">Hi, <%= currentUser.getFullName() %>!</h1>
                    <p style="color: var(--text-secondary);">Here is your Skill Time Bank activity status today.</p>
                </div>
                <a href="marketplace" class="btn btn-primary">+ Discover New Skills</a>
            </div>

            <% 
                String error = (String) request.getAttribute("errorMessage");
                if (error != null) {
            %>
                <div style="background-color: rgba(239, 68, 68, 0.1); border: 1px solid var(--danger); color: var(--danger); padding: 0.75rem; border-radius: 6px; margin-bottom: 1.5rem; font-size: 0.9rem;">
                    <%= error %>
                </div>
            <% 
                } 
            %>

            <!-- Stats strip -->
            <section class="stats-strip" style="margin-bottom: 2rem;">
                <div class="stat-widget">
                    <span class="label">Time Credits Wallet</span>
                    <span class="num-val credits-count"><%= String.format("%.0f", currentUser.getCredits()) %> Credits</span>
                </div>
                <div class="stat-widget">
                    <span class="label">Pending Sessions</span>
                    <%
                        int pendingSessionsCount = 0;
                        if (incoming != null) {
                            for (Booking b : incoming) {
                                if ("PENDING".equalsIgnoreCase(b.getStatus()) || "ACCEPTED".equalsIgnoreCase(b.getStatus())) {
                                    pendingSessionsCount++;
                                }
                            }
                        }
                        if (outgoing != null) {
                            for (Booking b : outgoing) {
                                if ("PENDING".equalsIgnoreCase(b.getStatus()) || "ACCEPTED".equalsIgnoreCase(b.getStatus())) {
                                    pendingSessionsCount++;
                                }
                            }
                        }
                    %>
                    <span class="num-val" style="color: var(--accent);"><%= pendingSessionsCount %> Booked</span>
                </div>
                <div class="stat-widget">
                    <span class="label">Sessions Hosted</span>
                    <span class="num-val" style="color: var(--success);"><%= hostedCount %> Classes</span>
                </div>
                <div class="stat-widget">
                    <span class="label">Teacher Rating</span>
                    <span class="num-val" style="color: var(--warning);"><%= String.format("%.1f", currentUser.getRating()) %> ★</span>
                </div>
            </section>

            <!-- Dashboard Grid split -->
            <div class="dashboard-grid">

                <!-- Left Column: Core Booking Tables -->
                <div class="main-board-panel">
                    
                    <!-- incoming requests from other students wishing to learn from User -->
                    <div class="table-panel">
                        <div class="panel-header">
                            <h2>Incoming Student Requests (You are the Teacher)</h2>
                        </div>
                        <div class="table-wrapper">
                            <table>
                                <thead>
                                    <tr>
                                        <th>Student</th>
                                        <th>Skill Requested</th>
                                        <th>Date &amp; Duration</th>
                                        <th>Credit Offer</th>
                                        <th>Action</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <% 
                                        if (incoming == null || incoming.isEmpty()) {
                                    %>
                                        <tr>
                                            <td colspan="5" style="text-align: center; color: var(--text-secondary); padding: 2rem 0;">No incoming student requests found.</td>
                                        </tr>
                                    <% 
                                        } else {
                                            for (Booking b : incoming) {
                                    %>
                                        <tr>
                                             <td>
                                                 <a href="profile?username=<%= b.getRequesterUsername() %>" style="color: var(--secondary); text-decoration: none; font-weight: 500;"><%= b.getRequesterName() %></a>
                                                 <div style="font-size: 0.8rem; color: var(--text-secondary); margin-top: 0.1rem;"><%= b.getRequesterEmail() %></div>
                                                 <% if (b.getNotes() != null && !b.getNotes().trim().isEmpty()) { %>
                                                     <div style="font-size: 0.8rem; color: var(--text-secondary); margin-top: 0.25rem; font-style: italic; max-width: 250px; word-wrap: break-word;">
                                                         "<%= b.getNotes() %>"
                                                     </div>
                                                 <% } %>
                                             </td>
                                            <td><%= b.getSkillTitle() %></td>
                                            <td><%= sdf.format(b.getBookingDate()) %> (<%= b.getDurationHours() %> Hours)</td>
                                            <td><%= String.format("%.0f", b.getCreditsCost()) %> Credits</td>
                                            <td>
                                                <% if ("PENDING".equalsIgnoreCase(b.getStatus())) { %>
                                                    <a href="dashboard?bookingId=<%= b.getId() %>&action=accept" class="btn btn-primary" style="padding: 0.4rem 0.8rem; font-size: 0.8rem; text-decoration: none;">Accept Request</a>
                                                    <a href="dashboard?bookingId=<%= b.getId() %>&action=decline" class="btn btn-secondary" style="padding: 0.4rem 0.8rem; font-size: 0.8rem; border-color: var(--danger); color: var(--danger); margin-left: 0.4rem; text-decoration: none;">Decline</a>
                                                <% } else if ("ACCEPTED".equalsIgnoreCase(b.getStatus())) { %>
                                                    <form action="dashboard" method="GET" style="display: flex; gap: 0.35rem; align-items: center; margin: 0;">
                                                        <input type="hidden" name="bookingId" value="<%= b.getId() %>">
                                                        <input type="hidden" name="action" value="complete">
                                                        <input type="text" name="pin" placeholder="Enter PIN" required style="padding: 0.4rem; border: 1px solid var(--border-color); border-radius: 4px; background: rgba(0,0,0,0.2); color: var(--text-main); font-size: 0.8rem; width: 80px; text-align: center;">
                                                        <button type="submit" class="btn btn-primary" style="padding: 0.4rem 0.8rem; font-size: 0.8rem; background-color: var(--success); border-color: var(--success);">Complete</button>
                                                    </form>
                                                <% } else { %>
                                                    <span class="status-capsule <%= "COMPLETED".equalsIgnoreCase(b.getStatus()) ? "status-completed" : "status-declined" %>"><%= b.getStatus() %></span>
                                                <% } %>
                                            </td>
                                        </tr>
                                    <% 
                                            }
                                        } 
                                    %>
                                </tbody>
                            </table>
                        </div>
                    </div>

                    <!-- sent requests where User wants to learn from other teachers -->
                    <div class="table-panel">
                        <div class="panel-header">
                            <h2>Requests Sent to Teachers (You are the Student)</h2>
                        </div>
                        <div class="table-wrapper">
                            <table>
                                <thead>
                                    <tr>
                                        <th>Teacher</th>
                                        <th>Skill Title</th>
                                        <th>Scheduled Date</th>
                                        <th>Time Credits</th>
                                        <th>Approval Status</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <% 
                                        if (outgoing == null || outgoing.isEmpty()) {
                                    %>
                                        <tr>
                                            <td colspan="5" style="text-align: center; color: var(--text-secondary); padding: 2rem 0;">No sent requests found.</td>
                                        </tr>
                                    <% 
                                        } else {
                                            for (Booking b : outgoing) {
                                    %>
                                        <tr>
                                             <td>
                                                 <a href="profile?username=<%= b.getProviderUsername() %>" style="color: var(--secondary); text-decoration: none; font-weight: 500;"><%= b.getProviderName() %></a>
                                                 <div style="font-size: 0.8rem; color: var(--text-secondary); margin-top: 0.1rem;"><%= b.getProviderEmail() %></div>
                                                 <% if (b.getNotes() != null && !b.getNotes().trim().isEmpty()) { %>
                                                     <div style="font-size: 0.8rem; color: var(--text-secondary); margin-top: 0.25rem; font-style: italic; max-width: 250px; word-wrap: break-word;">
                                                         "<%= b.getNotes() %>"
                                                     </div>
                                                 <% } %>
                                             </td>
                                            <td><%= b.getSkillTitle() %></td>
                                            <td><%= sdf.format(b.getBookingDate()) %> (<%= b.getDurationHours() %> Hours)</td>
                                            <td><%= String.format("%.0f", b.getCreditsCost()) %> Credits</td>
                                            <td>
                                                <span class="status-capsule <%= "PENDING".equalsIgnoreCase(b.getStatus()) ? "status-pending" : ("ACCEPTED".equalsIgnoreCase(b.getStatus()) ? "status-pending" : ("COMPLETED".equalsIgnoreCase(b.getStatus()) ? "status-completed" : "status-declined")) %>" style="<%= "ACCEPTED".equalsIgnoreCase(b.getStatus()) ? "background-color: var(--accent); color: #000;" : "" %>">
                                                    <%= b.getStatus() %>
                                                </span>
                                                <% if ("ACCEPTED".equalsIgnoreCase(b.getStatus()) && b.getVerificationPin() != null) { %>
                                                    <div style="font-size: 0.8rem; margin-top: 0.25rem; color: var(--accent); font-weight: bold;">
                                                        Verification PIN: <%= b.getVerificationPin() %>
                                                    </div>
                                                <% } %>
                                            </td>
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

                <!-- Right Column: Notifications Feed & Your Listings -->
                <div class="list-sidebar">
                    
                    <div class="sidebar-panel">
                        <h3>Notifications</h3>
                        <div class="notification-feed">
                            <%
                                boolean hasNotifications = false;
                                if (incoming != null) {
                                    for (Booking b : incoming) {
                                        if ("PENDING".equalsIgnoreCase(b.getStatus())) {
                                            hasNotifications = true;
                            %>
                                <div class="notification-item unread">
                                    <strong><%= b.getRequesterName() %></strong> requested: "<%= b.getSkillTitle() %>" for <%= sdf.format(b.getBookingDate()) %>.
                                </div>
                            <%
                                        }
                                    }
                                }
                                
                                if (outgoing != null) {
                                    for (Booking b : outgoing) {
                                        if ("COMPLETED".equalsIgnoreCase(b.getStatus())) {
                                            hasNotifications = true;
                            %>
                                <div class="notification-item">
                                    Learning Session complete: Spent <%= String.format("%.0f", b.getCreditsCost()) %> Credit with <strong><%= b.getProviderName() %></strong>.
                                </div>
                            <%
                                        }
                                    }
                                }
                                
                                if (!hasNotifications) {
                            %>
                                <div class="notification-item">
                                    Welcome offer: 5 free Time Credits added to wallet.
                                </div>
                            <% } %>
                        </div>
                    </div>

                    <div class="sidebar-panel">
                        <h3>Your Offered Skills</h3>
                        <div style="display: flex; flex-direction: column; gap: 0.6rem;">
                            <% if (currentUser.getOfferedSkills().isEmpty()) { %>
                                <p style="font-size: 0.85rem; color: var(--text-secondary);">You have not listed any skills yet.</p>
                            <% } else { 
                                for (String skill : currentUser.getOfferedSkills()) { %>
                                    <div style="background-color: rgba(11,15,23,0.4); padding: 0.75rem; border-radius: 8px; border: 1px solid var(--border-color);">
                                        <h4 style="font-size: 0.95rem; font-weight: 600; margin-bottom: 0.25rem;"><%= skill %></h4>
                                        <span class="badge badge-offered">Offered</span>
                                        <span style="font-size: 0.8rem; color: var(--text-secondary); float: right;">1 Credit / Hour</span>
                                    </div>
                            <% } 
                            } %>
                            <button class="btn btn-outline" style="width: 100%; font-size: 0.85rem;" data-open-modal="addSkillModal">+ Add New Skill</button>
                        </div>
                    </div>

                </div>

            </div>

        </div>
    </main>

    <!-- Overlay Pop-up Modal: Add New Skill -->
    <div id="addSkillModal" class="modal-overlay">
        <div class="modal-content">
            <div class="modal-header">
                <h3>Add New Skill</h3>
                <button class="close-btn">&times;</button>
            </div>
            <form action="addSkill" method="POST">
                <div class="form-group">
                    <label for="skillNameField">Skill Name</label>
                    <input type="text" id="skillNameField" name="skillName" placeholder="e.g. React, C++ Basics, Digital Design" required>
                </div>
                
                <div class="form-group">
                    <label for="skillTypeField">Listing Mode</label>
                    <select id="skillTypeField" name="skillType" required>
                        <option value="OFFERED">I want to Teach (Offered Skill)</option>
                        <option value="WANTED">I want to Learn (Desired Skill)</option>
                    </select>
                </div>

                <div style="background-color: rgba(6, 182, 212, 0.05); padding: 0.75rem; border-radius: 8px; border: 1px solid rgba(6, 182, 212, 0.2); font-size: 0.85rem; margin-top: 1rem; margin-bottom: 1.5rem; color: var(--text-secondary); line-height: 1.4;">
                    Your skill will immediately become listable on the marketplace and exchangeable for Credits at the community base rate (<strong>1 Credit/hr</strong>).
                </div>

                <button type="submit" class="btn btn-primary" style="width: 100%;">Add Skill to Portfolio</button>
            </form>
        </div>
    </div>

    <!-- Footer -->
    <footer style="border-top: 1px solid var(--border-color); padding: 2rem 0; text-align: center; color: var(--text-secondary); font-size: 0.9rem; margin-top: 4rem;">
        <div class="container-app">
            &copy; 2026 Skill Time Bank. Designed for P2P Community Development.
        </div>
    </footer>

    <script src="js/main.js"></script>
</body>
</html>
