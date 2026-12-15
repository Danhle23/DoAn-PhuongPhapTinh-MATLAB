function res = daoham_tien(mode, arg1, arg2, x0, orderStr)
% DAOHAM_TIEN Tinh dao ham cap 1 bang xap xi sai phan TIEN (Forward Difference)
% Ho tro ca O(h) (2 diem) va O(h^2) (3 diem) cho:
%   - mode = 'func': arg1 = f_input, arg2 = buoc h
%   - mode = 'data': arg1 = vector x, arg2 = vector y

    if nargin < 5 || isempty(orderStr), orderStr = 'O(h)'; end
    isOh2 = ~isempty(strfind(char(orderStr), '2'));
    if ~isscalar(x0) || ~isreal(x0) || ~isfinite(x0)
        error('Diem tinh dao ham x0 phai la so thuc huu han.');
    end

    if strcmpi(mode, 'func')
        [f, ~] = parse_math_func(arg1);
        h = arg2;
        if ~isscalar(h) || ~isreal(h) || ~isfinite(h) || h <= 0
            error('Buoc luoi h phai la so thuc duong huu han.');
        end

        if ~isOh2
            df_val = (f(x0 + h) - f(x0)) / h;
            formula = 'f''(x0) = [f(x0+h) - f(x0)] / h  [O(h)]';
            pts_x = [x0, x0 + h];
            orderApplied = 'O(h)';
        else
            df_val = (-f(x0 + 2*h) + 4*f(x0 + h) - 3*f(x0)) / (2*h);
            formula = 'f''(x0) = [-f(x0+2h) + 4f(x0+h) - 3f(x0)] / (2h)  [O(h^2)]';
            pts_x = [x0, x0 + h, x0 + 2*h];
            orderApplied = 'O(h^2)';
        end
        pts_y = f(pts_x);
        y0_val = f(x0);
        if ~isreal(df_val) || ~isfinite(df_val) || ~isreal(y0_val) || ~isfinite(y0_val) || ...
           ~isreal(pts_y) || any(~isfinite(pts_y))
            error('Ham so tra ve gia tri phuc hoac khong xac dinh (NaN/Inf) tai cac nut sai phan quanh x0.');
        end

        href = 1e-5;
        df_ref = (-f(x0 + 2*href) + 8*f(x0 + href) - 8*f(x0 - href) + f(x0 - 2*href)) / (12*href);
        if ~isreal(df_ref) || ~isfinite(df_ref)
            df_ref = NaN;
            abs_err = NaN;
        else
            abs_err = abs(df_val - df_ref);
        end

        res = struct( ...
            'method', ['Xap xi Tien - ' orderApplied], ...
            'mode', 'func', ...
            'x0', x0, ...
            'y0', y0_val, ...
            'h', h, ...
            'df', df_val, ...
            'df_ref', df_ref, ...
            'abs_err', abs_err, ...
            'formula', formula, ...
            'stencil_x', pts_x, ...
            'stencil_y', pts_y);
    else
        x_raw = arg1(:)';
        y_raw = arg2(:)';
        if numel(x_raw) ~= numel(y_raw) || numel(x_raw) < 2
            error('Vector x va y phai co cung do dai va it nhat 2 diem.');
        end
        if ~isreal(x_raw) || ~isreal(y_raw) || any(~isfinite(x_raw)) || any(~isfinite(y_raw))
            error('Du lieu x va y phai la cac so thuc huu han.');
        end

        [x, sortIdx] = sort(x_raw);
        y = y_raw(sortIdx);
        n = numel(x);

        diffs = diff(x);
        if any(diffs <= 0)
            error('Cac moc x phai doi mot phan biet (tang ngat, khong duoc trung nhau).');
        end
        h = diffs(1);
        isUniform = max(abs(diffs - h)) <= 1e-7 * max(1, abs(h));
        idx = find(abs(x - x0) <= 1e-9 * max(1, abs(x0)), 1, 'first');

        if isUniform && ~isempty(idx)
            if ~isOh2
                if idx + 1 > n
                    error('Khong the tinh xap xi TIEN O(h) tai moc cuoi cung x(%d) = %.6g (can i+1 <= n).', idx, x0);
                end
                df_val = (y(idx+1) - y(idx)) / h;
                formula = sprintf('f''(%.4g) = [y_%d - y_%d] / h  (h = %.4g, O(h))', x0, idx+1, idx, h);
                pts_x = x(idx:idx+1);
                pts_y = y(idx:idx+1);
                methodStr = 'Xap xi Tien (Du lieu) - O(h)';
            else
                if idx + 2 > n
                    error('Khong the tinh xap xi TIEN O(h^2) tai moc x(%d) = %.6g (can it nhat 2 moc phia truoc: i+2 <= n).', idx, x0);
                end
                df_val = (-y(idx+2) + 4*y(idx+1) - 3*y(idx)) / (2*h);
                formula = sprintf('f''(%.4g) = [-y_%d + 4y_%d - 3y_%d] / (2h)  (h = %.4g, O(h^2))', x0, idx+2, idx+1, idx, h);
                pts_x = x(idx:idx+2);
                pts_y = y(idx:idx+2);
                methodStr = 'Xap xi Tien (Du lieu) - O(h^2)';
            end
            y0_val = y(idx);
        else
            % Dich chuyen goc toa do ve x0 de tranh sai so so mu lon tren da thuc bac cao
            x_shift = x - x0;
            ns = noisuy_newton(x_shift, y, 0);
            dp = polyder(ns.poly_coeffs);
            df_val = polyval(dp, 0);
            y0_val = ns.y0;
            formula = 'Luoi khong deu / x0 ngoai nut -> Dao ham da thuc noi suy P''(x0)';
            pts_x = x;
            pts_y = y;
            methodStr = 'Xap xi Tien (Du lieu - Noi suy)';
        end

        res = struct( ...
            'method', methodStr, ...
            'mode', 'data', ...
            'x0', x0, ...
            'y0', y0_val, ...
            'h', h, ...
            'df', df_val, ...
            'df_ref', NaN, ...
            'abs_err', NaN, ...
            'formula', formula, ...
            'stencil_x', pts_x, ...
            'stencil_y', pts_y);
    end
end
