<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Skill Time Bank | Sign Up</title>
    <link rel="stylesheet" href="css/style.css">
</head>
<body>

    <!-- Header bar -->
    <header>
        <div class="nav-container">
            <a href="index.html" class="logo">Skill Time Bank</a>
            <div class="nav-actions">
                <a href="login" class="btn btn-secondary">Login</a>
                <a href="index.html" class="btn btn-outline">Back Home</a>
            </div>
        </div>
    </header>

    <!-- Main Content Form Section -->
    <main class="main-content">
        <div class="container-app">
            
            <div class="form-card">
                <h2 class="form-title">Join the Time Bank</h2>
                <p class="subtitle">Teach a skill, earn credits, learn what you love.</p>
                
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

                <form action="signup" method="POST">
                    <div class="form-group">
                        <label for="fullName">Full Name</label>
                        <input type="text" id="fullName" name="fullName" placeholder="e.g. Ajay Kumar" required>
                    </div>
                    
                    <div class="form-group">
                        <label for="email">Email Address</label>
                        <input type="email" id="email" name="email" placeholder="e.g. ajay25@gmail.com" required>
                    </div>
                    
                    <div class="form-group">
                        <label for="password">Password (min. 6 characters)</label>
                        <input type="password" id="password" name="password" placeholder="••••••••" required>
                    </div>

                    <div class="form-group">
                        <label for="skillsOffered">What skills can you share/teach?</label>
                        <input type="text" id="skillsOffered" name="skillsOffered" placeholder="e.g. JavaScript, Physics, Cooking (comma separated)" required>
                    </div>

                    <div class="form-group">
                        <label for="skillsWanted">What skills are you looking to learn?</label>
                        <input type="text" id="skillsWanted" name="skillsWanted" placeholder="e.g. Photoshop, Spanish, Algebra (comma separated)" required>
                    </div>
                    
                    <button type="submit" class="btn btn-primary submit-btn-full">Create Account & Claim 5 Credits</button>
                </form>
                
                <div class="auth-redirect">
                    Already have an account? <a href="login">Log In</a>
                </div>
            </div>

        </div>
    </main>

    <footer style="border-top: 1px solid var(--border-color); padding: 2rem 0; text-align: center; color: var(--text-secondary); font-size: 0.9rem; margin-top: 4rem;">
        <div class="container-app">
            &copy; 2026 Skill Time Bank. Designed for P2P Community Development.
        </div>
    </footer>

    <script src="js/main.js"></script>
</body>
</html>
