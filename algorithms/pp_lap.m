function res = pp_lap(f_input, a, b, tol, maxIter, phi_input)
% PP_LAP Tim nghiem phuong trinh f(x) = 0 bang phuong phap Lap don x = phi(x)
% Ho tro 2 che do:
%   1) Nguoi dung nhap truc tiep ham lap phi(x) (qua tham so phi_input)
%   2) Tu dong thu hep khoang phan ly va xay dung ham lap hoi tu phi(x) = x - lambda * f(x)
%      co kiem soat thu gian giam buoc khi can thiet cho ham mu doc lon.

    if nargin < 4 || isempty(tol), tol = 1e-6; end
    if nargin < 5 || isempty(maxIter), maxIter = 1000; end
    if nargin < 6, phi_input = ''; end

    [f, f_str] = parse_math_func(f_input);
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

    isManualPhi = ~isempty(strtrim(char(phi_input)));

    if isManualPhi
        [phi, phi_str] = parse_math_func(phi_input);
        x0 = 0.5 * (a + b);
        h_diff = min(1e-6, 0.05 * (b - a));
        dphi_num = @(x) (phi(x + h_diff) - phi(x - h_diff)) ./ (2 * h_diff);
        xs_check = linspace(a, b, 50);
        dphi_vals = dphi_num(xs_check);
        q_vals = abs(dphi_vals(isfinite(dphi_vals) & isreal(dphi_vals)));
        q_factor = max([0; q_vals(:)]);

        history = zeros(maxIter, 5);
        xk = x0;
        converged = false;

        for k = 1:maxIter
            x_next = phi(xk);
            if ~isreal(x_next) || ~isfinite(x_next) || abs(x_next) > 1e12
                error(['Day lap phan ky hoac co gia tri phuc tai buoc k = %d (x = %.4g). ' ...
                       'Hay thu thu hep khoang [a, b] hoac nhap ham phi(x) thoa |phi''(x)| < 1.'], k, real(x_next));
            end

            step_diff = abs(x_next - xk);
            if q_factor > 0 && q_factor < 0.95
                err = (q_factor / (1 - q_factor)) * step_diff;
            else
                err = step_diff;
            end

            fx_next = f(x_next);
            if ~isreal(fx_next) || ~isfinite(fx_next)
                error('Ham f(x) tra ve gia tri phuc hoac NaN/Inf tai buoc k = %d (x = %.4g).', k, x_next);
            end
            history(k, :) = [k, xk, x_next, fx_next, err];

            if step_diff <= tol && abs(fx_next) <= max(tol * 10, 1e-12)
                converged = true;
                xk = x_next;
                history = history(1:k, :);
                break;
            elseif err <= tol && abs(fx_next) <= 1e-4
                converged = true;
                xk = x_next;
                history = history(1:k, :);
                break;
            end

            xk = x_next;
        end
    else
        fa = f(a);
        fb = f(b);
        if ~isreal(fa) || ~isreal(fb) || ~isfinite(fa) || ~isfinite(fb)
            error('Ham f(x) tra ve gia tri phuc hoac NaN/Inf tai dau mut [a, b].');
        end

        a_loc = a;
        b_loc = b;
        fa_loc = fa;
        fb_loc = fb;

        % Quet khoang doi dau neu hai dau mut cung dau
        if fa_loc * fb_loc > 0
            xs = linspace(a, b, 200);
            ys = f(xs);
            valid = isfinite(ys) & (imag(ys) == 0);
            idx = find(valid(1:end-1) & valid(2:end) & (real(ys(1:end-1)) .* real(ys(2:end)) <= 0), 1, 'first');
            if ~isempty(idx)
                a_loc = xs(idx);
                b_loc = xs(idx+1);
                fa_loc = f(a_loc);
                fb_loc = f(b_loc);
            end
        end

        % Thu hep khoang phan ly bang toi da 6 buoc chia doi neu da co doi dau
        if fa_loc * fb_loc < 0
            for pre = 1:6
                mid = 0.5 * (a_loc + b_loc);
                fmid = f(mid);
                if ~isreal(fmid) || ~isfinite(fmid)
                    break;
                end
                if fmid == 0
                    a_loc = mid - 0.5 * min(1e-6, b_loc - a_loc);
                    b_loc = mid + 0.5 * min(1e-6, b_loc - a_loc);
                    break;
                elseif fa_loc * fmid < 0
                    b_loc = mid;
                    fb_loc = fmid;
                else
                    a_loc = mid;
                    fa_loc = fmid;
                end
            end
        end

        x0 = 0.5 * (a_loc + b_loc);
        h_diff = min(1e-6, 0.05 * max(b_loc - a_loc, 1e-12));
        df_num = @(x) (f(x + h_diff) - f(x - h_diff)) ./ (2 * h_diff);

        xs_loc = linspace(a_loc, b_loc, 100);
        dfdxs = df_num(xs_loc);
        dfdxs = dfdxs(isfinite(dfdxs) & isreal(dfdxs));
        if isempty(dfdxs)
            error('Khong the uoc luong dao ham thuc tren khoang [a, b].');
        end

        scaleRef = max([abs(fa_loc), abs(fb_loc), realmin]) / max(b_loc - a_loc, 1);
        slopeTol = max(realmin * 1e6, 1e-12 * scaleRef);

        m_min = min(dfdxs);
        M_max = max(dfdxs);
        if m_min * M_max > 0 && abs(m_min + M_max) > slopeTol
            lambda = 2.0 / (m_min + M_max);
        else
            df0 = df_num(x0);
            if ~isreal(df0) || ~isfinite(df0) || abs(df0) < slopeTol
                [~, idxMax] = max(abs([m_min, M_max]));
                vals = [m_min, M_max];
                df0 = vals(idxMax);
            end
            if abs(df0) < slopeTol
                error('Dao ham xap xi 0 tren khoang [a, b], khong the tu dong tao ham lap.');
            end
            lambda = 1.0 / df0;
        end

        phi = @(x) x - lambda .* f(x);
        phi_str = sprintf('x - (%.6g)*(%s)', lambda, f_str);

        dphi_num = @(x) (phi(x + h_diff) - phi(x - h_diff)) ./ (2 * h_diff);
        xs_check = linspace(a_loc, b_loc, 50);
        dphi_vals = dphi_num(xs_check);
        q_vals = abs(dphi_vals(isfinite(dphi_vals) & isreal(dphi_vals)));
        q_factor = max([0; q_vals(:)]);

        history = zeros(maxIter, 5);
        xk = x0;
        fxk = f(xk);
        if ~isreal(fxk) || ~isfinite(fxk)
            error('Ham f(x) khong xac dinh hoac co gia tri phuc tai diem xuat phat x0.');
        end
        converged = false;

        for k = 1:maxIter
            if fxk == 0
                converged = true;
                history(k, :) = [k, xk, xk, fxk, 0];
                history = history(1:k, :);
                break;
            end

            lambda_step = lambda;
            x_next = xk - lambda_step * fxk;
            fx_next = NaN;
            accepted = false;

            for ls = 1:24
                if isreal(x_next) && isfinite(x_next) && abs(x_next) <= 1e12
                    fx_cand = f(x_next);
                    if isreal(fx_cand) && isfinite(fx_cand) && abs(fx_cand) <= abs(fxk) * (1 + 1e-12)
                        fx_next = fx_cand;
                        accepted = true;
                        break;
                    end
                end
                lambda_step = 0.5 * lambda_step;
                x_next = xk - lambda_step * fxk;
            end

            if ~accepted
                if ~isreal(x_next) || ~isfinite(x_next) || abs(x_next) > 1e12
                    error('Day lap phan ky tai buoc k = %d.', k);
                end
                fx_next = f(x_next);
                if ~isreal(fx_next) || ~isfinite(fx_next)
                    error('Ham f(x) tra ve gia tri phuc hoac NaN/Inf tai buoc k = %d.', k);
                end
            end

            step_diff = abs(x_next - xk);
            if q_factor > 0 && q_factor < 0.95 && lambda_step == lambda
                err = (q_factor / (1 - q_factor)) * step_diff;
            else
                err = step_diff;
            end

            history(k, :) = [k, xk, x_next, fx_next, err];

            if fx_next == 0 || (step_diff <= tol && abs(fx_next) <= max(abs(fxk) * tol, 1e-12)) || err <= tol
                converged = true;
                xk = x_next;
                history = history(1:k, :);
                break;
            end

            xk = x_next;
            fxk = fx_next;
        end
    end

    if ~converged
        k = maxIter;
    end

    fk_final = f(xk);
    if ~isreal(fk_final) || ~isfinite(fk_final)
        error('Ham f(x) tra ve gia tri phuc hoac NaN/Inf tai nghiem x = %.6g.', xk);
    end

    msg = sprintf('Hoi tu sau %d lan lap voi phi(x) = %s (he so co q ~ %.3f).', k, phi_str, q_factor);
    if ~converged
        msg = sprintf('Chua dat sai so sau %d lan lap (sai so = %.3e, q ~ %.3f).', k, err, q_factor);
    end

    res = struct( ...
        'method', 'Lap don (Fixed-Point)', ...
        'root', xk, ...
        'f_root', fk_final, ...
        'iter', k, ...
        'err', err, ...
        'q_factor', q_factor, ...
        'phi_expr', phi_str, ...
        'phi_handle', phi, ...
        'history', history, ...
        'headers', {{'Lan lap k', 'x_k', 'x_{k+1} = phi(x_k)', 'f(x_{k+1})', 'Sai so'}}, ...
        'converged', converged, ...
        'message', msg);
end
