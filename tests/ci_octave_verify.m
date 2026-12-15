% CI_OCTAVE_VERIFY Bo kiem thu tu dong cac module giai thuat (tuong thich MATLAB & GNU Octave)
projDir = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(projDir, 'algorithms'));

fprintf('=== CHAY KIEM THU TU DONG CAC MODULE PHUONG PHAP TINH ===\n');

% -------------------------------------------------------------------------
% 1. Parsers & Helpers
% -------------------------------------------------------------------------
[fh_const, ~] = parse_math_func('5');
y_const_vec = fh_const([1, 2, 3, 4]);
assert(isequal(size(y_const_vec), [1, 4]) && all(y_const_vec == 5), ...
    'parse_math_func(''5'') phai tra ve mang cung kich thuoc voi x.');
y_const_mat = fh_const([1, 2; 3, 4]);
assert(isequal(size(y_const_mat), [2, 2]) && all(y_const_mat(:) == 5), ...
    'parse_math_func(''5'') phai giu nguyen kich thuoc ma tran dau vao.');

[fh_exp, ~] = parse_math_func('2e^(-x) + pi');
x_samp = [0, 1, 2];
assert(max(abs(fh_exp(x_samp) - (2 * exp(-x_samp) + pi))) < 1e-12, ...
    'parse_math_func phai ho tro 2e^(-x) va hang so pi.');

[fh_eq, ~] = parse_math_func('x^2 = 4');
assert(abs(fh_eq(2)) < 1e-12 && abs(fh_eq(3) - 5) < 1e-12, ...
    'parse_math_func phai chuyen VT = VP thanh (VT) - (VP).');

vec_parsed = parse_num_vector('0:0.5:2', 'x');
assert(isequal(vec_parsed, [0, 0.5, 1, 1.5, 2]), 'parse_num_vector sai voi dai so.');

pstr = poly_to_str([1, 0, -2, 5], 'x', 6);
assert(~isempty(strfind(pstr, 'x^3')) && ~isempty(strfind(pstr, '5')), ...
    'poly_to_str dinh dang da thuc khong dung.');

% -------------------------------------------------------------------------
% 2. Tim nghiem: Chia doi, Lap don, Newton-Raphson, Day cung
% -------------------------------------------------------------------------
exact_root = 2.094551481542327; % x^3 - 2*x - 5 = 0

r1 = pp_chiadoi('x^3 - 2*x - 5', 2, 3, 1e-7);
assert(r1.converged && abs(r1.root - exact_root) < 1e-6, 'Loi pp_chiadoi co ban.');

% Scaled tiny residual: '1e-18*(x - 2.5)' tren [1, 3.2] phai hoi tu ve 2.5 tren ca 4 phuong phap
r1_small = pp_chiadoi('1e-18*(x - 2.5)', 1, 3.2, 1e-6);
r2_small = pp_lap('1e-18*(x - 2.5)', 1, 3.2, 1e-6);
r3_small = pp_newton('1e-18*(x - 2.5)', 1, 3.2, 1e-6);
r4_small = pp_daycung('1e-18*(x - 2.5)', 1, 3.2, 1e-6);
assert(r1_small.converged && abs(r1_small.root - 2.5) < 1e-5, ...
    'pp_chiadoi dung som sai voi ham co bien do nho 1e-18*(x - 2.5).');
assert(r2_small.converged && abs(r2_small.root - 2.5) < 1e-5, ...
    'pp_lap dung som sai voi ham co bien do nho 1e-18*(x - 2.5).');
assert(r3_small.converged && abs(r3_small.root - 2.5) < 1e-5, ...
    'pp_newton dung som sai voi ham co bien do nho 1e-18*(x - 2.5).');
assert(r4_small.converged && abs(r4_small.root - 2.5) < 1e-5, ...
    'pp_daycung dung som sai voi ham co bien do nho 1e-18*(x - 2.5).');

% Bai toan Diode mach dien mac dinh trong app: phai hoi tu chinh xac tren ca 4 phuong phap
diode_expr = '1e-12*(exp(x/0.026) - 1) + (x - 5)/1000';
diode_ref = 0.577459484;
rd1 = pp_chiadoi(diode_expr, 0.5, 0.75, 1e-7);
rd2 = pp_lap(diode_expr, 0.5, 0.75, 1e-7);
rd3 = pp_newton(diode_expr, 0.5, 0.75, 1e-7);
rd4 = pp_daycung(diode_expr, 0.5, 0.75, 1e-7);
assert(rd1.converged && abs(rd1.root - diode_ref) < 1e-5, 'Loi bai toan Diode tren pp_chiadoi.');
assert(rd2.converged && abs(rd2.root - diode_ref) < 1e-5, 'Loi bai toan Diode tren pp_lap (auto).');
assert(rd3.converged && abs(rd3.root - diode_ref) < 1e-5, 'Loi bai toan Diode tren pp_newton.');
assert(rd4.converged && abs(rd4.root - diode_ref) < 1e-5, 'Loi bai toan Diode tren pp_daycung.');

% Pole-bracketing rejection: 1/(x - 1.5) va 1e-5/(x - 1.5) doi dau qua diem ky di x = 1.5
pole_rejected = false;
try
    r_pole1 = pp_chiadoi('1/(x - 1.5)', 1, 2, 1e-6);
    pole_rejected = ~r_pole1.converged;
catch
    pole_rejected = true;
end
assert(pole_rejected, 'pp_chiadoi phai tu choi hoi tu gia tai diem ky di 1/(x - 1.5) tren [1, 2].');

pole_asym_rejected = false;
try
    r_pole2 = pp_chiadoi('1/(x - 1.5)', 1, 2.1, 1e-6);
    pole_asym_rejected = ~r_pole2.converged;
catch
    pole_asym_rejected = true;
end
assert(pole_asym_rejected, 'pp_chiadoi phai tu choi hoi tu gia tai diem ky di 1/(x - 1.5) tren [1, 2.1].');

r_pole_scaled = pp_chiadoi('1e-5/(x - 1.5)', 1, 2.0001, 1e-6);
assert(~r_pole_scaled.converged, ...
    'pp_chiadoi phai dat converged == false voi cuc ty le nho 1e-5/(x - 1.5) tren [1, 2.0001].');

% Lap don: thu cong va tu dong tao phi(x)
r2_man = pp_lap('x^3 - 2*x - 5', 2, 3, 1e-7, 1000, '(2*x + 5)^(1/3)');
r2_auto = pp_lap('x^3 - 2*x - 5', 2, 3, 1e-7);
assert(r2_man.converged && abs(r2_man.root - exact_root) < 1e-6, 'Loi pp_lap thu cong.');
assert(r2_auto.converged && abs(r2_auto.root - exact_root) < 1e-6, 'Loi pp_lap tu dong.');

% Newton-Raphson & Day cung
r3 = pp_newton('x^3 - 2*x - 5', 2, 3, 1e-9);
assert(r3.converged && abs(r3.root - exact_root) < 1e-8, 'Loi pp_newton.');

r3_ovr = pp_newton('x^3 - 2*x - 5', 2, 3, 1e-9, 500, 2.5);
assert(r3_ovr.converged && abs(r3_ovr.root - exact_root) < 1e-8, 'Loi pp_newton voi x0_override.');

r4 = pp_daycung('x^3 - 2*x - 5', 2, 3, 1e-8);
assert(r4.converged && abs(r4.root - exact_root) < 1e-7, 'Loi pp_daycung.');

% -------------------------------------------------------------------------
% 3. Noi suy: Newton & Lagrange
% -------------------------------------------------------------------------
xn = [0, 1, 2, 4];
yn = [2, 3, 10, 66]; % x^3 + 2
nsN = noisuy_newton(xn, yn, 2.5);
nsL = noisuy_lagrange(xn, yn, 2.5);
assert(max(abs(nsN.poly_coeffs - [1, 0, 0, 2])) < 1e-10, 'Sai he so da thuc noisuy_newton.');
assert(max(abs(nsL.poly_coeffs - [1, 0, 0, 2])) < 1e-10, 'Sai he so da thuc noisuy_lagrange.');
assert(max(abs(nsN.poly_coeffs - nsL.poly_coeffs)) < 1e-10, 'Newton va Lagrange phai trung he so.');
assert(abs(nsN.y0 - 17.625) < 1e-10 && abs(nsL.y0 - 17.625) < 1e-10, 'Sai gia tri noi suy tai x0 = 2.5.');

nsL_hit = noisuy_lagrange(xn, yn, 2);
assert(nsL_hit.y0 == 10, 'noisuy_lagrange phai tra ve dung y_i khi x0 trung moc noi suy.');

xr_runge = linspace(-1, 1, 10);
nsN_runge = noisuy_newton(xr_runge, 1 ./ (1 + 25 * xr_runge.^2), 0.5);
nsL_runge = noisuy_lagrange(xr_runge, 1 ./ (1 + 25 * xr_runge.^2), 0.5);
assert(~isempty(nsN_runge.warning) && ~isempty(nsL_runge.warning), ...
    'Noi suy bac cao (n >= 9) phai co canh bao Runge.');

% -------------------------------------------------------------------------
% 4. Hoi quy: Tuyen tinh, Ham mu, Mu e, Logarit
% -------------------------------------------------------------------------
xr = [1, 2, 3, 4, 5];
hq1 = hoiquy_tuyentinh(xr, 3*xr + 2, 6);
hq2 = hoiquy_hammu(xr, 2.5*(xr.^2), 6);
hq3 = hoiquy_mue(xr, 3*exp(0.5*xr), 6);
hq4 = hoiquy_logarit([1, 2, 4, 8], 5 + 2*log([1, 2, 4, 8]), exp(2));
assert(abs(hq1.a - 3) < 1e-10 && abs(hq1.b - 2) < 1e-10 && abs(hq1.y_pred - 20) < 1e-10, 'Loi hoiquy_tuyentinh.');
assert(abs(hq2.a - 2.5) < 1e-9 && abs(hq2.b - 2) < 1e-9 && abs(hq2.y_pred - 90) < 1e-8, 'Loi hoiquy_hammu.');
assert(abs(hq3.a - 3) < 1e-8 && abs(hq3.b - 0.5) < 1e-9 && abs(hq3.y_pred - 3*exp(3)) < 1e-7, 'Loi hoiquy_mue.');
assert(abs(hq4.a - 5) < 1e-9 && abs(hq4.b - 2) < 1e-9 && abs(hq4.y_pred - 9) < 1e-8, 'Loi hoiquy_logarit.');

% Hang so y -> R^2 == 1
yc = [5, 5, 5, 5, 5];
hq1_c = hoiquy_tuyentinh(xr, yc, 6);
hq2_c = hoiquy_hammu(xr, yc, 6);
hq3_c = hoiquy_mue(xr, yc, 6);
hq4_c = hoiquy_logarit(xr, yc, 6);
assert(abs(hq1_c.r2 - 1) < 1e-12 && abs(hq2_c.r2 - 1) < 1e-12 && ...
       abs(hq3_c.r2 - 1) < 1e-12 && abs(hq4_c.r2 - 1) < 1e-12, ...
    'Hoi quy du lieu hang so y phai dat R^2 = 1.');

% -------------------------------------------------------------------------
% 5. Dao ham: Tien, Lui, Trung tam ('func' & 'data')
% -------------------------------------------------------------------------
df_exact_exp = exp(1.0);
dh_f_o1 = daoham_tien('func', 'exp(x)', 0.05, 1.0, 'O(h)');
dh_f_o2 = daoham_tien('func', 'exp(x)', 0.05, 1.0, 'O(h^2)');
assert(abs(dh_f_o2.df - df_exact_exp) < abs(dh_f_o1.df - df_exact_exp), ...
    'daoham_tien O(h^2) phai chinh xac hon O(h).');

dh_b_o1 = daoham_lui('func', 'exp(x)', 0.05, 1.0, 'O(h)');
dh_b_o2 = daoham_lui('func', 'exp(x)', 0.05, 1.0, 'O(h^2)');
assert(abs(dh_b_o2.df - df_exact_exp) < abs(dh_b_o1.df - df_exact_exp), ...
    'daoham_lui O(h^2) phai chinh xac hon O(h).');

dh_c_o2 = daoham_trungtam('func', 'exp(x)', 0.1, 1.0, 'O(h^2)');
dh_c_o4 = daoham_trungtam('func', 'exp(x)', 0.1, 1.0, 'O(h^4)');
assert(abs(dh_c_o4.df - df_exact_exp) < abs(dh_c_o2.df - df_exact_exp), ...
    'daoham_trungtam O(h^4) phai chinh xac hon O(h^2).');
assert(~isempty(strfind(dh_c_o2.method, 'O(h^2)')) && ~isempty(strfind(dh_c_o4.method, 'O(h^4)')), ...
    'daoham_trungtam.method (func) phai phan anh dung bac sai so.');

xd = 0:0.1:1;
yd2 = xd.^2;
yd3 = xd.^3;
dh_d_f = daoham_tien('data', xd, yd2, 0.5, 'O(h^2)');
dh_d_b = daoham_lui('data', xd, yd2, 0.5, 'O(h^2)');
dh_d_c2 = daoham_trungtam('data', xd, yd2, 0.5, 'O(h^2)');
dh_d_c4 = daoham_trungtam('data', xd, yd3, 0.5, 'O(h^4)');
assert(abs(dh_d_f.df - 1.0) < 1e-10 && abs(dh_d_b.df - 1.0) < 1e-10 && abs(dh_d_c2.df - 1.0) < 1e-10, ...
    'Dao ham du lieu O(h^2) tren x^2 phai chinh xac.');
assert(abs(dh_d_c4.df - 3*(0.5^2)) < 1e-10, ...
    'daoham_trungtam O(h^4) tren du lieu x^3 phai chinh xac.');
assert(~isempty(strfind(dh_d_c4.method, 'O(h^4)')), ...
    'daoham_trungtam.method phai ghi nhan O(h^4) khi dung stencil 5 diem.');

dh_d_c_near_edge = daoham_trungtam('data', xd, yd2, 0.1, 'O(h^4)');
assert(abs(dh_d_c_near_edge.df - 0.2) < 1e-10, ...
    'daoham_trungtam tai moc gan bien (x0 = 0.1) phai ha xuong O(h^2) hop le.');
assert(~isempty(strfind(dh_d_c_near_edge.method, 'O(h^2)')) && isempty(strfind(dh_d_c_near_edge.method, 'O(h^4)')), ...
    'daoham_trungtam.method tai moc gan bien khong duoc bao sai la O(h^4).');

% Fallback luoi khong deu
x_nu = [0, 0.2, 0.7, 1.0];
y_nu = x_nu.^2;
dh_nu_f = daoham_tien('data', x_nu, y_nu, 0.4, 'O(h^2)');
dh_nu_c = daoham_trungtam('data', x_nu, y_nu, 0.4, 'O(h^4)');
assert(abs(dh_nu_f.df - 0.8) < 1e-10 && abs(dh_nu_c.df - 0.8) < 1e-10, ...
    'Dao ham fallback da thuc noi suy tren luoi khong deu phai dung voi x^2.');
assert(isempty(strfind(dh_nu_c.method, 'O(h^4)')), ...
    'daoham_trungtam.method trong fallback noi suy khong duoc bao O(h^4).');

% Luoi khong deu voi x dich chuyen lon (1000..1001) tranh suy bien Vandermonde
x_big = 1000 + [0, 0.12, 0.27, 0.41, 0.59, 0.73, 0.88, 1.0];
dh_big = daoham_trungtam('data', x_big, sin(x_big), 1000.5, 'O(h^2)');
assert(abs(dh_big.df - cos(1000.5)) < 1e-5, ...
    'daoham_trungtam luoi khong deu tai x lon (1000..1001) phai khop cos(1000.5).');

% -------------------------------------------------------------------------
% 6. Tich phan: Hinh thang, Simpson 1/3, Simpson 3/8 ('func' & 'data')
% -------------------------------------------------------------------------
tp_ht_d = tichphan_hinhthang('data', [0, 0.3, 1.0], [1, 1.6, 3.0]);
assert(abs(tp_ht_d.I - 2.0) < 1e-10, 'Loi tichphan_hinhthang (data khong deu).');
tp_ht_f = tichphan_hinhthang('func', 'x^3', 0, 2, 200);
assert(abs(tp_ht_f.I - 4.0) < 1e-3, 'Loi tichphan_hinhthang (func).');

xs13 = 0:0.5:2;
tp_s13_d = tichphan_simpson13('data', xs13, xs13.^3);
tp_s13_f = tichphan_simpson13('func', 'x^3', 0, 2, 4);
assert(abs(tp_s13_d.I - 4.0) < 1e-12 && abs(tp_s13_f.I - 4.0) < 1e-12, ...
    'Loi tichphan_simpson13.');

xs38 = linspace(0, 2, 4);
tp_s38_d = tichphan_simpson38('data', xs38, xs38.^3);
tp_s38_f = tichphan_simpson38('func', 'x^3', 0, 2, 3);
assert(abs(tp_s38_d.I - 4.0) < 1e-12 && abs(tp_s38_f.I - 4.0) < 1e-12, ...
    'Loi tichphan_simpson38.');

% -------------------------------------------------------------------------
% 7. Giai thich tung buoc (khong emoji, khong rong)
% -------------------------------------------------------------------------
exp_domains = {
    'root', r1;
    'interp', nsN;
    'reg', hq1;
    'diff', dh_c_o2;
    'int', tp_s13_f
};
if exist('OCTAVE_VERSION', 'builtin')
    emoji_play = char([226 150 182]);
    emoji_check = char([226 156 148]);
    emoji_bolt = char([226 154 161]);
else
    emoji_play = char(9654);
    emoji_check = char(10004);
    emoji_bolt = char(9889);
end
for i = 1:size(exp_domains, 1)
    lines = giai_thich_tung_buoc(exp_domains{i, 1}, exp_domains{i, 2});
    assert(iscell(lines) && ~isempty(lines), 'giai_thich_tung_buoc phai tra ve cell khong rong.');
    joined = strjoin(lines, '\n');
    assert(isempty(strfind(joined, emoji_play)) && isempty(strfind(joined, emoji_check)) && ...
           isempty(strfind(joined, emoji_bolt)), ...
        'giai_thich_tung_buoc khong duoc chua emoji trang tri.');
end

% -------------------------------------------------------------------------
% 8. Kiem tra tu choi dau vao khong hop le (Boundary & Validation Cases)
% -------------------------------------------------------------------------
error_cases = {
    @() parse_math_func(''), 'parse_math_func rong';
    @() parse_num_vector('', 'x'), 'parse_num_vector rong';
    @() pp_chiadoi('x - 1', 3, 2, 1e-6), 'pp_chiadoi a >= b';
    @() pp_chiadoi('x - 1', 0, 2, 0), 'pp_chiadoi tol <= 0';
    @() pp_chiadoi('x - 1', 0, 2, NaN), 'pp_chiadoi tol NaN';
    @() pp_lap('x^3 - 2*x - 5', 3, 2, 1e-6), 'pp_lap a >= b';
    @() pp_lap('x^3 - 2*x - 5', 2, 3, -1e-5), 'pp_lap tol <= 0';
    @() pp_lap('x^3 - 2*x - 5', 2, 3, NaN), 'pp_lap tol NaN';
    @() pp_newton('x^3 - 2*x - 5', 3, 2, 1e-6), 'pp_newton a >= b';
    @() pp_newton('x^3 - 2*x - 5', 2, 3, 0), 'pp_newton tol <= 0';
    @() pp_newton('x^3 - 2*x - 5', 2, 3, NaN), 'pp_newton tol NaN';
    @() pp_newton('x^2 + 1', -1, 1, 1e-6, 50, 0), 'pp_newton df = 0';
    @() pp_daycung('x^3 - 2*x - 5', 3, 2, 1e-6), 'pp_daycung a >= b';
    @() pp_daycung('x^3 - 2*x - 5', 2, 3, -1e-6), 'pp_daycung tol <= 0';
    @() pp_daycung('x^3 - 2*x - 5', 2, 3, NaN), 'pp_daycung tol NaN';
    @() noisuy_newton([0, 1, 1], [1, 2, 3], 0.5), 'noisuy_newton trung moc x';
    @() noisuy_lagrange([0, 1, 1], [1, 2, 3], 0.5), 'noisuy_lagrange trung moc x';
    @() hoiquy_hammu([0, 1, 2], [1, 2, 3]), 'hoiquy_hammu x <= 0';
    @() hoiquy_hammu([1, 2, 3], [1, 0, 3]), 'hoiquy_hammu y <= 0';
    @() hoiquy_hammu([1, 2, 3], [1, 2, 3], 0), 'hoiquy_hammu x_pred <= 0';
    @() hoiquy_mue([1, 2, 3], [1, -1, 3]), 'hoiquy_mue y <= 0';
    @() hoiquy_logarit([0, 1, 2], [1, 2, 3]), 'hoiquy_logarit x <= 0';
    @() hoiquy_logarit([1, 2, 3], [1, 2, 3], -1), 'hoiquy_logarit x_pred <= 0';
    @() daoham_tien('data', [0, 0.5, 0.5, 1], [0, 1, 2, 3], 0.5, 'O(h)'), 'daoham_tien trung x';
    @() daoham_lui('data', [0, 0.5, 0.5, 1], [0, 1, 2, 3], 0.5, 'O(h)'), 'daoham_lui trung x';
    @() daoham_trungtam('data', [0, 0.5, 0.5, 1], [0, 1, 2, 3], 0.5, 'O(h^2)'), 'daoham_trungtam trung x';
    @() daoham_tien('data', xd, yd2, 1.0, 'O(h)'), 'daoham_tien O(h) tai bien phai';
    @() daoham_tien('data', xd, yd2, 0.9, 'O(h^2)'), 'daoham_tien O(h^2) thieu moc phai';
    @() daoham_lui('data', xd, yd2, 0.0, 'O(h)'), 'daoham_lui O(h) tai bien trai';
    @() daoham_lui('data', xd, yd2, 0.1, 'O(h^2)'), 'daoham_lui O(h^2) thieu moc trai';
    @() daoham_trungtam('data', xd, yd2, 0.0, 'O(h^2)'), 'daoham_trungtam tai bien trai';
    @() daoham_trungtam('data', xd, yd2, 1.0, 'O(h^2)'), 'daoham_trungtam tai bien phai';
    @() tichphan_hinhthang('func', 'x^2', 2, 1, 4), 'tichphan_hinhthang a >= b';
    @() tichphan_hinhthang('func', 'x^2', 1, 1, 4), 'tichphan_hinhthang a == b';
    @() tichphan_hinhthang('func', 'x^2', 0, 1, NaN), 'tichphan_hinhthang N NaN';
    @() tichphan_hinhthang('func', 'x^2', 0, 1, Inf), 'tichphan_hinhthang N Inf';
    @() tichphan_hinhthang('func', 'x^2', 0, 1, -2), 'tichphan_hinhthang N am';
    @() tichphan_hinhthang('func', 'x^2', 0, 1, 2.5), 'tichphan_hinhthang N khong nguyen';
    @() tichphan_hinhthang('func', '1/(x - 0.5)', 0, 1, 2), 'tichphan_hinhthang y_nodes Inf';
    @() tichphan_hinhthang('data', [0, 0.5, 0.5, 1], [1, 2, 3, 4]), 'tichphan_hinhthang trung x';
    @() tichphan_simpson13('func', 'x^2', 2, 1, 4), 'tichphan_simpson13 a >= b';
    @() tichphan_simpson13('func', 'x^2', 0, 1, NaN), 'tichphan_simpson13 N NaN';
    @() tichphan_simpson13('func', 'x^2', 0, 1, Inf), 'tichphan_simpson13 N Inf';
    @() tichphan_simpson13('func', 'x^2', 0, 1, -2), 'tichphan_simpson13 N am';
    @() tichphan_simpson13('func', 'x^2', 0, 1, 2.5), 'tichphan_simpson13 N khong nguyen';
    @() tichphan_simpson13('func', 'x^2', 0, 1, 3), 'tichphan_simpson13 N le';
    @() tichphan_simpson13('func', '1/(x - 0.5)', 0, 1, 2), 'tichphan_simpson13 y_nodes Inf';
    @() tichphan_simpson13('data', [0, 0.5, 0.5, 1, 1.5], [1, 2, 3, 4, 5]), 'tichphan_simpson13 trung x';
    @() tichphan_simpson38('func', 'x^2', 2, 1, 3), 'tichphan_simpson38 a >= b';
    @() tichphan_simpson38('func', 'x^2', 0, 1, NaN), 'tichphan_simpson38 N NaN';
    @() tichphan_simpson38('func', 'x^2', 0, 1, Inf), 'tichphan_simpson38 N Inf';
    @() tichphan_simpson38('func', 'x^2', 0, 1, -3), 'tichphan_simpson38 N am';
    @() tichphan_simpson38('func', 'x^2', 0, 1, 3.5), 'tichphan_simpson38 N khong nguyen';
    @() tichphan_simpson38('func', 'x^2', 0, 1, 4), 'tichphan_simpson38 N khong chia het 3';
    @() tichphan_simpson38('func', '1/(x - 0.5)', 0, 1.5, 3), 'tichphan_simpson38 y_nodes Inf';
    @() tichphan_simpson38('data', [0, 0.5, 0.5, 1], [1, 2, 3, 4]), 'tichphan_simpson38 trung x';
    % Tu choi mien thuc (so phuc tu sqrt(x) khi x < 0)
    @() pp_newton('sqrt(x) - 1', -1, 2, 1e-6, 50, -0.5), 'pp_newton so phuc sqrt(-0.5)';
    @() pp_daycung('sqrt(x) - 1', -1, 2, 1e-6), 'pp_daycung so phuc sqrt(-1)';
    @() tichphan_hinhthang('func', 'sqrt(x)', -1, 1, 4), 'tichphan_hinhthang so phuc sqrt(-1)';
    @() daoham_trungtam('func', 'sqrt(x)', 0.5, 0.2, 'O(h^2)'), 'daoham_trungtam so phuc sqrt(0.2 - 0.5)';
    @() daoham_lui('func', 'sqrt(x)', 0.5, 0.2, 'O(h)'), 'daoham_lui so phuc sqrt(0.2 - 0.5)';
    % Tu choi NaN/Inf/complex trong noisuy_newton, noisuy_lagrange, hoiquy_tuyentinh, hoiquy_logarit
    @() noisuy_newton([0, NaN, 2], [1, 2, 3], 1), 'noisuy_newton x NaN';
    @() noisuy_newton([0, 1, 2], [1, Inf, 3], 1), 'noisuy_newton y Inf';
    @() noisuy_newton([0, 1, 2], [1, 2, 3], 1 + 1i), 'noisuy_newton x0 complex';
    @() noisuy_newton([0, 1 + 1i, 2], [1, 2, 3], 1), 'noisuy_newton x complex';
    @() noisuy_lagrange([0, Inf, 2], [1, 2, 3], 1), 'noisuy_lagrange x Inf';
    @() noisuy_lagrange([0, 1, 2], [1, NaN, 3], 1), 'noisuy_lagrange y NaN';
    @() noisuy_lagrange([0, 1, 2], [1, 2, 3], NaN), 'noisuy_lagrange x0 NaN';
    @() noisuy_lagrange([0, 1, 2], [1, 2 + 1i, 3], 1), 'noisuy_lagrange y complex';
    @() hoiquy_tuyentinh([1, NaN, 3], [1, 2, 3], 2), 'hoiquy_tuyentinh x NaN';
    @() hoiquy_tuyentinh([1, 2, 3], [1, Inf, 3], 2), 'hoiquy_tuyentinh y Inf';
    @() hoiquy_tuyentinh([1, 2, 3], [1, 2, 3], Inf), 'hoiquy_tuyentinh x_pred Inf';
    @() hoiquy_tuyentinh([1, 2 + 1i, 3], [1, 2, 3], 2), 'hoiquy_tuyentinh x complex';
    @() hoiquy_logarit([1, NaN, 3], [1, 2, 3], 2), 'hoiquy_logarit x NaN';
    @() hoiquy_logarit([1, 2, 3], [1, Inf, 3], 2), 'hoiquy_logarit y Inf';
    @() hoiquy_logarit([1, 2, 3], [1, 2, 3], NaN), 'hoiquy_logarit x_pred NaN';
    @() hoiquy_logarit([1, 2, 3], [1, 2 + 1i, 3], 2), 'hoiquy_logarit y complex'
};

for k = 1:size(error_cases, 1)
    didThrow = false;
    try
        error_cases{k, 1}();
    catch
        didThrow = true;
    end
    assert(didThrow, sprintf('Ky vong bao loi voi truong hop: %s', error_cases{k, 2}));
end

fprintf('[CI SUCCESS] Da vuot qua toan bo %d truong hop kiem thu giai thuat va bien!\n', size(error_cases, 1));
