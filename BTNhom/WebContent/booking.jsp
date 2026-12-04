<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ page import="model.bean.Room,model.bean.User,java.time.LocalDate" %>
        <% Room room=(Room) request.getAttribute("room"); User account=(User) request.getAttribute("account"); String
            error=(String) request.getAttribute("error"); String csrfToken=(String) session.getAttribute("csrfToken");
            String checkIn=request.getParameter("checkIn"); String checkOut=request.getParameter("checkOut"); if
            (room==null || account==null) { response.sendRedirect("rooms"); return; } %>
            <!DOCTYPE html>
            <html lang="vi">

            <head>
                <meta charset="UTF-8">
                <meta name="viewport" content="width=device-width, initial-scale=1">
                <title>Đặt phòng | Mộc An</title>
            </head>

            <body>
                <jsp:include page="header.jsp" />
                <main>
                    <h1>Xác nhận thông tin đặt phòng</h1>
                    <% if (error !=null) { %>
                        <p>
                            <%= model.util.Html.escape(error) %>
                        </p>
                        <% } %>
                            <h2>Phòng đã chọn</h2>
                            <p>
                                <%= model.util.Html.escape(room.getName()) %> - <%=
                                        model.util.Html.escape(room.getType()) %>
                            </p>
                            <p>Sức chứa: <%= room.getCapacity() %> khách</p>
                            <p>Giá: <%= room.getPrice().toPlainString() %> đồng / đêm</p>
                            <form action="BookingServlet" method="post" data-confirm="Xác nhận đặt phòng này?">
                                <input type="hidden" name="csrfToken" value="<%= model.util.Html.escape(csrfToken) %>">
                                <input type="hidden" name="roomId" value="<%= room.getId() %>">
                                <p><label>Ngày nhận phòng <input type="date" name="checkIn" min="<%= LocalDate.now() %>"
                                            value="<%= model.util.Html.escape(checkIn) %>" required></label></p>
                                <p><label>Ngày trả phòng <input type="date" name="checkOut"
                                            min="<%= LocalDate.now().plusDays(1) %>"
                                            value="<%= model.util.Html.escape(checkOut) %>" required></label></p>
                                <button type="submit">Xác nhận đặt phòng</button>
                            </form>
                </main>
                <jsp:include page="footer.jsp" />
            </body>

            </html>