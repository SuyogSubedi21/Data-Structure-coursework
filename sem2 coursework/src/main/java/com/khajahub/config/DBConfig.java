package com.khajahub.config;

import java.sql.*;

public final class DBConfig {

    private static final String JDBC_URL =
            "jdbc:mysql://localhost:3306/khajahub?useSSL=false&serverTimezone=Asia/Kathmandu" +
            "&allowPublicKeyRetrieval=true&createDatabaseIfNotExist=true&characterEncoding=UTF-8";
    private static final String JDBC_USER     = "root";
    private static final String JDBC_PASSWORD = "";

    static {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            throw new RuntimeException("MySQL JDBC Driver not found", e);
        }
        initializeSchema();
    }

    private DBConfig() {}

    public static Connection getConnection() throws SQLException {
        return DriverManager.getConnection(JDBC_URL, JDBC_USER, JDBC_PASSWORD);
    }

    private static void initializeSchema() {
        try (Connection conn = getConnection(); Statement stmt = conn.createStatement()) {

            stmt.execute(
                "CREATE TABLE IF NOT EXISTS users (" +
                "  id        INT AUTO_INCREMENT PRIMARY KEY," +
                "  full_name VARCHAR(100) NOT NULL," +
                "  email     VARCHAR(120) UNIQUE NOT NULL," +
                "  password  VARCHAR(120) NOT NULL," +
                "  role      ENUM('user','admin') NOT NULL DEFAULT 'user'" +
                ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4");

            stmt.execute(
                "CREATE TABLE IF NOT EXISTS menu_items (" +
                "  id          INT AUTO_INCREMENT PRIMARY KEY," +
                "  name        VARCHAR(100) NOT NULL," +
                "  description VARCHAR(300)," +
                "  price       DECIMAL(10,2) NOT NULL," +
                "  category    VARCHAR(50)   NOT NULL DEFAULT 'Other'," +
                "  image_url   VARCHAR(500)," +
                "  available   TINYINT(1)    NOT NULL DEFAULT 1" +
                ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4");

            stmt.execute(
                "CREATE TABLE IF NOT EXISTS orders (" +
                "  id           INT AUTO_INCREMENT PRIMARY KEY," +
                "  user_id      INT           NOT NULL," +
                "  total_amount DECIMAL(10,2) NOT NULL," +
                "  status       VARCHAR(20)   NOT NULL DEFAULT 'pending'," +
                "  created_at   DATETIME      DEFAULT CURRENT_TIMESTAMP," +
                "  CONSTRAINT fk_ord_user FOREIGN KEY (user_id) REFERENCES users(id)" +
                ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4");

            stmt.execute(
                "CREATE TABLE IF NOT EXISTS order_items (" +
                "  id             INT AUTO_INCREMENT PRIMARY KEY," +
                "  order_id       INT           NOT NULL," +
                "  menu_item_id   INT           NOT NULL," +
                "  menu_item_name VARCHAR(100)  NOT NULL," +
                "  quantity       INT           NOT NULL," +
                "  price          DECIMAL(10,2) NOT NULL," +
                "  CONSTRAINT fk_oi_ord  FOREIGN KEY (order_id)     REFERENCES orders(id)," +
                "  CONSTRAINT fk_oi_item FOREIGN KEY (menu_item_id) REFERENCES menu_items(id)" +
                ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4");

            // Seed admin
            stmt.execute(
                "INSERT IGNORE INTO users (full_name, email, password, role) VALUES " +
                "('Admin','admin@khajahub.com','admin123','admin')");

            // Seed menu items once
            ResultSet rs = stmt.executeQuery("SELECT COUNT(*) FROM menu_items");
            rs.next();
            if (rs.getInt(1) == 0) {
                stmt.execute(
                    "INSERT INTO menu_items (name, description, price, category, image_url) VALUES " +
                    "('Dal Bhat','Traditional lentil soup with steamed rice, pickle & seasonal vegetables',120.00,'Main Course','images/dal-bhat.jpg')," +
                    "('Buff Momo','Juicy buffalo meat dumplings steamed to perfection with spicy tomato achar',100.00,'Snacks','images/buff-momo.jpg')," +
                    "('Veg Momo','Fresh mixed vegetable dumplings served with tomato chutney',80.00,'Snacks','images/veg-momo.jpg')," +
                    "('Thukpa','Warm Tibetan-style noodle soup with vegetables and Nepali spices',130.00,'Main Course','images/thukpa.jpg')," +
                    "('Veg Chowmein','Stir-fried noodles tossed with fresh vegetables and Nepali masala',100.00,'Snacks','images/veg-chowmein.jpg')," +
                    "('Samosa','2 crispy pastry pockets filled with spiced potato and green peas',30.00,'Snacks','images/samosa.jpg')," +
                    "('Aloo Paratha','Whole wheat flatbread stuffed with spiced mashed potato',80.00,'Snacks','images/aloo-paratha.jpg')," +
                    "('Chiya','Classic Nepali masala tea brewed with milk, ginger and cardamom',20.00,'Beverages','images/chiya.jpg')," +
                    "('Black Tea','Strong Nepali black tea — simple and refreshing',15.00,'Beverages','images/black-tea.jpg')," +
                    "('Mango Lassi','Smooth yoghurt blended with ripe mango, chilled and sweet',60.00,'Beverages','images/mango-lassi.jpg')," +
                    "('Kheer','Creamy rice pudding slow-cooked with milk, sugar and cardamom',60.00,'Desserts','images/kheer.jpg')," +
                    "('Sel Roti','Traditional Nepali ring-shaped sweet fried bread — crispy outside, soft inside',40.00,'Desserts','images/sel-roti.jpg')"
                );
            }
            // Always update images to local paths
            stmt.execute("UPDATE menu_items SET image_url='images/dal-bhat.jpg' WHERE name='Dal Bhat'");
            stmt.execute("UPDATE menu_items SET image_url='images/buff-momo.jpg' WHERE name='Buff Momo'");
            stmt.execute("UPDATE menu_items SET image_url='images/veg-momo.jpg' WHERE name='Veg Momo'");
            stmt.execute("UPDATE menu_items SET image_url='images/thukpa.jpg' WHERE name='Thukpa'");
            stmt.execute("UPDATE menu_items SET image_url='images/veg-chowmein.jpg' WHERE name='Veg Chowmein'");
            stmt.execute("UPDATE menu_items SET image_url='images/samosa.jpg' WHERE name='Samosa'");
            stmt.execute("UPDATE menu_items SET image_url='images/aloo-paratha.jpg' WHERE name='Aloo Paratha'");
            stmt.execute("UPDATE menu_items SET image_url='images/chiya.jpg' WHERE name='Chiya'");
            stmt.execute("UPDATE menu_items SET image_url='images/black-tea.jpg' WHERE name='Black Tea'");
            stmt.execute("UPDATE menu_items SET image_url='images/mango-lassi.jpg' WHERE name='Mango Lassi'");
            stmt.execute("UPDATE menu_items SET image_url='images/kheer.jpg' WHERE name='Kheer'");
            stmt.execute("UPDATE menu_items SET image_url='images/sel-roti.jpg' WHERE name='Sel Roti'");
            // Add extra items if not present
            stmt.execute("INSERT IGNORE INTO menu_items (name, description, price, category, image_url) VALUES ('Puri Tarkari','Deep-fried fluffy puri served with spiced potato curry',90.00,'Main Course','images/puri-tarkari.jpg')");
            stmt.execute("INSERT IGNORE INTO menu_items (name, description, price, category, image_url) VALUES ('Gundruk Soup','Traditional fermented leafy greens soup with Nepali spices',80.00,'Main Course','images/gundruk-soup.jpg')");
            stmt.execute("INSERT IGNORE INTO menu_items (name, description, price, category, image_url) VALUES ('Chatpate','Spicy puffed rice mixed with boiled potato, onion & tangy sauce',40.00,'Snacks','images/chatpate.jpg')");
            stmt.execute("INSERT IGNORE INTO menu_items (name, description, price, category, image_url) VALUES ('Bread Omelette','Toasted bread served with a spiced egg omelette',60.00,'Snacks','images/bread-omelette.jpg')");
            stmt.execute("INSERT IGNORE INTO menu_items (name, description, price, category, image_url) VALUES ('Cold Coffee','Chilled blended coffee with milk and ice — perfect on a hot day',50.00,'Beverages','images/cold-coffee.jpg')");
            stmt.execute("INSERT IGNORE INTO menu_items (name, description, price, category, image_url) VALUES ('Juju Dhau','Royal Bhaktapur yogurt — thick, creamy and mildly sweet',50.00,'Desserts','images/juju-dhau.jpg')");
        } catch (SQLException e) {
            System.err.println("[KhajaHub] DB init warning: " + e.getMessage());
        }
    }
}
