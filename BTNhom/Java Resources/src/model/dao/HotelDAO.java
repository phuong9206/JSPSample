package model.dao;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.Date;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import model.bean.Booking;
import model.bean.Room;
import model.bean.User;
import model.util.PasswordUtil;

public class HotelDAO {
    private static final String DEFAULT_DB_URL =
            "jdbc:mysql://localhost:3306/hotel_management?useUnicode=true&characterEncoding=UTF-8&serverTimezone=UTC";

    public User authenticate(String username, String password) {
        String sql = "SELECT id, username, password_hash, full_name, email, phone, role FROM users WHERE username = ?";
        try (Connection connection = getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setString(1, username);
            try (ResultSet result = statement.executeQuery()) {
                if (result.next() && PasswordUtil.verify(password, result.getString("password_hash"))) {
                    return userFrom(result);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    public boolean register(String username, String password, String fullName, String email, String phone) {
        phone = canonicalPhone(phone);
        if (phoneExists(phone, 0)) { return false; }
        String sql = "INSERT INTO users (username, password_hash, full_name, email, phone, role) VALUES (?, ?, ?, ?, ?, 'user')";
        try (Connection connection = getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setString(1, username);
            statement.setString(2, PasswordUtil.hash(password));
            statement.setString(3, fullName);
            statement.setString(4, email);
            statement.setString(5, phone);
            return statement.executeUpdate() == 1;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean usernameExists(String username) {
        try (Connection connection = getConnection();
             PreparedStatement statement = connection.prepareStatement("SELECT 1 FROM users WHERE username = ?")) {
            statement.setString(1, username);
            try (ResultSet result = statement.executeQuery()) { return result.next(); }
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean phoneExists(String phone, int excludingUserId) {
        String sql = "SELECT 1 FROM users WHERE phone = ? AND id <> ? LIMIT 1";
        try (Connection connection = getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setString(1, canonicalPhone(phone));
            statement.setInt(2, excludingUserId);
            try (ResultSet result = statement.executeQuery()) { return result.next(); }
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public User findUser(int id) {
        String sql = "SELECT id, username, full_name, email, phone, role FROM users WHERE id = ?";
        try (Connection connection = getConnection(); PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, id);
            try (ResultSet result = statement.executeQuery()) { return result.next() ? userFrom(result) : null; }
        } catch (SQLException e) { e.printStackTrace(); return null; }
    }

    public List<User> findUsers(String keyword) {
        List<User> users = new ArrayList<User>();
        String sql = "SELECT id, username, full_name, email, phone, role FROM users"
                + " WHERE (? = '' OR username LIKE ? OR full_name LIKE ? OR email LIKE ?) ORDER BY username";
        String value = keyword == null ? "" : keyword.trim();
        try (Connection connection = getConnection(); PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setString(1, value);
            statement.setString(2, "%" + value + "%");
            statement.setString(3, "%" + value + "%");
            statement.setString(4, "%" + value + "%");
            try (ResultSet result = statement.executeQuery()) {
                while (result.next()) { users.add(userFrom(result)); }
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return users;
    }

    public boolean updateProfile(int id, String fullName, String email, String phone) {
        phone = canonicalPhone(phone);
        if (phoneExists(phone, id)) { return false; }
        String sql = "UPDATE users SET full_name = ?, email = ?, phone = ? WHERE id = ?";
        try (Connection connection = getConnection(); PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setString(1, fullName);
            statement.setString(2, email);
            statement.setString(3, phone);
            statement.setInt(4, id);
            return statement.executeUpdate() == 1;
        } catch (SQLException e) { e.printStackTrace(); return false; }
    }

    public boolean changePassword(int id, String currentPassword, String newPassword) {
        try (Connection connection = getConnection()) {
            connection.setAutoCommit(false);
            try {
                String storedHash;
                try (PreparedStatement select = connection.prepareStatement(
                        "SELECT password_hash FROM users WHERE id = ? FOR UPDATE")) {
                    select.setInt(1, id);
                    try (ResultSet result = select.executeQuery()) {
                        if (!result.next()) { connection.rollback(); return false; }
                        storedHash = result.getString("password_hash");
                    }
                }
                if (!PasswordUtil.verify(currentPassword, storedHash)) { connection.rollback(); return false; }
                try (PreparedStatement update = connection.prepareStatement(
                        "UPDATE users SET password_hash = ? WHERE id = ?")) {
                    update.setString(1, PasswordUtil.hash(newPassword));
                    update.setInt(2, id);
                    if (update.executeUpdate() != 1) { connection.rollback(); return false; }
                }
                connection.commit();
                return true;
            } catch (Exception e) {
                connection.rollback();
                throw e;
            } finally {
                connection.setAutoCommit(true);
            }
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean saveUser(int id, String username, String password, String fullName,
            String email, String phone, String role) {
        if (!"user".equals(role) && !"admin".equals(role)) { return false; }
        phone = canonicalPhone(phone);
        if (phoneExists(phone, id)) { return false; }
        boolean insert = id == 0;
        boolean changePassword = password != null && !password.isEmpty();
        if (insert && !changePassword) { return false; }
        String sql;
        try {
            if (insert) {
                sql = "INSERT INTO users (username, password_hash, full_name, email, phone, role) VALUES (?, ?, ?, ?, ?, ?)";
            } else if (changePassword) {
                sql = "UPDATE users SET username = ?, password_hash = ?, full_name = ?, email = ?, phone = ?, role = ? WHERE id = ?";
            } else {
                sql = "UPDATE users SET username = ?, full_name = ?, email = ?, phone = ?, role = ? WHERE id = ?";
            }
            try (Connection connection = getConnection(); PreparedStatement statement = connection.prepareStatement(sql)) {
                int index = 1;
                statement.setString(index++, username);
                if (insert || changePassword) { statement.setString(index++, PasswordUtil.hash(password)); }
                statement.setString(index++, fullName);
                statement.setString(index++, email);
                statement.setString(index++, phone);
                statement.setString(index++, role);
                if (!insert) { statement.setInt(index, id); }
                return statement.executeUpdate() == 1;
            }
        } catch (Exception e) { e.printStackTrace(); return false; }
    }

    public boolean deleteUser(int id) {
        try (Connection connection = getConnection()) {
            connection.setAutoCommit(false);
            try (PreparedStatement deleteBookings = connection.prepareStatement("DELETE FROM bookings WHERE user_id = ?")) {
                deleteBookings.setInt(1, id);
                deleteBookings.executeUpdate();
            }
            try (PreparedStatement deleteUser = connection.prepareStatement("DELETE FROM users WHERE id = ?")) {
                deleteUser.setInt(1, id);
                boolean deleted = deleteUser.executeUpdate() == 1;
                connection.commit();
                return deleted;
            } catch (Exception e) {
                connection.rollback();
                throw e;
            }
        } catch (Exception e) { e.printStackTrace(); return false; }
    }

    public List<Room> findRooms(String keyword, boolean includeUnavailable) {
        List<Room> rooms = new ArrayList<Room>();
        String sql = "SELECT id, name, type, capacity, price_per_night, description, status FROM rooms"
            + " WHERE (? = '' OR name LIKE ? OR type LIKE ? OR description LIKE ?)"
            + (includeUnavailable ? "" : " AND status = 'AVAILABLE' AND NOT EXISTS"
                + " (SELECT 1 FROM bookings b WHERE b.room_id = rooms.id"
                + " AND b.status IN ('PENDING','CONFIRMED') AND b.check_in <= CURRENT_DATE AND b.check_out > CURRENT_DATE)")
            + " ORDER BY price_per_night, id";
        try (Connection connection = getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            String value = keyword == null ? "" : keyword.trim();
            statement.setString(1, value);
            statement.setString(2, "%" + value + "%");
            statement.setString(3, "%" + value + "%");
            statement.setString(4, "%" + value + "%");
            try (ResultSet result = statement.executeQuery()) {
                while (result.next()) { rooms.add(roomFrom(result)); }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return rooms;
    }

    public Room findRoom(int id) {
        try (Connection connection = getConnection();
             PreparedStatement statement = connection.prepareStatement("SELECT id, name, type, capacity, price_per_night, description, status FROM rooms WHERE id = ?")) {
            statement.setInt(1, id);
            try (ResultSet result = statement.executeQuery()) { return result.next() ? roomFrom(result) : null; }
        } catch (SQLException e) {
            e.printStackTrace();
            return null;
        }
    }

    public boolean saveRoom(int id, String name, String type, int capacity, BigDecimal price,
            String description, String status) {
        boolean insert = id == 0;
        String sql = insert
                ? "INSERT INTO rooms (name, type, capacity, price_per_night, description, status) VALUES (?, ?, ?, ?, ?, ?)"
                : "UPDATE rooms SET name = ?, type = ?, capacity = ?, price_per_night = ?, description = ?, status = ? WHERE id = ?";
        try (Connection connection = getConnection(); PreparedStatement statement = connection.prepareStatement(sql)) {
            bindRoom(statement, name, type, capacity, price, description, status);
            if (!insert) { statement.setInt(7, id); }
            return statement.executeUpdate() == 1;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean deleteRoom(int id) {
        try (Connection connection = getConnection();
             PreparedStatement statement = connection.prepareStatement("DELETE FROM rooms WHERE id = ?")) {
            statement.setInt(1, id);
            return statement.executeUpdate() == 1;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean createBooking(int userId, int roomId, Date checkIn, Date checkOut) {
        String overlapSql = "SELECT id FROM bookings WHERE room_id = ? AND status IN ('PENDING','CONFIRMED')"
                + " AND check_in < ? AND check_out > ? LIMIT 1";
        try (Connection connection = getConnection()) {
            connection.setAutoCommit(false);
            try {
                try (PreparedStatement lock = connection.prepareStatement("SELECT price_per_night, status FROM rooms WHERE id = ? FOR UPDATE")) {
                    lock.setInt(1, roomId);
                    try (ResultSet room = lock.executeQuery()) {
                        if (!room.next() || !"AVAILABLE".equals(room.getString("status"))) {
                            connection.rollback();
                            return false;
                        }
                        BigDecimal nightlyPrice = room.getBigDecimal("price_per_night");
                        try (PreparedStatement overlap = connection.prepareStatement(overlapSql)) {
                            overlap.setInt(1, roomId);
                            overlap.setDate(2, checkOut);
                            overlap.setDate(3, checkIn);
                            try (ResultSet result = overlap.executeQuery()) {
                                if (result.next()) { connection.rollback(); return false; }
                            }
                        }
                        long nights = (checkOut.getTime() - checkIn.getTime()) / 86400000L;
                        BigDecimal total = nightlyPrice.multiply(BigDecimal.valueOf(nights));
                        String insertSql = "INSERT INTO bookings (user_id, room_id, check_in, check_out, total_price, status) VALUES (?, ?, ?, ?, ?, 'CONFIRMED')";
                        try (PreparedStatement insert = connection.prepareStatement(insertSql)) {
                            insert.setInt(1, userId); insert.setInt(2, roomId);
                            insert.setDate(3, checkIn); insert.setDate(4, checkOut); insert.setBigDecimal(5, total);
                            insert.executeUpdate();
                        }
                    }
                }
                connection.commit();
                return true;
            } catch (Exception e) {
                connection.rollback();
                throw e;
            } finally {
                connection.setAutoCommit(true);
            }
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    public List<Booking> findBookings(int userId, boolean all) {
        List<Booking> bookings = new ArrayList<Booking>();
        String sql = "SELECT b.*, r.name AS room_name, u.full_name AS account_name FROM bookings b"
                + " JOIN rooms r ON r.id = b.room_id JOIN users u ON u.id = b.user_id"
                + (all ? "" : " WHERE b.user_id = ?") + " ORDER BY b.created_at DESC";
        try (Connection connection = getConnection(); PreparedStatement statement = connection.prepareStatement(sql)) {
            if (!all) { statement.setInt(1, userId); }
            try (ResultSet result = statement.executeQuery()) {
                while (result.next()) {
                        bookings.add(new Booking(result.getInt("id"), result.getInt("room_id"), result.getString("room_name"),
                            result.getDate("check_in"), result.getDate("check_out"),
                            result.getBigDecimal("total_price"), result.getString("status")));
                }
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return bookings;
    }

    public boolean cancelBooking(int bookingId, int userId, boolean admin) {
        String sql = "UPDATE bookings SET status = 'CANCELLED' WHERE id = ? AND status IN ('PENDING','CONFIRMED')"
            + (admin ? "" : " AND user_id = ?") + " AND check_in >= CURRENT_DATE";
        try (Connection connection = getConnection(); PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, bookingId);
            if (!admin) { statement.setInt(2, userId); }
            return statement.executeUpdate() == 1;
        } catch (SQLException e) { e.printStackTrace(); return false; }
    }

    private Connection getConnection() throws SQLException {
        try {
            Class.forName("com.mysql.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            throw new SQLException("MySQL Connector/J is missing from WEB-INF/lib", e);
        }

        String url = setting("HOTEL_DB_URL", DEFAULT_DB_URL);
        String username = setting("HOTEL_DB_USER", "root");
        String password = setting("HOTEL_DB_PASSWORD", "");
        Connection con = DriverManager.getConnection(url, username, password);
        return con;
    }

    private String setting(String name, String fallback) {
        String value = System.getenv(name);
        return value == null || value.trim().isEmpty() ? fallback : value;
    }

    private static User userFrom(ResultSet result) throws SQLException {
        return new User(result.getInt("id"), result.getString("username"), result.getString("full_name"),
                result.getString("email"), result.getString("phone"), result.getString("role"));
    }

    private static Room roomFrom(ResultSet result) throws SQLException {
        return new Room(result.getInt("id"), result.getString("name"), result.getString("type"),
                result.getInt("capacity"), result.getBigDecimal("price_per_night"), result.getString("description"),
                result.getString("status"));
    }

    private static void bindRoom(PreparedStatement statement, String name, String type, int capacity,
            BigDecimal price, String description, String status) throws SQLException {
        statement.setString(1, name); statement.setString(2, type); statement.setInt(3, capacity);
        statement.setBigDecimal(4, price); statement.setString(5, description);
        statement.setString(6, status);
    }

    private static String canonicalPhone(String phone) {
        return phone == null ? "" : phone.replaceAll("[^0-9]", "");
    }
}