<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ page import="java.util.List,model.bean.Booking" %>
        <% List<Booking> bookings = (List<Booking>) request.getAttribute("bookings");
                String csrfToken = (String) session.getAttribute("csrfToken");
                %>
                <!DOCTYPE html>
                <html lang="vi">

                <head>
                    <meta charset="UTF-8">
                    <meta name="viewport" content="width=device-width, initial-scale=1">
                    <title>Đặt phòng của tôi</title>
                </head>

                <body>
                    <jsp:include page="header.jsp" />
                    <main>
                        <h1>Đặt phòng của tôi</h1>
                        <% if ("1".equals(request.getParameter("booked"))) { %>
                            <p>Đặt phòng thành công.</p>
                            <% } %>
                                <% if ("1".equals(request.getParameter("cancelled"))) { %>
                                    <p>Đã hủy đặt phòng.</p>
                                    <% } %>
                                        <% if (bookings==null || bookings.isEmpty()) { %>
                                            <p>Chưa có đặt phòng.</p>
                                            <% } else { %>
                                                <table border="1">
                                                    <thead>
                                                        <tr>
                                                            <th>Phòng</th>
                                                            <th>Ngày nhận</th>
                                                            <th>Ngày trả</th>
                                                            <th>Tổng tiền</th>
                                                            <th>Trạng thái</th>
                                                            <th>Thao tác</th>
                                                        </tr>
                                                    </thead>
                                                    <tbody>
                                                        <% for (Booking booking : bookings) { %>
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
                                                                    <% if ("CONFIRMED".equals(booking.getStatus())
                                                                        || "PENDING" .equals(booking.getStatus())) { %>
                                                                        <form action="MyBookingsServlet" method="post"
                                                                            data-confirm="Xác nhận hủy đặt phòng này?">
                                                                            <input type="hidden" name="csrfToken"
                                                                                value="<%= model.util.Html.escape(csrfToken) %>">
                                                                            <input type="hidden" name="bookingId"
                                                                                value="<%= booking.getId() %>">
                                                                            <button type="submit">Hủy</button>
                                                                        </form>
                                                                        <% } %>
                                                                </td>
                                                            </tr>
                                                            <% } %>
                                                    </tbody>
                                                </table>
                                                <% } %>
                    </main>
                    <jsp:include page="footer.jsp" />
                </body>

                </html>