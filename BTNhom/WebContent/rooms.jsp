<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ page import="java.util.List,model.bean.Room" %>
        <% List<Room> rooms = (List<Room>) request.getAttribute("rooms");
                String keyword = (String) request.getAttribute("keyword");
                boolean adminView = Boolean.TRUE.equals(request.getAttribute("adminView"));
                %>
                <!DOCTYPE html>
                <html lang="vi">

                <head>
                    <meta charset="UTF-8">
                    <meta name="viewport" content="width=device-width, initial-scale=1">
                    <title>Tìm phòng</title>
                </head>

                <body>
                    <jsp:include page="header.jsp" />
                    <main>
                        <h1>Tìm phòng</h1>
                        <form action="rooms" method="get">
                            <label for="room-search">Tìm theo tên, loại phòng hoặc mô tả</label>
                            <input id="room-search" type="text" name="q" value="<%= model.util.Html.escape(keyword) %>">
                            <button type="submit">Tìm</button>
                        </form>
                        <% if (rooms==null || rooms.isEmpty()) { %>
                            <p>Không tìm thấy phòng phù hợp.</p>
                            <% } else { %>
                                <table>
                                    <thead>
                                        <tr>
                                            <th>Ảnh</th>
                                            <th>Tên phòng</th>
                                            <th>Loại</th>
                                            <th>Sức chứa</th>
                                            <th>Giá/đêm</th>
                                            <th>Mô tả</th>
                                            <th>Trạng thái</th>
                                            <th>Thao tác</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <% for (Room room : rooms) { %>
                                            <% if (adminView) { %>
                                                <tr>
                                                    <td>
                                                        <img class="room-thumb" src="<%= (room.getId() % 2 == 0) ? "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=400&q=80" : "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=400&q=80" %>" alt="<%= model.util.Html.escape(room.getName()) %>">
                                                    </td>
                                                    <td>
                                                        <%= model.util.Html.escape(room.getName()) %>
                                                    </td>
                                                    <td>
                                                        <%= model.util.Html.escape(room.getType()) %>
                                                    </td>
                                                    <td>
                                                        <%= room.getCapacity() %>
                                                    </td>
                                                    <td>
                                                        <%= room.getPrice().toPlainString() %> đồng
                                                    </td>
                                                    <td>
                                                        <%= model.util.Html.escape(room.getDescription()) %>
                                                    </td>
                                                    <td>
                                                        <%= "AVAILABLE" .equals(room.getStatus()) ? "Có thể đặt"
                                                            : "Không thể đặt" %>
                                                    </td>
                                                    <td><a href="admin?action=editRoom&amp;id=<%= room.getId() %>">Cập
                                                            nhật</a></td>
                                                </tr>
                                                <% } else { %>
                                                    <tr>
                                                        <td>
                                                            <img class="room-thumb" src="<%= (room.getId() % 2 == 0) ? "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=400&q=80" : "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=400&q=80" %>" alt="<%= model.util.Html.escape(room.getName()) %>">
                                                        </td>
                                                        <td>
                                                            <%= model.util.Html.escape(room.getName()) %>
                                                        </td>
                                                        <td>
                                                            <%= model.util.Html.escape(room.getType()) %>
                                                        </td>
                                                        <td>
                                                            <%= room.getCapacity() %>
                                                        </td>
                                                        <td>
                                                            <%= room.getPrice().toPlainString() %> đồng
                                                        </td>
                                                        <td>
                                                            <%= model.util.Html.escape(room.getDescription()) %>
                                                        </td>
                                                        <td>
                                                            <%= "AVAILABLE" .equals(room.getStatus()) ? "Có thể đặt"
                                                                : "Không thể đặt" %>
                                                        </td>
                                                        <td><a href="BookingServlet?roomId=<%= room.getId() %>">Đặt
                                                                phòng</a></td>
                                                    </tr>
                                                    <% } %>
                                                        <% } %>
                                    </tbody>
                                </table>
                                <% } %>

                                    <% if (adminView) { %>
                                        <p><a href="admin?action=addRoom">Thêm phòng</a></p>
                                        <% } %>
                    </main>
                    <jsp:include page="footer.jsp" />
                </body>

                </html>