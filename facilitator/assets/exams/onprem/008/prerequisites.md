Bảo vệ PV của StatefulSet, sao lưu dữ liệu tĩnh và khôi phục sang volume độc lập. Đọc lỗi CSI sau attach.

1. Xác định nơi dữ liệu tồn tại
2. Phục hồi mà không đọc nhầm ổ cũ
3. Bound, attached nhưng FailedMount

Trên ckad9999, chạy `cd /tmp/exam`. Làm theo thứ tự và giữ kết quả để chấm lại. Dùng local-path thật, không cần CSI bên ngoài. Hồ sơ CSI riêng là mẫu.
