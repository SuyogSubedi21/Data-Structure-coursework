package com.projectname.config;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.sql.Statement;

public final class DBConfig {

    private static final String JDBC_URL = "jdbc:h2:~/student_portal_db;AUTO_SERVER=TRUE";
    private static final String JDBC_USER = "sa";
    private static final String JDBC_PASSWORD = "";

    static {
        initializeSchema();
    }

    private DBConfig() {
    }

    public static Connection getConnection() throws SQLException {
        return DriverManager.getConnection(JDBC_URL, JDBC_USER, JDBC_PASSWORD);
    }

    private static void initializeSchema() {
        String createUsersTable = "CREATE TABLE IF NOT EXISTS users ("
                + "id INT AUTO_INCREMENT PRIMARY KEY,"
                + "full_name VARCHAR(100) NOT NULL,"
                + "email VARCHAR(120) UNIQUE NOT NULL,"
                + "password VARCHAR(120) NOT NULL"
                + ")";

        try (Connection connection = getConnection(); Statement statement = connection.createStatement()) {
            statement.execute(createUsersTable);
        } catch (SQLException e) {
            throw new RuntimeException("Failed to initialize database schema", e);
        }
    }
}
