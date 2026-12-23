function run_all_tests()
% RUN_ALL_TESTS Chay kiem thu toan bo giai thuat, giao dien 6 tab,
% xuat anh chup man hinh va dong goi AppPhuongPhapTinh_Designer.mlapp.

    projDir = fileparts(fileparts(mfilename('fullpath')));
    addpath(projDir);
    addpath(fullfile(projDir, 'algorithms'));
    addpath(fullfile(projDir, 'tests'));

    fprintf('=================================================================\n');
    fprintf(' BAT DAU KIEM THU HE THONG PHUONG PHAP TINH & MATLAB APP DESIGNER \n');
    fprintf('=================================================================\n');

    % 1. Chay bo kiem thu giai thuat & truong hop bien (tuong thich Octave/MATLAB)
    ci_octave_verify;

    % 2. Khoi chay AppPhuongPhapTinh, kiem tra 6 tab & Light Theme, xuat anh 6 tab
    shotDir = fullfile(projDir, 'screenshots');
    if ~isfolder(shotDir)
        mkdir(shotDir);
    end

    fprintf('\nDang khoi chay AppPhuongPhapTinh va ket xuat anh 6 tab...\n');
    app = AppPhuongPhapTinh();
    appGuard = onCleanup(@() safeDelete(app)); %#ok<NASGU>
    drawnow;
    pause(0.8);

    assert(numel(app.TabGroup.Children) == 6, ...
        'AppPhuongPhapTinh phai co dung 6 tab.');
    verifyLightTheme(app.UIFigure);
    assert(~isempty(app.RootAxes.Children) && ~isempty(app.RootConvAxes.Children) && ...
           ~isempty(app.InterpAxes.Children) && ~isempty(app.RegAxes.Children) && ...
           ~isempty(app.DiffAxes.Children) && ~isempty(app.IntAxes.Children), ...
        'Tat ca do thi tren 5 tab tinh toan phai duoc ve day du khi khoi dong.');

    tabs = {app.TabNghiem, app.TabNoiSuy, app.TabHoiQuy, ...
            app.TabDaoHam, app.TabTichPhan, app.TabGioiThieu};
    names = {'tab1_nghiem.png', 'tab2_noisuy.png', 'tab3_hoiquy.png', ...
             'tab4_daoham.png', 'tab5_tichphan.png', 'tab6_gioithieu.png'};

    for idx = 1:numel(tabs)
        app.TabGroup.SelectedTab = tabs{idx};
        drawnow;
        pause(0.4);
        outPath = fullfile(shotDir, names{idx});
        exportapp(app.UIFigure, outPath);
        assert(isfile(outPath), sprintf('Khong tao duoc anh %s.', outPath));
        fprintf('[PASS UI %d/6] Da luu anh giao dien: %s\n', idx, outPath);
    end

    % 3. Dong goi AppPhuongPhapTinh_Designer.mlapp sach se bang MLAPPSerializer
    mlappPath = fullfile(projDir, 'AppPhuongPhapTinh_Designer.mlapp');
    mSrcPath = fullfile(projDir, 'AppPhuongPhapTinh.m');

    app.TabGroup.SelectedTab = app.TabNghiem;
    drawnow;

    codeTxt = fileread(mSrcPath);
    codeTxt = strrep(codeTxt, 'classdef AppPhuongPhapTinh', 'classdef AppPhuongPhapTinh_Designer');
    codeTxt = strrep(codeTxt, 'function app = AppPhuongPhapTinh', 'function app = AppPhuongPhapTinh_Designer');
    codeTxt = strrep(codeTxt, 'AppPhuongPhapTinh.', 'AppPhuongPhapTinh_Designer.');
    assert(isempty(regexp(codeTxt, '\nend\s*\n\s*function\s+', 'once')), ...
        'AppPhuongPhapTinh.m khong duoc co ham cuc bo nam ngoai classdef.');

    allComps = findall(app.UIFigure);
    cbProps = {'ButtonPushedFcn', 'ValueChangedFcn', 'SelectionChangedFcn', 'CellEditCallback', 'CloseRequestFcn'};
    for cIdx = 1:numel(allComps)
        for cbIdx = 1:numel(cbProps)
            if isprop(allComps(cIdx), cbProps{cbIdx})
                allComps(cIdx).(cbProps{cbIdx}) = '';
            end
        end
    end

    props = properties(app);
    for pIdx = 1:numel(props)
        pName = props{pIdx};
        comp = app.(pName);
        if isa(comp, 'matlab.ui.Figure') || isa(comp, 'matlab.graphics.Graphics')
            if ~isprop(comp, 'DesignTimeProperties')
                pDyn = addprop(comp, 'DesignTimeProperties');
                pDyn.Transient = false;
                pDyn.Hidden = true;
            end
            dtp = struct('CodeName', pName, 'GroupId', '', 'ComponentCode', {{}});
            comp.DesignTimeProperties = dtp;
        end
    end

    ser = appdesigner.internal.serialization.MLAPPSerializer(mlappPath, app.UIFigure);
    ser.ClassName = 'AppPhuongPhapTinh_Designer';
    ser.MatlabCodeText = codeTxt;
    ser.OverwriteTargetFile = true;
    ser.Metadata.Name = 'AppPhuongPhapTinh_Designer';
    ser.Metadata.Summary = 'Ứng dụng Phương pháp tính trên MATLAB App Designer';
    ser.Metadata.Description = 'Ứng dụng giải bài toán Phương pháp tính trên MATLAB App Designer.';
    if isprop(ser.Metadata, 'Author') || isfield(ser.Metadata, 'Author')
        ser.Metadata.Author = 'Lê Thanh Danh, Trần Quốc Khánh, Lê Quốc Bảo, Đỗ Hoàng Đạt';
    end
    ser.Metadata.MinimumSupportedMATLABRelease = 'R2020b';
    ser.ScreenshotPath = fullfile(shotDir, 'tab1_nghiem.png');
    ser.save();
    assert(isfile(mlappPath), 'Khong tao duoc file AppPhuongPhapTinh_Designer.mlapp.');
    fprintf('[PASS MLAPP] Da dong goi thanh cong: %s\n', mlappPath);

    clear appGuard;
    safeDelete(app);
    drawnow;

    % 4. Khoi chay va kiem tra truc tiep AppPhuongPhapTinh_Designer.mlapp
    clear AppPhuongPhapTinh_Designer;
    rehash;
    dApp = AppPhuongPhapTinh_Designer();
    dAppGuard = onCleanup(@() safeDelete(dApp)); %#ok<NASGU>
    drawnow;
    pause(0.6);

    assert(numel(dApp.TabGroup.Children) == 6, ...
        'AppPhuongPhapTinh_Designer phai co dung 6 tab.');
    verifyLightTheme(dApp.UIFigure);

    dApp.onRootSolvePushed();
    drawnow;
    assert(~isempty(dApp.RootResultEdit.Value) && ~isempty(dApp.RootTable.Data), ...
        'Callback onRootSolvePushed tren AppPhuongPhapTinh_Designer khong cap nhat ket qua.');

    dApp.onTeamValidatePushed();
    drawnow;
    assert(height(dApp.TeamMemberTable.Data) == 4 && abs(sum(double(dApp.TeamMemberTable.Data{:, 5})) - 100) < 1e-6, ...
        'Bang thanh vien tren Tab 6 phai co du 4 thanh vien voi tong ty le = 100%%.');
    assert(~isempty(dApp.TeamTotalLabel.Text), ...
        'Callback onTeamValidatePushed tren AppPhuongPhapTinh_Designer khong cap nhat nhan.');

    clear dAppGuard;
    safeDelete(dApp);
    drawnow;
    fprintf('[PASS DESIGNER] AppPhuongPhapTinh_Designer khoi chay va thuc thi callback thanh cong.\n');

    fprintf('\n=================================================================\n');
    fprintf(' HOAN TAT TOAN BO KIEM THU GIAI THUAT VA GIAO DIEN APP DESIGNER \n');
    fprintf('=================================================================\n');
end

function verifyLightTheme(fig)
    if isprop(fig, 'Theme') && ~isempty(fig.Theme)
        if isprop(fig.Theme, 'BaseColorStyle')
            assert(strcmpi(fig.Theme.BaseColorStyle, 'light'), ...
                'Giao dien phai o che do Light Theme.');
        elseif ischar(fig.Theme) || isstring(fig.Theme)
            assert(strcmpi(char(fig.Theme), 'light'), ...
                'Giao dien phai o che do Light Theme.');
        end
    end
end

function safeDelete(obj)
    if ~isempty(obj) && isvalid(obj)
        delete(obj);
    end
end
