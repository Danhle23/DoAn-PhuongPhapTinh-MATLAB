function res = tichphan_simpson13(mode, arg1, arg2, arg3, arg4)
% TICHPHAN_SIMPSON13 Tinh tich phan xac dinh bang phuong phap Simpson 1/3 mo rong
% Dieu kien: So khoang chia N phai la SO CHAN (N >= 2, mod(N, 2) == 0).
% Ho tro ca che do 'func' (f, a, b, N) va 'data' (x, y cach deu voi N = length(x)-1 chan).

    if strcmpi(mode, 'data')
        x_raw = arg1(:)';
        y_raw = arg2(:)';
        n = numel(x_raw);
        N = n - 1;
        if n ~= numel(y_raw) || N < 2
            error('Simpson 1/3 tren du lieu can it nhat 3 diem (N >= 2 khoang chia).');
        end
        if ~isreal(x_raw) || ~isreal(y_raw) || any(~isfinite(x_raw)) || any(~isfinite(y_raw))
            error('Du lieu x va y phai la cac so thuc huu han.');
        end
        if mod(N, 2) ~= 0
            error('Simpson 1/3 yeu cau so khoang chia N = length(x)-1 = %d phai la SO CHAN.', N);
        end

        [x, sortIdx] = sort(x_raw);
        y = y_raw(sortIdx);

        dx = diff(x);
        if any(dx <= 0)
            error('Cac moc x phai doi mot phan biet (tang ngat, khong duoc trung nhau).');
        end
        h = dx(1);
        if max(abs(dx - h)) > 1e-6 * max(1, abs(h))
            error('Simpson 1/3 tren du lieu roi rac yeu cau cac moc x phai CACH DEU nhau.');
        end

        w = ones(1, n);
        w(2:2:end-1) = 4;
        w(3:2:end-2) = 2;
        I = (h / 3) * sum(w .* y);

        res = struct( ...
            'method', 'Simpson 1/3 (Du lieu x, y)', ...
            'mode', 'data', ...
            'I', I, ...
            'I_exact', NaN, ...
            'abs_err', NaN, ...
            'N', N, ...
            'h', h, ...
            'x_nodes', x, ...
            'y_nodes', y, ...
            'weights', w * (h / 3), ...
            'formula', 'I = (h/3) * [y_0 + 4*(y_1+y_3+...) + 2*(y_2+y_4+...) + y_N]');
    else
        [f, ~] = parse_math_func(arg1);
        a = arg2;
        b = arg3;
        if ~isscalar(a) || ~isscalar(b) || ~isreal(a) || ~isreal(b) || ~isfinite(a) || ~isfinite(b) || a >= b
            error('Can tich phan [a, b] khong hop le: can a, b thuc huu han va a < b.');
        end
        if ~isscalar(arg4) || ~isreal(arg4) || ~isfinite(arg4) || arg4 < 2 || arg4 ~= floor(arg4) || mod(arg4, 2) ~= 0
            error('Phuong phap Simpson 1/3 yeu cau so khoang chia N phai la SO NGUYEN DUONG CHAN (vi du: 2, 4, 6, 10, 20).');
        end
        N = double(arg4);

        h = (b - a) / N;
        x_nodes = linspace(a, b, N + 1);
        y_nodes = f(x_nodes);
        if ~isreal(y_nodes) || any(~isfinite(y_nodes))
            error('Ham so tra ve gia tri phuc hoac khong xac dinh (NaN/Inf) tai mot hoac nhieu nut chia tren [a, b].');
        end

        w = ones(1, N + 1);
        w(2:2:end-1) = 4;
        w(3:2:end-2) = 2;

        I = (h / 3) * sum(w .* y_nodes);
        try
            I_exact = integral(f, a, b, 'RelTol', 1e-12, 'AbsTol', 1e-14);
        catch
            try
                I_exact = quadgk(f, a, b);
            catch
                I_exact = NaN;
            end
        end
        if ~isreal(I_exact) || ~isfinite(I_exact)
            I_exact = NaN;
        end

        res = struct( ...
            'method', 'Simpson 1/3 (Ham so)', ...
            'mode', 'func', ...
            'I', I, ...
            'I_exact', I_exact, ...
            'abs_err', abs(I - I_exact), ...
            'N', N, ...
            'h', h, ...
            'x_nodes', x_nodes, ...
            'y_nodes', y_nodes, ...
            'weights', w * (h / 3), ...
            'formula', 'I = (h/3) * [y_0 + 4*sum(y_le) + 2*sum(y_chan) + y_N]');
    end
end
