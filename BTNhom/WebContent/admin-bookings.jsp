<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ page import="java.util.List,model.bean.Booking,model.bean.User" %>
        <% List<Booking> bookings = (List<Booking>) request.getAttribute("bookings");
                String csrfToken = (String) session.getAttribute("csrfToken");
                User admin = (User) session.getAttribute("user");
                if (admin == null || !"admin".equals(admin.getRole())) { response.sendError(403); return; }
                %>
                <!DOCTYPE html>
                <html lang="vi">

                <head>
                    <meta charset="UTF-8">
                    <meta name="viewport" content="width=device-width, initial-scale=1">
                    <title>Đơn đặt phòng</title>
                </head>

                <body>
                    <jsp:include page="header.jsp" />
                    <main>
                        <h1>Đơn đặt phòng</h1>
                        <% if ("saved".equals(request.getParameter("notice"))) { %>
                            <p>Đã cập nhật trạng thái đặt phòng.</p>
                            <% } else if ("failed".equals(request.getParameter("notice"))) { %>
                                <p>Không thể cập nhật trạng thái đặt phòng.</p>
                                <% } %>
                                    <table border="1">
                                        <thead>
                                            <tr>
                                                <th>Phòng</th>
                                                <th>Nhận phòng</th>
                                                <th>Trả phòng</th>
                                                <th>Tổng tiền</th>
                                                <th>Trạng thái</th>
                                                <th>Thao tác</th>
                                            </tr>
                                        </thead>
                                        <tbody>
                                            <% if (bookings !=null) { for (Booking booking : bookings) { %>
                                                <tr>
                                                    <td>
                                                        <%= model.util.Html.escape(booking.getRoomName()) %>
                                                    </td>
                                                    <td>
                                                        <%= booking.getCheckIn() %>
                                                    </td>
                                                    <td>
                                                        <%= booking.getCheckOut() %>
                                                    </td>
                                                    <td>
                                                        <%= booking.getTotalPrice().toPlainString() %>
                                                    </td>
                                                    <td>
                                                        <%= model.util.Html.escape(booking.getStatus()) %>
                                                    </td>
                                                    <td>
                                                        <% if ("CONFIRMED".equals(booking.getStatus()) || "PENDING"
                                                            .equals(booking.getStatus())) { %>
                                                            <form action="admin" method="post" class="button-row"
                                                                data-confirm="Xác nhận hủy đặt phòng này?">
                                                                <input type="hidden" name="csrfToken"
                                                                    value="<%= model.util.Html.escape(csrfToken) %>">
                                                                <input type="hidden" name="action"
                                                                    value="cancelBooking">
                                                                <input type="hidden" name="id"
                                                                    value="<%= booking.getId() %>">
                                                                <button type="submit">Hủy</button>
                                                            </form>
                                                            <% } %>
                                                    </td>
                                                </tr>
                                                <% } } %>
                                        </tbody>
                                    </table>
                    </main>
                    <jsp:include page="footer.jsp" />
                </body>

                </html>