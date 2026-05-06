-- Hướng tiếp cận 1: Lọc Trễ (Bad Practice)
-- Ở cách này, chúng ta nạp tất cả dữ liệu vào "máy xay" (GROUP BY), sau đó mới dùng bộ lọc (HAVING) để nhặt ra những gì cần thiết.
-- Logic: GROUP BY hotel_id HAVING status = 'COMPLETED' AND COUNT(*) >= 50 AND AVG(total_price) > 3000000.

-- Hướng tiếp cận 2: Lọc Sớm (Clean Code - Tối ưu)
-- Chúng ta dùng "cái sàng" (WHERE) để loại bỏ rác ngay từ cửa vào, sau đó mới đưa phần dữ liệu sạch vào máy xay.
-- Logic: WHERE status = 'COMPLETED' → sau đó mới GROUP BY → cuối cùng là HAVING COUNT(*) >= 50 AND AVG(total_price) > 3000000.

/* 
BẢNG SO SÁNH & ĐÁNH GIÁ HIỆU NĂNG (TRADE-OFF)
================================================================================
TIÊU CHÍ          | CÁCH 1 (LỌC TRỄ VỚI HAVING)    | CÁCH 2 (LỌC SỚM VỚI WHERE)
------------------|--------------------------------|----------------------------
Giai đoạn lọc     | Sau khi gom nhóm (Lọc trễ)     | Trước khi gom nhóm (Lọc sớm)
Khối lượng xử lý  | Toàn bộ bản ghi (Millions)     | Chỉ bản ghi 'COMPLETED'
Tài nguyên CPU    | Gánh nặng tính toán rất cao    | Tối ưu, chỉ tính dữ liệu mục tiêu
Tài nguyên RAM    | Tốn nhiều để giữ các nhóm tạm  | Tiết kiệm, vùng nhớ nhỏ gọn
Tốc độ thực thi   | Chậm, dễ gây treo hệ thống     | Nhanh, mượt mà
------------------|--------------------------------|----------------------------
*/
-- Gánh nặng RAM: Database phải cấp phát một vùng nhớ khổng lồ để lưu trữ các nhóm (buckets) chứa cả đơn hủy và đơn lỗi.
-- Gánh nặng CPU: CPU lãng phí hàng tỷ chu kỳ xử lý để thực hiện các phép toán gộp (COUNT, AVG) trên những dòng dữ liệu mà cuối cùng sẽ bị loại bỏ. Điều này làm tăng thời gian phản hồi (latency) của hệ thống.

-- Câu lệnh hoàn chỉnh theo cách 2:
SELECT hotel_id, COUNT(*) AS total_completed, AVG(total_price) AS average_revenue
FROM Bookings
WHERE status = 'COMPLETED'
GROUP BY hotel_id
HAVING COUNT(*) >= 50 
AND AVG(total_price) > 3000000;

