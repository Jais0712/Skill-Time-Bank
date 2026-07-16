package com.skilltimebank.db;

import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.Statement;

public class TestConnection {
    public static void main(String[] args) {
        try {
            System.out.println("Attempting to connect to database using DBConnection...");
            Connection conn = DBConnection.getConnection();
            System.out.println("Connection SUCCESSFUL!");
            try (Statement stmt = conn.createStatement();
                    ResultSet rs = stmt.executeQuery("SELECT id, username, email FROM users")) {
                boolean found = false;
                while (rs.next()) {
                    found = true;
                    System.out.println("User in DB: ID=" + rs.getInt("id") + ", Username=" + rs.getString("username")
                            + ", Email=" + rs.getString("email"));
                }
                if (!found) {
                    System.out.println("WARNING: Connection was successful, but the users table is EMPTY!");
                }
            }
            conn.close();
        } catch (Exception e) {
            System.out.println("DB Connection FAILED!");
            e.printStackTrace();
        }
    }
}
