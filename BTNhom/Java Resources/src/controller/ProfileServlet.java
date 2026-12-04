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

@WebServlet("/profile")
public class ProfileServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private final HotelDAO dao = new HotelDAO();

    @Override protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = (User) request.getSession().getAttribute("user");
        if (user == null) { response.sendRedirect("login"); return; }
        request.setAttribute("profile", user);
        request.getRequestDispatcher("/profile.jsp").forward(request, response);
    }

    @Override protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession(false);
        User user = session == null ? null : (User) session.getAttribute("user");
        if (user == null) { response.sendError(HttpServletResponse.SC_FORBIDDEN); return; }

        String action = value(request, "action");
        if ("changePassword".equals(action)) {
            String currentPassword = request.getParameter("currentPassword");
            String newPassword = request.getParameter("newPassword");
            String confirmPassword = request.getParameter("confirmPassword");
            if (newPassword == null || newPassword.length() < 10 || !newPassword.equals(confirmPassword)) {
                request.setAttribute("passwordError", "Mật khẩu mới cần ít nhất 10 ký tự và phải khớp xác nhận.");
            } else if (currentPassword == null || !dao.changePassword(user.getId(), currentPassword, newPassword)) {
                request.setAttribute("passwordError", "Mật khẩu hiện tại không đúng hoặc không thể đổi mật khẩu.");
            } else {
                request.setAttribute("passwordMessage", "Đã đổi mật khẩu.");
            }
            request.setAttribute("profile", dao.findUser(user.getId()));
            request.getRequestDispatcher("/profile.jsp").forward(request, response);
            return;
        }

        String fullName = value(request, "fullName");
        String email = value(request, "email");
        String phone = value(request, "phone");
        if (fullName.isEmpty() || fullName.length() > 120 || !validEmail(email) || !validPhone(phone)) {
            request.setAttribute("error", "Vui lòng kiểm tra họ tên, email và số điện thoại.");
            request.setAttribute("profile", user);
            request.getRequestDispatcher("/profile.jsp").forward(request, response);
            return;
        }
        if (dao.phoneExists(phone, user.getId())) {
            request.setAttribute("error", "Số điện thoại này đã được tài khoản khác sử dụng.");
            request.setAttribute("profile", user);
            request.getRequestDispatcher("/profile.jsp").forward(request, response);
            return;
        }
        if (!dao.updateProfile(user.getId(), fullName, email, phone)) {
            request.setAttribute("error", "Không thể cập nhật thông tin.");
            request.setAttribute("profile", user);
            request.getRequestDispatcher("/profile.jsp").forward(request, response);
            return;
        }
        session.setAttribute("user", dao.findUser(user.getId()));
        response.sendRedirect("profile?saved=1");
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