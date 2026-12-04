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

@WebServlet("/login")
public class LoginServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private final HotelDAO dao = new HotelDAO();

    @Override protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.getRequestDispatcher("/login.jsp").forward(request, response);
    }

    @Override protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String username = value(request, "username");
        User user = dao.authenticate(username, request.getParameter("password"));
        if (user == null) {
            request.setAttribute("error", "Tên đăng nhập hoặc mật khẩu chưa chính xác.");
            request.setAttribute("username", username);
            request.getRequestDispatcher("/login.jsp").forward(request, response);
            return;
        }
        HttpSession oldSession = request.getSession(false);
        Integer pendingRoom = oldSession == null ? null : (Integer) oldSession.getAttribute("pendingRoomId");
        if (oldSession != null) { oldSession.invalidate(); }
        HttpSession session = request.getSession(true);
        session.setAttribute("user", user);
        session.setAttribute("role", user.getRole());
        if (pendingRoom != null) { session.setAttribute("pendingRoomId", pendingRoom); }
        Csrf.token(session);
        response.sendRedirect(pendingRoom == null ? "index.jsp" : "BookingServlet?roomId=" + pendingRoom);
    }

    private static String value(HttpServletRequest request, String name) {
        String value = request.getParameter(name);
        return value == null ? "" : value.trim();
    }
}