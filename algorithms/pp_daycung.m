function res = pp_daycung(f_input, a, b, tol, maxIter)
% PP_DAYCUNG Tim nghiem phuong trinh f(x) = 0 bang phuong phap Day cung
% Su dung day cung kep khoang (Regula Falsi + hieu chinh Illinois chong ket bien)
% khi co doi dau f(a)*f(b) < 0, va Secant thuan neu khong phat hien khoang doi dau.

    if nargin < 4 || isempty(tol), tol = 1e-6; end
    if nargin < 5 || isempty(maxIter), maxIter = 500; end

    [f, ~] = parse_math_func(f_input);
    if ~isscalar(a) || ~isscalar(b) || ~isreal(a) || ~isreal(b) || ~isfinite(a) || ~isfinite(b) || a >= b
        error('Khoang phan ly [a, b] khong hop le: can a, b thuc huu han va a < b.');
    end
    if ~isscalar(tol) || ~isreal(tol) || ~isfinite(tol) || tol <= 0
        error('Sai so cho phep phai la so thuc duong huu han.');
    end
    if ~isscalar(maxIter) || ~isreal(maxIter) || ~isfinite(maxIter) || maxIter < 1
        error('So lan lap toi da phai la so nguyen duong huu han.');
    end
    maxIter = floor(maxIter);

    fa0 = f(a);
    fb0 = f(b);
    if ~isreal(fa0) || ~isreal(fb0) || ~isfinite(fa0) || ~isfinite(fb0)
        error('Ham so tra ve gia tri phuc hoac khong xac dinh (NaN/Inf) tai hai dau mut a hoac b.');
    end

    if fa0 == 0
        res = buildResult(a, fa0, 0, 0, [0, a, b, fa0, a, 0], true, ...
            'Dau mut a la nghiem chinh xac cua phuong trinh.');
        return;
    elseif fb0 == 0
        res = buildResult(b, fb0, 0, 0, [0, a, b, fb0, b, 0], true, ...
            'Dau mut b la nghiem chinh xac cua phuong trinh.');
        return;
    end

    % Thu tim khoang doi dau neu fa0 * fb0 > 0
    hasBracket = (fa0 * fb0 < 0);
    if ~hasBracket
        xs = linspace(a, b, 200);
        ys = f(xs);
        valid = isfinite(ys) & (imag(ys) == 0);
        idx = find(valid(1:end-1) & valid(2:end) & (real(ys(1:end-1)) .* real(ys(2:end)) <= 0), 1, 'first');
        if ~isempty(idx)
            a = xs(idx);
            b = xs(idx+1);
            fa0 = f(a);
            fb0 = f(b);
            if ~isreal(fa0) || ~isreal(fb0) || ~isfinite(fa0) || ~isfinite(fb0)
                error('Ham so khong xac dinh hoac co gia tri phuc tren khoang con.');
            end
            if fa0 == 0
                res = buildResult(a, fa0, 0, 0, [0, a, b, fa0, a, 0], true, ...
                    'Diem chia luoi a la nghiem chinh xac cua phuong trinh.');
                return;
            elseif fb0 == 0
                res = buildResult(b, fb0, 0, 0, [0, a, b, fb0, b, 0], true, ...
                    'Diem chia luoi b la nghiem chinh xac cua phuong trinh.');
                return;
            end
            hasBracket = (fa0 * fb0 < 0);
        end
    end

    history = zeros(maxIter, 6);
    converged = false;

    if hasBracket
        ak = a;
        bk = b;
        fak = fa0;
        fbk = fb0;
        fak_eff = fa0;
        fbk_eff = fb0;
        lastMoved = 0; % 1: ak cap nhat, 2: bk cap nhat
        x_last = 0.5 * (ak + bk);

        for k = 1:maxIter
            denom = fbk_eff - fak_eff;
            scaleRef = max([abs(fa0), abs(fb0), abs(fak), abs(fbk), realmin]);
            denomTol = max(realmin * 1e6, 1e-14 * scaleRef);
            if abs(denom) < denomTol
                x_next = 0.5 * (ak + bk);
            else
                x_next = bk - fbk_eff * (bk - ak) / denom;
            end

            if ~isreal(x_next) || ~isfinite(x_next)
                error('Phuong phap Day cung phat sinh gia tri khong hop le tai buoc k = %d.', k);
            end

            fx_next = f(x_next);
            if ~isreal(fx_next) || ~isfinite(fx_next)
                error('Ham so tra ve gia tri phuc hoac NaN/Inf tai x = %.6g (buoc k = %d).', x_next, k);
            end

            if k == 1
                err = min(abs(x_next - ak), abs(x_next - bk));
            else
                err = abs(x_next - x_last);
            end
            history(k, :) = [k, ak, bk, fx_next, x_next, err];

            if fx_next == 0 || (k >= 2 && err <= tol) || abs(bk - ak) <= tol
                converged = true;
                xk = x_next;
                history = history(1:k, :);
                break;
            end

            if fak * fx_next < 0
                bk = x_next;
                fbk = fx_next;
                fbk_eff = fx_next;
                if lastMoved == 2
                    fak_eff = 0.5 * fak_eff; % Hieu chinh Illinois
                end
                lastMoved = 2;
            else
                ak = x_next;
                fak = fx_next;
                fak_eff = fx_next;
                if lastMoved == 1
                    fbk_eff = 0.5 * fbk_eff; % Hieu chinh Illinois
                end
                lastMoved = 1;
            end
            x_last = x_next;
            xk = x_next;
        end
    else
        x_prev = a;
        xk = b;
        f_prev = fa0;

        for k = 1:maxIter
            fxk = f(xk);
            if ~isreal(fxk) || ~isfinite(fxk)
                error('Ham so tra ve gia tri phuc hoac NaN/Inf tai x = %.6g (buoc k = %d).', xk, k);
            end
            denom = fxk - f_prev;
            scaleRef = max([abs(fa0), abs(fb0), abs(fxk), abs(f_prev), realmin]);
            denomTol = max(realmin * 1e6, 1e-12 * scaleRef);
            if abs(denom) < denomTol
                error('Mau so f(x_k) - f(x_{k-1}) ~ 0 tai buoc k = %d.', k);
            end
            x_next = xk - fxk * (xk - x_prev) / denom;
            if ~isreal(x_next) || ~isfinite(x_next) || abs(x_next) > 1e12
                error('Phuong phap Day cung phan ky tai buoc k = %d (x = %.4g).', k, real(x_next));
            end
            err = abs(x_next - xk);
            history(k, :) = [k, x_prev, xk, fxk, x_next, err];

            fx_next = f(x_next);
            if ~isreal(fx_next) || ~isfinite(fx_next)
                error('Ham so tra ve gia tri phuc hoac NaN/Inf tai x = %.6g (buoc k = %d).', x_next, k);
            end

            if err <= tol || fx_next == 0
                converged = true;
                xk = x_next;
                history = history(1:k, :);
                break;
            end
            x_prev = xk;
            f_prev = fxk;
            xk = x_next;
        end
    end

    if ~converged
        k = maxIter;
    end

    fk_final = f(xk);
    if ~isreal(fk_final) || ~isfinite(fk_final)
        error('Ham so khong xac dinh hoac co gia tri phuc tai nghiem x = %.6g.', xk);
    end
    msg = sprintf('Phuong phap Day cung hoan tat sau %d lan lap (sai so = %.3e).', k, err);
    res = buildResult(xk, fk_final, k, err, history, converged, msg);
end

function res = buildResult(root, f_root, iter, err, history, converged, msg)
    res = struct( ...
        'method', 'Day cung (Secant)', ...
        'root', root, ...
        'f_root', f_root, ...
        'iter', iter, ...
        'err', err, ...
        'history', history, ...
        'headers', {{'Lan lap k', 'x_{k-1}', 'x_k', 'f(x_k)', 'x_{k+1}', 'Sai so |dx|'}}, ...
        'converged', converged, ...
        'message', msg);
end
