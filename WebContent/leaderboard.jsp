<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List" %>
<%@ page import="com.skilltimebank.model.User" %>
<%
    List<User> list = new com.skilltimebank.dao.UserDAO().getAllUsers();
    User currentUser = (User) session.getAttribute("currentUser");
    
    // Sort users by rating desc, then credits desc
    if (list != null) {
        java.util.Collections.sort(list, new java.util.Comparator<User>() {
            public int compare(User o1, User o2) {
                int c = Double.compare(o2.getRating(), o1.getRating());
                if (c != 0) return c;
                return Double.compare(o2.getCredits(), o1.getCredits());
            }
        });
    }
    
    User u1 = (list != null && list.size() > 0) ? list.get(0) : null;
    User u2 = (list != null && list.size() > 1) ? list.get(1) : null;
    User u3 = (list != null && list.size() > 2) ? list.get(2) : null;
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Skill Time Bank | Leaderboard</title>
    <link rel="stylesheet" href="css/style.css">
</head>
<body>

    <!-- Header bar -->
    <header>
        <div class="nav-container">
            <a href="index.html" class="logo">Skill Time Bank</a>
            <div class="nav-actions">
                <% if (currentUser != null) { %>
                    <a href="dashboard" class="btn btn-secondary">Dashboard</a>
                    <a href="marketplace" class="btn btn-secondary">Marketplace</a>
                    <a href="wallet" class="btn btn-secondary">Wallet</a>
                    <a href="leaderboard" class="btn btn-outline" style="border-color: var(--secondary);">Leaderboard</a>
                    <button class="btn btn-primary" onclick="window.location.href='dashboard'"><%= currentUser.getFullName() %> (<%= String.format("%.0f", currentUser.getCredits()) %> Credits)</button>
                    <a href="logout" class="btn btn-secondary" style="opacity: 0.8; margin-left: 0.5rem;">Logout</a>
                <% } else { %>
                    <a href="login" class="btn btn-primary">Login</a>
                    <a href="signup" class="btn btn-secondary">Sign Up</a>
                <% } %>
            </div>
        </div>
    </header>

    <!-- Main Content -->
    <main class="main-content">
        <div class="container-app">
            
            <div style="margin-bottom: 2rem; text-align: center;">
                <h1 style="font-family: var(--font-heading); font-size: 2.2rem;">Community Leaderboard</h1>
                <p style="color: var(--text-secondary); max-width: 600px; margin: 0.5rem auto 0 auto;">Celebrating our top mentors who have shared their hours and knowledge with the community.</p>
            </div>

            <!-- Top 3 podium layout cards -->
            <div class="cards-grid" style="grid-template-columns: repeat(auto-fit, minmax(280px, 1fr)); margin-bottom: 3rem; gap: 1.5rem;">
                
                <!-- 2nd Place -->
                <% if (u2 != null) { %>
                <div class="card-item" style="border-color: #94a3b8; background: linear-gradient(135deg, rgba(148, 163, 184, 0.05) 0%, rgba(21, 28, 44, 0.9) 100%); text-align: center;">
                    <span style="font-size: 2rem; color: #94a3b8; display: block; margin-bottom: 0.5rem;">🥈 #2</span>
                    <h3 style="font-family: var(--font-heading); font-size: 1.25rem;">
                        <a href="profile?username=<%= u2.getUsername() %>" style="color: white; text-decoration: none;"><%= u2.getFullName() %></a>
                    </h3>
                    <p style="color: var(--text-secondary); font-size: 0.9rem;">
                        <%= u2.getOfferedSkills().isEmpty() ? "Generous Mentor" : u2.getOfferedSkills().get(0) %>
                    </p>
                    <div style="margin-top: 1rem; font-size: 1.1rem; font-weight: 700; color: var(--secondary);"><%= String.format("%.0f", u2.getCredits()) %> Credits Portfolio</div>
                    <div class="rating-badge" style="justify-content: center; margin: 0.5rem auto 0 auto; width: fit-content;">★ <%= String.format("%.1f", u2.getRating()) %></div>
                </div>
                <% } %>

                <!-- 1st Place -->
                <% if (u1 != null) { %>
                <div class="card-item" style="border-color: var(--warning); background: linear-gradient(135deg, rgba(245, 158, 11, 0.05) 0%, rgba(21, 28, 44, 0.9) 100%); text-align: center; transform: scale(1.05);">
                    <span style="font-size: 2.5rem; color: var(--warning); display: block; margin-bottom: 0.5rem;">👑 #1</span>
                    <h3 style="font-family: var(--font-heading); font-size: 1.4rem;">
                        <a href="profile?username=<%= u1.getUsername() %>" style="color: white; text-decoration: none;"><%= u1.getFullName() %></a>
                    </h3>
                    <p style="color: var(--text-secondary); font-size: 0.9rem;">
                        <%= u1.getOfferedSkills().isEmpty() ? "Python Guildmaster" : u1.getOfferedSkills().get(0) %>
                    </p>
                    <div style="margin-top: 1rem; font-size: 1.25rem; font-weight: 700; color: var(--warning);"><%= String.format("%.0f", u1.getCredits()) %> Credits Portfolio</div>
                    <div class="rating-badge" style="justify-content: center; margin: 0.5rem auto 0 auto; width: fit-content;">★ <%= String.format("%.1f", u1.getRating()) %></div>
                </div>
                <% } %>

                <!-- 3rd Place -->
                <% if (u3 != null) { %>
                <div class="card-item" style="border-color: #b45309; background: linear-gradient(135deg, rgba(180, 83, 9) 0%, rgba(21, 28, 44, 0.9) 100%); text-align: center;">
                    <span style="font-size: 2rem; color: #cd7f32; display: block; margin-bottom: 0.5rem;">🥉 #3</span>
                    <h3 style="font-family: var(--font-heading); font-size: 1.25rem;">
                        <a href="profile?username=<%= u3.getUsername() %>" style="color: white; text-decoration: none;"><%= u3.getFullName() %></a>
                    </h3>
                    <p style="color: var(--text-secondary); font-size: 0.9rem;">
                        <%= u3.getOfferedSkills().isEmpty() ? "Expert Learner" : u3.getOfferedSkills().get(0) %>
                    </p>
                    <div style="margin-top: 1rem; font-size: 1.1rem; font-weight: 700; color: var(--secondary);"><%= String.format("%.0f", u3.getCredits()) %> Credits Portfolio</div>
                    <div class="rating-badge" style="justify-content: center; margin: 0.5rem auto 0 auto; width: fit-content;">★ <%= String.format("%.1f", u3.getRating()) %></div>
                </div>
                <% } %>

            </div>

            <!-- Full Leaderboard Table list -->
            <div class="table-panel" style="margin-bottom: 2rem;">
                <div class="panel-header">
                    <h2>Full Leaderboard rankings</h2>
                </div>
                <div class="table-wrapper">
                    <table>
                        <thead>
                            <tr>
                                <th>Rank</th>
                                <th>Name</th>
                                <th>Primary Skills</th>
                                <th>Time Wallet Balance</th>
                                <th>Rating Stars</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% 
                                if (list != null) {
                                    int rank = 1;
                                    for (User u : list) {
                                        String skillsLabel = u.getOfferedSkills().isEmpty() ? "General Mentorship" : String.join(", ", u.getOfferedSkills());
                                        String decoration = "";
                                        if (rank == 1) decoration = "style=\"font-weight: bold; color: var(--warning);\"";
                                        else if (rank == 2) decoration = "style=\"font-weight: bold; color: #94a3b8;\"";
                                        else if (rank == 3) decoration = "style=\"font-weight: bold; color: #cd7f32;\"";
                                        
                                        String nameSuffix = "";
                                        if (currentUser != null && u.getId() == currentUser.getId()) {
                                            nameSuffix = " (You)";
                                        }
                            %>
                                <tr>
                                    <td <%= decoration %>>#<%= rank %></td>
                                    <td><strong><a href="profile?username=<%= u.getUsername() %>" style="color: white; text-decoration: none;"><%= u.getFullName() %></a><%= nameSuffix %></strong></td>
                                    <td><%= skillsLabel %></td>
                                    <td><%= String.format("%.0f", u.getCredits()) %> Credits</td>
                                    <td><%= String.format("%.1f", u.getRating()) %> ★</td>
                                </tr>
                            <% 
                                        rank++;
                                    }
                                } 
                            %>
                        </tbody>
                    </table>
                </div>
            </div>

        </div>
    </main>

    <!-- Footer -->
    <footer style="border-top: 1px solid var(--border-color); padding: 2rem 0; text-align: center; color: var(--text-secondary); font-size: 0.9rem;">
        <div class="container-app">
            &copy; 2026 Skill Time Bank. Designed for P2P Community Development.
        </div>
    </footer>

    <script src="js/main.js"></script>
</body>
</html>
