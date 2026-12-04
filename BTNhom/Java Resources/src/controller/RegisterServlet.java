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
import model.util.Csrf;

@WebServlet("/register")
public class RegisterServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private final HotelDAO dao = new HotelDAO();

    @Override protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.getRequestDispatcher("/register.jsp").forward(request, response);
    }

    @Override protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String username = value(request, "username");
        String password = request.getParameter("password");
        String confirm = request.getParameter("confirmPassword");
        String fullName = value(request, "fullName");
        String email = value(request, "email");
        String phone = value(request, "phone");
        String error = null;
        if (!username.matches("[A-Za-z0-9._-]{3,40}") || fullName.isEmpty() || fullName.length() > 120
                || !validPhone(phone) || !validEmail(email)) {
            error = "Vui lòng kiểm tra tên đăng nhập, họ tên, số điện thoại và email.";
        } else if (password == null || password.length() < 10 || !password.equals(confirm)) {
            error = "Mật khẩu cần ít nhất 10 ký tự và phải khớp xác nhận.";
        } else if (dao.usernameExists(username)) {
            error = "Tên đăng nhập này đã được sử dụng.";
        } else if (dao.phoneExists(phone, 0)) {
            error = "Số điện thoại này đã được sử dụng.";
        }
        if (error != null) {
            request.setAttribute("error", error);
            request.setAttribute("username", username);
            request.setAttribute("fullName", fullName);
            request.setAttribute("email", email);
            request.setAttribute("phone", phone);
            request.getRequestDispatcher("/register.jsp").forward(request, response);
            return;
        }
        if (!dao.register(username, password, fullName, email, phone)) {
            request.setAttribute("error", "Không thể tạo tài khoản. Vui lòng thử lại.");
            request.getRequestDispatcher("/register.jsp").forward(request, response);
            return;
        }
        User user = dao.authenticate(username, password);
        HttpSession oldSession = request.getSession(false);
        Integer pendingRoom = oldSession == null ? null : (Integer) oldSession.getAttribute("pendingRoomId");
        if (oldSession != null) { oldSession.invalidate(); }
        HttpSession session = request.getSession(true);
        session.setAttribute("user", user);
        session.setAttribute("role", "user");
        if (pendingRoom != null) { session.setAttribute("pendingRoomId", pendingRoom); }
        Csrf.token(session);
        response.sendRedirect(pendingRoom == null ? "index.jsp" : "BookingServlet?roomId=" + pendingRoom);
    }

    private static String value(HttpServletRequest request, String name) {
        String value = request.getParameter(name);
        return value == null ? "" : value.trim();
    }

    private static boolean validEmail(String email) {
        return email.isEmpty() || (email.length() <= 190 && email.matches("^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$"));
    }

    private static boolean validPhone(String phone) {
        return phone.matches("^\\+?[0-9][0-9 ()-]{7,19}$")
                && phone.replaceAll("[^0-9]", "").length() >= 9
                && phone.replaceAll("[^0-9]", "").length() <= 15;
    }
}