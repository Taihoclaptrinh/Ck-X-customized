Gỡ FailedScheduling, tách startup khỏi readiness và tính số replica HPA từ request.

1. Có máy rảnh, Pod vẫn Pending
2. Kubelet có đang tự tạo vòng lặp restart?
3. HPA đề xuất nhiều hơn sức chứa

Trên ckad9999, chạy `cd /tmp/exam`. Làm theo thứ tự và giữ kết quả để chấm lại. Dùng hai worker. HPA được chấm theo spec và mẫu metrics cố định.
