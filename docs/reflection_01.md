1. Khó khăn khi cài Docker/DBeaver và cách bạn xử lý?
- Cài đặt Docker thành công, nhưng Dbeaver không kết nối với Docker
- Lí do: máy đang cài phiên bản postgres 17,12, port xung đột
- Giải quyết: đổi port sang 5434 nối với cổng 5432 trong docker, kết nối thành công