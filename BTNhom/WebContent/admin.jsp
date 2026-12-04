<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ page import="java.util.List,model.bean.Room,model.bean.User" %>
        <% List<Room> rooms = (List<Room>) request.getAttribute("rooms");
                User adminUser = (User) session.getAttribute("user");
                if (adminUser == null || !"admin".equals(adminUser.getRole())) {
                response.sendError(403);
                return;
                }
                %>
                <!DOCTYPE html>
                <html lang="vi">

                <head>
                    <meta charset="UTF-8">
                    <meta name="viewport" content="width=device-width, initial-scale=1">
                    <title>Quản trị khách sạn</title>
                </head>

                <body>
                    <jsp:include page="header.jsp" />
                    <main>
                        <h1>Quản trị khách sạn</h1>
                        <% if ("saved".equals(request.getParameter("notice"))) { %>
                            <p>Đã lưu thay đổi.</p>
                            <% } %>
                                <% if ("failed".equals(request.getParameter("notice"))) { %>
                                    <p>Không thể lưu thay đổi.</p>
                                    <% } %>

                                        <h2>Danh sách phòng</h2>
                                        <table border="1">
                                            <thead>
                                                <tr>
                                                    <th>Tên phòng</th>
                                                    <th>Loại</th>
                                                    <th>Sức chứa</th>
                                                    <th>Giá/đêm</th>
                                                    <th>Trạng thái</th>
                                                    <th>Mô tả</th>
                                                    <th>Thao tác</th>
                                                </tr>
                                            </thead>
                                            <tbody>
                                                <% if (rooms !=null) { for (Room room : rooms) { %>
                                                    <tr>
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
                                                            <%= room.getPrice().toPlainString() %>
                                                        </td>
                                                        <td>
                                                            <%= "AVAILABLE" .equals(room.getStatus()) ? "Đang mở"
                                                                : "Bảo trì" %>
                                                        </td>
                                                        <td>
                                                            <%= model.util.Html.escape(room.getDescription()) %>
                                                        </td>
                                                        <td><a href="admin?action=editRoom&amp;id=<%= room.getId() %>">Cập
                                                                nhật</a></td>
                                                    </tr>
                                                    <% } } %>
                                            </tbody>
                                        </table>
                                        <form action="admin" method="get" class="button-row">
                                            <input type="hidden" name="action" value="addRoom">
                                            <button type="submit">Thêm phòng</button>
                                        </form>
                    </main>
                    <jsp:include page="footer.jsp" />
                </body>

                </html>