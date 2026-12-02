# Bài làm DevOps – ShopLite

Họ tên: Phạm Thị Hồng Nhung
Mã sinh viên: B24DTCN261
Lớp: CNTT4
Repository: https://github.com/pthongnhung/CNTT4_DevOps_Danhgianangluc

## Pha 1 (không dùng AI) – tự đánh dấu phần đã push trước mốc 1

- [ ] 4.1.1 Git  - [ ] 4.1.2 Nginx  - [ ] 4.1.3 PostgreSQL
- [ ] 4.2.1 Dockerfile  - [ ] 4.2.2 docker-compose  - [ ] 4.2.3 CI

## Pha 2 (được dùng AI)

### Báo cáo sự cố hệ thống junior/

Bản luyện tập có AI hỗ trợ. Các hiện tượng dưới đây được suy ra từ cấu hình gốc. Các lệnh trong bảng dành cho lần kiểm chứng trên Codespace.

| Hiện tượng | Nguyên nhân | Cách sửa | Kiểm chứng |
|---|---|---|---|
| PostgreSQL có thể dừng khi khởi tạo volume trống | Compose đọc POSTGRES_PASSWORD từ host nhưng tệp mẫu cung cấp DB_PASSWORD | Ánh xạ DB_PASSWORD vào POSTGRES_PASSWORD của db và DB_PASSWORD của app | `docker compose -f junior/docker-compose.yml logs db` |
| App không phân giải được máy chủ CSDL | DB_HOST là postgres trong khi dịch vụ tên db | Đổi DB_HOST thành db | `curl -fsS localhost:8080/actuator/health`, kiểm tra components.db.status |
| App có thể kết nối trước khi PostgreSQL nhận kết nối TCP | depends_on dạng danh sách chỉ kiểm tra thứ tự khởi động | Thêm pg_isready qua TCP và condition service_healthy | `docker compose -f junior/docker-compose.yml ps` và `docker inspect -f '{{.RestartCount}}' "$(docker compose -f junior/docker-compose.yml ps -q app)"` |
| Nginx có thể báo server directive is not allowed here | Block server được mount làm toàn bộ nginx.conf | Mount vào conf.d/default.conf | `docker compose -f junior/docker-compose.yml exec proxy nginx -t` |
| Proxy không phân giải được upstream | Tên shop-app khác tên service app | Dùng app:8080 và chờ healthcheck của app | `curl -i localhost:8080/api/products` |

### Pipeline phát hành

| Hiện tượng | Nguyên nhân | Cách sửa | Kiểm chứng |
|---|---|---|---|
| Push tag không tạo run | Bộ lọc theo nhánh | Chuyển sang push.tags | `gh run list --workflow release.yml` |
| Test không tìm thấy wrapper hoặc thiếu JDK phù hợp | Bước test chạy tại root và cài Java 11 | Dùng JDK 17, chạy tại app | `cd app && ./gradlew test` |
| Build không tìm thấy Dockerfile | Context là root | Build tại ./app | `docker build -t shoplite app` |
| Push có thể bị từ chối với quyền token mặc định chỉ đọc | Workflow chưa yêu cầu quyền ghi package | Cấp packages: write, chuẩn hóa tên owner chữ thường | Kiểm tra bước Build and push trong Actions, thử kéo image khi chưa đăng nhập |
| Image không có latest và phiên bản mặc định là dev | Pipeline chỉ gửi một tag và không truyền phiên bản vào image | Thêm latest và truyền tên tag qua build arg APP_VERSION | Chạy image với profile local rồi gọi `curl localhost:8080/api/version` |

### Nhật ký dùng AI

| Yêu cầu | Gợi ý của AI | Quyết định trong bản luyện tập |
|---|---|---|
| Hoàn thiện phần Git đang dở | Kiểm tra commit revert sẵn có, hai nhánh và byte trong .gitignore | Giữ commit revert, merge hai dòng changelog, sửa quy tắc .env bị lẫn byte NUL. |
| Hoàn thiện hệ thống junior | Dùng healthcheck và tên dịch vụ trong mạng Compose | Giữ kiểm tra TCP cho db để tránh nhận nhầm socket tạm khi PostgreSQL khởi tạo. Dùng endpoint health cho app. |
| Sửa pipeline phát hành | Test trước khi push, dùng tên tag làm phiên bản | Giữ cả hai đề xuất. Tài khoản và mật khẩu không được ghi vào workflow. |

### Kết quả chạy trực tiếp trong Codespace

- Bản luyện tập có AI hỗ trợ, không có mốc thi 90 phút để đối chiếu.
- Git giữ cả hai dòng CHANGELOG và lịch sử trước đó. Tag có chú thích v1.1.0 đã push. Git bỏ qua cả .env ở gốc và junior/.env.
- Chạy liên tiếp hai lần mỗi script Intern. Nginx trả HTTP 200 qua 8082, mount chỉ đọc. PostgreSQL nhận kết nối tới khuyenmai bằng user km qua container, mở cổng máy 5434 và dùng volume pgdata-km.
- Gradle test và bootJar thành công trên JDK 17. CI lưu artifact shoplite-jar.
- Đo image ban đầu được 365.494.068 byte. Thử JRE headless đóng gói sẵn vẫn vượt giới hạn. Dùng jlink trong giai đoạn build, kiểm tra lại image được 212.464.590 byte trên Codespace. Container chạy bằng user shop, có Java 17, không có javac hoặc Gradle.
- Compose gốc lưu sản phẩm “Bút bi luyện tập” giá 5000. Sau down và up, API vẫn trả sản phẩm cùng id.
- Qua proxy 8080, API sản phẩm trả 200, health của ứng dụng và db đều UP. App và db healthy, app không restart, giới hạn bộ nhớ 512 MiB. Chỉ proxy công bố cổng.
- CI và Release image lần đầu đều thành công. Package GHCR công khai; lần kéo ẩn danh và chạy image release-1 với profile local trả đúng phiên bản release-1. Bản thu gọn dùng tag release-2.

- Bản cuối cũng đạt phép thử với cả bốn khóa .env thay đổi. Tạo sản phẩm trả HTTP 201, dữ liệu còn sau khi down/up. GitHub Actions đã chạy thành công CI 46833405550 và Release image 46833405218. Kéo ẩn danh được release-2 và latest cùng image, kích thước 212.464.608 byte. Chạy profile local trả health UP và /api/version trả release-2.
