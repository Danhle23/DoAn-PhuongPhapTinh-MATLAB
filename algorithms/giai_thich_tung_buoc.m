function lines = giai_thich_tung_buoc(domain, res)
% GIAI_THICH_TUNG_BUOC Tom tat ket qua va cac buoc tinh chinh cho giao dien

    lines = {};
    switch lower(domain)
        case 'root'
            lines{end+1} = sprintf('Phương pháp: %s', res.method);
            H = res.history;
            nShow = min(3, size(H, 1));
            for k = 1:nShow
                if ~isempty(strfind(char(res.method), 'Chia'))
                    lines{end+1} = sprintf('  Bước %d: [%.5g, %.5g], c = %.6g, f(c) = %.3e, sai số = %.3e', ...
                        H(k,1), H(k,2), H(k,3), H(k,4), H(k,5), H(k,6)); %#ok<AGROW>
                elseif ~isempty(strfind(char(res.method), 'Newton'))
                    lines{end+1} = sprintf('  Bước %d: x_k = %.6g, x_{k+1} = %.6g - (%.3g)/(%.3g) = %.7g', ...
                        H(k,1), H(k,2), H(k,2), H(k,3), H(k,4), H(k,5)); %#ok<AGROW>
                else
                    lines{end+1} = sprintf('  Bước %d: x_k = %.6g, x_{k+1} = %.7g, sai số = %.3e', ...
                        H(k,1), H(k,2), H(k,3), H(k,end)); %#ok<AGROW>
                end
            end
            if size(H, 1) > 3
                lines{end+1} = sprintf('  (Xem đầy đủ %d bước trong bảng bên phải)', size(H, 1));
            end
            if isfield(res, 'converged') && ~res.converged
                lines{end+1} = sprintf('Ghi chú: %s', res.message);
            else
                lines{end+1} = sprintf('Nghiệm x* = %.10f (|f(x*)| = %.2e)', res.root, abs(res.f_root));
            end

        case 'interp'
            lines{end+1} = sprintf('Phương pháp: %s (bậc %d, %d điểm)', ...
                res.method, res.degree, numel(res.x));
            lines{end+1} = sprintf('Đa thức thu gọn: P(x) = %s', res.poly_str);
            if isfield(res, 'newton_str')
                lines{end+1} = sprintf('Dạng Newton: P(x) = %s', res.newton_str);
            end
            if ~isempty(res.x0)
                lines{end+1} = sprintf('Tại x0 = %.6g: P(%.6g) = %.10g', ...
                    res.x0, res.x0, res.y0);
            end

        case 'reg'
            lines{end+1} = sprintf('Mô hình: %s', res.method);
            lines{end+1} = sprintf('Phương trình: %s (a = %.6g, b = %.6g)', res.eq_str, res.a, res.b);
            lines{end+1} = sprintf('R^2 = %.5f, RMSE = %.5g', res.r2, res.rmse);
            if ~isempty(res.x_pred)
                lines{end+1} = sprintf('Dự đoán tại x = %.6g: y = %.10g', res.x_pred, res.y_pred);
            end

        case 'diff'
            lines{end+1} = sprintf('Phương pháp: %s', res.method);
            lines{end+1} = sprintf('Công thức: %s', res.formula);
            if ~isnan(res.df_ref)
                lines{end+1} = sprintf('f''(%.4g) = %.10f (tham chiếu %.10f, sai số %.3e)', ...
                    res.x0, res.df, res.df_ref, res.abs_err);
            else
                lines{end+1} = sprintf('f''(%.4g) = %.10f (bước h = %.4g)', res.x0, res.df, res.h);
            end

        case 'int'
            lines{end+1} = sprintf('Phương pháp: %s (N = %d, h = %.5g)', ...
                res.method, res.N, res.h);
            lines{end+1} = sprintf('Công thức: %s', res.formula);
            if ~isnan(res.I_exact)
                lines{end+1} = sprintf('I = %.10f (tham chiếu %.10f, sai số %.3e)', ...
                    res.I, res.I_exact, res.abs_err);
            else
                lines{end+1} = sprintf('I = %.10f', res.I);
            end
    end
end
