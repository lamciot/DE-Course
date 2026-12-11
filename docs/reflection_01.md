1. Khó khăn khi cài Docker/DBeaver và cách bạn xử lý?
<<<<<<< HEAD
* Cài đặt Docker thành công, nhưng Dbeaver không kết nối với Docker
* Lí do: máy đang cài phiên bản postgres 17,12, port xung đột
* Giải quyết: đổi port sang 5434 nối với cổng 5432 trong docker, kết nối thành công



2\. Vì sao chọn data type như vậy cho tiền tệ / thời gian / ID? Cho 1 ví dụ cụ thể.

* Vì đó là giới hạn số tiền giao dịch, tránh các rủi ro chuyển số tiền quá lớn
* Và datatype numeric để tránh lỗi khi tính tổng số tiền thập phân





3\. Hiểu thế nào về quan hệ 1:N giữa customers và orders? Vẽ/kể ví dụ 1

customer có N orders.

* 1 khánh hàng có thể có nhiều order
* Các order sẽ có id riêng, ngày mua riêng, số lượng product khác nhau nhưng sẽ lưu răng người này mua



4\. Nếu schema cần sửa sau này (thêm cột, đổi FK), bạn sẽ xử lý thế nào (ALTER

vs tạo lại)?

* Sử dụng SQL Script để sửa lại
* cascade sẽ biến để liên kết các cột giữa các table

=======
- Cài đặt Docker thành công, nhưng Dbeaver không kết nối với Docker
- Lí do: máy đang cài phiên bản postgres 17,12, port xung đột
- Giải quyết: đổi port sang 5434 nối với cổng 5432 trong docker, kết nối thành công
>>>>>>> 8abea2d0a58b675dbbf5fe1f6a8258f63462e074
