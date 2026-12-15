function res = pp_newton(f_input, a, b, tol, maxIter, x0_override)
% PP_NEWTON Tim nghiem phuong trinh f(x) = 0 bang phuong phap Newton-Raphson (Tiep tuyen)
% Tu dong chon diem xuat phat Fourier f(x0)*f''(x0) > 0 tren [a, b] neu khong chi dinh x0.

    if nargin < 4 || isempty(tol), tol = 1e-6; end
    if nargin < 5 || isempty(maxIter), maxIter = 500; end
    if nargin < 6, x0_override = []; end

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

    h1 = min(1e-5, 0.01 * (b - a));
    df = @(x) (-f(x + 2*h1) + 8*f(x + h1) - 8*f(x - h1) + f(x - 2*h1)) ./ (12 * h1);
    h2 = min(1e-4, 0.02 * (b - a));
    d2f = @(x) (f(x + h2) - 2*f(x) + f(x - h2)) ./ (h2^2);

    fa_ref = f(a);
    fb_ref = f(b);
    if ~isempty(x0_override)
        if ~isscalar(x0_override) || ~isreal(x0_override) || ~isfinite(x0_override)
            error('Diem xuat phat x0 phai la so thuc huu han.');
        end
        x0 = x0_override;
        if ~isreal(fa_ref) || ~isfinite(fa_ref), fa_ref = 0; end
        if ~isreal(fb_ref) || ~isfinite(fb_ref), fb_ref = 0; end
    else
        if ~isreal(fa_ref) || ~isreal(fb_ref) || ~isfinite(fa_ref) || ~isfinite(fb_ref)
            error('Ham so tra ve gia tri phuc hoac NaN/Inf tai hai dau mut a hoac b.');
        end
        d2fa = d2f(a);
        d2fb = d2f(b);
        if isreal(d2fa) && isfinite(d2fa) && fa_ref * d2fa > 0
            x0 = a;
        elseif isreal(d2fb) && isfinite(d2fb) && fb_ref * d2fb > 0
            x0 = b;
        else
            x0 = 0.5 * (a + b);
        end
    end

    history = zeros(maxIter, 6);
    xk = x0;
    converged = false;

    for k = 1:maxIter
        fxk = f(xk);
        dfxk = df(xk);

        if ~isreal(fxk) || ~isreal(dfxk) || ~isfinite(fxk) || ~isfinite(dfxk)
            error('Ham so hoac dao ham tra ve gia tri phuc hoac NaN/Inf tai x = %.6g (buoc %d).', xk, k);
        end

        scaleRef = max([abs(fa_ref), abs(fb_ref), abs(fxk), realmin]);
        slopeTol = max(realmin * 1e6, 1e-12 * scaleRef / max(b - a, 1));
        if abs(dfxk) < slopeTol
            error('Dao ham f''(x_k) ~ 0 tai x = %.6g (buoc %d). Tiep tuyen song song truc hoanh.', xk, k);
        end

        x_next = xk - fxk / dfxk;
        if ~isreal(x_next) || ~isfinite(x_next) || abs(x_next) > 1e12
            error('Phuong phap Newton-Raphson phan ky tai buoc k = %d (x = %.4g).', k, real(x_next));
        end

        err = abs(x_next - xk);
        history(k, :) = [k, xk, fxk, dfxk, x_next, err];

        fx_next = f(x_next);
        if ~isreal(fx_next) || ~isfinite(fx_next)
            error('Ham so tra ve gia tri phuc hoac NaN/Inf tai x = %.6g (buoc %d).', x_next, k);
        end

        if err <= tol || fx_next == 0
            converged = true;
            xk = x_next;
            history = history(1:k, :);
            break;
        end

        xk = x_next;
    end

    if ~converged
        k = maxIter;
    end

    fk_final = f(xk);
    if ~isreal(fk_final) || ~isfinite(fk_final)
        error('Ham so tra ve gia tri phuc hoac NaN/Inf tai nghiem x = %.6g.', xk);
    end

    msg = sprintf('Hoi tu bac 2 sau %d lan lap tu x0 = %.6g (sai so = %.3e).', k, x0, err);
    if ~converged
        msg = sprintf('Chua hoi tu sau %d lan lap (sai so = %.3e).', k, err);
    end

    res = struct( ...
        'method', 'Newton-Raphson (Tiep tuyen)', ...
        'root', xk, ...
        'f_root', fk_final, ...
        'x0', x0, ...
        'iter', k, ...
        'err', err, ...
        'history', history, ...
        'headers', {{'Lan lap k', 'x_k', 'f(x_k)', 'f''(x_k)', 'x_{k+1}', 'Sai so |dx|'}}, ...
        'converged', converged, ...
        'message', msg);
end
