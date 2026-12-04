package model.util;

import java.sql.Connection;
import java.sql.SQLException;
import javax.naming.InitialContext;
import javax.sql.DataSource;

public final class Database {
    private static volatile DataSource fallbackPool;

    private Database() { }

    public static Connection getConnection() throws SQLException {
        try {
            DataSource dataSource = (DataSource) new InitialContext().lookup("java:comp/env/jdbc/HotelDB");
            return dataSource.getConnection();
        } catch (Exception jndiUnavailable) {
            return fallbackPool().getConnection();
        }
    }

    private static DataSource fallbackPool() throws SQLException {
        DataSource pool = fallbackPool;
        if (pool != null) { return pool; }
        synchronized (Database.class) {
            if (fallbackPool == null) {
                String driverClass = loadDriver();
                org.apache.tomcat.jdbc.pool.PoolProperties properties = new org.apache.tomcat.jdbc.pool.PoolProperties();
                properties.setUrl(setting("HOTEL_DB_URL",
                        "jdbc:mysql://localhost:3306/hotel_management?useUnicode=true&characterEncoding=UTF-8&serverTimezone=UTC"));
                properties.setDriverClassName(driverClass);
                properties.setUsername(setting("HOTEL_DB_USER", "hotel_app"));
                properties.setPassword(setting("HOTEL_DB_PASSWORD", ""));
                properties.setInitialSize(2);
                properties.setMaxActive(40);
                properties.setMaxIdle(10);
                properties.setMinIdle(4);
                properties.setMaxWait(10000);
                properties.setValidationQuery("SELECT 1");
                properties.setTestOnBorrow(true);
                fallbackPool = new org.apache.tomcat.jdbc.pool.DataSource(properties);
            }
            return fallbackPool;
        }
    }

    private static String loadDriver() throws SQLException {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            return "com.mysql.cj.jdbc.Driver";
        } catch (ClassNotFoundException e) {
            try {
                Class.forName("com.mysql.jdbc.Driver");
                return "com.mysql.jdbc.Driver";
            } catch (ClassNotFoundException legacyDriverMissing) {
                throw new SQLException("MySQL Connector/J is missing from WEB-INF/lib", legacyDriverMissing);
            }
        }
    }

    private static String setting(String name, String fallback) {
        String value = System.getenv(name);
        return value == null || value.trim().isEmpty() ? fallback : value;
    }
}