<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.skilltimebank.model.User" %>
<%@ page import="java.util.List" %>
<%
    User currentUser = (User) session.getAttribute("currentUser");
    User profileUser = (User) request.getAttribute("profileUser");
    if (profileUser == null) {
        response.sendRedirect("marketplace");
        return;
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Skill Time Bank | <%= profileUser.getFullName() %>'s Profile</title>
    <link rel="stylesheet" href="css/style.css">
    <style>
        .profile-btn {
            background-color: var(--secondary);
            border-color: var(--secondary);
        }
        .profile-btn:hover {
            background-color: #0891b2;
            border-color: #0891b2;
        }
    </style>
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
                    <a href="leaderboard" class="btn btn-secondary">Leaderboard</a>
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
            
            <div style="margin-bottom: 2rem; display: flex; align-items: center; gap: 1.5rem;">
                <div class="user-avatar-placeholder" style="width: 70px; height: 70px; font-size: 2rem; background: linear-gradient(135deg, var(--secondary) 0%, var(--primary) 100%);">
                    <%= profileUser.getFullName().substring(0, 1).toUpperCase() %>
                </div>
                <div>
                    <h1 style="font-family: var(--font-heading); font-size: 2.2rem; margin: 0;"><%= profileUser.getFullName() %></h1>
                    <p style="color: var(--text-secondary); margin: 0.25rem 0 0 0;">Member Profile &amp; Skill Credit Portfolio</p>
                </div>
            </div>

            <!-- Stats strip -->
            <section class="stats-strip" style="margin-bottom: 2rem;">
                <div class="stat-widget">
                    <span class="label">Time Credits Wallet</span>
                    <span class="num-val credits-count"><%= String.format("%.0f", profileUser.getCredits()) %> Credits</span>
                </div>
                <div class="stat-widget">
                    <span class="label">Account Status</span>
                    <span class="num-val" style="color: var(--success);"><%= profileUser.getStatus() %></span>
                </div>
                <div class="stat-widget">
                    <span class="label">Skills Offered</span>
                    <span class="num-val" style="color: var(--accent);"><%= profileUser.getOfferedSkills().size() %> Skills</span>
                </div>
                <div class="stat-widget">
                    <span class="label">Mentor Rating</span>
                    <span class="num-val" style="color: var(--warning);"><%= String.format("%.1f", profileUser.getRating()) %> ★</span>
                </div>
            </section>

            <!-- Grid Layout -->
            <div class="dashboard-grid">

                <!-- Left Column: Skills Details -->
                <div class="main-board-panel">
                    
                    <!-- Offered Skills -->
                    <div class="table-panel" style="margin-bottom: 2rem;">
                        <div class="panel-header">
                            <h2>Offered Skills (Teach Mode)</h2>
                        </div>
                        <div class="table-wrapper">
                            <table>
                                <thead>
                                    <tr>
                                        <th>Skill</th>
                                        <th>Rate</th>
                                        <th>Session Mode</th>
                                        <th>Action</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <% 
                                        List<String> offered = profileUser.getOfferedSkills();
                                        if (offered == null || offered.isEmpty()) {
                                    %>
                                        <tr>
                                            <td colspan="4" style="text-align: center; color: var(--text-secondary); padding: 2rem 0;">This member hasn't listed any skills to teach yet.</td>
                                        </tr>
                                    <% 
                                        } else {
                                            for (String s : offered) {
                                    %>
                                        <tr>
                                            <td><strong><%= s %></strong></td>
                                            <td><span style="color: var(--warning); font-weight: 600;">1 Credit / Hour</span></td>
                                            <td><span class="status-capsule status-completed">Online Class</span></td>
                                            <td>
                                                <% if (currentUser != null && profileUser.getId() == currentUser.getId()) { %>
                                                    <span style="font-size: 0.85rem; color: var(--text-secondary);">Your Skill</span>
                                                <% } else { %>
                                                    <button class="btn btn-primary" style="padding: 0.4rem 0.8rem; font-size: 0.8rem;" 
                                                        data-open-modal="bookingModal" 
                                                        data-skill-title="<%= s %>" 
                                                        data-offered-skills="<%= String.join("|", offered) %>"
                                                        data-teacher-name="<%= profileUser.getUsername() %>" 
                                                        data-skill-rate="1">Request Session</button>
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

                    <!-- Wanted Skills -->
                    <div class="table-panel">
                        <div class="panel-header">
                            <h2>Desired Skills (Learn Mode)</h2>
                        </div>
                        <div class="table-wrapper">
                            <table>
                                <thead>
                                    <tr>
                                        <th>Skill</th>
                                        <th>Rate Offer</th>
                                        <th>Avidity Status</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <% 
                                        List<String> wanted = profileUser.getWantedSkills();
                                        if (wanted == null || wanted.isEmpty()) {
                                    %>
                                        <tr>
                                            <td colspan="3" style="text-align: center; color: var(--text-secondary); padding: 2rem 0;">This member hasn't listed any desired skills yet.</td>
                                        </tr>
                                    <% 
                                        } else {
                                            for (String s : wanted) {
                                    %>
                                        <tr>
                                            <td><strong><%= s %></strong></td>
                                            <td><span style="color: var(--secondary); font-weight: 600;">1 Credit / Hour</span></td>
                                            <td><span class="status-capsule status-pending">Eager to Learn</span></td>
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

                <!-- Right Column: Sidebar info -->
                <div class="side-panel">
                    
                    <div class="side-widget">
                        <h3>About Mentor</h3>
                        <div style="font-size: 0.9rem; border-bottom: 1px solid var(--border-color); padding-bottom: 0.75rem; margin-bottom: 0.75rem;">
                            <span style="color: var(--text-secondary); display: block;">FULL NAME</span>
                            <strong style="color: white; font-size: 1.05rem;"><%= profileUser.getFullName() %></strong>
                        </div>
                        <div style="font-size: 0.9rem; border-bottom: 1px solid var(--border-color); padding-bottom: 0.75rem; margin-bottom: 0.75rem;">
                            <span style="color: var(--text-secondary); display: block;">EMAIL CONTACT</span>
                            <strong style="color: white; font-size: 0.95rem;"><%= profileUser.getEmail() %></strong>
                        </div>
                        <div style="font-size: 0.9rem;">
                            <span style="color: var(--text-secondary); display: block;">USERNAME</span>
                            <strong style="color: var(--secondary); font-size: 0.95rem;">@<%= profileUser.getUsername() %></strong>
                        </div>
                    </div>

                    <div class="side-widget" style="background: linear-gradient(135deg, rgba(6, 182, 212, 0.05) 0%, rgba(10, 15, 30, 0.9) 100%); border-color: rgba(6, 182, 212, 0.3);">
                        <h3>Direct Exchange</h3>
                        <p style="font-size: 0.85rem; color: var(--text-secondary); line-height: 1.4;">
                            Book a learning session using your Time Credits. Make sure you have enough Time Credits in your wallet to cover the duration.
                        </p>
                        <% if (currentUser != null && profileUser.getId() != currentUser.getId() && !offered.isEmpty()) { %>
                            <button class="btn btn-primary" style="width: 100%; margin-top: 1rem;" 
                                data-open-modal="bookingModal" 
                                data-skill-title="<%= offered.get(0) %>" 
                                data-offered-skills="<%= String.join("|", offered) %>"
                                data-teacher-name="<%= profileUser.getUsername() %>" 
                                data-skill-rate="1">Request Session Now</button>
                        <% } else if (currentUser == null) { %>
                            <button class="btn btn-secondary" style="width: 100%; margin-top: 1rem;" onclick="window.location.href='login'">Login to Book</button>
                        <% } %>
                    </div>

                </div>

            </div>

        </div>
    </main>

    <!-- Overlay Pop-up Modal: Request Booking -->
    <div id="bookingModal" class="modal-overlay">
        <div class="modal-content">
            <div class="modal-header">
                <h3>Request Learning Session</h3>
                <button class="close-btn">&times;</button>
            </div>
            <form action="requestSession" method="POST">
                <input type="hidden" name="teacherName" id="hiddenTeacherName">
                <input type="hidden" name="skillRate" id="hiddenSkillRate">

                <div style="background-color: rgba(11, 15, 23, 0.4); padding: 1rem; border-radius: 8px; margin-bottom: 1.5rem; border: 1px solid var(--border-color);">
                    <small style="color: var(--text-secondary); display: block; margin-bottom: 0.25rem;">SKILL TOPIC (CHOOSE ONE)</small>
                    <select id="modalSkillSelect" name="skillTitle" required style="width: 100%; background-color: rgba(11, 15, 23, 0.8); border: 1px solid var(--border-color); padding: 0.5rem; border-radius: 6px; color: var(--secondary); font-weight: 600; font-size: 1rem; outline: none; margin-bottom: 0.25rem;">
                    </select>
                    
                    <div style="display: flex; justify-content: space-between; margin-top: 0.75rem; border-top: 1px dashed var(--border-color); padding-top: 0.5rem; font-size: 0.85rem;">
                        <span>Mentor: <strong class="modal-teacher-name" style="color: white;">Name</strong></span>
                        <span>Rate: <strong style="color: var(--warning);"><span class="modal-rate-value">1</span> Credit/hr</strong></span>
                    </div>
                </div>

                <div class="form-group">
                    <label for="bookingDate">Date of Session</label>
                    <input type="date" id="bookingDate" name="bookingDate" required min="2026-07-13">
                </div>

                <div class="form-group">
                    <label for="durationInput">Session Duration (Hours)</label>
                    <input type="number" id="durationInput" name="durationHours" min="1" max="5" value="2" required>
                </div>

                <div class="form-group">
                    <label for="notes">Your Contact / Google Meet Link (Required)</label>
                    <textarea id="notes" name="notes" placeholder="Please fill out this field with your class Google Meet link or email ID so the teacher can contact you." required rows="3"></textarea>
                </div>

                <div style="display: flex; justify-content: space-between; align-items: center; background-color: rgba(6, 182, 212, 0.05); padding: 1rem; border-radius: 8px; border: 1px solid rgba(6, 182, 212, 0.2); margin-top: 1rem; margin-bottom: 1.5rem;">
                    <div style="font-size: 0.9rem;">
                        <span style="color: var(--text-secondary); display: block;">ESTIMATED TIME COST</span>
                        <strong id="totalCostDisplay" style="font-size: 1.25rem;">2 Credits</strong>
                    </div>
                    <div style="font-size: 0.8rem; text-align: right; color: var(--text-secondary);">
                        Your Pocket Balance:<br>
                        <strong style="color: white;"><%= currentUser != null ? String.format("%.0f", currentUser.getCredits()) : "0" %> Credits</strong>
                    </div>
                </div>

                <% if (currentUser != null) { %>
                    <button type="submit" class="btn btn-primary" style="width: 100%;">Confirm Booking Request</button>
                <% } else { %>
                    <button type="button" class="btn btn-primary" style="width: 100%; opacity: 0.6;" onclick="window.location.href='login'">Login to request session</button>
                <% } %>
            </form>
        </div>
    </div>

    <!-- Footer -->
    <footer style="border-top: 1px solid var(--border-color); padding: 2rem 0; text-align: center; color: var(--text-secondary); font-size: 0.9rem;">
        <div class="container-app">
            &copy; 2026 Skill Time Bank. Designed for P2P Community Development.
        </div>
    </footer>

    <script src="js/main.js"></script>
    <script>
        document.addEventListener("DOMContentLoaded", () => {
            const modal = document.getElementById("bookingModal");
            const closeBtn = modal.querySelector(".close-btn");
            const teacherNameInput = document.getElementById("hiddenTeacherName");
            const skillRateInput = document.getElementById("hiddenSkillRate");
            const durationInput = document.getElementById("durationInput");
            const totalCostDisplay = document.getElementById("totalCostDisplay");

            function updateTotalCost() {
                const rate = parseFloat(skillRateInput.value) || 1;
                const hours = parseInt(durationInput.value) || 1;
                totalCostDisplay.textContent = (rate * hours) + " Credits";
            }

            durationInput.addEventListener("input", updateTotalCost);

            document.querySelectorAll("[data-open-modal='bookingModal']").forEach(trigger => {
                trigger.addEventListener("click", () => {
                    const title = trigger.getAttribute("data-skill-title");
                    const name = trigger.getAttribute("data-teacher-name");
                    const rate = trigger.getAttribute("data-skill-rate");
                    const offeredStr = trigger.getAttribute("data-offered-skills") || "";

                    teacherNameInput.value = name;
                    skillRateInput.value = rate;

                    const select = document.getElementById("modalSkillSelect");
                    select.innerHTML = "";
                    
                    const skills = offeredStr ? offeredStr.split("|").map(s => s.trim()).filter(s => s.length > 0) : [];
                    if (skills.length === 0 && title) {
                        skills.push(title);
                    }
                    if (skills.length === 0) {
                        skills.push("General Mentorship");
                    }
                    
                    skills.forEach(skill => {
                        const opt = document.createElement("option");
                        opt.value = skill;
                        opt.textContent = skill;
                        if (skill === title) {
                            opt.selected = true;
                        }
                        select.appendChild(opt);
                    });

                    modal.querySelector(".modal-teacher-name").textContent = name.toUpperCase();
                    modal.querySelector(".modal-rate-value").textContent = rate;

                    updateTotalCost();
                    modal.classList.add("active");
                });
            });

            closeBtn.addEventListener("click", () => {
                modal.classList.remove("active");
            });

            modal.addEventListener("click", (e) => {
                if (e.target === modal) {
                    modal.classList.remove("active");
                }
            });
        });
    </script>
</body>
</html>
