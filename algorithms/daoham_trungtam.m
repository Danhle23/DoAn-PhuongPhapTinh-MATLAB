function res = daoham_trungtam(mode, arg1, arg2, x0, orderStr)
% DAOHAM_TRUNGTAM Tinh dao ham cap 1 bang xap xi sai phan TRUNG TAM (Central Difference)
% Ho tro O(h^2): [f(x0+h) - f(x0-h)] / (2h)
% va O(h^4) (4 diem): [-f(x0+2h) + 8f(x0+h) - 8f(x0-h) + f(x0-2h)] / (12h)

    if nargin < 5 || isempty(orderStr), orderStr = 'O(h^2)'; end
    isOh4 = ~isempty(strfind(char(orderStr), '4'));
    if ~isscalar(x0) || ~isreal(x0) || ~isfinite(x0)
        error('Diem tinh dao ham x0 phai la so thuc huu han.');
    end

    if strcmpi(mode, 'func')
        [f, ~] = parse_math_func(arg1);
        h = arg2;
        if ~isscalar(h) || ~isreal(h) || ~isfinite(h) || h <= 0
            error('Buoc luoi h phai la so thuc duong huu han.');
        end

        if ~isOh4
            df_val = (f(x0 + h) - f(x0 - h)) / (2*h);
            formula = 'f''(x0) = [f(x0+h) - f(x0-h)] / (2h)  [O(h^2)]';
            pts_x = [x0 - h, x0, x0 + h];
        else
            df_val = (-f(x0 + 2*h) + 8*f(x0 + h) - 8*f(x0 - h) + f(x0 - 2*h)) / (12*h);
            formula = 'f''(x0) = [-f(x0+2h) + 8f(x0+h) - 8f(x0-h) + f(x0-2h)] / (12h)  [O(h^4)]';
            pts_x = [x0 - 2*h, x0 - h, x0, x0 + h, x0 + 2*h];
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
            'method', ['Xap xi Trung tam - ' ifelse_str(isOh4, 'O(h^4)', 'O(h^2)')], ...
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
        if numel(x_raw) ~= numel(y_raw) || numel(x_raw) < 3
            error('Sai phan trung tam tren du lieu roi rac can it nhat 3 diem (x, y).');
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
            if idx == 1 || idx == n
                error('Khong the tinh xap xi TRUNG TAM tai bien x(%d) = %.6g (can ca hai moc lan can i-1 va i+1).', idx, x0);
            end
            if isOh4 && idx - 2 >= 1 && idx + 2 <= n
                df_val = (-y(idx+2) + 8*y(idx+1) - 8*y(idx-1) + y(idx-2)) / (12*h);
                formula = sprintf('f''(%.4g) = [-y_%d + 8y_%d - 8y_%d + y_%d] / (12h)  (O(h^4))', x0, idx+2, idx+1, idx-1, idx-2);
                pts_x = x(idx-2:idx+2);
                pts_y = y(idx-2:idx+2);
                methodStr = 'Xap xi Trung tam (Du lieu) - O(h^4)';
            else
                df_val = (y(idx+1) - y(idx-1)) / (2*h);
                formula = sprintf('f''(%.4g) = [y_%d - y_%d] / (2h)  (h = %.4g, O(h^2))', x0, idx+1, idx-1, h);
                pts_x = x(idx-1:idx+1);
                pts_y = y(idx-1:idx+1);
                methodStr = 'Xap xi Trung tam (Du lieu) - O(h^2)';
            end
            y0_val = y(idx);
        else
            x_shift = x - x0;
            ns = noisuy_newton(x_shift, y, 0);
            dp = polyder(ns.poly_coeffs);
            df_val = polyval(dp, 0);
            y0_val = ns.y0;
            formula = 'Luoi khong deu / x0 ngoai nut -> Dao ham da thuc noi suy P''(x0)';
            pts_x = x;
            pts_y = y;
            methodStr = 'Xap xi Trung tam (Du lieu - Noi suy)';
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

function out = ifelse_str(cond, sTrue, sFalse)
    if cond, out = sTrue; else, out = sFalse; end
end
