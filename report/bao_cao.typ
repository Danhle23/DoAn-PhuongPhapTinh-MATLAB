#let cfg = json("/group_config.json")
#let authors = cfg.members.map(m => m.name)

#set document(
  title: "Báo cáo Đồ án Thực hành Phương pháp tính",
  author: authors,
)

#set page(
  paper: "a4",
  margin: (top: 2.2cm, bottom: 2.2cm, left: 2.5cm, right: 2.0cm),
  header: context {
    if counter(page).get().first() > 1 {
      set text(size: 9.5pt, fill: rgb("#334155"))
      grid(
        columns: (1fr, 1fr),
        align: (left, right),
        [Đại học Khoa Học Tự Nhiên],
        [Khoa Điện tử - Viễn thông],
      )
      v(-0.45em)
      line(length: 100%, stroke: 0.5pt + rgb("#94a3b8"))
    }
  },
  footer: context {
    if counter(page).get().first() > 1 {
      set text(size: 9.5pt, fill: rgb("#334155"))
      line(length: 100%, stroke: 0.5pt + rgb("#cbd5e1"))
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

#set text(font: "Times New Roman", size: 12pt, lang: "vi", fill: rgb("#0f172a"))
#set par(justify: true, leading: 0.72em)
#show raw: set text(font: "Menlo", size: 9.5pt)
#show math.equation: set text(font: "New Computer Modern Math")
#show figure: set block(breakable: false)
#show table: set par(justify: false)

#set heading(numbering: "1.1")
#show heading.where(level: 1): it => {
  pagebreak(weak: true)
  v(0.3em)
  block(
    width: 100%,
    below: 0.85em,
    breakable: false,
    {
      set text(size: 15pt, weight: "bold", fill: rgb("#0f2c59"))
      if it.numbering != none {
        [Chương #counter(heading).display(): ]
      }
      it.body
      v(0.22em)
      line(length: 100%, stroke: 0.9pt + rgb("#1d4ed8"))
    },
  )
}
#show heading.where(level: 2): it => block(
  above: 1.05em,
  below: 0.5em,
  breakable: false,
  {
    set text(size: 13pt, weight: "bold", fill: rgb("#1e3a5f"))
    it
  },
)
#show heading.where(level: 3): it => block(
  above: 0.8em,
  below: 0.35em,
  breakable: false,
  {
    set text(size: 12pt, weight: "bold", fill: rgb("#334155"))
    it
  },
)

#let nice-table(..args) = {
  set text(size: 10.5pt)
  set par(justify: false)
  table(
    inset: (x: 7pt, y: 5pt),
    stroke: 0.5pt + rgb("#94a3b8"),
    fill: (_, row) => if row == 0 { rgb("#e8eef7") } else if calc.odd(row) { rgb("#f8fafc") } else { white },
    ..args,
  )
}

// =========================================================================
// TRANG BÌA (KHÔNG HEADER / FOOTER)
// =========================================================================
#rect(
  width: 100%,
  height: 100%,
  stroke: (thickness: 1.5pt, paint: rgb("#1e3a5f")),
  inset: 1.0cm,
  {
    set align(center)
    text(size: 12.5pt, weight: "bold")[ĐẠI HỌC QUỐC GIA THÀNH PHỐ HỒ CHÍ MINH]
    linebreak()
    text(size: 13pt, weight: "bold", fill: rgb("#0f2c59"))[#upper(cfg.university.split(",").at(0))]
    linebreak()
    text(size: 12pt, weight: "bold")[#upper(cfg.faculty)]

    v(1.2cm)
    image("/assets/logo_hcmus.png", width: 3.6cm)
    v(1.0cm)

    text(size: 18pt, weight: "bold", fill: rgb("#0f2c59"))[BÁO CÁO ĐỒ ÁN CUỐI KỲ]
    v(0.35cm)
    text(size: 13.5pt, weight: "bold")[Học phần: #cfg.course_name]
    linebreak()
    text(size: 11.5pt, fill: rgb("#334155"))[Mã lớp học phần: #raw(cfg.course_code)]

    v(1.1cm)
    block(
      width: 94%,
      inset: (x: 14pt, y: 12pt),
      fill: rgb("#f1f5f9"),
      stroke: 0.75pt + rgb("#94a3b8"),
      radius: 4pt,
      text(size: 14pt, weight: "bold", fill: rgb("#0f2c59"))[
        XÂY DỰNG ỨNG DỤNG GIẢI CÁC BÀI TOÁN PHƯƠNG PHÁP TÍNH TRÊN MATLAB APP DESIGNER
      ],
    )

    v(1.3cm)
    align(left)[
      #box(inset: (left: 0.7cm))[
        #set text(size: 12pt)
        #grid(
          columns: (4.5cm, 1fr),
          row-gutter: 0.45em,
          [*Giảng viên hướng dẫn:*], [#cfg.lecturer],
          [*Sinh viên thực hiện:*], [#cfg.members.at(0).name],
          [*Mã số sinh viên:*], [#raw(cfg.members.at(0).mssv)],
          [*Lớp:*], [#raw(cfg.class_name)],
          [*Mã nhóm nộp bài:*], [#raw(cfg.group_name)],
          [*Kho mã nguồn:*], [#text(size: 10.5pt)[#link(cfg.repo_url)[#raw(cfg.repo_url)]]],
        )
      ]
    ]

    v(1fr)
    text(size: 12pt, weight: "bold")[Thành phố Hồ Chí Minh – Năm học #cfg.academic_year]
  },
)

#pagebreak()

// =========================================================================
// MỤC LỤC
// =========================================================================
#outline(title: [Mục lục], indent: 1.5em, depth: 2)
#pagebreak()

// =========================================================================
// CHƯƠNG 1
// =========================================================================
= Giới thiệu đề tài và mục tiêu thực hiện

== Bối cảnh và lý do chọn đề tài
Trong thực hành kỹ thuật điện – điện tử, tự động hóa và mô phỏng hệ thống vật lý, phần lớn phương trình phi tuyến, mô hình cảm biến hay dữ liệu đo đạc thực nghiệm từ dao động ký không có nghiệm giải tích tường minh. Chẳng hạn, phương trình xác định điểm làm việc của đi-ốt bán dẫn theo mô hình Shockley chứa hàm mũ phi tuyến, nhiệt điện trở NTC biến thiên phi tuyến theo nhiệt độ theo bảng tra rời rạc, hay điện năng tiêu thụ cần tích phân trực tiếp từ chuỗi công suất đo theo thời gian.

MATLAB là môi trường tính toán kỹ thuật chuẩn mực cho phép kết hợp xử lý đại số ma trận, giải tích số và trực quan hóa đồ thị. Tuy nhiên, nếu chỉ chạy từng đoạn mã rời rạc trong Command Window, người sử dụng khó theo dõi đồng thời diễn biến sai số qua từng bước lặp, khó đối chiếu các phương pháp với nhau và dễ gặp lỗi khi nhập dữ liệu mới. Đồ án này xây dựng một ứng dụng thống nhất trên nền tảng MATLAB App Designer (`matlab.apps.AppBase`), tách bạch lớp giao diện khỏi thư viện hàm giải thuật độc lập nhằm bảo đảm tính rõ ràng, dễ kiểm thử và tái sử dụng.

== Mục tiêu và phạm vi chức năng
Ứng dụng được thiết kế xoay quanh năm nhóm bài toán cốt lõi của môn Phương pháp tính cùng một thẻ thông tin quản lý nhóm thực hiện:
+ *Tìm nghiệm phương trình $f(x) = 0$:* Cài đặt bốn phương pháp Chia đôi (Bisection), Lặp đơn (Fixed-Point), Newton-Raphson (Tiếp tuyến) và Dây cung (Secant), kèm đồ thị hàm số, tiếp tuyến Newton và đồ thị hội tụ sai số theo thang logarit.
+ *Nội suy đa thức:* Cài đặt nội suy Newton theo bảng tỷ hiệu kết hợp lược đồ Horner và nội suy Lagrange dạng Barycentric ổn định số học, đồng thời đối chiếu trực quan với Spline bậc ba.
+ *Hồi quy bình phương cực tiểu:* Cài đặt bốn mô hình hồi quy gồm Tuyến tính ($y = a x + b$), Hàm lũy thừa ($y = a x^b$), Hàm mũ cơ số tự nhiên ($y = a e^(b x)$) và Hàm logarit ($y = a + b ln(x)$), tự động xếp hạng mô hình theo hệ số xác định $R^2$ và sai số căn phương trung bình (RMSE).
+ *Đạo hàm số học:* Hỗ trợ cả chế độ hàm giải tích $f(x)$ với bước $h$ và chế độ bảng dữ liệu rời rạc $(x, y)$ theo ba công thức sai phân Tiến, Lùi, Trung tâm với các bậc chính xác $O(h)$, $O(h^2)$ và $O(h^4)$, vẽ trực quan đường tiếp tuyến và các nút lưới sai phân.
+ *Tích phân xác định:* Hỗ trợ hàm số trên $[a, b]$ với $N$ khoảng chia và bảng dữ liệu $(x, y)$ theo Quy tắc Hình thang, Simpson $1/3$ ($N$ chẵn) và Simpson $3/8$ ($N$ chia hết cho $3$), tô miền diện tích và hiển thị bảng trọng số từng nút.
+ *Thông tin nhóm và phân công:* Đọc cấu hình từ `group_config.json`, hiển thị thông tin học phần, logo trường, bảng tỷ lệ đóng góp có kiểm tra tổng bằng $100\%$ và hỗ trợ xuất tệp CSV.

== Tổ chức thư mục và danh sách module giải thuật
Toàn bộ 20 tệp hàm độc lập trong thư mục `algorithms/` được phân chia theo từng nhóm chức năng như @tbl-modules.

#figure(
  nice-table(
    columns: (auto, 1.3fr, 2.2fr),
    align: (center, left, left),
    table.header([*Nhóm*], [*Tên tệp hàm*], [*Chức năng chính*]),
    [Phân tích cú pháp], [`parse_math_func.m`], [Chuyển biểu thức chuỗi hoặc `VT = VP` sang function handle vector hóa `@(x)`],
    [Phân tích dữ liệu], [`parse_num_vector.m`], [Đọc chuỗi số, dải `a:h:b` hoặc `linspace` thành vector hàng `double`],
    [Định dạng], [`poly_to_str.m`], [Chuyển vector hệ số đa thức MATLAB sang chuỗi biểu thức chuẩn],
    [Diễn giải], [`giai_thich_tung_buoc.m`], [Tạo tóm tắt các bước tính và kết quả bằng tiếng Việt cho giao diện],
    [Tìm nghiệm], [`pp_chiadoi.m`], [Phương pháp Chia đôi kèm quét khoảng đổi dấu và phát hiện tiệm cận đứng],
    [Tìm nghiệm], [`pp_lap.m`], [Phương pháp Lặp đơn thủ công hoặc tự động thu hẹp khoảng và chọn tham số thư giãn $lambda$],
    [Tìm nghiệm], [`pp_newton.m`], [Newton-Raphson chọn điểm xuất phát Fourier và đạo hàm $O(h^4)$],
    [Tìm nghiệm], [`pp_daycung.m`], [Phương pháp Dây cung (Regula Falsi – Illinois và Secant) kiểm soát kẹt biên và chia cho 0],
    [Nội suy], [`noisuy_newton.m`], [Bảng tỷ hiệu Newton, hệ số thu gọn và lượng giá theo sơ đồ Horner],
    [Nội suy], [`noisuy_lagrange.m`], [Nội suy Lagrange dạng Barycentric ổn định số học khi trùng nút],
    [Hồi quy], [`hoiquy_tuyentinh.m`], [Hồi quy bình phương cực tiểu tuyến tính $y = a x + b$],
    [Hồi quy], [`hoiquy_hammu.m`], [Hồi quy hàm lũy thừa $y = a x^b$ ($x > 0, y > 0$)],
    [Hồi quy], [`hoiquy_mue.m`], [Hồi quy hàm mũ $y = a e^(b x)$ ($y > 0$)],
    [Hồi quy], [`hoiquy_logarit.m`], [Hồi quy logarit $y = a + b ln(x)$ ($x > 0$)],
    [Đạo hàm], [`daoham_tien.m`], [Sai phân Tiến $O(h)$, $O(h^2)$ và nội suy khi lưới không đều],
    [Đạo hàm], [`daoham_lui.m`], [Sai phân Lùi $O(h)$, $O(h^2)$ và nội suy khi lưới không đều],
    [Đạo hàm], [`daoham_trungtam.m`], [Sai phân Trung tâm $O(h^2)$, $O(h^4)$ và tự động điều chỉnh tại cận biên],
    [Tích phân], [`tichphan_hinhthang.m`], [Quy tắc Hình thang mở rộng cho lưới đều và không đều],
    [Tích phân], [`tichphan_simpson13.m`], [Simpson $1/3$ kiểm tra điều kiện $N >= 2$ và $N$ chẵn],
    [Tích phân], [`tichphan_simpson38.m`], [Simpson $3/8$ kiểm tra điều kiện $N >= 3$ và $N$ chia hết cho $3$],
  ),
  caption: [Danh sách các module giải thuật độc lập trong thư mục `algorithms/`.],
) <tbl-modules>

// =========================================================================
// CHƯƠNG 2
// =========================================================================
= Cơ sở lý thuyết và minh họa thuật toán

== Giải phương trình phi tuyến $f(x) = 0$

=== Phương pháp Chia đôi (Bisection)
Giả sử $f$ liên tục trên đoạn $[a, b]$ và thỏa điều kiện phân ly $f(a) dot f(b) < 0$. Tại bước lặp thứ $k$, ta xét trung điểm:
$ c_k = (a_k + b_k) / 2, quad epsilon_k = (|b_k - a_k|) / 2 $
Nếu $f(a_k) dot f(c_k) < 0$, ta gán $b_(k+1) = c_k$; ngược lại gán $a_(k+1) = c_k$. Sai số tiên nghiệm giảm theo cấp số nhân với công bội $1/2$:
$ |c_k - x^*| <= (b - a) / 2^k $
Trong hàm `pp_chiadoi.m`, nếu $f(a) dot f(b) > 0$, thuật toán quét thêm lưới 200 điểm trên $[a, b]$ để tự động tìm khoảng con đổi dấu. Điều kiện dừng sử dụng $f(c_k) = 0$ hoặc $epsilon_k <= "tol"$ (thay cho ngưỡng $|f(c_k)| < epsilon_"mach"$) nhằm tránh dừng non với các hàm có biên độ rất nhỏ như $10^(-18)(x - 2.5)$. Đồng thời, thuật toán phát hiện phân kỳ tại điểm kỳ dị (như $1/(x - 1.5)$) khi $f(c_k)$ không hữu hạn hoặc $|f(c_k)|$, $min(|f(a_k)|, |f(b_k)|)$ tăng vượt ngưỡng so với biên ban đầu.

=== Phương pháp Lặp đơn (Fixed-Point Iteration)
Phương trình $f(x) = 0$ được biến đổi tương đương thành dạng $x = phi.alt(x)$ với dãy lặp $x_(k+1) = phi.alt(x_k)$. Theo nguyên lý ánh xạ co Banach, nếu $phi.alt$ ánh xạ $[a, b]$ vào chính nó và tồn tại hằng số co $q = max_(x in [a, b]) |phi.alt'(x)| < 1$, dãy hội tụ duy nhất về nghiệm $x^*$ với đánh giá sai số hậu nghiệm:
$ |x_(k+1) - x^*| <= q / (1 - q) |x_(k+1) - x_k| $
Khi người dùng để trống biểu thức $phi.alt(x)$, hàm `pp_lap.m` trước hết quét tìm khoảng con đổi dấu (nếu $f(a) f(b) > 0$) rồi tự động thu hẹp khoảng phân ly bằng tối đa 6 bước chia đôi trước khi ước lượng $m = min f'(x)$ và $M = max f'(x)$ trên khoảng đã thu hẹp để xây dựng hàm thư giãn:
$ phi.alt(x) = x - lambda f(x), quad lambda = 2 / (m + M) quad ("khi" m dot M > 0, "ngược lại" lambda = 1 / f'(x_0)) $
Trong quá trình lặp tự động, nếu $|f(x_(k+1))|$ chưa giảm so với $|f(x_k)|$, thuật toán tự động giảm nửa bước thư giãn $lambda_"step" <- lambda_"step" / 2$ (tối đa 24 lần) nhằm giữ tính ổn định cho các hàm tăng dốc dạng hàm mũ như phương trình đi-ốt.

=== Phương pháp Newton-Raphson (Tiếp tuyến)
Xuất phát từ khai triển Taylor bậc nhất quanh $x_k$, phương pháp thay đường cong $f(x)$ bằng tiếp tuyến tại $(x_k, f(x_k))$:
$ x_(k+1) = x_k - f(x_k) / (f'(x_k)) $
Để bảo đảm hội tụ đơn điệu và tránh dao động ban đầu, điểm xuất phát $x_0$ được chọn tại đầu mút $a$ hoặc $b$ thỏa điều kiện Fourier $f(x_0) f''(x_0) > 0$. Đạo hàm $f'(x_k)$ được xấp xỉ trung tâm 4 điểm đạt độ chính xác $O(h^4)$ với $h = min(10^(-5), 0.01(b - a))$, kèm ngưỡng kiểm tra độ dốc chuẩn hóa theo quy mô biên độ $|f|$ trên $[a, b]$. Khi $x_k$ đủ gần nghiệm đơn, phương pháp đạt hội tụ bậc hai ($|e_(k+1)| approx C |e_k|^2$).

=== Phương pháp Dây cung (Regula Falsi – Illinois và Secant)
Hàm `pp_daycung.m` ưu tiên giữ nghiệm trong khoảng phân ly khi $f(a) f(b) < 0$ (hoặc sau khi quét lưới 200 điểm tìm được khoảng con đổi dấu) bằng phương pháp Dây cung kẹp khoảng (Regula Falsi) kết hợp hiệu chỉnh Illinois:
$ x_(k+1) = b_k - f_"eff" (b_k) dot (b_k - a_k) / (f_"eff" (b_k) - f_"eff" (a_k)) $
Nếu một đầu mút được giữ nguyên liên tiếp qua hai bước, giá trị hiệu dụng tại đầu mút đó được giảm nửa ($f_"eff" <- 0.5 f_"eff"$) để chống kẹt biên một phía và đạt hội tụ siêu tuyến tính. Trường hợp không tìm thấy khoảng đổi dấu, thuật toán chuyển sang dây cung mở (Secant) với công thức:
$ x_(k+1) = x_k - f(x_k) dot (x_k - x_(k-1)) / (f(x_k) - f(x_(k-1))) $
có bậc hội tụ $p = (1 + sqrt(5))/2 approx 1.618$. Cả hai nhánh đều kiểm tra giá trị hữu hạn tại các nút và bảo vệ mẫu số theo ngưỡng tỷ lệ với biên độ hàm nhằm tránh lỗi chia cho 0 mà vẫn xử lý chính xác các hàm có biên độ rất nhỏ.

== Nội suy đa thức

=== Nội suy Newton và lược đồ Horner
Với $n$ mốc phân biệt $x_1, x_2, ..., x_n$ và giá trị tương ứng $y_1, y_2, ..., y_n$, tồn tại duy nhất một đa thức $P_(n-1)(x)$ bậc không quá $n - 1$ thỏa $P_(n-1)(x_i) = y_i$. Bảng tỷ hiệu Newton được xây dựng đệ quy:
$ f[x_i] = y_i, quad f[x_i, ..., x_(i+j)] = (f[x_(i+1), ..., x_(i+j)] - f[x_i, ..., x_(i+j-1)]) / (x_(i+j) - x_i) $
Đa thức nội suy dạng chính tắc Newton có dạng:
$ P_(n-1)(x) = c_1 + c_2 (x - x_1) + dots.c + c_n product_(m=1)^(n-1) (x - x_m), quad c_k = f[x_1, ..., x_k] $
Giá trị $P_(n-1)(x_0)$ được tính bằng lược đồ Horner suy rộng theo chiều ngược từ $k = n - 1$ về $1$ với độ phức tạp $O(n)$ và ổn định số học cao hơn phép tính lũy thừa trực tiếp.

=== Nội suy Lagrange dạng Barycentric
Đa thức nội suy Lagrange biểu diễn theo các đa thức cơ sở $L_i (x)$:
$ P_(n-1)(x) = sum_(i=1)^n y_i L_i (x), quad L_i (x) = product_(j=1, j != i)^n (x - x_j) / (x_i - x_j) $
Để tính toán ổn định ở quy mô lớn và tránh sai số chia gần 0 khi $x_0$ trùng mốc $x_i$, `noisuy_lagrange.m` tính sẵn trọng số Barycentric:
$ w_i = 1 / (product_(j=1, j != i)^n (x_i - x_j)), quad P(x) = (sum_(i=1)^n (w_i y_i)/(x - x_i)) / (sum_(i=1)^n (w_i)/(x - x_i)) $
Khi $|x - x_i| < 10^(-14)$, hàm trả về trực tiếp $y_i$. Cả hai hàm Newton và Lagrange đều cảnh báo hiện tượng dao động Runge ở vùng biên khi $n >= 9$.

== Hồi quy bình phương cực tiểu
Khác với nội suy ép đường cong đi qua mọi điểm, hồi quy tìm hàm $hat(y) = f(x; a, b)$ sao cho tổng bình phương phần dư $S = sum_(i=1)^n (y_i - hat(y)_i)^2$ đạt cực tiểu. Bốn mô hình được cài đặt gồm:
- *Tuyến tính:* $y = a x + b$, giải hệ phương trình chuẩn cho $a, b$.
- *Hàm lũy thừa:* $y = a x^b$ ($x > 0, y > 0$), tuyến tính hóa thành $ln(y) = ln(a) + b ln(x)$.
- *Hàm mũ cơ số $e$:* $y = a e^(b x)$ ($y > 0$), tuyến tính hóa thành $ln(y) = ln(a) + b x$.
- *Hàm logarit:* $y = a + b ln(x)$ ($x > 0$), đặt ẩn phụ $X = ln(x)$ rồi hồi quy tuyến tính.

Để so sánh công bằng giữa các mô hình trên cùng một tập dữ liệu, hai chỉ số đánh giá $R^2$ và RMSE đều được tính trên không gian $y$ gốc:
$ R^2 = 1 - (sum_(i=1)^n (y_i - hat(y)_i)^2) / (sum_(i=1)^n (y_i - macron(y))^2), quad "RMSE" = sqrt(1/n sum_(i=1)^n (y_i - hat(y)_i)^2) $
Trường hợp dữ liệu hằng số ($"SS"_"tot" < 10^(-15)$), nếu phần dư bằng 0 thì $R^2 = 1.0$.

== Đạo hàm số học
Từ khai triển Taylor quanh $x_0$ với bước lưới đều $h > 0$, ba nhóm công thức sai phân được cài đặt trong `daoham_tien.m`, `daoham_lui.m` và `daoham_trungtam.m`:
- *Sai phân Tiến:*
  $ f'(x_0) approx (f(x_0 + h) - f(x_0)) / h + O(h), quad f'(x_0) approx (-f(x_0 + 2h) + 4f(x_0 + h) - 3f(x_0)) / (2h) + O(h^2) $
- *Sai phân Lùi:*
  $ f'(x_0) approx (f(x_0) - f(x_0 - h)) / h + O(h), quad f'(x_0) approx (3f(x_0) - 4f(x_0 - h) + f(x_0 - 2h)) / (2h) + O(h^2) $
- *Sai phân Trung tâm:*
  $ f'(x_0) approx (f(x_0 + h) - f(x_0 - h)) / (2h) + O(h^2) $
  $ f'(x_0) approx (-f(x_0 + 2h) + 8f(x_0 + h) - 8f(x_0 - h) + f(x_0 - 2h)) / (12h) + O(h^4) $
Ở chế độ dữ liệu rời rạc, các hàm kiểm tra tính tăng ngặt của các mốc $x_i$, kiểm tra điều kiện biên của stencil (trong `daoham_trungtam.m`, nếu chọn $O(h^4)$ tại nút cận biên chỉ đủ 3 điểm thì tự động hạ xuống $O(h^2)$ kèm cập nhật nhãn phương pháp). Khi lưới không đều hoặc $x_0$ nằm ngoài các nút lưới, thuật toán dời gốc tọa độ về $x_"shift" = x - x_0$ trước khi dựng đa thức nội suy Newton và lấy đạo hàm $P'(0)$, giúp tránh suy biến số học khi $|x|$ lớn.

== Tích phân xác định
Để xấp xỉ $I = integral_a^b f(x) dif x$ trên $[a, b]$ chia thành $N$ khoảng với bước $h = (b - a)/N$ và các nút $x_i = a + i h$ ($y_i = f(x_i)$):
- *Quy tắc Hình thang mở rộng* (áp dụng cho mọi $N >= 1$, hỗ trợ cả dữ liệu không đều):
  $ I approx h / 2 [y_0 + 2 sum_(i=1)^(N-1) y_i + y_N] $
- *Phương pháp Simpson $1/3$* (bắt buộc $N >= 2$ và $N$ chẵn):
  $ I approx h / 3 [y_0 + 4 sum_(i "lẻ") y_i + 2 sum_(i "chẵn") y_i + y_N] $
- *Phương pháp Simpson $3/8$* (bắt buộc $N >= 3$ và $N$ chia hết cho $3$):
  $ I approx (3h) / 8 [y_0 + 3 sum_(3 divides.not i) y_i + 2 sum_(3 divides i) y_i + y_N] $

// =========================================================================
// CHƯƠNG 3
// =========================================================================
= Kiến trúc phần mềm và thiết kế giao diện

== Phân tầng kiến trúc và tách module
Ứng dụng được tổ chức theo mô hình hai lớp rõ ràng:
+ *Lớp giao diện (`AppPhuongPhapTinh.m` và `AppPhuongPhapTinh_Designer.mlapp`):* Kế thừa `matlab.apps.AppBase`, quản lý `UIFigure`, bố cục lưới linh hoạt (`uigridlayout`), `uitabgroup` gồm đúng 6 thẻ chức năng và các callback xử lý sự kiện. Lớp giao diện không chứa công thức số học trực tiếp mà chuyển tham số sang các hàm trong `algorithms/`, sau đó cập nhật bảng dữ liệu (`uitable`), hộp tóm tắt (`uitextarea`) và đồ thị (`uiaxes`).
+ *Lớp thuật toán (`algorithms/*.m`):* Gồm 20 hàm thuần túy không phụ thuộc vào UI, nhận đầu vào chuẩn hóa và trả về cấu trúc `struct` thống nhất. Nhờ tách rời này, toàn bộ thư viện giải thuật có thể chạy kiểm thử không giao diện (headless) trên cả MATLAB và GNU Octave.

Để bảo đảm hiển thị nhất quán trên MATLAB R2026a (macOS vốn mặc định chế độ tối theo hệ điều hành) lẫn các phiên bản từ R2020b trở lên, hàm khởi tạo giao diện khóa chế độ sáng an toàn bằng kiểm tra thuộc tính động:
```matlab
if isprop(app.UIFigure, 'ThemeMode'), app.UIFigure.ThemeMode = 'manual'; end
if isprop(app.UIFigure, 'Theme'), app.UIFigure.Theme = 'light'; end
```
Toàn bộ hàm phụ trợ nội bộ như `ifelse` được đưa vào khối `methods (Access = private, Static)` bên trong `classdef`, giúp `MLAPPSerializer` đóng gói nguyên vẹn mã nguồn vào tệp `AppPhuongPhapTinh_Designer.mlapp` mà không sinh lỗi hàm cục bộ ngoài lớp.

== Bộ phân tích biểu thức và kiểm soát đầu vào
Hàm `parse_math_func.m` chuẩn hóa biểu thức toán học tự nhiên của người dùng thành `function_handle` vector hóa:
- Chuyển phương trình dạng `VT = VP` thành `(VT) - (VP)`.
- Chuyển `ln(...)`, `lg(...)` sang `log(...)`, `log10(...)`, đồng thời chuẩn hóa `e^(...)` và hằng số `e` sang `exp(...)` mà vẫn giữ nguyên ký hiệu khoa học như `1e-12` trong phương trình đi-ốt.
- Hỗ trợ nhân ẩn (`2x`, `2pi`, `2e^(-x)`, `)(`, `x(`) và vector hóa các toán tử `^`, `*`, `/` thành `.^`, `.*`, `./`.
- Bọc đầu ra thành `@(x) raw_f(x) + 0.*x` để các biểu thức hằng số (ví dụ `'5'`) luôn trả về mảng cùng kích thước với vector đầu vào `x`.

Mọi hàm giải thuật đều kiểm tra tính hữu hạn (`isfinite`), điều kiện biên ($a < b$, $"tol" > 0$, $N$ nguyên dương phù hợp phương pháp, mốc $x$ tăng ngặt không trùng lặp) và phát sinh thông báo tiếng Việt cụ thể khi đầu vào không hợp lệ.

== Luồng thao tác trên 6 thẻ chức năng
+ *Thẻ 1 – Tìm Nghiệm:* Chọn bài toán mẫu hoặc nhập $f(x)$, $phi.alt(x)$, $[a, b]$, sai số và phương pháp; quan sát đồ thị $f(x)$ (cùng tiếp tuyến Newton) ở giữa, đồ thị hội tụ sai số thang logarit bên phải và bảng lịch sử lặp ở dưới; hỗ trợ xuất ảnh PNG 300 DPI và bảng CSV.
+ *Thẻ 2 – Nội Suy:* Nhập trực tiếp dãy $(x, y)$ hoặc nạp tệp CSV từ `sample_data/`; chọn Newton, Lagrange hoặc chế độ so sánh với Spline bậc ba; xem đa thức thu gọn và bảng tỷ hiệu hoặc trọng số Barycentric.
+ *Thẻ 3 – Hồi Quy:* Nạp dữ liệu thực nghiệm, chọn một mô hình cụ thể hoặc chế độ tự động xếp hạng theo $R^2$; hiển thị đường cong hồi quy, điểm dự đoán và bảng sai lệch từng điểm $|e_i|$.
+ *Thẻ 4 – Đạo Hàm:* Chuyển đổi linh hoạt giữa đầu vào hàm số $f(x)$ và dữ liệu rời rạc $(x, y)$; chọn bậc sai số $O(h)$ hoặc $O(h^2)$ và đối chiếu Tiến, Lùi, Trung tâm cùng tiếp tuyến tại $x_0$.
+ *Thẻ 5 – Tích Phân:* Tính tích phân xác định từ hàm số hoặc bảng đo rời rạc; đối chiếu Hình thang, Simpson $1/3$, Simpson $3/8$ khi $N$ thỏa mãn điều kiện chia hết; tô miền diện tích và liệt kê bảng trọng số $w_i$.
+ *Thẻ 6 – Giới Thiệu Nhóm:* Nạp tự động `group_config.json` (có cấu trúc dự phòng nội bộ nếu thiếu tệp), hiển thị biểu trưng Trường ĐH Khoa học Tự nhiên (`assets/logo_hcmus.png`), thông tin môn học, giảng viên hướng dẫn, bảng thành viên cho phép chỉnh sửa trực tiếp, kiểm tra tổng tỷ lệ đóng góp bằng $100\%$ (`>= 0`, hữu hạn) và xuất bảng ra tệp CSV.

// =========================================================================
// CHƯƠNG 4
// =========================================================================
= Kết quả thực nghiệm và kiểm thử

== Kết quả giao diện thực tế trên MATLAB R2026a
Toàn bộ 6 thẻ giao diện được kiểm chạy và xuất trực tiếp từ `AppPhuongPhapTinh` trên MATLAB R2026a ở chế độ Light Theme. Các hình từ @fig-tab1 đến @fig-tab6 minh họa kết quả hiển thị thực tế của từng chức năng.

#figure(
  image("/screenshots/tab1_nghiem.png", width: 96%),
  caption: [Giao diện Thẻ 1 (Tìm Nghiệm): So sánh bốn phương pháp giải $x^3 - 2x - 5 = 0$ trên $[2, 3]$ và đồ thị hội tụ logarit.],
) <fig-tab1>

#figure(
  image("/screenshots/tab2_noisuy.png", width: 96%),
  caption: [Giao diện Thẻ 2 (Nội Suy): Đa thức nội suy Newton bậc 3, bảng tỷ hiệu và điểm dự đoán tại $x_0 = 2.5$.],
) <fig-tab2>

#figure(
  image("/screenshots/tab3_hoiquy.png", width: 96%),
  caption: [Giao diện Thẻ 3 (Hồi Quy): So sánh bốn mô hình hồi quy và lựa chọn mô hình tuyến tính có $R^2 = 0.99974$.],
) <fig-tab3>

#figure(
  image("/screenshots/tab4_daoham.png", width: 96%),
  caption: [Giao diện Thẻ 4 (Đạo Hàm): Đối chiếu sai phân Tiến, Lùi, Trung tâm $O(h^2)$ tại $x_0 = 1$ kèm tiếp tuyến minh họa.],
) <fig-tab4>

#figure(
  image("/screenshots/tab5_tichphan.png", width: 96%),
  caption: [Giao diện Thẻ 5 (Tích Phân): So sánh Hình thang, Simpson $1/3$ và Simpson $3/8$ cho $integral_0^pi (sin x + x^2) dif x$ với $N = 12$.],
) <fig-tab5>

#figure(
  image("/screenshots/tab6_gioithieu.png", width: 96%),
  caption: [Giao diện Thẻ 6 (Giới Thiệu Nhóm): Thông tin học phần, logo HCMUS và bảng phân công cá nhân đọc từ `group_config.json`.],
) <fig-tab6>

== Kiểm thử tự động và đối chiếu nghiệm giải tích
Hai bộ kiểm thử `tests/ci_octave_verify.m` (đối chiếu các ca nghiệm chuẩn cùng 77 trường hợp kiểm thử biên chạy trên cả GNU Octave và MATLAB) và `tests/run_all_tests.m` (kiểm tra khởi tạo `AppPhuongPhapTinh`, ánh xạ đầy đủ đồ thị trên cả 6 trục tọa độ, chế độ Light Theme, đóng gói `AppPhuongPhapTinh_Designer.mlapp` và thực thi callback trực tiếp trên tệp `.mlapp`) đều hoàn tất với toàn bộ ca đạt chuẩn. @tbl-verify trình bày đối chiếu giữa giá trị giải tích chuẩn và kết quả tính toán từ phần mềm trên các ca đại diện.

#figure(
  nice-table(
    columns: (1.1fr, 1.8fr, 0.9fr, 1.15fr, 0.65fr),
    align: (left, left, right, right, right),
    table.header([*Nhóm thuật toán*], [*Bài toán kiểm thử*], [*Giá trị chuẩn*], [*Kết quả MATLAB*], [*Sai lệch*]),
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
  caption: [Tổng hợp đối chiếu kết quả tính toán với nghiệm giải tích trên các ca kiểm thử chuẩn.],
) <tbl-verify>

Ngoài các ca nghiệm đúng, bộ kiểm thử còn xác nhận xử lý đúng các trường hợp biên: từ chối hội tụ giả tại điểm kỳ dị $1/(x - 1.5)$ trên cả $[1, 2]$ và $[1, 2.1]$; từ chối mốc $x$ trùng lặp trong nội suy, đạo hàm và tích phân dữ liệu; trả về $R^2 = 1$ với dữ liệu $y$ hằng số; phát hiện sai tham số $N$ không nguyên, âm, lẻ (Simpson $1/3$) hoặc không chia hết cho $3$ (Simpson $3/8$).

// =========================================================================
// CHƯƠNG 5
// =========================================================================
= Hạn chế và hướng khắc phục

Trong quá trình phân tích giải thuật và kiểm thử trường hợp biên, một số hạn chế cố hữu của các phương pháp số cổ điển đã được ghi nhận cùng hướng xử lý cụ thể:

+ *Nghiệm bội chẵn và nhiều nghiệm trong khoảng $[a, b]$:* Phương pháp Chia đôi dựa trên đổi dấu $f(a)f(b) < 0$ không phát hiện được nghiệm bội chẵn (nơi đồ thị tiếp xúc trục hoành mà không đổi dấu), đồng thời chỉ trả về khoảng đổi dấu đầu tiên khi có nhiều nghiệm. *Hướng khắc phục:* Tách khoảng bằng cực trị đạo hàm $f'(x) = 0$ hoặc kết hợp phương pháp Newton có giảm bậc đa thức để tìm toàn bộ nghiệm thực.
+ *Hiện tượng dao động Runge ở nội suy bậc cao:* Khi số điểm mốc cách đều tăng lớn ($n >= 9$), đa thức nội suy bậc $n - 1$ có thể dao động mạnh ở hai đầu khoảng dù đi qua chính xác mọi điểm dữ liệu. *Hướng khắc phục:* Ứng dụng đã phát cảnh báo khi $n >= 9$ và cung cấp chế độ đối chiếu với Spline bậc ba; có thể mở rộng thêm tùy chọn phân bố nút Chebyshev hoặc nội suy từng khúc Hermite.
+ *Sai lệch tối ưu khi tuyến tính hóa hồi quy phi tuyến:* Phép biến đổi logarit $ln(y)$ biến đổi trọng số sai số theo tỷ lệ tương đối thay vì cực tiểu hóa trực tiếp tổng bình phương sai lệch trên $y$ gốc. *Hướng khắc phục:* Các hàm hồi quy hiện đã tính $R^2$ và RMSE trên $y$ gốc để đánh giá trung thực; bước phát triển tiếp theo là bổ sung bộ giải bình phương cực tiểu phi tuyến Gauss–Newton hoặc Levenberg–Marquardt.
+ *Sai số triệt tiêu dấu chấm động khi bước $h$ quá nhỏ:* Trong đạo hàm số học, giảm $h$ quá nhỏ (ví dụ $h < 10^(-8)$) làm tăng sai số làm tròn dạng $O(epsilon_"mach" / h)$ do trừ hai giá trị gần bằng nhau trong chuẩn IEEE-754 `double`. *Hướng khắc phục:* Ứng dụng cung cấp công thức sai phân trung tâm $O(h^4)$ để đạt độ chính xác cao ở bước $h$ vừa phải ($10^(-4)$ đến $10^(-2)$), hạn chế vùng mất chữ số có nghĩa.
+ *Ràng buộc số khoảng chia và kỳ dị biên trong Newton–Cotes:* Simpson $1/3$ và $3/8$ yêu cầu lưới đều cùng tính chia hết của $N$, đồng thời cả ba quy tắc Newton–Cotes đóng đều đánh giá hàm trực tiếp tại hai cận $a, b$ nên không tính được nếu hàm bị gián đoạn ở đầu mút. *Hướng khắc phục:* Kiểm tra chặt tính chia hết và hữu hạn tại mọi nút chia trước khi tính; có thể mở rộng thêm cầu phương Gauss–Legendre (mở hai đầu mút) và tích phân thích nghi Simpson.

// =========================================================================
// CHƯƠNG 6
// =========================================================================
= Quản lý mã nguồn bằng Git và GitHub

Mã nguồn của đồ án được lưu trữ và theo dõi phiên bản trên GitHub tại địa chỉ:
#align(center)[#link(cfg.repo_url)[#raw(cfg.repo_url)]]

Quy trình làm việc và kiểm soát chất lượng mã nguồn gồm ba thành phần:
+ *Cấu trúc tệp và loại trừ tệp tạm:* Tệp `.gitignore` loại trừ các tệp tự lưu của MATLAB (`*.asv`, `*.m~`, `*.autosave`), thư mục sản phẩm đóng gói (`dist/`) và tệp hệ thống (`.DS_Store`, `__pycache__/`), giữ lịch sử kho lưu trữ gọn gàng.
+ *Phát triển theo nhánh chức năng:* Mỗi nhóm thuật toán và thẻ giao diện được tách theo từng nhánh `feat/*` độc lập trước khi hợp nhất vào nhánh chính `main`, giúp dễ đối chiếu thay đổi khi bảo trì từng module trong `algorithms/`.
+ *Kiểm thử tự động trên GitHub Actions (CI):* Tệp cấu hình `.github/workflows/ci_verify.yml` tự động kích hoạt mỗi khi đẩy mã lên `main` hoặc `feat/**`, cài đặt GNU Octave trên môi trường Ubuntu và chạy `octave --no-gui --quiet tests/ci_octave_verify.m` để bảo đảm toàn bộ 20 hàm trong `algorithms/` luôn vượt qua 77 kiểm tra trường hợp biên cùng các ca đối chiếu hàm chuẩn.

// =========================================================================
// CHƯƠNG 7
// =========================================================================
= Phân công thực hiện và tổng kết

== Bảng phân công nhiệm vụ và tỷ lệ đóng góp
Đồ án được thực hiện theo hình thức cá nhân; dữ liệu phân công dưới đây được đọc trực tiếp từ tệp cấu hình `group_config.json` dùng chung với Thẻ 6 của ứng dụng (@tbl-team).

#figure(
  nice-table(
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
  caption: [Bảng phân công thực hiện và tỷ lệ đóng góp đọc từ `group_config.json`.],
) <tbl-team>

== Tự đánh giá mức độ hoàn thành theo tiêu chí
@tbl-self-eval-report và @tbl-self-eval-app tổng hợp mức độ hoàn thiện của từng hạng mục trong phần báo cáo (chiếm $30\%$ trọng số học phần) và phần ứng dụng (chiếm $70\%$ trọng số học phần), đối chiếu trực tiếp với mã nguồn, giao diện thực tế và kết quả kiểm thử tự động.

#let compact-table(..args) = {
  set text(size: 9.2pt)
  set par(justify: false, leading: 0.52em)
  table(
    inset: (x: 5pt, y: 3.3pt),
    stroke: 0.45pt + rgb("#94a3b8"),
    fill: (_, row) => if row == 0 { rgb("#e8eef7") } else if calc.odd(row) { rgb("#f8fafc") } else { white },
    ..args,
  )
}

#figure(
  compact-table(
    columns: (auto, 2.25fr, 1.85fr, auto, auto),
    align: (center, left, left, right, right),
    table.header([*TT*], [*Hạng mục báo cáo*], [*Vị trí trình bày*], [*Tối đa*], [*Tự đánh giá*]),
    [1], [Trang bìa, giới thiệu đề tài, thông tin tác giả], [Trang bìa, Chương 1 và @tbl-team], [1.0], [1.0],
    [2], [Minh họa thuật toán cho từng phương pháp], [Chương 2 (đầy đủ công thức & bước xử lý)], [2.5], [2.5],
    [3], [Mô tả kiến trúc và hoạt động của ứng dụng], [Chương 3 (phân tầng, parser, 6 thẻ UI)], [1.5], [1.5],
    [4], [Minh họa kết quả và ca kiểm thử từng phương pháp], [Chương 4 (@fig-tab1 – @fig-tab6, @tbl-verify)], [2.0], [2.0],
    [5], [Phân tích hạn chế và đề xuất hướng khắc phục], [Chương 5 (5 nhóm hạn chế & giải pháp)], [1.0], [1.0],
    [6], [Quản lý mã nguồn và kiểm thử tự động trên GitHub], [Chương 6 (repo GitHub + Actions CI)], [1.0], [1.0],
    [7], [Phân công, tỷ lệ 100% và tự đánh giá hoàn thành], [Chương 7 (@tbl-team – @tbl-self-eval-app)], [1.0], [1.0],
    table.cell(colspan: 3, align: right)[*Tổng điểm phần báo cáo (trọng số 30%)*],
    [*10.0*], [*10.0*],
  ),
  caption: [Bảng tự đánh giá mức độ hoàn thành các hạng mục phần báo cáo.],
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
    [8], [Tìm nghiệm bằng phương pháp Lặp đơn], [`algorithms/pp_lap.m` (thủ công & tự động)], [0.4], [0.4],
    [9], [Tìm nghiệm bằng phương pháp Newton], [`algorithms/pp_newton.m` (+ `pp_daycung.m`)], [0.4], [0.4],
    [10], [Vẽ đồ thị hàm số cần tìm nghiệm], [`RootAxes` kèm tiếp tuyến & đồ thị hội tụ log], [0.4], [0.4],
    [11], [Tìm đa thức nội suy Newton], [`algorithms/noisuy_newton.m` (bảng tỷ hiệu)], [0.4], [0.4],
    [12], [Dự đoán giá trị bằng nội suy Newton], [Lượng giá $P(x_0)$ qua sơ đồ Horner], [0.4], [0.4],
    [13], [Tìm đa thức nội suy Lagrange], [`algorithms/noisuy_lagrange.m` (Barycentric)], [0.4], [0.4],
    [14], [Dự đoán giá trị bằng nội suy Lagrange], [Lượng giá $P(x_0)$ ổn định tại mốc trùng], [0.4], [0.4],
    [15], [Tìm và vẽ hồi quy tuyến tính], [`algorithms/hoiquy_tuyentinh.m`, `RegAxes`], [0.4], [0.4],
    [16], [Tìm và vẽ hồi quy hàm lũy thừa ($a x^b$)], [`algorithms/hoiquy_hammu.m`, `RegAxes`], [0.4], [0.4],
    [17], [Tìm và vẽ hồi quy hàm mũ $e$ ($a e^(b x)$)], [`algorithms/hoiquy_mue.m` (+ `hoiquy_logarit.m`)], [0.4], [0.4],
    [18], [Tính đạo hàm từ dữ liệu rời rạc $(x, y)$], [Chế độ `'data'` trong `daoham_*.m`], [0.4], [0.4],
    [19], [Tính đạo hàm từ hàm số $f(x)$], [Chế độ `'func'` với bước lưới $h$], [0.4], [0.4],
    [20], [Chuyển đổi xấp xỉ Tiến, Lùi, Trung tâm], [`daoham_tien`, `daoham_lui`, `daoham_trungtam`], [0.4], [0.4],
    [21], [Tính tích phân Hình thang từ dữ liệu $(x, y)$], [`tichphan_hinhthang.m` (lưới đều & không đều)], [0.4], [0.4],
    [22], [Tính tích phân Hình thang từ hàm số $f(x)$], [`tichphan_hinhthang.m` chế độ `'func'`], [0.4], [0.4],
    [23], [Tính tích phân bằng Simpson $1/3$], [`algorithms/tichphan_simpson13.m` ($N$ chẵn)], [0.4], [0.4],
    [24], [Tính tích phân bằng Simpson $3/8$], [`algorithms/tichphan_simpson38.m` ($3 divides N$)], [0.4], [0.4],
    [25], [Tổ chức hàm độc lập cho từng phương pháp], [20 tệp module tách biệt trong `algorithms/`], [0.4], [0.4],
    table.cell(colspan: 3, align: right)[*Tổng điểm phần ứng dụng (trọng số 70%)*],
    [*10.0*], [*10.0*],
  ),
  caption: [Bảng tự đánh giá mức độ hoàn thành các hạng mục phần ứng dụng.],
) <tbl-self-eval-app>

== Tổng kết và hướng phát triển
Ứng dụng đã hoàn thiện đầy đủ năm nhóm bài toán Phương pháp tính cùng thẻ giới thiệu thông tin học phần trên cả mã nguồn `.m` (`AppPhuongPhapTinh.m`) và gói nhị phân App Designer (`AppPhuongPhapTinh_Designer.mlapp`), hoạt động ổn định trên MATLAB R2026a ở chế độ Light Theme. Các thuật toán được tách module độc lập, vượt qua toàn bộ 77 kiểm tra biên cùng các ca đối chiếu tự động trên GNU Octave và MATLAB, đồng thời khắc phục các trường hợp biên như biểu thức hằng số, sai số biên độ nhỏ, điểm kỳ dị tiệm cận đứng và kiểm tra tính tăng ngặt của dữ liệu rời rạc.

Trong thời gian tới, phần mềm có thể mở rộng thêm bài toán giải hệ phương trình tuyến tính (Gauss, phân rã LU, lặp Jacobi/Gauss–Seidel), giải phương trình vi phân thường (Euler, Runge–Kutta bậc 4) và cầu phương Gauss–Legendre để hoàn thiện bộ công cụ tính toán số phục vụ các học phần chuyên ngành Điện tử – Viễn thông.
