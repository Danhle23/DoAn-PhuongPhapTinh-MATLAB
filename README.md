# Đồ án Thực hành Phương pháp tính và MATLAB

[![MATLAB](https://img.shields.io/badge/MATLAB-R2020b%2B%20%7C%20R2026a-0076A8?logo=mathworks&logoColor=white)](https://github.com/Danhle23/DoAn-PhuongPhapTinh-MATLAB)
[![Architecture](https://img.shields.io/badge/Architecture-Modular%20OOP%20AppBase-6366F1)](./AppPhuongPhapTinh.m)

Ứng dụng giải các bài toán **Phương pháp tính** kết hợp trực quan hóa đồ thị trên nền tảng **MATLAB App Designer (`matlab.apps.AppBase`)**, phục vụ học phần **Thực hành phương pháp tính - 24DTV_DKD2** tại Khoa Điện tử - Viễn thông, Trường Đại học Khoa học Tự nhiên, ĐHQG-TP.HCM.

- **Sinh viên thực hiện:** Lê Thanh Danh (MSSV: `24207086`, Lớp: `24DTV_DKD2`)
- **Giảng viên hướng dẫn:** Huỳnh Quốc Thịnh
- **Mã nhóm nộp bài:** `24207086_LeThanhDanh`

## Giao diện ứng dụng (MATLAB R2026a)

| Tab 1: Tìm Nghiệm & Hội Tụ Log | Tab 3: Hồi Quy & Đánh Giá $R^2$ |
| :---: | :---: |
| ![Tab 1 Nghiệm](./screenshots/tab1_nghiem.png) | ![Tab 3 Hồi quy](./screenshots/tab3_hoiquy.png) |

| Tab 4: Đạo Hàm & Tiếp Tuyến | Tab 5: Tích Phân Hình Thang & Simpson |
| :---: | :---: |
| ![Tab 4 Đạo hàm](./screenshots/tab4_daoham.png) | ![Tab 5 Tích phân](./screenshots/tab5_tichphan.png) |

## Cấu trúc thư mục dự án

```text
DoAn_PhuongPhapTinh_MATLAB/
├── AppPhuongPhapTinh.m               # Lớp giao diện chính kế thừa matlab.apps.AppBase (6 Tabs)
├── AppPhuongPhapTinh_Designer.mlapp  # Gói ứng dụng mở trực tiếp trong App Designer
├── KhoiChay_App.m                    # Script khởi chạy nhanh ứng dụng
├── group_config.json                 # Cấu hình thông tin học phần, giảng viên và thành viên
├── algorithms/                       # Các hàm giải thuật độc lập
│   ├── parse_math_func.m             # Chuyển biểu thức toán học sang @(x) vector hóa
│   ├── parse_num_vector.m            # Đọc chuỗi dữ liệu số đa định dạng
│   ├── poly_to_str.m                 # Định dạng chuỗi đa thức
│   ├── giai_thich_tung_buoc.m        # Tóm tắt kết quả và các bước tính toán
│   ├── pp_chiadoi.m                  # Tìm nghiệm: Chia đôi (Bisection)
│   ├── pp_lap.m                      # Tìm nghiệm: Lặp đơn x = phi(x)
│   ├── pp_newton.m                   # Tìm nghiệm: Newton-Raphson (Tiếp tuyến)
│   ├── pp_daycung.m                  # Tìm nghiệm: Dây cung (Secant)
│   ├── noisuy_newton.m               # Nội suy: Đa thức Newton (Bảng tỷ hiệu & Horner)
│   ├── noisuy_lagrange.m             # Nội suy: Đa thức Lagrange & Barycentric
│   ├── hoiquy_tuyentinh.m            # Hồi quy: Tuyến tính y = a*x + b
│   ├── hoiquy_hammu.m                # Hồi quy: Hàm lũy thừa y = a*x^b
│   ├── hoiquy_mue.m                  # Hồi quy: Hàm mũ cơ số e: y = a*e^(b*x)
│   ├── hoiquy_logarit.m              # Hồi quy: Hàm Logarit y = a + b*ln(x)
│   ├── daoham_tien.m                 # Đạo hàm: Sai phân Tiến O(h) và O(h^2)
│   ├── daoham_lui.m                  # Đạo hàm: Sai phân Lùi O(h) và O(h^2)
│   ├── daoham_trungtam.m             # Đạo hàm: Sai phân Trung tâm O(h^2) và O(h^4)
│   ├── tichphan_hinhthang.m          # Tích phân: Quy tắc Hình thang mở rộng
│   ├── tichphan_simpson13.m          # Tích phân: Phương pháp Simpson 1/3 (N chẵn)
│   └── tichphan_simpson38.m          # Tích phân: Phương pháp Simpson 3/8 (N chia hết cho 3)
├── assets/                           # Tài nguyên hình ảnh (logo_hcmus.png)
├── sample_data/                      # Tập tin dữ liệu CSV thực nghiệm để nạp từ giao diện
├── screenshots/                      # Ảnh chụp giao diện 6 Tab từ MATLAB
├── tests/                            # Bộ kiểm thử tự động các thuật toán và giao diện
└── report/                           # Mã nguồn Typst và script đóng gói báo cáo PDF/ZIP
```

## Hướng dẫn chạy ứng dụng

1. Mở **MATLAB** (tương thích từ R2020b đến R2026a+).
2. Đặt thư mục làm việc (**Current Folder**) tại `DoAn_PhuongPhapTinh_MATLAB`.
3. Chạy lệnh trong **Command Window** (hoặc mở `KhoiChay_App.m` và bấm **Run / F5**):
   ```matlab
   KhoiChay_App
   ```
4. Để chạy kiểm thử tự động các thuật toán và giao diện:
   ```matlab
   addpath('algorithms');
   addpath('tests');
   ci_octave_verify
   run_all_tests
   ```
