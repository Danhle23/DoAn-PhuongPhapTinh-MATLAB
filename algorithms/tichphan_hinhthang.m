function res = tichphan_hinhthang(mode, arg1, arg2, arg3, arg4)
% TICHPHAN_HINHTHANG Tinh tich phan xac dinh bang quy tac Hinh thang mo rong
% Ho tro 2 che do:
%   - mode = 'data': tichphan_hinhthang('data', x, y) (ho tro ca moc cach deu & khong deu)
%   - mode = 'func': tichphan_hinhthang('func', f_input, a, b, N)

    if strcmpi(mode, 'data')
        x_raw = arg1(:)';
        y_raw = arg2(:)';
        n = numel(x_raw);
        if n ~= numel(y_raw) || n < 2
            error('Du lieu x va y phai co cung do dai va it nhat 2 diem.');
        end
        if ~isreal(x_raw) || ~isreal(y_raw) || any(~isfinite(x_raw)) || any(~isfinite(y_raw))
            error('Du lieu x va y phai la cac so thuc huu han.');
        end

        [x, sortIdx] = sort(x_raw);
        y = y_raw(sortIdx);

        dx = diff(x);
        if any(dx <= 0)
            error('Cac moc x phai doi mot phan biet (tang ngat, khong duoc trung nhau).');
        end
        sub_areas = 0.5 * dx .* (y(1:end-1) + y(2:end));
        I = sum(sub_areas);

        res = struct( ...
            'method', 'Hinh thang (Du lieu x, y)', ...
            'mode', 'data', ...
            'I', I, ...
            'I_exact', NaN, ...
            'abs_err', NaN, ...
            'N', n - 1, ...
            'h', mean(dx), ...
            'x_nodes', x, ...
            'y_nodes', y, ...
            'weights', [], ...
            'formula', 'I = sum_{i=1}^{N} (x_{i+1} - x_i)/2 * (y_i + y_{i+1})');
    else
        [f, ~] = parse_math_func(arg1);
        a = arg2;
        b = arg3;
        if ~isscalar(a) || ~isscalar(b) || ~isreal(a) || ~isreal(b) || ~isfinite(a) || ~isfinite(b) || a >= b
            error('Can tich phan [a, b] khong hop le: can a, b thuc huu han va a < b.');
        end
        if ~isscalar(arg4) || ~isreal(arg4) || ~isfinite(arg4) || arg4 < 1 || arg4 ~= floor(arg4)
            error('So khoang chia N phai la so nguyen duong huu han (N >= 1).');
        end
        N = double(arg4);

        h = (b - a) / N;
        x_nodes = linspace(a, b, N + 1);
        y_nodes = f(x_nodes);
        if ~isreal(y_nodes) || any(~isfinite(y_nodes))
            error('Ham so tra ve gia tri phuc hoac khong xac dinh (NaN/Inf) tai mot hoac nhieu nut chia tren [a, b].');
        end

        w = 2 * ones(1, N + 1);
        w(1) = 1;
        w(end) = 1;
        I = (h / 2) * sum(w .* y_nodes);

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
            'method', 'Hinh thang (Ham so)', ...
            'mode', 'func', ...
            'I', I, ...
            'I_exact', I_exact, ...
            'abs_err', abs(I - I_exact), ...
            'N', N, ...
            'h', h, ...
            'x_nodes', x_nodes, ...
            'y_nodes', y_nodes, ...
            'weights', w * (h / 2), ...
            'formula', 'I = (h/2) * [y_0 + 2*(y_1 + ... + y_{N-1}) + y_N]');
    end
end
