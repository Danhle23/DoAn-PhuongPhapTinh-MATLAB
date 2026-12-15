function lines = giai_thich_tung_buoc(domain, res)
% GIAI_THICH_TUNG_BUOC Sinh tom tat ket qua va cac buoc tinh toan bang tieng Viet

    lines = {};
    switch lower(domain)
        case 'root'
            lines{end+1} = sprintf('Phương pháp: %s', res.method);
            H = res.history;
            nShow = min(3, size(H, 1));
            for k = 1:nShow
                if ~isempty(strfind(char(res.method), 'Chia'))
                    lines{end+1} = sprintf('  - Bước %d: Khoảng [%.5g, %.5g], trung điểm c = %.6g, f(c) = %.3e, sai số = %.3e', ...
                        H(k,1), H(k,2), H(k,3), H(k,4), H(k,5), H(k,6)); %#ok<AGROW>
                elseif ~isempty(strfind(char(res.method), 'Newton'))
                    lines{end+1} = sprintf('  - Bước %d: x_k = %.6g, x_{k+1} = %.6g - (%.3g)/(%.3g) = %.7g', ...
                        H(k,1), H(k,2), H(k,2), H(k,3), H(k,4), H(k,5)); %#ok<AGROW>
                else
                    lines{end+1} = sprintf('  - Bước %d: x_k = %.6g -> x_{k+1} = %.7g (sai số = %.3e)', ...
                        H(k,1), H(k,2), H(k,3), H(k,end)); %#ok<AGROW>
                end
            end
            if size(H, 1) > 3
                lines{end+1} = sprintf('  ... (tổng cộng %d bước lặp trong bảng bên phải)', size(H, 1));
            end
            if isfield(res, 'converged') && ~res.converged
                lines{end+1} = sprintf('Lưu ý: %s', res.message);
            else
                lines{end+1} = sprintf('Kết luận: Nghiệm x* = %.10f (f(x*) = %.2e).', res.root, res.f_root);
            end

        case 'interp'
            lines{end+1} = sprintf('Phương pháp: %s (Đa thức bậc %d qua %d điểm)', ...
                res.method, res.degree, numel(res.x));
            lines{end+1} = sprintf('- Đa thức thu gọn: P(x) = %s', res.poly_str);
            if isfield(res, 'newton_str')
                lines{end+1} = sprintf('- Dạng Newton: P(x) = %s', res.newton_str);
            end
            if ~isempty(res.x0)
                lines{end+1} = sprintf('- Giá trị tại x0 = %.6g: P(%.6g) = %.10g.', ...
                    res.x0, res.x0, res.y0);
            end

        case 'reg'
            lines{end+1} = sprintf('Mô hình hồi quy: %s', res.method);
            lines{end+1} = sprintf('- Phương trình: %s (a = %.6g, b = %.6g)', res.eq_str, res.a, res.b);
            lines{end+1} = sprintf('- Chỉ số khớp: R^2 = %.5f (%.2f%% phương sai giải thích được) | RMSE = %.5g', ...
                res.r2, res.r2 * 100, res.rmse);
            if ~isempty(res.x_pred)
                lines{end+1} = sprintf('Kết luận dự đoán: Tại x = %.6g -> y = %.10g.', res.x_pred, res.y_pred);
            end

        case 'diff'
            lines{end+1} = sprintf('Phương pháp đạo hàm: %s', res.method);
            lines{end+1} = sprintf('- Công thức: %s', res.formula);
            if ~isnan(res.df_ref)
                lines{end+1} = sprintf('Kết quả: f''(%.4g) = %.10f | Tham chiếu = %.10f | Sai số = %.3e.', ...
                    res.x0, res.df, res.df_ref, res.abs_err);
            else
                lines{end+1} = sprintf('Kết quả từ dữ liệu đo: f''(%.4g) = %.10f (bước h ≈ %.4g).', res.x0, res.df, res.h);
            end

        case 'int'
            lines{end+1} = sprintf('Phương pháp tích phân: %s (N = %d khoảng, h = %.5g)', ...
                res.method, res.N, res.h);
            lines{end+1} = sprintf('- Công thức: %s', res.formula);
            if ~isnan(res.I_exact)
                lines{end+1} = sprintf('Kết quả: I = %.10f | Tham chiếu = %.10f | Sai số = %.3e.', ...
                    res.I, res.I_exact, res.abs_err);
            else
                lines{end+1} = sprintf('Kết quả từ dữ liệu đo: I = %.10f.', res.I);
            end
    end
end
