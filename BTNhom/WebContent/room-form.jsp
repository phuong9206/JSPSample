<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ page import="model.bean.Room,model.bean.User" %>
        <% User admin=(User) session.getAttribute("user"); if (admin==null || !"admin".equals(admin.getRole())) {
            response.sendError(403); return; } Room room=(Room) request.getAttribute("room"); String csrfToken=(String)
            session.getAttribute("csrfToken"); String error=(String) request.getAttribute("error"); Integer
            idValue=(Integer) request.getAttribute("roomId"); int id=idValue==null ? 0 : idValue.intValue(); boolean
            editing=id> 0;
            String confirmMessage = editing ? "Xác nhận cập nhật phòng này?" : "Xác nhận thêm phòng?";
            String name = (String) request.getAttribute("roomName");
            String type = (String) request.getAttribute("roomType");
            String capacity = (String) request.getAttribute("roomCapacity");
            String price = (String) request.getAttribute("roomPrice");
            String description = (String) request.getAttribute("roomDescription");
            String status = (String) request.getAttribute("roomStatus");
            if (name == null) { name = room == null ? "" : room.getName(); }
            if (type == null) { type = room == null ? "" : room.getType(); }
            if (capacity == null) { capacity = room == null ? "" : String.valueOf(room.getCapacity()); }
            if (price == null) { price = room == null ? "" : room.getPrice().toPlainString(); }
            if (description == null) { description = room == null ? "" : room.getDescription(); }
            if (status == null) { status = room == null ? "AVAILABLE" : room.getStatus(); }
            %>
            <!DOCTYPE html>
            <html lang="vi">

            <head>
                <meta charset="UTF-8">
                <meta name="viewport" content="width=device-width, initial-scale=1">
                <title>
                    <%= editing ? "Cập nhật phòng" : "Thêm phòng" %>
                </title>
            </head>

            <body>
                <jsp:include page="header.jsp" />
                <main>
                    <h1>
                        <%= editing ? "Cập nhật phòng" : "Thêm phòng" %>
                    </h1>
                    <% if (error !=null) { %>
                        <p>
                            <%= model.util.Html.escape(error) %>
                        </p>
                        <% } %>
                            <form id="room-form" action="admin" method="post" data-confirm="<%= confirmMessage %>">
                                <input type="hidden" name="csrfToken" value="<%= model.util.Html.escape(csrfToken) %>">
                                <input type="hidden" name="action" value="saveRoom">
                                <input type="hidden" name="id" value="<%= id %>">
                                <p><label>Tên phòng <input type="text" name="name" maxlength="100"
                                            value="<%= model.util.Html.escape(name) %>" required></label></p>
                                <p><label>Loại phòng <input type="text" name="type" maxlength="60"
                                            value="<%= model.util.Html.escape(type) %>" required></label></p>
                                <p><label>Sức chứa <input type="number" name="capacity" min="1" max="20"
                                            value="<%= model.util.Html.escape(capacity) %>" required></label></p>
                                <p><label>Giá/đêm <input type="number" name="price" min="1" step="1"
                                            value="<%= model.util.Html.escape(price) %>" required></label></p>
                                <p><label>Mô tả <textarea name="description"
                                            maxlength="1000"><%= model.util.Html.escape(description) %></textarea></label>
                                </p>
                                <p><label>Trạng thái
                                        <select name="status">
                                            <option value="AVAILABLE" <%="AVAILABLE" .equals(status) ? "selected" : ""
                                                %>>Đang mở</option>
                                            <option value="MAINTENANCE" <%="MAINTENANCE" .equals(status) ? "selected"
                                                : "" %>>Bảo trì</option>
                                        </select>
                                    </label></p>
                            </form>
                            <div class="button-actions">
                                <button type="submit" form="room-form">
                                    <%= editing ? "Cập nhật" : "Thêm phòng" %>
                                </button>
                                <% if (editing) { %>
                                    <form action="admin" method="post" class="inline-form"
                                        data-confirm="Xác nhận xóa phòng này?">
                                        <input type="hidden" name="csrfToken"
                                            value="<%= model.util.Html.escape(csrfToken) %>">
                                        <input type="hidden" name="action" value="deleteRoom">
                                        <input type="hidden" name="id" value="<%= id %>">
                                        <button type="submit">Xóa</button>
                                    </form>
                                    <% } %>
                            </div>
                            <p><a href="admin">Quay lại danh sách phòng</a></p>
                </main>
                <jsp:include page="footer.jsp" />
            </body>

            </html>