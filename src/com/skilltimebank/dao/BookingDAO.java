package com.skilltimebank.dao;

import com.skilltimebank.db.DBConnection;
import com.skilltimebank.model.Booking;
import com.skilltimebank.model.Transaction;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class BookingDAO {

    public boolean createBooking(Booking booking) {
        String sqlBooking = "INSERT INTO bookings (requester_id, provider_id, skill_title, booking_date, duration_hours, credits_cost, status, notes) VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
        String sqlCheckCredits = "SELECT credits FROM users WHERE id = ?";

        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false); // Ensure transaction atomic integrity

            double requesterCredits = 0.0;

            // 1. Check requester exists and has sufficient credits (in their wallet)
            try (PreparedStatement psCheck = conn.prepareStatement(sqlCheckCredits)) {
                psCheck.setInt(1, booking.getRequesterId());
                try (ResultSet rs = psCheck.executeQuery()) {
                    if (rs.next()) {
                        requesterCredits = rs.getDouble("credits");
                    } else {
                        conn.rollback();
                        return false;
                    }
                }
            }

            if (requesterCredits < booking.getCreditsCost()) {
                // Insufficient points to request this session
                conn.rollback();
                return false;
            }

            // 2. Insert into bookings as PENDING (no credits deducted yet)
            try (PreparedStatement psBook = conn.prepareStatement(sqlBooking)) {
                psBook.setInt(1, booking.getRequesterId());
                psBook.setInt(2, booking.getProviderId());
                psBook.setString(3, booking.getSkillTitle());
                psBook.setDate(4, new java.sql.Date(booking.getBookingDate().getTime()));
                psBook.setInt(5, booking.getDurationHours());
                psBook.setDouble(6, booking.getCreditsCost());
                psBook.setString(7, "PENDING");
                psBook.setString(8, booking.getNotes());
                psBook.executeUpdate();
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

    public List<Booking> getIncomingBookings(int providerId) {
        List<Booking> list = new ArrayList<>();
        String sql = "SELECT b.*, u.full_name AS requester_name, u.email AS requester_email, u.username AS requester_username "
                +
                "FROM bookings b JOIN users u ON b.requester_id = u.id " +
                "WHERE b.provider_id = ? ORDER BY b.booking_date DESC";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, providerId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapBooking(rs, "requester_name", null));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<Booking> getOutgoingBookings(int requesterId) {
        List<Booking> list = new ArrayList<>();
        String sql = "SELECT b.*, u.full_name AS provider_name, u.email AS provider_email, u.username AS provider_username "
                +
                "FROM bookings b JOIN users u ON b.provider_id = u.id " +
                "WHERE b.requester_id = ? ORDER BY b.booking_date DESC";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, requesterId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapBooking(rs, null, "provider_name"));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public boolean updateBookingStatus(int bookingId, String newStatus) {
        String sqlGetBooking = "SELECT * FROM bookings WHERE id = ?";
        String sqlUpdateBooking = "UPDATE bookings SET status = ? WHERE id = ?";
        String sqlCheckUser = "SELECT credits FROM users WHERE id = ?";
        String sqlUpdateUser = "UPDATE users SET credits = ? WHERE id = ?";
        String sqlInsertTxn = "INSERT INTO wallet_transactions (id, subject, sender_id, receiver_id, amount, txn_date) VALUES (?, ?, ?, ?, ?, ?)";

        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false);

            // 1. Fetch current booking details
            int requesterId = -1;
            int providerId = -1;
            double cost = 0.0;
            String currentStatus = "";
            String skillTitle = "";

            try (PreparedStatement psGet = conn.prepareStatement(sqlGetBooking)) {
                psGet.setInt(1, bookingId);
                try (ResultSet rs = psGet.executeQuery()) {
                    if (rs.next()) {
                        requesterId = rs.getInt("requester_id");
                        providerId = rs.getInt("provider_id");
                        cost = rs.getDouble("credits_cost");
                        currentStatus = rs.getString("status");
                        skillTitle = rs.getString("skill_title");
                    } else {
                        conn.rollback();
                        return false;
                    }
                }
            }

            // State Transition Rules:
            // - PENDING can transition to ACCEPTED or DECLINED
            // - ACCEPTED can transition to COMPLETED
            if ("PENDING".equalsIgnoreCase(currentStatus)) {
                if (!"ACCEPTED".equalsIgnoreCase(newStatus) && !"DECLINED".equalsIgnoreCase(newStatus)) {
                    conn.rollback();
                    return false;
                }
            } else if ("ACCEPTED".equalsIgnoreCase(currentStatus)) {
                if (!"COMPLETED".equalsIgnoreCase(newStatus)) {
                    conn.rollback();
                    return false;
                }
            } else {
                // Cannot change status from COMPLETED or DECLINED
                conn.rollback();
                return false;
            }

            // 2. Process financial transitions (only on COMPLETED)
            if ("COMPLETED".equalsIgnoreCase(newStatus)) {
                double reqCredits = 0.0;
                double provCredits = 0.0;

                // Get requester (student) credits
                try (PreparedStatement psReq = conn.prepareStatement(sqlCheckUser)) {
                    psReq.setInt(1, requesterId);
                    try (ResultSet rs = psReq.executeQuery()) {
                        if (rs.next()) {
                            reqCredits = rs.getDouble("credits");
                        }
                    }
                }

                // Get provider (teacher) credits
                try (PreparedStatement psProv = conn.prepareStatement(sqlCheckUser)) {
                    psProv.setInt(1, providerId);
                    try (ResultSet rs = psProv.executeQuery()) {
                        if (rs.next()) {
                            provCredits = rs.getDouble("credits");
                        }
                    }
                }

                // Verify student has enough credits (prevent negative wallets)
                if (reqCredits < cost) {
                    conn.rollback();
                    return false;
                }

                // Deduct from requester
                try (PreparedStatement psUpReq = conn.prepareStatement(sqlUpdateUser)) {
                    psUpReq.setDouble(1, reqCredits - cost);
                    psUpReq.setInt(2, requesterId);
                    psUpReq.executeUpdate();
                }

                // Add to provider
                try (PreparedStatement psUpProv = conn.prepareStatement(sqlUpdateUser)) {
                    psUpProv.setDouble(1, provCredits + cost);
                    psUpProv.setInt(2, providerId);
                    psUpProv.executeUpdate();
                }

                // Log auditing transaction ledger record
                String txnId = "TXN-" + (10000 + (int) (Math.random() * 90000));
                try (PreparedStatement psTxn = conn.prepareStatement(sqlInsertTxn)) {
                    psTxn.setString(1, txnId);
                    psTxn.setString(2, skillTitle);
                    psTxn.setInt(3, requesterId);
                    psTxn.setInt(4, providerId);
                    psTxn.setDouble(5, cost);
                    psTxn.setDate(6, new java.sql.Date(System.currentTimeMillis()));
                    psTxn.executeUpdate();
                }
            }

            // 3. Update the booking status
            if ("ACCEPTED".equalsIgnoreCase(newStatus)) {
                String sqlUpdateAccept = "UPDATE bookings SET status = ?, verification_pin = ? WHERE id = ?";
                String pin = String.format("%06d", (int) (Math.random() * 1000000));
                try (PreparedStatement psUpdateAccept = conn.prepareStatement(sqlUpdateAccept)) {
                    psUpdateAccept.setString(1, "ACCEPTED");
                    psUpdateAccept.setString(2, pin);
                    psUpdateAccept.setInt(3, bookingId);
                    psUpdateAccept.executeUpdate();
                }
            } else {
                try (PreparedStatement psUpdateBook = conn.prepareStatement(sqlUpdateBooking)) {
                    psUpdateBook.setString(1, newStatus);
                    psUpdateBook.setInt(2, bookingId);
                    psUpdateBook.executeUpdate();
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

    private Booking mapBooking(ResultSet rs, String reqLabel, String provLabel) throws SQLException {
        Booking b = new Booking();
        b.setId(rs.getInt("id"));
        b.setRequesterId(rs.getInt("requester_id"));
        b.setProviderId(rs.getInt("provider_id"));
        b.setSkillTitle(rs.getString("skill_title"));
        b.setBookingDate(rs.getDate("booking_date"));
        b.setDurationHours(rs.getInt("duration_hours"));
        b.setCreditsCost(rs.getDouble("credits_cost"));
        b.setStatus(rs.getString("status"));
        b.setNotes(rs.getString("notes"));
        b.setVerificationPin(rs.getString("verification_pin"));

        if (reqLabel != null) {
            b.setRequesterName(rs.getString(reqLabel));
            try {
                b.setRequesterEmail(rs.getString("requester_email"));
                b.setRequesterUsername(rs.getString("requester_username"));
            } catch (SQLException e) {
                // Ignore if not present
            }
        }
        if (provLabel != null) {
            b.setProviderName(rs.getString(provLabel));
            try {
                b.setProviderEmail(rs.getString("provider_email"));
                b.setProviderUsername(rs.getString("provider_username"));
            } catch (SQLException e) {
                // Ignore if not present
            }
        }
        return b;
    }

    public boolean verifyBookingPin(int bookingId, String enteredPin) {
        if (enteredPin == null) {
            return false;
        }
        String sql = "SELECT verification_pin FROM bookings WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, bookingId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    String dbPin = rs.getString("verification_pin");
                    return dbPin != null && dbPin.trim().equals(enteredPin.trim());
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }
}
