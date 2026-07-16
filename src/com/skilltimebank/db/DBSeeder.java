package com.skilltimebank.db;

import java.io.BufferedReader;
import java.io.FileReader;
import java.sql.Connection;
import java.sql.Statement;

public class DBSeeder {
    public static void main(String[] args) {
        String schemaPath = "C:\\Users\\jaish\\OneDrive\\Documents\\SM\\db\\schema.sql";
        String sampleDataPath = "C:\\Users\\jaish\\OneDrive\\Documents\\SM\\db\\sample_data.sql";
        try (Connection conn = DBConnection.getConnection();
                Statement stmt = conn.createStatement()) {

            System.out.println("Reading and executing schema.sql...");
            executeSqlFile(schemaPath, stmt);

            System.out.println("Reading and executing sample_data.sql...");
            executeSqlFile(sampleDataPath, stmt);

            System.out.println("Database seeded SUCCESSFULY!");
        } catch (Exception e) {
            System.out.println("Error seeding database:");
            e.printStackTrace();
        }
    }

    private static void executeSqlFile(String filePath, Statement stmt) throws Exception {
        try (BufferedReader br = new BufferedReader(new FileReader(filePath))) {
            StringBuilder sb = new StringBuilder();
            String line;
            while ((line = br.readLine()) != null) {
                String trimmed = line.trim();
                // Ignore comments and empty lines
                if (trimmed.startsWith("--") || trimmed.isEmpty() || trimmed.startsWith("/*")) {
                    continue;
                }
                sb.append(line).append("\n");
                if (trimmed.endsWith(";")) {
                    String sql = sb.toString().trim();
                    if (sql.endsWith(";")) {
                        sql = sql.substring(0, sql.length() - 1);
                    }
                    if (!sql.isEmpty() && !sql.toUpperCase().startsWith("USE")) {
                        stmt.execute(sql);
                    }
                    sb.setLength(0); // Clear buffer
                }
            }
        }
    }
}
