<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List" %>
<%@ page import="com.skilltimebank.model.User" %>

<%
    List<User> userList = (List<User>) request.getAttribute("users");
    User currentUser = (User) session.getAttribute("currentUser");
    if (userList == null) {
        userList = new com.skilltimebank.dao.UserDAO().getAllUsers();
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Skill Time Bank | Marketplace</title>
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
                    <a href="marketplace" class="btn btn-outline" style="border-color: var(--secondary);">Marketplace</a>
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

            <!-- Marketplace Hero -->
            <section class="hero-block" style="margin-top: 1rem; margin-bottom: 2rem;">
                <h1 class="hero-tag" style="font-size: 2.6rem;">Discover Amazing <span>Skills</span></h1>
                <p class="hero-desc" style="font-size: 1rem; margin-bottom: 1.5rem;">Connect with talented individuals and exchange skills that matter to you.</p>
            </section>

            <!-- Search and Filter bar -->
            <div class="search-controls">
                <div class="search-input-wrapper">
                    <input type="text" id="searchField" placeholder="Search skills or names...">
                </div>
                
                <select id="categoryFilter" class="filter-select">
                    <option value="">All Categories</option>
                    <option value="technology">Technology</option>
                    <option value="design">Design</option>
                    <option value="languages">Languages</option>
                </select>
                
                <button class="btn btn-primary" style="padding: 0.75rem 1.5rem; gap: 0.5rem;" onclick="alert('Filtering applied!')">
                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><polygon points="22 3 2 3 10 12.46 10 19 14 21 14 12.46 22 3"></polygon></svg>
                    Filter
                </button>
            </div>

            <!-- Showing results tag -->
            <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 1rem; font-size: 0.9rem; color: var(--text-secondary);">
                <span class="showing-count">Showing 0 of 0 users</span>
                <span>Page 1 of 1</span>
            </div>

            <!-- Marketplace Cards Grid -->
            <div class="cards-grid">
                <% 
                    if (userList != null) {
                        for (User u : userList) {
                            if (currentUser != null && u.getId() == currentUser.getId()) {
                                continue; // Skip displaying self
                            }
                            String firstSkillCategory = "technology"; 
                            if (!u.getOfferedSkills().isEmpty()) {
                                String fs = u.getOfferedSkills().get(0).toLowerCase();
                                if (fs.contains("css") || fs.contains("design") || fs.contains("photoshop")) {
                                    firstSkillCategory = "design";
                                } else if (fs.contains("english") || fs.contains("spanish") || fs.contains("speaking")) {
                                    firstSkillCategory = "languages";
                                }
                            }
                %>
                    <div class="card-item" data-category="<%= firstSkillCategory %>">
                        <div>
                            <div class="card-header">
                                <div class="user-info">
                                    <div class="user-avatar-placeholder"><%= u.getFullName().substring(0, 1).toUpperCase() %></div>
                                    <div class="user-details">
                                        <h3><%= u.getFullName() %></h3>
                                        <p>Member since Jan 2026</p>
                                    </div>
                                </div>
                                <div class="rating-badge">
                                    <span class="star-icon">★</span> <%= String.format("%.1f", u.getRating()) %>
                                </div>
                            </div>
                            <div class="card-body">
                                <div class="skills-section-wrapper">
                                    <div class="skills-section-label">Skills Offered</div>
                                    <div class="badges-row">
                                        <% for (String skill : u.getOfferedSkills()) { %>
                                            <span class="badge badge-offered"><%= skill %></span>
                                        <% } %>
                                    </div>
                                </div>
                                <div class="skills-section-wrapper" style="margin-top: 0.75rem;">
                                    <div class="skills-section-label">Skills Wanted</div>
                                    <div class="badges-row">
                                        <% for (String skill : u.getWantedSkills()) { %>
                                            <span class="badge badge-wanted"><%= skill %></span>
                                        <% } %>
                                    </div>
                                </div>
                                <div class="availability-indicator">
                                    <span class="dot-status dot-online"></span>
                                    <span style="color: var(--text-secondary);"><%= u.getStatus() %></span>
                                </div>
                            </div>
                        </div>
                        <div class="card-actions">
                            <a href="profile?username=<%= u.getUsername() %>" class="btn btn-secondary" style="text-decoration: none; text-align: center; display: inline-flex; align-items: center; justify-content: center;">View Profile</a>
                            <button class="btn btn-primary" data-open-modal="bookingModal" 
                                    data-skill-title="<%= u.getOfferedSkills().isEmpty() ? "General Mentorship" : u.getOfferedSkills().get(0) %>" 
                                    data-offered-skills="<%= String.join("|", u.getOfferedSkills()) %>"
                                    data-teacher-name="<%= u.getUsername() %>" 
                                    data-skill-rate="1">Request</button>
                        </div>
                    </div>
                <% 
                        }
                    } 
                %>
            </div>

            <!-- Page Selection Pagination -->
            <div class="pagination-wrapper">
                <div>Page 1 of 1</div>
                <div style="display: flex; gap: 0.5rem;">
                    <button class="btn btn-secondary" style="padding: 0.5rem 1rem;" disabled>&lt; Previous</button>
                    <button class="btn btn-secondary" style="padding: 0.5rem 1rem;" disabled>Next &gt;</button>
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
                <!-- Hidden fields for dynamic parameters -->
                <input type="hidden" name="teacherName" id="hiddenTeacherName">
                <input type="hidden" name="skillRate" id="hiddenSkillRate">

                <div style="background-color: rgba(11, 15, 23, 0.4); padding: 1rem; border-radius: 8px; margin-bottom: 1.5rem; border: 1px solid var(--border-color);">
                    <small style="color: var(--text-secondary); display: block; margin-bottom: 0.25rem;">SKILL TOPIC (CHOOSE ONE)</small>
                    <select id="modalSkillSelect" name="skillTitle" required style="width: 100%; background-color: rgba(11, 15, 23, 0.8); border: 1px solid var(--border-color); padding: 0.5rem; border-radius: 6px; color: var(--secondary); font-weight: 600; font-size: 1rem; outline: none; margin-bottom: 0.25rem;">
                    </select>
                    
                    <div style="display: flex; justify-content: space-between; margin-top: 0.75rem; border-top: 1px dashed var(--border-color); padding-top: 0.5rem; font-size: 0.85rem;">
                        <span>Mentor: <strong class="modal-teacher-name" style="color: white;">HIYA</strong></span>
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
                        <strong style="color: white;"><%= currentUser != null ? String.format("%.0f", currentUser.getCredits()) : "5" %> Credits</strong>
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
    
    <!-- Custom inline JS to load parameters into form inputs -->
    <script>
        document.addEventListener("DOMContentLoaded", () => {
            document.querySelectorAll("[data-open-modal='bookingModal']").forEach(trigger => {
                trigger.addEventListener("click", () => {
                    const title = trigger.getAttribute("data-skill-title");
                    const offeredStr = trigger.getAttribute("data-offered-skills") || "";
                    const name = trigger.getAttribute("data-teacher-name");
                    const rate = trigger.getAttribute("data-skill-rate");

                    document.getElementById("hiddenTeacherName").value = name;
                    document.getElementById("hiddenSkillRate").value = rate;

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

                    document.querySelector(".modal-teacher-name").innerText = name.toUpperCase();
                    document.querySelector(".modal-rate-value").innerText = rate;
                });
            });
        });
    </script>
</body>
</html>
