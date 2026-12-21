Web luôn xin 250m CPU dù hầu như không có tải. Cần kiểm tra khuyến nghị trước khi áp dụng.

1. Metrics Server cung cấp số đo. VPA recommender tổng hợp lịch sử và đưa ra lowerBound, target, upperBound theo container.
2. minAllowed và maxAllowed chặn khuyến nghị quá nhỏ hoặc vượt ngân sách. uncappedTarget cho thấy giá trị trước giới hạn.
3. Off chỉ khuyến nghị. Dùng rollout thủ công và theo dõi latency dưới tải thực trước khi mang sizing sang production.

Chỉ cài recommender, dùng Metrics Server của K3s. Chờ vài chu kỳ thu thập. Khi status trống hãy xem kubectl -n sizing describe vpa web và kubectl top pods -n sizing.

Cần mạng để tải image và tài nguyên setup. Dùng kubectl get events -n sizing --sort-by=.lastTimestamp để phân biệt lỗi tải image và lỗi cấu hình.
