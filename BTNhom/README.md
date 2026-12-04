# Mộc An Hotel

Ứng dụng quản lý phòng và đặt/trả phòng theo Servlet/JSP, JDBC, MySQL và Tomcat 8.5+, tương thích Java 8. Cấu trúc gần với `BTHSo6`: `Java Resources/src`, `Java Resources/lib` và `WebContent`.

## Chức năng

- Trang `index.jsp` hiện menu theo role: guest có tìm phòng/đăng ký/đăng nhập; user có tìm phòng/profile/đặt phòng/thoát; admin có thêm mục quản lý users và đơn đặt.
- Guest chỉ thấy phòng đang mở và không bị booking hiện tại chiếm. Khi chọn đặt, mã phòng được giữ trong session rồi yêu cầu đăng nhập/đăng ký; sau đó tiếp tục biểu mẫu ngày nhận/trả.
- Tài khoản `user` xem/hủy đơn sắp tới và chỉ sửa profile của chính mình. Booking chỉ lưu user, room, ngày và tổng tiền.
- Tài khoản `admin` xem/sửa/xóa/thêm phòng ngay tại bảng tìm phòng, xem/hủy đơn và CRUD users. Xóa user sẽ xóa các booking liên quan. Quyền được kiểm tra phía server.
- Mọi request tạo session; session khách tiếp tục tồn tại qua các request. Đăng nhập/đăng ký đổi session ID bằng cách tạo session mới để hạn chế session fixation.

## Chạy cục bộ

1. Cài JDK 8+ (script dùng JDK tại `C:\Program Files\Apache NetBeans\jdk`), Tomcat 8.5+ và MySQL. Đặt MySQL Connector/J tại `Java Resources\lib\mysql-connector-java.jar`. Script có thể lấy driver từ `..\BTHSo6\Java Resources\lib` nếu có.
2. Tạo schema và dữ liệu mẫu: `mysql -u root -p < database/schema.sql`.
    Với database đã tạo từ schema cũ, sao lưu trước rồi chạy một lần: `mysql -u root -p < database/migrate-remove-room-images-and-booking-guest-fields.sql`. Lệnh này xóa `rooms.image_url` và `bookings.guest_name`, `guest_email`, `guest_phone`, `guests`; xóa user qua admin cũng xóa booking liên quan. Cột booking đã gỡ không thể khôi phục từ schema mới.
    Với database đã tạo trước khi kiểm tra trùng số điện thoại, chạy thêm một lần: `mysql -u root -p < database/migrate-add-unique-user-phone.sql`.
3. Tạo tài khoản database riêng cho ứng dụng, không dùng `root`:

```sql
CREATE USER 'hotel_app'@'localhost' IDENTIFIED BY 'THAY_BANG_MAT_KHAU_DAI_NGAU_NHIEN';
GRANT SELECT, INSERT, UPDATE, DELETE ON hotel_management.* TO 'hotel_app'@'localhost';
FLUSH PRIVILEGES;
```

4. Cấu hình `HOTEL_DB_USER` và `HOTEL_DB_PASSWORD` trong PowerShell trước khi chạy deploy; nếu password chưa đặt, script hỏi bằng prompt ẩn. URL tùy chỉnh qua `HOTEL_DB_URL`. Nếu không có JNDI, ứng dụng dùng Tomcat JDBC Pool với giới hạn 40 kết nối; cấu hình JNDI bên dưới để quản lý pool ở container.
5. Từ PowerShell chạy `cd "...\BTNhom"` rồi `./deploy.ps1`. Ứng dụng ở `http://localhost:8080/BTNhom/`.
6. Đăng ký tài khoản đầu tiên, sau đó cấp quyền quản trị một cách chủ động trong MySQL:

```sql
USE hotel_management;
UPDATE users SET role = 'admin' WHERE username = 'TEN_DANG_NHAP_CUA_BAN';
```

Người đăng ký mới luôn có vai trò `user`; biểu mẫu đăng ký không nhận role từ client.

## Connection pool Tomcat

Đặt file cấu hình riêng ngoài source control tại `$CATALINA_BASE/conf/Catalina/localhost/BTNhom.xml` (tạo thư mục nếu cần). Thay mật khẩu ví dụ bằng secret riêng; file này không nên đưa vào Git:

```xml
<Context>
  <Resource name="jdbc/HotelDB" auth="Container"
    type="javax.sql.DataSource"
    factory="org.apache.tomcat.dbcp.dbcp2.BasicDataSourceFactory"
    driverClassName="com.mysql.cj.jdbc.Driver"
    url="jdbc:mysql://127.0.0.1:3306/hotel_management?useUnicode=true&amp;characterEncoding=UTF-8&amp;serverTimezone=UTC"
    username="hotel_app" password="THAY_BANG_SECRET"
    maxTotal="40" maxIdle="10" minIdle="4" maxWaitMillis="10000"
    validationQuery="SELECT 1" testOnBorrow="true" />
</Context>
```

DAO dùng `java:comp/env/jdbc/HotelDB` khi JNDI được cấu hình; nếu không, ứng dụng tạo Tomcat JDBC Pool nội bộ (40 active, 10 idle tối đa, kiểm tra `SELECT 1` khi mượn kết nối). Hãy điều chỉnh `maxTotal`/`maxActive` theo giới hạn kết nối MySQL: tổng pool của mọi Tomcat không được vượt quá ngân sách kết nối DB.

## Tải lớn, cân bằng tải và bảo mật

- Đặt Nginx/HAProxy phía trước nhiều Tomcat, dùng health check, TLS, giới hạn tốc độ ở endpoint đăng nhập/đăng ký, giới hạn kích thước request và timeout hợp lý. Ví dụ Nginx đơn giản:

```nginx
upstream hotel_app {
    ip_hash;
    server 127.0.0.1:8081 max_fails=3 fail_timeout=10s;
    server 127.0.0.1:8082 max_fails=3 fail_timeout=10s;
}
server {
    listen 443 ssl;
    server_name hotel.example.com;
    location / {
        proxy_set_header Host $host;
        proxy_set_header X-Forwarded-Proto https;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_pass http://hotel_app;
    }
}
```

- Session hiện lưu trong bộ nhớ Tomcat, vì vậy cấu hình affinity/sticky session khi chạy nhiều node. Để failover thật sự, dùng Tomcat session replication hoặc session store dùng chung và kiểm thử cấu hình trước khi phát hành; cơ sở dữ liệu ứng dụng đã dùng chung.
- Connection pool JNDI hoặc Tomcat JDBC Pool nội bộ tránh tạo kết nối mới cho từng request; chỉ lấy kết nối trong thời gian truy vấn/transaction và luôn đóng bằng try-with-resources. Theo dõi pool wait, connection usage, slow query và giới hạn kết nối DB.
- Production chỉ qua HTTPS; bật `Secure` cookie tại proxy/container HTTPS, giữ `HttpOnly`, dùng cookie-only session tracking và thời gian session ngắn. Secret DB chỉ lưu ở secret store/cấu hình ngoài repo.
- Mật khẩu băm PBKDF2-HMAC-SHA256 với salt riêng; SQL dùng `PreparedStatement`; JSP escape dữ liệu; POST được bảo vệ CSRF; response có CSP, `X-Frame-Options`, `nosniff` và cache-control; quyền được kiểm tra phía server.
- Dùng tài khoản MySQL ít quyền, sao lưu định kỳ, vá Tomcat/JDK/Connector-J, không để lộ stack trace/secret trên production. Cần bổ sung giám sát, rate limiting, kiểm thử tải, HTTPS thật và quy trình khôi phục trước khi đưa lên mạng công cộng.

## Kiểm thử

Chạy sau khi ứng dụng và MySQL đã hoạt động:

```powershell
powershell -ExecutionPolicy Bypass -File tests/security-smoke.ps1
powershell -ExecutionPolicy Bypass -File tests/load-smoke.ps1 -Requests 120 -Concurrency 16
```

Các test chỉ chấp nhận `http://localhost:8080/BTNhom`. Security smoke kiểm tra SQL injection/XSS dạng chuỗi an toàn, CSRF, quyền guest, method và cookie session. Load smoke có trần 500 request/32 đồng thời; đó là kiểm tra hồi quy, không phải benchmark năng lực. Đăng ký kèm `role=admin` cũng đã được kiểm tra và vẫn tạo user thường. Profile một triệu phiên đồng thời và yêu cầu staging phân tán nằm trong [tests/MILLION_USERS.md](tests/MILLION_USERS.md); profile này chưa được chạy trên máy local.

## Ghi chú triển khai

Đây là nền tảng bài tập có thể chạy nội bộ. Cập nhật thông tin nhóm, domain, TLS và thông tin kết nối trước khi triển khai thật. Giao diện dùng HTML mặc định, không tải CSS hay hình ảnh. Script `deploy.ps1` giả định đường dẫn Tomcat/JDK giống môi trường `BTHSo6`; sửa hai biến đầu script nếu máy khác.