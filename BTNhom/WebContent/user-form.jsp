<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ page import="model.bean.User" %>
        <% User admin=(User) session.getAttribute("user"); if (admin==null || !"admin".equals(admin.getRole())) {
            response.sendError(403); return; } User editUser=(User) request.getAttribute("editUser"); Integer
            idValue=(Integer) request.getAttribute("userId"); int userId=idValue==null ? 0 : idValue.intValue(); boolean
            editing=userId> 0;
            String csrfToken = (String) session.getAttribute("csrfToken");
            String confirmMessage = editing ? "Xác nhận cập nhật người dùng này?" : "Xác nhận thêm người dùng?";
            String username = (String) request.getAttribute("username");
            String fullName = (String) request.getAttribute("fullName");
            String email = (String) request.getAttribute("email");
            String phone = (String) request.getAttribute("phone");
            String role = (String) request.getAttribute("selectedRole");
            String error = (String) request.getAttribute("error");
            if (username == null) { username = editUser == null ? "" : editUser.getUsername(); }
            if (fullName == null) { fullName = editUser == null ? "" : editUser.getFullName(); }
            if (email == null) { email = editUser == null ? "" : editUser.getEmail(); }
            if (phone == null) { phone = editUser == null ? "" : editUser.getPhone(); }
            if (role == null) { role = editUser == null ? "user" : editUser.getRole(); }
            %>
            <!DOCTYPE html>
            <html lang="vi">

            <head>
                <meta charset="UTF-8">
                <meta name="viewport" content="width=device-width, initial-scale=1">
                <title>
                    <%= editing ? "Cập nhật người dùng" : "Thêm người dùng" %>
                </title>
            </head>

            <body>
                <jsp:include page="header.jsp" />
                <main>
                    <h1>
                        <%= editing ? "Cập nhật người dùng" : "Thêm người dùng" %>
                    </h1>
                    <% if (error !=null) { %>
                        <p>
                            <%= model.util.Html.escape(error) %>
                        </p>
                        <% } %>
                            <form id="user-form" action="users" method="post" data-confirm="<%= confirmMessage %>">
                                <input type="hidden" name="csrfToken" value="<%= model.util.Html.escape(csrfToken) %>">
                                <input type="hidden" name="action" value="saveUser">
                                <input type="hidden" name="id" value="<%= userId %>">
                                <p><label>Tên đăng nhập <input type="text" name="username" minlength="3" maxlength="40"
                                            value="<%= model.util.Html.escape(username) %>" required></label></p>
                                <p><label>Họ tên <input type="text" name="fullName" maxlength="120"
                                            value="<%= model.util.Html.escape(fullName) %>" required></label></p>
                                <p><label>Email <input type="email" name="email" maxlength="190"
                                            value="<%= model.util.Html.escape(email) %>"></label></p>
                                <p><label>Điện thoại <input type="tel" name="phone" maxlength="25"
                                            value="<%= model.util.Html.escape(phone) %>" required></label></p>
                                <p><label>Quyền
                                        <select name="role">
                                            <option value="user" <%="user" .equals(role) ? "selected" : "" %>>user
                                            </option>
                                            <option value="admin" <%="admin" .equals(role) ? "selected" : "" %>>admin
                                            </option>
                                        </select>
                                    </label></p>
                                <p><label>
                                        <%= editing ? "Mật khẩu mới (để trống nếu không đổi)" : "Mật khẩu" %>
                                            <input type="password" name="password" minlength="10"
                                                autocomplete="new-password" <%=editing ? "" : "required" %>>
                                    </label></p>
                            </form>
                            <div class="button-actions">
                                <button type="submit" form="user-form">
                                    <%= editing ? "Cập nhật" : "Thêm người dùng" %>
                                </button>
                                <% if (editing && userId !=admin.getId()) { %>
                                    <form action="users" method="post" class="inline-form"
                                        data-confirm="Xác nhận xóa người dùng này và các đặt phòng liên quan?">
                                        <input type="hidden" name="csrfToken"
                                            value="<%= model.util.Html.escape(csrfToken) %>">
                                        <input type="hidden" name="action" value="deleteUser">
                                        <input type="hidden" name="id" value="<%= userId %>">
                                        <button type="submit">Xóa</button>
                                    </form>
                                    <% } %>
                            </div>
                            <p><a href="users">Quay lại danh sách người dùng</a></p>
                </main>
                <jsp:include page="footer.jsp" />
            </body>

            </html>