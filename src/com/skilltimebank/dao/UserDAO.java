package com.skilltimebank.dao;

import com.skilltimebank.db.DBConnection;
import com.skilltimebank.model.User;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class UserDAO {

    public User validateLogin(String email, String password) {
        String sql = "SELECT * FROM users WHERE email = ? AND password = ?";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, email);
            ps.setString(2, password);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    User user = mapUser(rs);
                    loadUserSkills(user, conn);
                    return user;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public User getUserByUsername(String username) {
        String sql = "SELECT * FROM users WHERE username = ?";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, username);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    User user = mapUser(rs);
                    loadUserSkills(user, conn);
                    return user;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public User getUserByEmail(String email) {
        String sql = "SELECT * FROM users WHERE email = ?";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, email);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    User user = mapUser(rs);
                    loadUserSkills(user, conn);
                    return user;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public User getUserById(int id) {
        String sql = "SELECT * FROM users WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    User user = mapUser(rs);
                    loadUserSkills(user, conn);
                    return user;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public List<User> getAllUsers() {
        List<User> list = new ArrayList<>();
        String sql = "SELECT * FROM users ORDER BY rating DESC, full_name ASC";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql);
                ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                User user = mapUser(rs);
                loadUserSkills(user, conn);
                list.add(user);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public boolean createUser(User user) {
        String sqlUser = "INSERT INTO users (username, full_name, email, password, credits, escrow, rating, status) VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
        String sqlSkill = "INSERT INTO user_skills (user_id, skill_name, skill_type) VALUES (?, ?, ?)";
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false); // Transaction boundaries

            int userId = -1;
            try (PreparedStatement psUser = conn.prepareStatement(sqlUser, Statement.RETURN_GENERATED_KEYS)) {
                psUser.setString(1, user.getUsername());
                psUser.setString(2, user.getFullName());
                psUser.setString(3, user.getEmail());
                psUser.setString(4, user.getPassword());
                psUser.setDouble(5, user.getCredits());
                psUser.setDouble(6, user.getEscrow());
                psUser.setDouble(7, user.getRating());
                psUser.setString(8, user.getStatus());

                int affected = psUser.executeUpdate();
                if (affected == 0) {
                    conn.rollback();
                    return false;
                }

                try (ResultSet keys = psUser.getGeneratedKeys()) {
                    if (keys.next()) {
                        userId = keys.getInt(1);
                        user.setId(userId);
                    }
                }
            }

            if (userId != -1) {
                // Insert Offered Skills
                try (PreparedStatement psSkill = conn.prepareStatement(sqlSkill)) {
                    for (String skill : user.getOfferedSkills()) {
                        psSkill.setInt(1, userId);
                        psSkill.setString(2, skill.trim());
                        psSkill.setString(3, "OFFERED");
                        psSkill.addBatch();
                    }
                    // Insert Wanted Skills
                    for (String skill : user.getWantedSkills()) {
                        psSkill.setInt(1, userId);
                        psSkill.setString(2, skill.trim());
                        psSkill.setString(3, "WANTED");
                        psSkill.addBatch();
                    }
                    psSkill.executeBatch();
                }
            }

            conn.commit();
            return true;
        } catch (SQLException e) {
            if (conn != null) {
                try {
                    conn.rollback();
                } catch (SQLException ex) {
                    ex.printStackTrace();
                }
            }
            e.printStackTrace();
        } finally {
            if (conn != null) {
                try {
                    conn.close();
                } catch (SQLException ex) {
                    ex.printStackTrace();
                }
            }
        }
        return false;
    }

    public boolean updateCredits(int userId, double credits, double escrow, Connection conn) throws SQLException {
        String sql = "UPDATE users SET credits = ?, escrow = ? WHERE id = ?";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setDouble(1, credits);
            ps.setDouble(2, escrow);
            ps.setInt(3, userId);
            return ps.executeUpdate() > 0;
        }
    }

    public boolean addUserSkill(int userId, String skillName, String skillType) {
        String sql = "INSERT INTO user_skills (user_id, skill_name, skill_type) VALUES (?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setString(2, skillName.trim());
            ps.setString(3, skillType.trim().toUpperCase());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    private User mapUser(ResultSet rs) throws SQLException {
        return new User(
                rs.getInt("id"),
                rs.getString("username"),
                rs.getString("full_name"),
                rs.getString("email"),
                rs.getString("password"),
                rs.getDouble("credits"),
                rs.getDouble("escrow"),
                rs.getDouble("rating"),
                rs.getString("status"));
    }

    private void loadUserSkills(User user, Connection conn) throws SQLException {
        String sql = "SELECT skill_name, skill_type FROM user_skills WHERE user_id = ?";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, user.getId());
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    String skillName = rs.getString("skill_name");
                    String skillType = rs.getString("skill_type");
                    if ("OFFERED".equalsIgnoreCase(skillType)) {
                        user.addOfferedSkill(skillName);
                    } else if ("WANTED".equalsIgnoreCase(skillType)) {
                        user.addWantedSkill(skillName);
                    }
                }
            }
        }
    }
}
