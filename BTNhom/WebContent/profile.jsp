<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ page import="model.bean.User" %>
        <% User profile=(User) request.getAttribute("profile"); if (profile==null) { response.sendRedirect("login");
            return; } String error=(String) request.getAttribute("error"); String csrfToken=(String)
            session.getAttribute("csrfToken"); %>
            <!DOCTYPE html>
            <html lang="vi">

            <head>
                <meta charset="UTF-8">
                <meta name="viewport" content="width=device-width, initial-scale=1">
                <title>Thông tin cá nhân</title>
            </head>

            <body>
                <jsp:include page="header.jsp" />
                <main>
                    <h1>Thông tin cá nhân</h1>
                    <% if ("1".equals(request.getParameter("saved"))) { %>
                        <p>Đã cập nhật thông tin.</p>
                        <% } %>
                            <% if (error !=null) { %>
                                <p>
                                    <%= model.util.Html.escape(error) %>
                                </p>
                                <% } %>
                                    <% if (request.getAttribute("passwordError") !=null) { %>
                                        <p>
                                            <%= model.util.Html.escape(request.getAttribute("passwordError")) %>
                                        </p>
                                        <% } %>
                                            <% if (request.getAttribute("passwordMessage") !=null) { %>
                                                <p>
                                                    <%= model.util.Html.escape(request.getAttribute("passwordMessage"))
                                                        %>
                                                </p>
                                                <% } %>
                                                    <form action="profile" method="post"
                                                        data-confirm="Xác nhận cập nhật thông tin?">
                                                        <input type="hidden" name="csrfToken"
                                                            value="<%= model.util.Html.escape(csrfToken) %>">
                                                        <input type="hidden" name="action" value="updateProfile">
                                                        <p><label>Tên đăng nhập <input type="text"
                                                                    value="<%= model.util.Html.escape(profile.getUsername()) %>"
                                                                    readonly></label></p>
                                                        <p><label>Họ và tên <input type="text" name="fullName"
                                                                    maxlength="120"
                                                                    value="<%= model.util.Html.escape(profile.getFullName()) %>"
                                                                    required></label></p>
                                                        <p><label>Email <input type="email" name="email" maxlength="190"
                                                                    value="<%= model.util.Html.escape(profile.getEmail()) %>"></label>
                                                        </p>
                                                        <p><label>Số điện thoại <input type="tel" name="phone"
                                                                    maxlength="25"
                                                                    value="<%= model.util.Html.escape(profile.getPhone()) %>"
                                                                    required></label>
                                                        </p>
                                                        <button type="submit">Cập nhật</button>
                                                    </form>
                                                    <h2>Đổi mật khẩu</h2>
                                                    <form action="profile" method="post"
                                                        data-confirm="Xác nhận đổi mật khẩu?">
                                                        <input type="hidden" name="csrfToken"
                                                            value="<%= model.util.Html.escape(csrfToken) %>">
                                                        <input type="hidden" name="action" value="changePassword">
                                                        <p><label>Mật khẩu hiện tại <input type="password"
                                                                    name="currentPassword"
                                                                    autocomplete="current-password" required></label>
                                                        </p>
                                                        <p><label>Mật khẩu mới <input type="password" name="newPassword"
                                                                    minlength="10" autocomplete="new-password"
                                                                    required></label></p>
                                                        <p><label>Xác nhận mật khẩu mới <input type="password"
                                                                    name="confirmPassword" minlength="10"
                                                                    autocomplete="new-password" required></label></p>
                                                        <button type="submit">Đổi mật khẩu</button>
                                                    </form>
                </main>
                <jsp:include page="footer.jsp" />
            </body>

            </html>