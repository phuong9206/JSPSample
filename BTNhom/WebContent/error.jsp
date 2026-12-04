<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <% Object statusValue=request.getAttribute("javax.servlet.error.status_code"); int status=statusValue instanceof
        Integer ? ((Integer) statusValue).intValue() : 500; String title=status==403 ? "Bạn chưa có quyền truy cập" :
        status==404 ? "Không tìm thấy trang" : "Có lỗi xảy ra" ; String message=status==403
        ? "Trang này chỉ dành cho tài khoản được cấp quyền." : status==404
        ? "Đường dẫn có thể đã thay đổi hoặc không tồn tại." : "Yêu cầu chưa thể hoàn tất. Vui lòng thử lại sau." ; %>
        <!DOCTYPE html>
        <html lang="vi">

        <head>
            <meta charset="UTF-8">
            <meta name="viewport" content="width=device-width, initial-scale=1">
            <title>
                <%= model.util.Html.escape(title) %> | Mộc An
            </title>
        </head>

        <body>
            <jsp:include page="header.jsp" />
            <main class="page-shell">
                <div>
                    <p class="eyebrow">MỘC AN HOTEL · <%= status %>
                    </p>
                    <h1>
                        <%= model.util.Html.escape(title) %>
                    </h1>
                    <p>
                        <%= model.util.Html.escape(message) %>
                    </p>
                </div>
            </main>
            <jsp:include page="footer.jsp" />
        </body>

        </html>