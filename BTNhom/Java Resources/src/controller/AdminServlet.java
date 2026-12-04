package controller;

import java.io.IOException;
import java.math.BigDecimal;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import model.bean.Room;
import model.bean.User;
import model.dao.HotelDAO;

@WebServlet("/admin")
public class AdminServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private final HotelDAO dao = new HotelDAO();

    @Override protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = (User) request.getSession().getAttribute("user");
        if (user == null || !"admin".equals(user.getRole())) { response.sendError(HttpServletResponse.SC_FORBIDDEN); return; }
        String action = request.getParameter("action");
        if ("bookings".equals(action)) {
            request.setAttribute("bookings", dao.findBookings(0, true));
            request.getRequestDispatcher("/admin-bookings.jsp").forward(request, response);
            return;
        }
        if ("addRoom".equals(action)) {
            request.setAttribute("roomId", Integer.valueOf(0));
            request.getRequestDispatcher("/room-form.jsp").forward(request, response);
            return;
        }
        if ("editRoom".equals(action)) {
            int roomId = parseInt(request.getParameter("id"), 0);
            Room room = roomId > 0 ? dao.findRoom(roomId) : null;
            if (room == null) { response.sendError(HttpServletResponse.SC_NOT_FOUND); return; }
            request.setAttribute("room", room);
            request.setAttribute("roomId", Integer.valueOf(roomId));
            request.getRequestDispatcher("/room-form.jsp").forward(request, response);
            return;
        }
        request.setAttribute("rooms", dao.findRooms("", true));
        request.getRequestDispatcher("/admin.jsp").forward(request, response);
    }

    @Override protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = (User) request.getSession().getAttribute("user");
        if (user == null || !"admin".equals(user.getRole())) { response.sendError(HttpServletResponse.SC_FORBIDDEN); return; }
        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");
        boolean success = false;
        try {
            if ("saveRoom".equals(action)) {
                int id = parseInt(request.getParameter("id"), -1);
                String name = value(request, "name");
                String type = value(request, "type");
                String capacityValue = value(request, "capacity");
                String priceValue = value(request, "price");
                int capacity = Integer.parseInt(capacityValue);
                BigDecimal price = new BigDecimal(priceValue);
                String status = "MAINTENANCE".equals(request.getParameter("status")) ? "MAINTENANCE" : "AVAILABLE";
                if (id >= 0 && !name.isEmpty() && name.length() <= 100 && !type.isEmpty()
                        && type.length() <= 60 && capacity > 0 && capacity <= 20
                        && price.signum() > 0 && price.scale() <= 0 && price.precision() <= 12
                        && value(request, "description").length() <= 1000) {
                    success = dao.saveRoom(id, name, type, capacity, price,
                            value(request, "description"), status);
                }
                if (!success) {
                    request.setAttribute("room", id > 0 ? dao.findRoom(id) : null);
                    request.setAttribute("roomId", Integer.valueOf(Math.max(id, 0)));
                    request.setAttribute("roomName", name);
                    request.setAttribute("roomType", type);
                    request.setAttribute("roomCapacity", capacityValue);
                    request.setAttribute("roomPrice", priceValue);
                    request.setAttribute("roomDescription", value(request, "description"));
                    request.setAttribute("roomStatus", status);
                    request.setAttribute("error", "Kiểm tra lại thông tin phòng rồi thử lại.");
                    request.getRequestDispatcher("/room-form.jsp").forward(request, response);
                    return;
                }
            } else if ("deleteRoom".equals(action)) {
                success = dao.deleteRoom(Integer.parseInt(request.getParameter("id")));
            } else if ("cancelBooking".equals(action)) {
                success = dao.cancelBooking(Integer.parseInt(request.getParameter("id")), user.getId(), true);
            }
        } catch (Exception ignored) { }
        String target = "cancelBooking".equals(action) ? "admin?action=bookings&notice=" : "admin?notice=";
        response.sendRedirect(target + (success ? "saved" : "failed"));
    }

    private static String value(HttpServletRequest request, String name) {
        String value = request.getParameter(name);
        return value == null ? "" : value.trim();
    }

    private static int parseInt(String value, int fallback) {
        try { return Integer.parseInt(value); } catch (Exception e) { return fallback; }
    }
}