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

@WebServlet("/MyBookingsServlet")
public class MyBookingsServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private final HotelDAO dao = new HotelDAO();

    @Override protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");
        if (user == null) { response.sendRedirect("login"); return; }
        request.setAttribute("bookings", dao.findBookings(user.getId(), false));
        request.getRequestDispatcher("/bookings.jsp").forward(request, response);
    }

    @Override protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        User user = session == null ? null : (User) session.getAttribute("user");
        if (user == null) { response.sendError(HttpServletResponse.SC_FORBIDDEN); return; }
        int id;
        try { id = Integer.parseInt(request.getParameter("bookingId")); }
        catch (Exception e) { response.sendError(HttpServletResponse.SC_BAD_REQUEST); return; }
        if (!dao.cancelBooking(id, user.getId(), false)) {
            response.sendError(HttpServletResponse.SC_CONFLICT, "Đơn đặt phòng không còn ở trạng thái có thể hủy.");
            return;
        }
        response.sendRedirect("MyBookingsServlet?cancelled=1");
    }
}