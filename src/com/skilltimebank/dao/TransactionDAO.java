package com.skilltimebank.dao;

import com.skilltimebank.db.DBConnection;
import com.skilltimebank.model.Transaction;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class TransactionDAO {

    public List<Transaction> getTransactionsForUser(int userId) {
        List<Transaction> list = new ArrayList<>();
        // Query to get transactions where the user is either sender or receiver
        String sql = "SELECT t.*, u1.full_name AS sender_name, u2.full_name AS receiver_name " +
                "FROM wallet_transactions t " +
                "LEFT JOIN users u1 ON t.sender_id = u1.id " +
                "LEFT JOIN users u2 ON t.receiver_id = u2.id " +
                "WHERE t.sender_id = ? OR t.receiver_id = ? " +
                "ORDER BY t.txn_date DESC, t.created_at DESC";

        try (Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setInt(2, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Transaction txn = new Transaction();
                    txn.setId(rs.getString("id"));
                    txn.setSubject(rs.getString("subject"));

                    int sId = rs.getInt("sender_id");
                    txn.setSenderId(rs.wasNull() ? null : sId);
                    txn.setSenderName(rs.getString("sender_name"));

                    int rId = rs.getInt("receiver_id");
                    txn.setReceiverId(rs.wasNull() ? null : rId);
                    txn.setReceiverName(rs.getString("receiver_name"));

                    txn.setAmount(rs.getDouble("amount"));
                    txn.setTxnDate(rs.getDate("txn_date"));
                    list.add(txn);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }
}
