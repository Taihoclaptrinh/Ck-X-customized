Checkout cần phân tán replica trên ba node. Quy tắc cứng có thể chặn Pod thứ tư hoặc làm rollout đứng yên.

1. Ba node được gắn nhãn lab-zone theo mô hình hai node zone a và một node zone b. Đây là vùng mô phỏng trên cùng máy.
2. Pod anti-affinity bắt buộc loại node có Pod khớp selector. Spread chỉ giới hạn chênh lệch số Pod giữa các miền.
3. Scheduler chỉ xét lúc đặt Pod. Xem FailedScheduling, đối chiếu labels và theo dõi rollout sau khi đổi Pod template.

Ba Deployment dùng image pause nhỏ và chiến lược Recreate để tránh surge khi mỗi node chỉ nhận một bản sao. Dùng kubectl -n placement get pods -o wide và kubectl get nodes -L lab-zone. Chờ cả ba node Ready.

Cần mạng để tải image và tài nguyên setup. Dùng kubectl get events -n placement --sort-by=.lastTimestamp để phân biệt lỗi tải image và lỗi cấu hình.
