<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ page import="model.bean.User" %>
        <% response.setCharacterEncoding("UTF-8"); User currentUser=(User) session.getAttribute("user"); String
            csrfToken=(String) session.getAttribute("csrfToken"); String styleNonce=(String)
            request.getAttribute("cspStyleNonce"); %>
            <!DOCTYPE html>
            <html lang="vi">

            <head>
                <meta charset="UTF-8">
                <meta name="viewport" content="width=device-width, initial-scale=1">
                <style nonce="<%= model.util.Html.escape(styleNonce) %>">
                    body {
                        font-size: 18px;
                    }

                    button,
                    input,
                    select,
                    textarea {
                        font: inherit;
                    }

                    .inline-form {
                        display: inline;
                    }

                    .button-row {
                        display: inline-block;
                        margin: 0 0.35rem 0.35rem 0;
                    }

                    .button-actions {
                        align-items: center;
                        display: flex;
                        gap: 0.4rem;
                    }

                    .link-button {
                        appearance: none;
                        background: none;
                        border: 0;
                        color: #00e;
                        cursor: pointer;
                        font: inherit;
                        padding: 0;
                        text-decoration: underline;
                    }
                </style>
                <link rel="stylesheet" href="styles.css">
                <title>Mộc An Hotel</title>
            </head>

            <body>
                <div class="page-container">
                    <div class="hero-banner">
                        <div>
                            <h1>Mộc An Hotel</h1>
                            <p>Không gian nghỉ dưỡng yên bình giữa thiên nhiên</p>
                        </div>
                        <img src="https://images.unsplash.com/photo-1566073771259-6a8506099945?auto=format&fit=crop&w=600&q=80" alt="Mộc An Hotel">
                    </div>
                <% if (currentUser==null) { %>
                    <p>Xin chào khách. Chọn chức năng:</p>
                    <ol class="nav-grid">
                        <li><a href="rooms">Tìm phòng</a></li>
                        <li><a href="register">Đăng ký</a></li>
                        <li><a href="login">Đăng nhập</a></li>
                    </ol>
                    <% } else { %>
                        <p>Xin chào, <%= model.util.Html.escape(currentUser.getFullName()) %>.</p>
                        <ol class="nav-grid">
                            <li><a href="rooms">Tìm phòng</a></li>
                            <li><a href="profile">Thông tin cá nhân</a></li>
                            <% if ("admin".equals(currentUser.getRole())) { %>
                                <li><a href="users">Người dùng</a></li>
                                <li><a href="admin">Quản lý phòng</a></li>
                                <li><a href="admin?action=bookings">Đơn đặt phòng</a></li>
                                <% } else { %>
                                    <li><a href="MyBookingsServlet">Đặt phòng của tôi</a></li>
                                    <% } %>
                        </ol>
                        <form action="logout" method="post" class="inline-form">
                            <input type="hidden" name="csrfToken" value="<%= model.util.Html.escape(csrfToken) %>">
                            <button type="submit" class="link-button">Thoát</button>
                        </form>
                        <% } %>
                </div>
            </body>

            </html>