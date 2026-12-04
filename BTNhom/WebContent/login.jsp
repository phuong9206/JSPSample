<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <% String error=(String) request.getAttribute("error"); String username=(String) request.getAttribute("username");
        String csrfToken=(String) session.getAttribute("csrfToken"); %>
        <!DOCTYPE html>
        <html lang="vi">

        <head>
            <meta charset="UTF-8">
            <meta name="viewport" content="width=device-width, initial-scale=1">
            <title>Đăng nhập</title>
        </head>

        <body>
            <jsp:include page="header.jsp" />
            <main>
                <h1>Đăng nhập</h1>
                <% if (error !=null) { %>
                    <p>
                        <%= model.util.Html.escape(error) %>
                    </p>
                    <% } %>
                        <form action="login" method="post">
                            <input type="hidden" name="csrfToken" value="<%= model.util.Html.escape(csrfToken) %>">
                            <p><label>Tên đăng nhập <input type="text" name="username" maxlength="40"
                                        autocomplete="username" value="<%= model.util.Html.escape(username) %>"
                                        required></label></p>
                            <p><label>Mật khẩu <input type="password" name="password" autocomplete="current-password"
                                        required></label></p>
                            <button type="submit">Đăng nhập</button>
                        </form>
                        <p><a href="register">Đăng ký</a></p>
            </main>
            <jsp:include page="footer.jsp" />
        </body>

        </html>