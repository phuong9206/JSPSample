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

@WebServlet("/rooms")
public class RoomsServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private final HotelDAO dao = new HotelDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String keyword = request.getParameter("q") == null ? "" : request.getParameter("q").trim();
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");
        boolean adminView = user != null && "admin".equals(user.getRole());
        request.setAttribute("keyword", keyword);
        request.setAttribute("adminView", adminView);
        request.setAttribute("rooms", dao.findRooms(keyword, adminView));
        request.getRequestDispatcher("/rooms.jsp").forward(request, response);
    }
}