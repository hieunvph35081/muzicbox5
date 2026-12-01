# Karaoke Manager v2.5 - Giao diện Khách hàng Chuyên nghiệp & Slider Chạy Tự Động

## Các nâng cấp mới trong phiên bản này
1. **Nâng cấp toàn diện giao diện trang Khách hàng (`/khach`):**
   - **Slider chạy tự động (Hero Banner):** Tự động chuyển cảnh mượt mà mỗi 5,5 giây kèm nút điều hướng Trái/Phải (`‹` `›`) và chấm chuyển trang; có sẵn 3 slide phong cách Lounge/Karaoke sang trọng ngay cả khi quán chưa tải ảnh banner lên.
   - **Thanh điều hướng (Navbar) hiệu ứng kính mờ & chuyển chi nhánh nhanh.**
   - **Thẻ phòng hát chuyên nghiệp:** Hiển thị nhãn **PHÒNG VIP** ánh kim, số lượng khách tối đa, giá giờ hát nổi bật và nút **Đặt phòng này** điền sẵn phòng vào phiếu đặt.
   - **Khu vực Ưu đãi & Voucher nổi bật:** Hiển thị các chương trình giảm giá/mã Voucher đang chạy kèm nút **Copy mã** 1 chạm.
   - **Đầy đủ các phần:** Thông tin chi nhánh, Bảng giá phòng, Điểm nổi bật dịch vụ, Thư viện ảnh, Thực đơn đồ ăn/nước, Quy trình đặt phòng 3 bước, Form đặt phòng trực tuyến, Tra cứu đơn theo SĐT và Chân trang đa chi nhánh.
2. **Giữ nguyên toàn bộ tính năng v2.4:** Quản lý Ưu đãi/Voucher, Giảm giá trực tiếp có cảnh báo Telegram, Báo cáo dòng tiền khuyến mãi, Phân quyền & Thông báo Telegram theo từng cơ sở (`b1`, `b2`, `b3`), Nhắn Zalo xác nhận 1 chạm.

## v2.6 - Màn hình khách + Vòng quay may mắn
- **Màn hình khách** `/man-hinh-khach?br=b1`: tự hiện hóa đơn + mã QR khi nhân viên mở Bật phòng, Trả phòng hoặc Bán lẻ; hiện "Đã thanh toán" sau khi thu tiền. Xem thử: `?demo=1`.
- **Vòng quay may mắn** `/vong-quay?br=b1`: khách quét QR trên màn hình khách, nhập SĐT, quay và nhận mã giảm giá. Kết quả do máy chủ quyết định theo tỉ lệ cài đặt.
- **Quản lý > Ưu đãi & Voucher > Vòng quay may mắn**: bật/tắt, đặt tên, hạn mã, số lượt quay/SĐT/ngày, giới hạn số mã phát/ngày, phạm vi cơ sở, thêm/xóa/sửa ô giải (giảm %, giảm tiền, không trúng), chỉnh tỉ trọng (hiện tỉ lệ trúng thực và chi phí giảm trung bình), xem danh sách mã đã phát, kiểm tra nhanh một mã, hủy mã.
- **Nhân viên**: ở màn thanh toán chọn "Nhập mã Voucher" và nhập mã vòng quay như mã thường. App báo rõ lý do nếu mã đã dùng, hết hạn, sai cơ sở hoặc chưa đủ đơn tối thiểu; mã được đánh dấu đã dùng khi thanh toán xong.
- Khách có thể tự kiểm tra mã tại trang vòng quay (mục "Kiểm tra mã giảm giá").
- Sửa lỗi sẵn có: tab Bán lẻ báo lỗi `cartRoom is not defined`.
