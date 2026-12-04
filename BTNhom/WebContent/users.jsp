<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ page import="java.util.List,model.bean.User" %>
        <% User admin=(User) session.getAttribute("user"); List<User> users = (List<User>)
                request.getAttribute("users");
                String keyword = (String) request.getAttribute("keyword");
                if (admin == null || !"admin".equals(admin.getRole())) {
                response.sendError(403);
                return;
                }
                %>
                <!DOCTYPE html>
                <html lang="vi">

                <head>
                    <meta charset="UTF-8">
                    <meta name="viewport" content="width=device-width, initial-scale=1">
                    <title>Người dùng</title>
                </head>

                <body>
                    <jsp:include page="header.jsp" />
                    <main>
                        <h1>Người dùng</h1>
                        <% if ("saved".equals(request.getParameter("notice"))) { %>
                            <p>Đã lưu thay đổi.</p>
                            <% } else if ("failed".equals(request.getParameter("notice"))) { %>
                                <p>Không thể lưu thay đổi.</p>
                                <% } %>
                                    <form action="users" method="get">
                                        <label>Tìm người dùng <input type="text" name="q"
                                                value="<%= model.util.Html.escape(keyword) %>"></label>
                                        <button type="submit">Tìm</button>
                                    </form>
                                    <table border="1">
                                        <thead>
                                            <tr>
                                                <th>Tên đăng nhập</th>
                                                <th>Họ tên</th>
                                                <th>Email</th>
                                                <th>Điện thoại</th>
                                                <th>Quyền</th>
                                                <th>Thao tác</th>
                                            </tr>
                                        </thead>
                                        <tbody>
                                            <% if (users !=null) { for (User user : users) { %>
                                                <tr>
                                                    <td>
                                                        <%= model.util.Html.escape(user.getUsername()) %>
                                                    </td>
                                                    <td>
                                                        <%= model.util.Html.escape(user.getFullName()) %>
                                                    </td>
                                                    <td>
                                                        <%= model.util.Html.escape(user.getEmail()) %>
                                                    </td>
                                                    <td>
                                                        <%= model.util.Html.escape(user.getPhone()) %>
                                                    </td>
                                                    <td>
                                                        <%= model.util.Html.escape(user.getRole()) %>
                                                    </td>
                                                    <td><a href="users?action=editUser&amp;id=<%= user.getId() %>">Cập
                                                            nhật</a></td>
                                                </tr>
                                                <% } } %>
                                        </tbody>
                                    </table>
                                    <form action="users" method="get" class="button-row">
                                        <input type="hidden" name="action" value="addUser">
                                        <button type="submit">Thêm người dùng</button>
                                    </form>
                    </main>
                    <jsp:include page="footer.jsp" />
                </body>

                </html>