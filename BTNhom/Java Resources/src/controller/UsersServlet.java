package controller;

import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import model.bean.User;
import model.dao.HotelDAO;

@WebServlet("/users")
public class UsersServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private final HotelDAO dao = new HotelDAO();

    @Override protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = (User) request.getSession().getAttribute("user");
        if (user == null || !"admin".equals(user.getRole())) { response.sendError(HttpServletResponse.SC_FORBIDDEN); return; }
        String action = value(request, "action");
        if ("addUser".equals(action)) {
            request.setAttribute("userId", Integer.valueOf(0));
            request.getRequestDispatcher("/user-form.jsp").forward(request, response);
            return;
        }
        if ("editUser".equals(action)) {
            int userId = parseInt(request.getParameter("id"), 0);
            User selected = userId > 0 ? dao.findUser(userId) : null;
            if (selected == null) { response.sendError(HttpServletResponse.SC_NOT_FOUND); return; }
            request.setAttribute("editUser", selected);
            request.setAttribute("userId", Integer.valueOf(userId));
            request.getRequestDispatcher("/user-form.jsp").forward(request, response);
            return;
        }
        String keyword = value(request, "q");
        request.setAttribute("keyword", keyword);
        request.setAttribute("users", dao.findUsers(keyword));
        request.getRequestDispatcher("/users.jsp").forward(request, response);
    }

    @Override protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession(false);
        User current = session == null ? null : (User) session.getAttribute("user");
        if (current == null || !"admin".equals(current.getRole())) { response.sendError(HttpServletResponse.SC_FORBIDDEN); return; }

        String action = value(request, "action");
        int id = parseInt(request.getParameter("id"), 0);
        boolean success = false;
        if ("saveUser".equals(action)) {
            String username = value(request, "username");
            String password = request.getParameter("password");
            String fullName = value(request, "fullName");
            String email = value(request, "email");
            String phone = value(request, "phone");
            String role = value(request, "role");
                boolean duplicatePhone = validPhone(phone) && dao.phoneExists(phone, id);
            boolean valid = id >= 0 && username.matches("[A-Za-z0-9._-]{3,40}") && !fullName.isEmpty()
                    && fullName.length() <= 120 && validEmail(email) && validPhone(phone) && !duplicatePhone
                    && ("user".equals(role) || "admin".equals(role))
                    && (password == null || password.isEmpty() || password.length() >= 10)
                    && (id != 0 || (password != null && password.length() >= 10));
            if (valid) { success = dao.saveUser(id, username, password, fullName, email, phone, role); }
            if (!success) {
                request.setAttribute("userId", Integer.valueOf(Math.max(id, 0)));
                request.setAttribute("editUser", id > 0 ? dao.findUser(id) : null);
                request.setAttribute("username", username);
                request.setAttribute("fullName", fullName);
                request.setAttribute("email", email);
                request.setAttribute("phone", phone);
                request.setAttribute("selectedRole", role);
                request.setAttribute("error", duplicatePhone ? "Số điện thoại này đã được tài khoản khác sử dụng."
                    : "Kiểm tra lại thông tin người dùng rồi thử lại.");
                request.getRequestDispatcher("/user-form.jsp").forward(request, response);
                return;
            }
            if (success && id == current.getId()) {
                User refreshed = dao.findUser(id);
                session.setAttribute("user", refreshed);
                session.setAttribute("role", refreshed.getRole());
                if (!"admin".equals(refreshed.getRole())) { response.sendRedirect("index.jsp"); return; }
            }
        } else if ("deleteUser".equals(action) && id > 0 && id != current.getId()) {
            success = dao.deleteUser(id);
        }
        response.sendRedirect("users?notice=" + (success ? "saved" : "failed"));
    }

    private static String value(HttpServletRequest request, String name) {
        String value = request.getParameter(name);
        return value == null ? "" : value.trim();
    }

    private static boolean validEmail(String email) {
        return email.isEmpty() || (email.length() <= 190 && email.matches("^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$"));
    }

    private static boolean validPhone(String phone) {
        int digits = phone.replaceAll("[^0-9]", "").length();
        return phone.matches("^\\+?[0-9][0-9 ()-]{7,19}$") && digits >= 9 && digits <= 15;
    }

    private static int parseInt(String value, int fallback) {
        try { return Integer.parseInt(value); } catch (Exception e) { return fallback; }
    }
}