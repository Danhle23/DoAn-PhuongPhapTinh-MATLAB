#let cfg = json("/group_config.json")
#let authors = cfg.members.map(m => m.name)

#set document(
  title: "Báo cáo Đồ án Thực hành Phương pháp tính",
  author: authors,
)

#set page(
  paper: "a4",
  margin: (top: 2.3cm, bottom: 2.3cm, left: 2.8cm, right: 2.0cm),
  header: context {
    if counter(page).get().first() > 1 {
      set text(font: "Times New Roman", size: 10pt, style: "italic", fill: black)
      grid(
        columns: (1fr, 1fr),
        align: (left, right),
        [Đại học Khoa Học Tự Nhiên],
        [Khoa Điện tử - Viễn thông],
      )
      v(-0.45em)
      line(length: 100%, stroke: 0.5pt + black)
    }
  },
  footer: context {
    if counter(page).get().first() > 1 {
      set text(font: "Times New Roman", size: 10pt, fill: black)
      line(length: 100%, stroke: 0.45pt + luma(110))
      v(-0.45em)
      grid(
        columns: (1fr, auto),
        align: (left, right),
        [Báo Cáo Thực Hành Matlab – 2026],
        [Trang #counter(page).display()],
      )
    }
  },
)

#set text(font: "Times New Roman", size: 12pt, lang: "vi", fill: black)
#set par(justify: true, leading: 0.72em, first-line-indent: 0pt)
#show raw: set text(font: "Menlo", size: 9.5pt)
#show math.equation: set text(font: "New Computer Modern Math")
#show figure: set block(breakable: false)
#show table: set par(justify: false)

#set heading(numbering: "1.1")
#show heading.where(level: 1): it => {
  pagebreak(weak: true)
  v(0.2em)
  block(
    width: 100%,
    below: 0.8em,
    breakable: false,
    {
      set text(size: 14pt, weight: "bold", fill: black)
      if it.numbering != none {
        [CHƯƠNG #counter(heading).display(). ]
      }
      upper(it.body)
    },
  )
}
#show heading.where(level: 2): it => block(
  above: 1.0em,
  below: 0.45em,
  breakable: false,
  {
    set text(size: 12.5pt, weight: "bold", fill: black)
    it
  },
)
#show heading.where(level: 3): it => block(
  above: 0.75em,
  below: 0.35em,
  breakable: false,
  {
    set text(size: 12pt, weight: "bold", style: "italic", fill: black)
    it
  },
)

#let plain-table(..args) = {
  set text(size: 10.5pt, fill: black)
  set par(justify: false)
  table(
    inset: (x: 6pt, y: 4.5pt),
    stroke: 0.5pt + luma(70),
    fill: (_, row) => if row == 0 { luma(240) } else { white },
    ..args,
  )
}

#let compact-table(..args) = {
  set text(size: 8.9pt, fill: black)
  set par(justify: false, leading: 0.45em)
  table(
    inset: (x: 5pt, y: 2.3pt),
    stroke: 0.45pt + luma(70),
    fill: (_, row) => if row == 0 { luma(240) } else { white },
    ..args,
  )
}

// =========================================================================
// TRANG BÌA (KHUNG ĐÔI CỔ ĐIỂN ĐEN TRẮNG, KHÔNG HEADER / FOOTER)
// =========================================================================
#rect(
  width: 100%,
  height: 100%,
  stroke: 1.5pt + black,
  inset: 4pt,
  rect(
    width: 100%,
    height: 100%,
    stroke: 0.5pt + black,
    inset: 1.0cm,
    {
      set align(center)
      text(size: 12.5pt, weight: "bold")[ĐẠI HỌC QUỐC GIA THÀNH PHỐ HỒ CHÍ MINH]
      linebreak()
      text(size: 13pt, weight: "bold")[#upper(cfg.university.split(",").at(0))]
      linebreak()
      text(size: 12pt, weight: "bold")[#upper(cfg.faculty)]

      v(1.3cm)
      image("/assets/logo_hcmus.png", width: 3.5cm)
      v(1.1cm)

      text(size: 17pt, weight: "bold")[BÁO CÁO ĐỒ ÁN KẾT THÚC MÔN]
      v(0.35cm)
      text(size: 13pt, weight: "bold")[Học phần: #cfg.course_name]
      linebreak()
      text(size: 11.5pt)[Mã lớp học phần: #raw(cfg.course_code)]

      v(1.1cm)
      line(length: 55%, stroke: 0.6pt + black)
      v(0.35cm)
      text(size: 13.5pt, weight: "bold")[
        XÂY DỰNG ỨNG DỤNG GIẢI CÁC BÀI TOÁN\ PHƯƠNG PHÁP TÍNH TRÊN MATLAB APP DESIGNER
      ]
      v(0.35cm)
      line(length: 55%, stroke: 0.6pt + black)

      v(0.9cm)
      align(left)[
        #box(inset: (left: 0.45cm))[
          #set text(size: 11.5pt)
          #grid(
            columns: (4.3cm, 1fr),
            row-gutter: 0.42em,
            [*Giảng viên hướng dẫn:*], [#cfg.lecturer],
            [*Lớp:*], [#raw(cfg.class_name)],
            [*Nhóm thực hiện:*], [#raw(cfg.group_name)],
            [*Thành viên:*], [
              #for (i, m) in cfg.members.enumerate() {
                [#(i + 1). #m.name – MSSV: #raw(m.mssv)]
                if i < cfg.members.len() - 1 { linebreak() }
              }
            ],
            [*Kho mã nguồn:*], [#text(size: 10pt)[#link(cfg.repo_url)[#raw(cfg.repo_url)]]],
          )
        ]
      ]

      v(1fr)
      text(size: 12pt, weight: "bold")[Thành phố Hồ Chí Minh, tháng 12 năm 2026]
    },
  ),
)

#pagebreak()

// =========================================================================
// MỤC LỤC
// =========================================================================
#outline(title: [MỤC LỤC], indent: 1.5em, depth: 2)
#pagebreak()

// =========================================================================
// CHƯƠNG 1
// =========================================================================
= Giới thiệu đề tài

== Đặt vấn đề
Trong các bài toán kỹ thuật điện - điện tử, nhiều phương trình phi tuyến và tập dữ liệu đo thực nghiệm không có nghiệm giải tích đóng. Điển hình là phương trình điểm làm việc của đi-ốt bán dẫn theo mô hình Shockley (chứa hàm mũ $e^(V / V_T)$), bảng tra đặc tính nhiệt điện trở NTC biến thiên phi tuyến theo nhiệt độ, hay tính điện năng tiêu thụ bằng tích phân chuỗi công suất đo theo thời gian.

Khi giải các bài toán này bằng từng file script rời rạc trong Command Window của MATLAB, việc thay đổi tham số, so sánh tốc độ hội tụ giữa các thuật toán hoặc quan sát sai số trên đồ thị tốn nhiều thao tác thủ công và dễ nhầm lẫn dữ liệu. Để khắc phục, ứng dụng được xây dựng trên MATLAB App Designer (`matlab.apps.AppBase`) gồm 6 thẻ chức năng tương ứng với năm chủ đề phương pháp tính và một thẻ thông tin thực hiện, đồng thời tách toàn bộ thuật toán ra 20 hàm độc lập trong thư mục `algorithms/`.

== Phạm vi chức năng
Các chức năng chính đã cài đặt gồm:
+ Giải phương trình $f(x) = 0$ bằng Chia đôi, Lặp đơn, Newton-Raphson và Dây cung; vẽ đồ thị $f(x)$ cùng đồ thị hội tụ sai số theo thang logarit.
+ Nội suy đa thức theo Newton (bảng tỷ hiệu, lược đồ Horner) và Lagrange (dạng Barycentric), hỗ trợ đối chiếu với đường cong Spline bậc ba.
+ Hồi quy bình phương cực tiểu cho bốn dạng hàm: tuyến tính $y = a x + b$, hàm lũy thừa $y = a x^b$, hàm mũ cơ số $e$ ($y = a e^(b x)$) và logarit $y = a + b ln(x)$, kèm tính hệ số xác định $R^2$ và sai số RMSE.
+ Tính đạo hàm số học từ hàm $f(x)$ hoặc bảng dữ liệu $(x, y)$ theo sai phân Tiến, Lùi và Trung tâm ở các bậc $O(h)$, $O(h^2)$ và $O(h^4)$, vẽ đường tiếp tuyến tại điểm cần tính.
+ Tính tích phân xác định từ hàm $f(x)$ hoặc bảng $(x, y)$ theo quy tắc Hình thang, Simpson $1/3$ và Simpson $3/8$, tô miền diện tích và hiển thị bảng trọng số nút.
+ Hiển thị thông tin học phần, tác giả và tỷ lệ đóng góp (đọc từ `group_config.json`), kiểm tra tổng tỷ lệ bằng $100\%$ và xuất file CSV.

== Danh sách module giải thuật
Các hàm tính toán trong thư mục `algorithms/` được phân chia theo từng phương pháp như trong @tbl-modules.

#figure(
  plain-table(
    columns: (auto, 1.35fr, 2.2fr),
    align: (center, left, left),
    table.header([*Nhóm*], [*Tên tệp hàm*], [*Chức năng*]),
    [Phân tích cú pháp], [`parse_math_func.m`], [Chuyển chuỗi biểu thức hoặc `VT = VP` sang function handle `@(x)` vector hóa],
    [Phân tích dữ liệu], [`parse_num_vector.m`], [Đọc chuỗi số, dải `a:h:b` hoặc `linspace` thành vector hàng `double`],
    [Định dạng], [`poly_to_str.m`], [Chuyển vector hệ số đa thức MATLAB sang chuỗi biểu thức],
    [Diễn giải], [`giai_thich_tung_buoc.m`], [Tạo tóm tắt các bước lặp và công thức áp dụng hiển thị trên giao diện],
    [Tìm nghiệm], [`pp_chiadoi.m`], [Phương pháp Chia đôi có quét khoảng đổi dấu và phát hiện điểm kỳ dị],
    [Tìm nghiệm], [`pp_lap.m`], [Phương pháp Lặp đơn nhập tay $phi.alt(x)$ hoặc tự động chọn hệ số thư giãn $lambda$],
    [Tìm nghiệm], [`pp_newton.m`], [Newton-Raphson chọn điểm đầu Fourier và xấp xỉ đạo hàm bậc 4],
    [Tìm nghiệm], [`pp_daycung.m`], [Phương pháp Dây cung (Regula Falsi cải tiến Illinois và Secant)],
    [Nội suy], [`noisuy_newton.m`], [Bảng tỷ hiệu Newton, hệ số đa thức thu gọn và lượng giá Horner],
    [Nội suy], [`noisuy_lagrange.m`], [Nội suy Lagrange dạng Barycentric xử lý chính xác khi trùng nút],
    [Hồi quy], [`hoiquy_tuyentinh.m`], [Hồi quy tuyến tính $y = a x + b$],
    [Hồi quy], [`hoiquy_hammu.m`], [Hồi quy hàm lũy thừa $y = a x^b$ ($x > 0, y > 0$)],
    [Hồi quy], [`hoiquy_mue.m`], [Hồi quy hàm mũ $y = a e^(b x)$ ($y > 0$)],
    [Hồi quy], [`hoiquy_logarit.m`], [Hồi quy logarit $y = a + b ln(x)$ ($x > 0$)],
    [Đạo hàm], [`daoham_tien.m`], [Sai phân Tiến $O(h)$, $O(h^2)$ và nội suy khi lưới không đều],
    [Đạo hàm], [`daoham_lui.m`], [Sai phân Lùi $O(h)$, $O(h^2)$ và nội suy khi lưới không đều],
    [Đạo hàm], [`daoham_trungtam.m`], [Sai phân Trung tâm $O(h^2)$, $O(h^4)$ và tự hạ bậc ở cận biên],
    [Tích phân], [`tichphan_hinhthang.m`], [Quy tắc Hình thang cho cả lưới đều và không đều],
    [Tích phân], [`tichphan_simpson13.m`], [Simpson $1/3$ kiểm tra điều kiện $N >= 2$ và $N$ chẵn],
    [Tích phân], [`tichphan_simpson38.m`], [Simpson $3/8$ kiểm tra điều kiện $N >= 3$ và $3 divides N$],
  ),
  caption: [Danh sách 20 hàm độc lập trong thư mục `algorithms/`.],
) <tbl-modules>

// =========================================================================
// CHƯƠNG 2
// =========================================================================
= Cơ sở lý thuyết và thuật toán

== Giải phương trình phi tuyến $f(x) = 0$

=== Phương pháp Chia đôi (Bisection)
Xét $f(x)$ liên tục trên $[a, b]$ với $f(a) dot f(b) < 0$. Ở bước lặp thứ $k$, tính trung điểm và bán kính khoảng hiện tại:
$ c_k = (a_k + b_k) / 2, quad epsilon_k = (|b_k - a_k|) / 2 $
Nếu $f(a_k) dot f(c_k) < 0$ thì cập nhật $b_(k+1) = c_k$; ngược lại cập nhật $a_(k+1) = c_k$. Sai số sau $k$ bước thỏa $|c_k - x^*| <= (b - a) / 2^k$.

Trong `pp_chiadoi.m`, nếu $f(a) dot f(b) > 0$, hàm quét thêm lưới 200 điểm trên $[a, b]$ để tìm khoảng con đổi dấu. Vòng lặp dừng khi $f(c_k) = 0$ hoặc $epsilon_k <= "tol"$ thay vì so sánh $|f(c_k)| < epsilon_"mach"$, giúp không dừng sớm với các hàm có biên độ rất nhỏ như $10^(-18)(x - 2.5)$. Nếu $f(c_k)$ không hữu hạn hoặc độ lớn $|f(c_k)|$ cùng $min(|f(a_k)|, |f(b_k)|)$ tăng đột biến so với biên ban đầu, thuật toán đánh dấu `converged = false` để tránh nhận nhầm điểm tiệm cận đứng (ví dụ $1/(x - 1.5)$) làm nghiệm.

=== Phương pháp Lặp đơn (Fixed-Point Iteration)
Đưa phương trình $f(x) = 0$ về dạng $x = phi.alt(x)$ và lặp $x_(k+1) = phi.alt(x_k)$. Nếu $phi.alt$ ánh xạ $[a, b]$ vào chính nó và có hệ số co $q = max_(x in [a, b]) |phi.alt'(x)| < 1$, dãy hội tụ về nghiệm duy nhất với đánh giá hậu nghiệm:
$ |x_(k+1) - x^*| <= q / (1 - q) |x_(k+1) - x_k| $
Khi người dùng không nhập $phi.alt(x)$, `pp_lap.m` tìm khoảng đổi dấu rồi thu hẹp bằng tối đa 6 bước chia đôi trước khi ước lượng $m = min f'(x)$ và $M = max f'(x)$ trên khoảng thu hẹp để đặt:
$ phi.alt(x) = x - lambda f(x), quad lambda = 2 / (m + M) quad ("nếu" m dot M > 0, "ngược lại" lambda = 1 / f'(x_0)) $
Trong quá trình lặp, nếu $|f(x_(k+1))|$ không giảm so với $|f(x_k)|$, thuật toán giảm nửa bước thư giãn $lambda_"step" <- lambda_"step" / 2$ (tối đa 24 lần) để giữ hội tụ cho các hàm tăng dốc như phương trình đi-ốt.

=== Phương pháp Newton-Raphson (Tiếp tuyến)
Từ khai triển Taylor bậc nhất quanh $x_k$, nghiệm xấp xỉ kế tiếp được tính theo giao điểm tiếp tuyến với trục hoành:
$ x_(k+1) = x_k - f(x_k) / (f'(x_k)) $
Điểm đầu $x_0$ được chọn tại đầu mút $a$ hoặc $b$ thỏa điều kiện Fourier $f(x_0) f''(x_0) > 0$. Đạo hàm $f'(x_k)$ dùng công thức trung tâm 4 điểm $O(h^4)$ với $h = min(10^(-5), 0.01(b - a))$ và kiểm tra ngưỡng đạo hàm chuẩn hóa theo quy mô $|f|$ trên $[a, b]$. Quanh nghiệm đơn, phương pháp hội tụ bậc hai ($|e_(k+1)| approx C |e_k|^2$).

=== Phương pháp Dây cung (Regula Falsi - Illinois và Secant)
Khi có khoảng đổi dấu $f(a) f(b) < 0$ (hoặc tìm được qua lưới quét 200 điểm), `pp_daycung.m` chạy Regula Falsi kèm hiệu chỉnh Illinois:
$ x_(k+1) = b_k - f_"eff" (b_k) dot (b_k - a_k) / (f_"eff" (b_k) - f_"eff" (a_k)) $
Nếu một đầu mút giữ nguyên hai bước liên tiếp, giá trị $f_"eff"$ tại đầu mút đó được nhân $0.5$ để tránh kẹt biên một phía. Khi không có khoảng đổi dấu, hàm chuyển sang công thức dây cung mở (Secant) có bậc hội tụ $p approx 1.618$:
$ x_(k+1) = x_k - f(x_k) dot (x_k - x_(k-1)) / (f(x_k) - f(x_(k-1))) $

== Nội suy đa thức

=== Nội suy Newton và lược đồ Horner
Với $n$ mốc phân biệt $(x_i, y_i)$, bảng tỷ hiệu Newton được tính đệ quy:
$ f[x_i] = y_i, quad f[x_i, ..., x_(i+j)] = (f[x_(i+1), ..., x_(i+j)] - f[x_i, ..., x_(i+j-1)]) / (x_(i+j) - x_i) $
Đa thức nội suy bậc không quá $n - 1$ viết dưới dạng:
$ P_(n-1)(x) = c_1 + c_2 (x - x_1) + dots.c + c_n product_(m=1)^(n-1) (x - x_m), quad c_k = f[x_1, ..., x_k] $
Tại giá trị cần dự đoán $x_0$, `noisuy_newton.m` lượng giá theo lược đồ Horner ngược từ $k = n - 1$ về $1$ với độ phức tạp $O(n)$.

=== Nội suy Lagrange dạng Barycentric
Đa thức Lagrange cổ điển:
$ P_(n-1)(x) = sum_(i=1)^n y_i L_i (x), quad L_i (x) = product_(j=1, j != i)^n (x - x_j) / (x_i - x_j) $
Để tránh chia số gần 0 và cải thiện ổn định số học, `noisuy_lagrange.m` tính trọng số Barycentric:
$ w_i = 1 / (product_(j=1, j != i)^n (x_i - x_j)), quad P(x) = (sum_(i=1)^n (w_i y_i)/(x - x_i)) / (sum_(i=1)^n (w_i)/(x - x_i)) $
Khi $|x - x_i| < 10^(-14)$, hàm trả thẳng $y_i$. Cả hai hàm nội suy đều phát cảnh báo dao động Runge khi số mốc $n >= 9$.

== Hồi quy bình phương cực tiểu
Phương pháp tìm bộ tham số $(a, b)$ cực tiểu hóa tổng bình phương phần dư $S = sum_(i=1)^n (y_i - hat(y)_i)^2$ cho bốn mô hình:
- Tuyến tính $y = a x + b$: giải trực tiếp hệ phương trình chuẩn bậc nhất.
- Hàm lũy thừa $y = a x^b$ ($x > 0, y > 0$): tuyến tính hóa thành $ln(y) = ln(a) + b ln(x)$.
- Hàm mũ cơ số $e$ dạng $y = a e^(b x)$ ($y > 0$): tuyến tính hóa thành $ln(y) = ln(a) + b x$.
- Hàm logarit $y = a + b ln(x)$ ($x > 0$): đổi biến $X = ln(x)$ rồi hồi quy tuyến tính.

Hệ số xác định $R^2$ và sai số căn phương trung bình RMSE của cả bốn mô hình đều được tính trên không gian $y$ gốc để so sánh trực tiếp trên cùng một thang đo:
$ R^2 = 1 - (sum_(i=1)^n (y_i - hat(y)_i)^2) / (sum_(i=1)^n (y_i - macron(y))^2), quad "RMSE" = sqrt(1/n sum_(i=1)^n (y_i - hat(y)_i)^2) $
Nếu $y$ là hằng số ($"SS"_"tot" < 10^(-15)$) và tổng bình phương sai số bằng 0 thì hàm gán $R^2 = 1.0$.

== Đạo hàm số học
Với bước lưới đều $h > 0$, ba tệp `daoham_tien.m`, `daoham_lui.m` và `daoham_trungtam.m` cài đặt các công thức sai phân suy từ khai triển Taylor:
- Sai phân Tiến:
  $ f'(x_0) approx (f(x_0 + h) - f(x_0)) / h + O(h), quad f'(x_0) approx (-f(x_0 + 2h) + 4f(x_0 + h) - 3f(x_0)) / (2h) + O(h^2) $
- Sai phân Lùi:
  $ f'(x_0) approx (f(x_0) - f(x_0 - h)) / h + O(h), quad f'(x_0) approx (3f(x_0) - 4f(x_0 - h) + f(x_0 - 2h)) / (2h) + O(h^2) $
- Sai phân Trung tâm:
  $ f'(x_0) approx (f(x_0 + h) - f(x_0 - h)) / (2h) + O(h^2) $
  $ f'(x_0) approx (-f(x_0 + 2h) + 8f(x_0 + h) - 8f(x_0 - h) + f(x_0 - 2h)) / (12h) + O(h^4) $

Ở chế độ dữ liệu rời rạc $(x, y)$, hàm kiểm tra dãy $x$ tăng ngặt và số điểm lân cận quanh $x_0$ (khi chọn $O(h^4)$ ở nút gần biên không đủ 5 điểm, `daoham_trungtam.m` tự hạ xuống $O(h^2)$ và cập nhật lại trường `res.method`). Khi lưới không đều hoặc $x_0$ không trùng mốc, thuật toán dời tọa độ về $x_"shift" = x - x_0$ trước khi dựng đa thức Newton và tính $P'(0)$ để hạn chế suy biến điều kiện số khi $|x|$ lớn.

== Tích phân xác định
Với tích phân $I = integral_a^b f(x) dif x$ chia $[a, b]$ thành $N$ khoảng đều $h = (b - a)/N$, các nút $x_i = a + i h$ và $y_i = f(x_i)$:
- Quy tắc Hình thang (áp dụng mọi $N >= 1$, hỗ trợ cả dữ liệu lưới không đều):
  $ I approx h / 2 [y_0 + 2 sum_(i=1)^(N-1) y_i + y_N] $
- Quy tắc Simpson $1/3$ (yêu cầu $N >= 2$ và $N$ chẵn):
  $ I approx h / 3 [y_0 + 4 sum_(i "lẻ") y_i + 2 sum_(i "chẵn") y_i + y_N] $
- Quy tắc Simpson $3/8$ (yêu cầu $N >= 3$ và $3 divides N$):
  $ I approx (3h) / 8 [y_0 + 3 sum_(3 divides.not i) y_i + 2 sum_(3 divides i) y_i + y_N] $

// =========================================================================
// CHƯƠNG 3
// =========================================================================
= Thiết kế kiến trúc và hoạt động của ứng dụng

== Tổ chức lớp giao diện và lớp tính toán
Chương trình tách thành hai tầng riêng biệt. Tầng giao diện gồm `AppPhuongPhapTinh.m` (kế thừa `matlab.apps.AppBase`) và gói nhị phân `AppPhuongPhapTinh_Designer.mlapp`, đảm nhiệm bố cục `uigridlayout`, nhóm 6 thẻ `uitabgroup` và các hàm callback sự kiện. Tầng tính toán gồm 20 hàm thuần trong `algorithms/`, không phụ thuộc đối tượng UI nên chạy kiểm thử trực tiếp được trên dòng lệnh MATLAB và GNU Octave.

Trên MATLAB R2026a (macOS), cửa sổ ứng dụng mặc định theo giao diện tối của hệ điều hành khiến độ tương phản trục đồ thị giảm khi xuất ảnh. Khối khởi tạo giao diện khóa chế độ sáng an toàn với kiểm tra thuộc tính `isprop` để vẫn tương thích các bản MATLAB cũ hơn (từ R2020b):
```matlab
if isprop(app.UIFigure, 'ThemeMode'), app.UIFigure.ThemeMode = 'manual'; end
if isprop(app.UIFigure, 'Theme'), app.UIFigure.Theme = 'light'; end
```
Hàm phụ `ifelse` được đặt trong khối `methods (Access = private, Static)` của lớp thay vì hàm cục bộ ngoài `classdef`, giúp `MLAPPSerializer` đóng gói nguyên vẹn vào `AppPhuongPhapTinh_Designer.mlapp`.

== Xử lý biểu thức và kiểm tra đầu vào
Hàm `parse_math_func.m` chuyển biểu thức toán học dạng chuỗi sang `function_handle` vector hóa qua các bước:
+ Tách phương trình dạng `VT = VP` thành `(VT) - (VP)`.
+ Đổi `ln(...)`, `lg(...)` thành `log(...)`, `log10(...)` và đổi `e^(...)`, hằng số `e` thành `exp(...)` mà không làm hỏng ký hiệu khoa học như `1e-12`.
+ Chèn phép nhân ẩn (`2x`, `2pi`, `2e^(-x)`, `)(`, `x(`) và vector hóa `^`, `*`, `/` thành `.^`, `.*`, `./`.
+ Bọc biểu thức đầu ra dạng `@(x) raw_f(x) + 0.*x` để hàm hằng số (như `'5'`) vẫn trả về mảng đúng kích thước của `x`.

Trước khi chạy lặp, từng hàm giải thuật đều kiểm tra tính hữu hạn (`isfinite`), số thực (`isreal`), điều kiện khoảng $a < b$, sai số $"tol" > 0$, tính chia hết của $N$ và tính tăng ngặt của vector mốc $x$.

== Hoạt động của 6 thẻ chức năng
- Thẻ 1 (Tìm Nghiệm): cho phép chọn bài toán mẫu hoặc nhập $f(x)$, $phi.alt(x)$, $[a, b]$ và sai số; vẽ song song đồ thị hàm số kèm tiếp tuyến Newton ở khung giữa, đồ thị hội tụ sai số thang logarit ở khung phải và bảng lịch sử từng bước lặp ở phía dưới; hỗ trợ lưu ảnh PNG 300 DPI và xuất CSV.
- Thẻ 2 (Nội Suy): nhập trực tiếp vector $(x, y)$ hoặc đọc từ file CSV trong `sample_data/`; chọn Newton, Lagrange hoặc so sánh với Spline bậc ba; in đa thức thu gọn và bảng tỷ hiệu hoặc trọng số Barycentric.
- Thẻ 3 (Hồi Quy): nạp bảng số liệu, chạy một mô hình riêng hoặc chế độ tự động so sánh bốn mô hình và chọn theo $R^2$ lớn nhất; vẽ đường cong hồi quy, điểm dự đoán và bảng phần dư $|e_i|$.
- Thẻ 4 (Đạo Hàm): chuyển đổi giữa nguồn hàm số $f(x)$ và bảng dữ liệu $(x, y)$; chọn bậc sai số $O(h)$ hoặc $O(h^2)$, đối chiếu ba công thức Tiến, Lùi, Trung tâm và vẽ tiếp tuyến tại $x_0$.
- Thẻ 5 (Tích Phân): nhập hàm $f(x)$ trên $[a, b]$ với $N$ khoảng chia hoặc dữ liệu rời rạc $(x, y)$; đối chiếu Hình thang, Simpson $1/3$, Simpson $3/8$, tô miền diện tích và in bảng trọng số $w_i$.
- Thẻ 6 (Giới Thiệu Nhóm): nạp dữ liệu từ `group_config.json`, hiển thị logo trường (`assets/logo_hcmus.png`), thông tin học phần và bảng phân công cho phép chỉnh trực tiếp, kiểm tra tổng tỷ lệ đóng góp bằng $100\%$ và xuất CSV.

// =========================================================================
// CHƯƠNG 4
// =========================================================================
= Kết quả chạy ứng dụng và kiểm thử

== Ảnh chụp giao diện thực tế trên MATLAB R2026a
Sáu thẻ giao diện sau khi chạy trên MATLAB R2026a (chế độ Light Theme) được xuất trực tiếp thành ảnh từ @fig-tab1 đến @fig-tab6.

#figure(
  image("/screenshots/tab1_nghiem.png", width: 95%),
  caption: [Thẻ 1 (Tìm Nghiệm): So sánh bốn phương pháp giải $x^3 - 2x - 5 = 0$ trên $[2, 3]$ và đồ thị hội tụ sai số logarit.],
) <fig-tab1>

#figure(
  image("/screenshots/tab2_noisuy.png", width: 95%),
  caption: [Thẻ 2 (Nội Suy): Đa thức nội suy Newton bậc 3, bảng tỷ hiệu và điểm dự đoán tại $x_0 = 2.5$.],
) <fig-tab2>

#figure(
  image("/screenshots/tab3_hoiquy.png", width: 95%),
  caption: [Thẻ 3 (Hồi Quy): Đối chiếu bốn mô hình hồi quy và chọn mô hình tuyến tính ($R^2 = 0.99974$).],
) <fig-tab3>

#figure(
  image("/screenshots/tab4_daoham.png", width: 95%),
  caption: [Thẻ 4 (Đạo Hàm): So sánh sai phân Tiến, Lùi, Trung tâm $O(h^2)$ tại $x_0 = 1$ và đường tiếp tuyến.],
) <fig-tab4>

#figure(
  image("/screenshots/tab5_tichphan.png", width: 95%),
  caption: [Thẻ 5 (Tích Phân): So sánh Hình thang, Simpson $1/3$ và Simpson $3/8$ cho $integral_0^pi (sin x + x^2) dif x$ với $N = 12$.],
) <fig-tab5>

#figure(
  image("/screenshots/tab6_gioithieu.png", width: 95%),
  caption: [Thẻ 6 (Giới Thiệu Nhóm): Thông tin học phần, logo HCMUS và bảng phân công 4 thành viên đọc từ `group_config.json`.],
) <fig-tab6>

== Kiểm thử tự động và đối chiếu giá trị giải tích
Quá trình kiểm tra sử dụng hai kịch bản: `tests/ci_octave_verify.m` gồm 77 ca kiểm thử giải thuật và trường hợp biên (chạy được trên cả GNU Octave và MATLAB) và `tests/run_all_tests.m` kiểm tra khởi tạo `AppPhuongPhapTinh`, kiểm tra dữ liệu vẽ trên cả 6 trục `uiaxes`, đóng gói `AppPhuongPhapTinh_Designer.mlapp` và gọi thử callback trực tiếp trên file `.mlapp`. Các giá trị đối chiếu với nghiệm giải tích của từng phương pháp được liệt kê trong @tbl-verify.

#figure(
  plain-table(
    columns: (1.1fr, 1.8fr, 0.9fr, 1.15fr, 0.65fr),
    align: (left, left, right, right, right),
    table.header([*Phương pháp*], [*Ca kiểm thử*], [*Giá trị chuẩn*], [*Kết quả MATLAB*], [*Sai lệch*]),
    [Chia đôi (`pp_chiadoi`)], [$x^3 - 2x - 5 = 0,$ $[2, 3],$ $"tol" = 10^(-7)$], [`2.0945514815`], [`2.0945515037`\ (24 lặp)], [`< 1e-7`],
    [Chia đôi biên độ nhỏ], [$10^(-18)(x - 2.5) = 0,$ $[1, 3.2],$ $"tol" = 10^(-6)$], [`2.5000000000`], [`2.5000001431`\ (22 lặp)], [`< 1e-6`],
    [Lặp đơn (`pp_lap`)], [$phi.alt(x) = (2x + 5)^(1/3)$ và tự động, $[2, 3],$ $"tol" = 10^(-7)$], [`2.0945514815`], [`2.0945514985` (thủ công, 9 lặp)\ `2.0945514832` (tự động, 3 lặp)], [`< 1e-7`],
    [Newton (`pp_newton`)], [$x^3 - 2x - 5 = 0,$ $[2, 3],$ $"tol" = 10^(-9)$], [`2.0945514815`], [`2.0945514815`\ (6 lặp)], [`< 1e-15`],
    [Dây cung (`pp_daycung`)], [$x^3 - 2x - 5 = 0,$ $[2, 3],$ $"tol" = 10^(-8)$], [`2.0945514815`], [`2.0945514815`\ (8 lặp)], [`< 1e-15`],
    [Nội suy Newton / Lagrange], [$P(2.5)$ qua $(0, 2), (1, 3),$ $(2, 10), (4, 66)$], [`17.62500000`], [`17.62500000`], [`< 1e-12`],
    [Hồi quy Tuyến tính], [$y = 3x + 2$ tại $x = 6$], [`20.00000000`], [`20.00000000`], [`< 1e-12`],
    [Hồi quy Hàm lũy thừa], [$y = 2.5 x^2$ tại $x = 6$], [`90.00000000`], [`90.00000000`], [`< 1e-12`],
    [Hồi quy Mũ $e$], [$y = 3 e^(0.5 x)$ tại $x = 6$], [`60.25661077`], [`60.25661077`], [`< 1e-12`],
    [Hồi quy Logarit], [$y = 5 + 2 ln(x)$ tại $x = e^2$], [`9.00000000`], [`9.00000000`], [`< 1e-12`],
    [Đạo hàm Tiến $O(h^2)$], [$f(x) = e^x$ (hàm số), $h = 0.05$, $x_0 = 1$], [`2.71828183`], [`2.71592963`], [`2.35e-3`],
    [Đạo hàm Lùi $O(h^2)$], [$f(x) = e^x$ (hàm số), $h = 0.05$, $x_0 = 1$], [`2.71828183`], [`2.71609959`], [`2.18e-3`],
    [Đạo hàm Trung tâm $O(h^4)$], [$f(x) = x^3$ (dữ liệu) tại $x_0 = 0.5$], [`0.75000000`], [`0.75000000`], [`< 1e-15`],
    [Hình thang (dữ liệu)], [$y = 2x + 1$ trên $[0, 0.3, 1.0]$], [`2.00000000`], [`2.00000000`], [`< 1e-15`],
    [Hình thang (hàm số)], [$integral_0^2 x^3 dif x$, $N = 200$], [`4.00000000`], [`4.00010000`], [`1.00e-4`],
    [Simpson $1/3$ ($N = 4$)], [$integral_0^2 x^3 dif x$], [`4.00000000`], [`4.00000000`], [`< 1e-12`],
    [Simpson $3/8$ ($N = 3$)], [$integral_0^2 x^3 dif x$], [`4.00000000`], [`4.00000000`], [`< 1e-15`],
  ),
  caption: [Kết quả đối chiếu với nghiệm giải tích trên các ca kiểm thử chuẩn.],
) <tbl-verify>

Ngoài các ca nghiệm đúng, bộ test `ci_octave_verify.m` còn kiểm tra các tình huống biên gồm: loại điểm kỳ dị $1/(x - 1.5)$ trên cả $[1, 2]$ và $[1, 2.1]$ (cũng như dạng tỷ lệ nhỏ $10^(-5)/(x - 1.5)$); hội tụ mạch đi-ốt $10^(-12)(e^(x/0.026) - 1) + (x - 5)/1000 = 0$ trên cả bốn bộ giải; báo lỗi mốc $x$ trùng trong nội suy, đạo hàm, tích phân; trả $R^2 = 1$ với dữ liệu $y$ hằng số; báo lỗi khi $N$ lẻ (Simpson $1/3$) hoặc không chia hết cho $3$ (Simpson $3/8$). Toàn bộ 77 ca đều vượt qua trên GNU Octave và MATLAB R2026a.

// =========================================================================
// CHƯƠNG 5
// =========================================================================
= Hạn chế và hướng khắc phục

Qua quá trình cài đặt và kiểm thử biên, các hạn chế hiện có của các phương pháp số trong ứng dụng cùng hướng xử lý được ghi nhận như sau:

+ Nghiệm bội chẵn và nhiều nghiệm trong $[a, b]$: Phương pháp Chia đôi dựa vào đổi dấu $f(a)f(b) < 0$ nên bỏ sót nghiệm bội chẵn (đồ thị tiếp xúc trục hoành không đổi dấu) và chỉ tìm khoảng đổi dấu đầu tiên nếu đoạn chứa nhiều nghiệm. Hướng khắc phục là kết hợp tìm cực trị qua $f'(x) = 0$ để tách khoảng hoặc giảm bậc đa thức sau khi tìm được từng nghiệm.
+ Dao động Runge với nội suy bậc cao: Khi số mốc cách đều tăng ($n >= 9$), đa thức nội suy bậc $n - 1$ dễ dao động lớn gần hai đầu khoảng dù đi qua đúng các điểm mốc. Ứng dụng hiện cảnh báo khi $n >= 9$ và cho đối chiếu với Spline bậc ba; có thể bổ sung thêm nút Chebyshev hoặc nội suy Hermite từng khúc.
+ Sai lệch trọng số khi tuyến tính hóa hồi quy phi tuyến: Biến đổi $ln(y)$ tối ưu sai số tương đối thay vì tổng bình phương sai lệch trực tiếp trên $y$. Các hàm hiện đã tính $R^2$ và RMSE trên $y$ gốc để phản ánh đúng sai lệch thực tế; có thể cải thiện độ khớp bằng giải trực tiếp bình phương cực tiểu phi tuyến Gauss-Newton hoặc Levenberg-Marquardt.
+ Mất chữ số có nghĩa khi bước đạo hàm $h$ quá nhỏ: Nếu chọn $h < 10^(-8)$, sai số làm tròn $O(epsilon_"mach"/h)$ trong phép trừ hai giá trị gần nhau theo chuẩn IEEE-754 `double` sẽ lấn át sai số cắt cụt. Việc dùng sai phân trung tâm $O(h^4)$ cho phép giữ $h$ ở vùng $10^(-4)$ đến $10^(-2)$ mà vẫn đạt độ chính xác cao.
+ Ràng buộc lưới đều và kỳ dị đầu mút trong Newton-Cotes: Simpson $1/3$ và $3/8$ bắt buộc lưới đều kèm điều kiện chia hết của $N$, đồng thời cả ba công thức đóng đều tính giá trị hàm tại cận $a, b$ nên không áp dụng được nếu hàm gián đoạn ở đầu mút. Hướng mở rộng là bổ sung cầu phương mở Gauss-Legendre và tích phân thích nghi Simpson.

// =========================================================================
// CHƯƠNG 6
// =========================================================================
= Quản lý mã nguồn với Git và GitHub

Toàn bộ mã nguồn ứng dụng, tập kiểm thử và tài liệu được lưu tại kho GitHub:
#align(center)[#link(cfg.repo_url)[#raw(cfg.repo_url)]]

Việc quản lý phiên bản được thực hiện với ba điểm chính:
+ Cấu hình `.gitignore` để không đưa các tệp tự lưu của MATLAB (`*.asv`, `*.m~`, `*.autosave`), thư mục đóng gói (`dist/`) và tệp hệ thống (`.DS_Store`, `__pycache__/`) vào kho lưu trữ.
+ Ghi nhận lịch sử commit theo từng nhóm bài toán (`feat(core)`, `feat(nghiem)`, `feat(noisuy)`, `feat(hoiquy)`, `feat(daoham-tichphan)`, `feat(ui)`) trên nhánh chính `main`, thuận tiện tra cứu khi cần sửa đổi riêng từng tệp trong `algorithms/`.
+ Thiết lập quy trình kiểm thử tự động trên GitHub Actions tại `.github/workflows/ci_verify.yml`: mỗi lần `push` lên `main` hoặc mở `pull_request`, hệ thống tự cài GNU Octave trên Ubuntu và chạy `octave --no-gui --quiet tests/ci_octave_verify.m` để kiểm chứng toàn bộ 20 hàm với 77 ca kiểm thử.

// =========================================================================
// CHƯƠNG 7
// =========================================================================
= Phân công thực hiện và đánh giá

== Phân công nhiệm vụ và tỷ lệ đóng góp
Nhóm gồm 4 sinh viên lớp `24DTV_DKD2` phân chia công việc theo từng nhóm bài toán; bảng phân công đọc từ `group_config.json` (dùng chung với Thẻ 6 của ứng dụng) được liệt kê tại @tbl-team.

#figure(
  plain-table(
    columns: (auto, auto, 1.15fr, auto, 2.3fr, auto),
    align: (center, center, left, center, left, right),
    table.header([*STT*], [*MSSV*], [*Họ và tên*], [*Lớp*], [*Nhiệm vụ thực hiện*], [*Tỷ lệ*]),
    ..cfg.members.map(m => (
      [#m.stt],
      [#raw(m.mssv)],
      [#m.name],
      [#raw(m.class_name)],
      [#m.role],
      [#m.contribution%],
    )).flatten(),
    table.cell(colspan: 5, align: right)[*Tổng tỷ lệ đóng góp*],
    [*#cfg.members.map(m => m.contribution).sum()%*],
  ),
  caption: [Bảng phân công nhiệm vụ và tỷ lệ đóng góp của nhóm.],
) <tbl-team>

== Tự đánh giá theo tiêu chí
Kết quả tự đánh giá mức độ hoàn thành cho phần báo cáo (trọng số $30\%$) và phần ứng dụng (trọng số $70\%$) được đối chiếu trực tiếp với mã nguồn, giao diện và kết quả kiểm thử tại @tbl-self-eval-report và @tbl-self-eval-app.

#figure(
  compact-table(
    columns: (auto, 2.25fr, 1.85fr, auto, auto),
    align: (center, left, left, right, right),
    table.header([*TT*], [*Hạng mục báo cáo*], [*Vị trí trình bày*], [*Tối đa*], [*Tự đánh giá*]),
    [1], [Trang bìa, giới thiệu đề tài, danh sách thành viên], [Trang bìa, Chương 1 và @tbl-team], [1.0], [1.0],
    [2], [Minh họa thuật toán cho từng phương pháp], [Chương 2 (công thức và bước xử lý)], [2.5], [2.5],
    [3], [Mô tả kiến trúc và hoạt động của ứng dụng], [Chương 3 (phân tầng, parser, 6 thẻ UI)], [1.5], [1.5],
    [4], [Minh họa kết quả và ca kiểm thử từng phương pháp], [Chương 4 (@fig-tab1 – @fig-tab6, @tbl-verify)], [2.0], [2.0],
    [5], [Phân tích hạn chế và hướng khắc phục], [Chương 5 (5 nhóm hạn chế và giải pháp)], [1.0], [1.0],
    [6], [Quản lý mã nguồn và CI trên GitHub], [Chương 6 (repo GitHub và Actions CI)], [1.0], [1.0],
    [7], [Phân công, tỷ lệ 100% và tự đánh giá tiêu chí], [Chương 7 (@tbl-team – @tbl-self-eval-app)], [1.0], [1.0],
    table.cell(colspan: 3, align: right)[*Tổng điểm phần báo cáo (trọng số 30%)*],
    [*10.0*], [*10.0*],
  ),
  caption: [Bảng tự đánh giá mức độ hoàn thành phần báo cáo.],
) <tbl-self-eval-report>

#figure(
  compact-table(
    columns: (auto, 2.25fr, 1.85fr, auto, auto),
    align: (center, left, left, right, right),
    table.header([*TT*], [*Hạng mục ứng dụng*], [*Minh chứng cài đặt & kiểm thử*], [*Tối đa*], [*Tự đánh giá*]),
    [1], [Thiết kế giao diện Thẻ Tìm Nghiệm], [Thẻ 1 (`AppPhuongPhapTinh.m`, @fig-tab1)], [0.4], [0.4],
    [2], [Thiết kế giao diện Thẻ Nội Suy], [Thẻ 2 (`AppPhuongPhapTinh.m`, @fig-tab2)], [0.4], [0.4],
    [3], [Thiết kế giao diện Thẻ Hồi Quy], [Thẻ 3 (`AppPhuongPhapTinh.m`, @fig-tab3)], [0.4], [0.4],
    [4], [Thiết kế giao diện Thẻ Đạo Hàm], [Thẻ 4 (`AppPhuongPhapTinh.m`, @fig-tab4)], [0.4], [0.4],
    [5], [Thiết kế giao diện Thẻ Tích Phân], [Thẻ 5 (`AppPhuongPhapTinh.m`, @fig-tab5)], [0.4], [0.4],
    [6], [Thiết kế giao diện Thẻ Giới Thiệu Nhóm], [Thẻ 6 (`group_config.json`, @fig-tab6)], [0.4], [0.4],
    [7], [Tìm nghiệm bằng phương pháp Chia đôi], [`algorithms/pp_chiadoi.m`], [0.4], [0.4],
    [8], [Tìm nghiệm bằng phương pháp Lặp đơn], [`algorithms/pp_lap.m` (thủ công và tự động)], [0.4], [0.4],
    [9], [Tìm nghiệm bằng phương pháp Newton], [`algorithms/pp_newton.m` (kèm `pp_daycung.m`)], [0.4], [0.4],
    [10], [Vẽ đồ thị hàm số cần tìm nghiệm], [`RootAxes` kèm tiếp tuyến và đồ thị hội tụ log], [0.4], [0.4],
    [11], [Tìm đa thức nội suy Newton], [`algorithms/noisuy_newton.m` (bảng tỷ hiệu)], [0.4], [0.4],
    [12], [Dự đoán giá trị bằng nội suy Newton], [Lượng giá $P(x_0)$ qua sơ đồ Horner], [0.4], [0.4],
    [13], [Tìm đa thức nội suy Lagrange], [`algorithms/noisuy_lagrange.m` (Barycentric)], [0.4], [0.4],
    [14], [Dự đoán giá trị bằng nội suy Lagrange], [Lượng giá $P(x_0)$ ổn định tại mốc trùng], [0.4], [0.4],
    [15], [Tìm và vẽ hồi quy tuyến tính], [`algorithms/hoiquy_tuyentinh.m`, `RegAxes`], [0.4], [0.4],
    [16], [Tìm và vẽ hồi quy hàm lũy thừa ($a x^b$)], [`algorithms/hoiquy_hammu.m`, `RegAxes`], [0.4], [0.4],
    [17], [Tìm và vẽ hồi quy hàm mũ $e$ ($a e^(b x)$)], [`algorithms/hoiquy_mue.m` (kèm `hoiquy_logarit.m`)], [0.4], [0.4],
    [18], [Tính đạo hàm từ dữ liệu rời rạc $(x, y)$], [Chế độ `'data'` trong `daoham_*.m`], [0.4], [0.4],
    [19], [Tính đạo hàm từ hàm số $f(x)$], [Chế độ `'func'` với bước lưới $h$], [0.4], [0.4],
    [20], [Chuyển đổi xấp xỉ Tiến, Lùi, Trung tâm], [`daoham_tien`, `daoham_lui`, `daoham_trungtam`], [0.4], [0.4],
    [21], [Tính tích phân Hình thang từ dữ liệu $(x, y)$], [`tichphan_hinhthang.m` (lưới đều và không đều)], [0.4], [0.4],
    [22], [Tính tích phân Hình thang từ hàm số $f(x)$], [`tichphan_hinhthang.m` chế độ `'func'`], [0.4], [0.4],
    [23], [Tính tích phân bằng Simpson $1/3$], [`algorithms/tichphan_simpson13.m` ($N$ chẵn)], [0.4], [0.4],
    [24], [Tính tích phân bằng Simpson $3/8$], [`algorithms/tichphan_simpson38.m` ($3 divides N$)], [0.4], [0.4],
    [25], [Tổ chức hàm độc lập cho từng phương pháp], [20 tệp module tách biệt trong `algorithms/`], [0.4], [0.4],
    table.cell(colspan: 3, align: right)[*Tổng điểm phần ứng dụng (trọng số 70%)*],
    [*10.0*], [*10.0*],
  ),
  caption: [Bảng tự đánh giá mức độ hoàn thành phần ứng dụng.],
) <tbl-self-eval-app>

== Tổng kết
Cả hai phiên bản giao diện (`AppPhuongPhapTinh.m` và `AppPhuongPhapTinh_Designer.mlapp`) cùng 20 hàm giải thuật rời trong `algorithms/` đã chạy kiểm chứng trên MATLAB R2026a và vượt qua toàn bộ 77 ca kiểm thử trên GNU Octave. Các trường hợp dễ gây lỗi khi sử dụng thực tế như biểu thức hằng số, sai số biên độ nhỏ, điểm kỳ dị tiệm cận đứng và kiểm tra tính tăng ngặt của dữ liệu đều đã được xử lý. Nếu tiếp tục phát triển, có thể bổ sung thêm nhóm giải hệ phương trình tuyến tính (Gauss, LU, lặp Gauss-Seidel) và giải phương trình vi phân thường (Euler, Runge-Kutta bậc 4) vào cùng cấu trúc thẻ hiện tại.
