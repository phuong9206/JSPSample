package controller;

import java.io.IOException;
import java.sql.Date;
import java.time.LocalDate;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import model.bean.Room;
import model.bean.User;
import model.dao.HotelDAO;

@WebServlet("/BookingServlet")
public class BookingServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private final HotelDAO dao = new HotelDAO();

    @Override protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        int roomId = parseInt(request.getParameter("roomId"), -1);
        Room room = dao.findRoom(roomId);
        if (room == null || !"AVAILABLE".equals(room.getStatus())) { response.sendRedirect("rooms"); return; }
        HttpSession session = request.getSession();
        if (!(session.getAttribute("user") instanceof User)) {
            session.setAttribute("pendingRoomId", roomId);
            response.sendRedirect("login");
            return;
        }
        request.setAttribute("room", room);
        request.setAttribute("account", session.getAttribute("user"));
        request.getRequestDispatcher("/booking.jsp").forward(request, response);
    }

    @Override protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession(false);
        User user = session == null ? null : (User) session.getAttribute("user");
        if (user == null || !("user".equals(user.getRole()) || "admin".equals(user.getRole()))) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }
        int roomId = parseInt(request.getParameter("roomId"), -1);
        Room room = dao.findRoom(roomId);
        try {
            Date checkIn = Date.valueOf(request.getParameter("checkIn"));
            Date checkOut = Date.valueOf(request.getParameter("checkOut"));
            if (room == null || !checkIn.toLocalDate().isAfter(LocalDate.now().minusDays(1))
                    || !checkOut.after(checkIn)) {
                throw new IllegalArgumentException();
            }
            if (dao.createBooking(user.getId(), roomId, checkIn, checkOut)) {
                session.removeAttribute("pendingRoomId");
                response.sendRedirect("MyBookingsServlet?booked=1");
                return;
            }
            request.setAttribute("error", "Phòng vừa được đặt hoặc không còn khả dụng trong thời gian đã chọn.");
        } catch (Exception e) {
            request.setAttribute("error", "Thông tin đặt phòng chưa hợp lệ. Hãy kiểm tra ngày, số khách và liên hệ.");
        }
        if (room == null) { response.sendRedirect("rooms"); return; }
        request.setAttribute("room", room);
        request.setAttribute("account", user);
        request.getRequestDispatcher("/booking.jsp").forward(request, response);
    }

    private static int parseInt(String value, int fallback) {
        try { return Integer.parseInt(value); } catch (Exception e) { return fallback; }
    }
}