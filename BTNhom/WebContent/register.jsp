<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <% String error=(String) request.getAttribute("error"); String csrfToken=(String) session.getAttribute("csrfToken");
        String fullName=(String) request.getAttribute("fullName"); String username=(String)
        request.getAttribute("username"); String email=(String) request.getAttribute("email"); String phone=(String)
        request.getAttribute("phone"); %>
        <!DOCTYPE html>
        <html lang="vi">

        <head>
            <meta charset="UTF-8">
            <meta name="viewport" content="width=device-width, initial-scale=1">
            <title>Đăng ký</title>
        </head>

        <body>
            <jsp:include page="header.jsp" />
            <main>
                <h1>Đăng ký</h1>
                <% if (error !=null) { %>
                    <p>
                        <%= model.util.Html.escape(error) %>
                    </p>
                    <% } %>
                        <form action="register" method="post" data-confirm="Xác nhận tạo tài khoản?">
                            <input type="hidden" name="csrfToken" value="<%= model.util.Html.escape(csrfToken) %>">
                            <p><label>Họ và tên <input type="text" name="fullName" maxlength="120"
                                        value="<%= model.util.Html.escape(fullName) %>" required></label></p>
                            <p><label>Tên đăng nhập <input type="text" name="username" minlength="3" maxlength="40"
                                        value="<%= model.util.Html.escape(username) %>" required></label></p>
                            <p><label>Email <input type="email" name="email" maxlength="190"
                                        value="<%= model.util.Html.escape(email) %>"></label></p>
                            <p><label>Số điện thoại <input type="tel" name="phone" minlength="9" maxlength="25"
                                        value="<%= model.util.Html.escape(phone) %>" required></label></p>
                            <p><label>Mật khẩu <input type="password" name="password" minlength="10"
                                        autocomplete="new-password" required></label></p>
                            <p><label>Nhập lại mật khẩu <input type="password" name="confirmPassword" minlength="10"
                                        autocomplete="new-password" required></label></p>
                            <button type="submit">Tạo tài khoản</button>
                        </form>
                        <p><a href="login">Đăng nhập</a></p>
            </main>
            <jsp:include page="footer.jsp" />
        </body>

        </html>