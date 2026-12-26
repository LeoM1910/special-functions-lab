function SpecialFunctionsExplorer
%SPECIALFUNCTIONSEXPLORER 数学物理方程特殊函数交互实验台
%   直接运行本文件即可。界面可调函数族、阶数/次数、区间和显示方式，
%   并实时显示曲线、方程、递推关系、渐近行为与实零点。

families = { ...
    'Legendre：P_l 与 Q_l'; ...
    '连带 Legendre：P_l^m'; ...
    'Bessel：J_ν 与 N_ν'; ...
    'Hankel：H_ν^(1) 与 H_ν^(2)'; ...
    '修正 Bessel：I_ν 与 K_ν'; ...
    '球 Bessel：j_l 与 n_l'; ...
    '半奇数阶：J_{l+1/2} 与 J_{-(l+1/2)}'; ...
    'Gamma Γ(x) 与 digamma ψ(x)'; ...
    '误差函数 erf(x) 与 erfc(x)'};

fig = uifigure( ...
    'Name','数学物理方程 · 特殊函数交互实验室', ...
    'Position',[80 70 1220 760], ...
    'Color',[0.965 0.973 0.985], ...
    'CloseRequestFcn',@closeApp);

mainGrid = uigridlayout(fig,[1 2]);
mainGrid.ColumnWidth = {310,'1x'};
mainGrid.RowHeight = {'1x'};
mainGrid.Padding = [12 12 12 12];
mainGrid.ColumnSpacing = 12;

controlPanel = uipanel(mainGrid, ...
    'Title','参数与观察方式', ...
    'FontWeight','bold', ...
    'BackgroundColor',[1 1 1]);
controlPanel.Layout.Row = 1;
controlPanel.Layout.Column = 1;

rightPanel = uipanel(mainGrid, ...
    'Title','函数曲线与性质', ...
    'FontWeight','bold', ...
    'BackgroundColor',[1 1 1]);
rightPanel.Layout.Row = 1;
rightPanel.Layout.Column = 2;

leftGrid = uigridlayout(controlPanel,[17 2]);
leftGrid.RowHeight = repmat({30},1,17);
leftGrid.RowHeight{1} = 44;
leftGrid.RowHeight{2} = 32;
leftGrid.RowHeight{17} = 44;
leftGrid.ColumnWidth = {104,'1x'};
leftGrid.Padding = [10 10 10 10];
leftGrid.RowSpacing = 7;
leftGrid.ColumnSpacing = 8;

familyDD = uidropdown(leftGrid, ...
    'Items',families, ...
    'Value',families{3}, ...
    'FontWeight','bold', ...
    'ValueChangedFcn',@familyChanged);
familyDD.Layout.Row = 1;
familyDD.Layout.Column = [1 2];

lSpinner = uispinner(leftGrid, ...
    'Limits',[0 20], ...
    'Step',1, ...
    'RoundFractionalValues','on', ...
    'Value',3, ...
    'ValueDisplayFormat','%d', ...
    'ValueChangedFcn',@controlsChanged);
lSpinner.Layout.Row = 2;
lSpinner.Layout.Column = 2;
lLabel = uilabel(leftGrid,'Text','整数阶 l','HorizontalAlignment','right');
lLabel.Layout.Row = 2;
lLabel.Layout.Column = 1;

nuSpinner = uispinner(leftGrid, ...
    'Limits',[0 20], ...
    'Step',0.1, ...
    'RoundFractionalValues','off', ...
    'Value',3.0, ...
    'ValueDisplayFormat','%.2f', ...
    'ValueChangedFcn',@controlsChanged);
nuSpinner.Layout.Row = 3;
nuSpinner.Layout.Column = 2;
nuLabel = uilabel(leftGrid,'Text','实数阶 ν','HorizontalAlignment','right');
nuLabel.Layout.Row = 3;
nuLabel.Layout.Column = 1;

mSpinner = uispinner(leftGrid, ...
    'Limits',[0 20], ...
    'Step',1, ...
    'RoundFractionalValues','on', ...
    'Value',1, ...
    'ValueDisplayFormat','%d', ...
    'ValueChangedFcn',@controlsChanged);
mSpinner.Layout.Row = 4;
mSpinner.Layout.Column = 2;
mLabel = uilabel(leftGrid,'Text','次数 m','HorizontalAlignment','right');
mLabel.Layout.Row = 4;
mLabel.Layout.Column = 1;

xminEdit = uieditfield(leftGrid,'numeric', ...
    'Value',0.08, ...
    'ValueDisplayFormat','%.3f', ...
    'ValueChangedFcn',@controlsChanged);
xminEdit.Layout.Row = 5;
xminEdit.Layout.Column = 2;
xminLabel = uilabel(leftGrid,'Text','x 最小值','HorizontalAlignment','right');
xminLabel.Layout.Row = 5;
xminLabel.Layout.Column = 1;

xmaxEdit = uieditfield(leftGrid,'numeric', ...
    'Value',20, ...
    'ValueDisplayFormat','%.3f', ...
    'ValueChangedFcn',@controlsChanged);
xmaxEdit.Layout.Row = 6;
xmaxEdit.Layout.Column = 2;
xmaxLabel = uilabel(leftGrid,'Text','x 最大值','HorizontalAlignment','right');
xmaxLabel.Layout.Row = 6;
xmaxLabel.Layout.Column = 1;

sampleSpinner = uispinner(leftGrid, ...
    'Limits',[200 6000], ...
    'Step',100, ...
    'RoundFractionalValues','on', ...
    'Value',1600, ...
    'ValueDisplayFormat','%d', ...
    'ValueChangedFcn',@controlsChanged);
sampleSpinner.Layout.Row = 7;
sampleSpinner.Layout.Column = 2;
sampleLabel = uilabel(leftGrid,'Text','采样点数','HorizontalAlignment','right');
sampleLabel.Layout.Row = 7;
sampleLabel.Layout.Column = 1;

complexModes = {'实部 Re','虚部 Im','模 |f|','相位 angle'};
modeDD = uidropdown(leftGrid, ...
    'Items',complexModes, ...
    'Value',complexModes{1}, ...
    'ValueChangedFcn',@controlsChanged);
modeDD.Layout.Row = 8;
modeDD.Layout.Column = 2;
modeLabel = uilabel(leftGrid,'Text','复函数显示','HorizontalAlignment','right');
modeLabel.Layout.Row = 8;
modeLabel.Layout.Column = 1;

secondCheck = uicheckbox(leftGrid, ...
    'Text','显示第二解 / 对照函数', ...
    'Value',true, ...
    'ValueChangedFcn',@controlsChanged);
secondCheck.Layout.Row = 9;
secondCheck.Layout.Column = [1 2];

zeroCheck = uicheckbox(leftGrid, ...
    'Text','标注第一函数的实零点', ...
    'Value',true, ...
    'ValueChangedFcn',@controlsChanged);
zeroCheck.Layout.Row = 10;
zeroCheck.Layout.Column = [1 2];

derivativeCheck = uicheckbox(leftGrid, ...
    'Text','叠加第一函数的一阶导数', ...
    'Value',false, ...
    'ValueChangedFcn',@controlsChanged);
derivativeCheck.Layout.Row = 11;
derivativeCheck.Layout.Column = [1 2];

logCheck = uicheckbox(leftGrid, ...
    'Text','纵轴使用对数刻度（仅正实值有效）', ...
    'Value',false, ...
    'ValueChangedFcn',@controlsChanged);
logCheck.Layout.Row = 12;
logCheck.Layout.Column = [1 2];

gridCheck = uicheckbox(leftGrid, ...
    'Text','显示坐标网格', ...
    'Value',true, ...
    'ValueChangedFcn',@controlsChanged);
gridCheck.Layout.Row = 13;
gridCheck.Layout.Column = [1 2];

updateButton = uibutton(leftGrid,'push', ...
    'Text','立即重绘', ...
    'ButtonPushedFcn',@controlsChanged);
updateButton.Layout.Row = 14;
updateButton.Layout.Column = 1;

resetButton = uibutton(leftGrid,'push', ...
    'Text','恢复默认','ButtonPushedFcn',@resetDefaults);
resetButton.Layout.Row = 14;
resetButton.Layout.Column = 2;

saveButton = uibutton(leftGrid,'push', ...
    'Text','保存当前图像…','ButtonPushedFcn',@saveImage);
saveButton.Layout.Row = 15;
saveButton.Layout.Column = [1 2];

helpButton = uibutton(leftGrid,'push', ...
    'Text','怎样用这个程序观察性质？','ButtonPushedFcn',@showHelp);
helpButton.Layout.Row = 16;
helpButton.Layout.Column = [1 2];

statusLabel = uilabel(leftGrid, ...
    'Text','就绪', ...
    'FontColor',[0.22 0.33 0.46], ...
    'HorizontalAlignment','left');
statusLabel.Layout.Row = 17;
statusLabel.Layout.Column = [1 2];

rightGrid = uigridlayout(rightPanel,[2 1]);
rightGrid.RowHeight = {'1x',180};
rightGrid.ColumnWidth = {'1x'};
rightGrid.Padding = [6 6 6 6];
rightGrid.RowSpacing = 5;

ax = uiaxes(rightGrid);
ax.Layout.Row = 1;
ax.Layout.Column = 1;
ax.FontName = 'Microsoft YaHei UI';
ax.FontSize = 11;
ax.Box = 'on';

infoBox = uitextarea(rightGrid, ...
    'Editable','off', ...
    'FontName','Microsoft YaHei UI', ...
    'FontSize',10.5, ...
    'BackgroundColor',[0.965 0.978 0.992], ...
    'Value',{'正在初始化…'});
infoBox.Layout.Row = 2;
infoBox.Layout.Column = 1;

familyChanged([],[]);

% -------------------------------------------------------------------------
function familyChanged(~,~)
    resetButton.Enable = 'on';
    value = familyDD.Value;

    lSpinner.Enable = 'off';
    nuSpinner.Enable = 'off';
    mSpinner.Enable = 'off';
    modeDD.Enable = 'off';
    secondCheck.Enable = 'on';
    zeroCheck.Enable = 'on';
    derivativeCheck.Enable = 'on';

    if startsWith(value,'Legendre')
        lSpinner.Enable = 'on'; mSpinner.Enable = 'off';
        xminEdit.Value = -0.995; xmaxEdit.Value = 0.995;
        lSpinner.Value = 4; modeDD.Value = '实部 Re';
        zeroCheck.Value = true;
    elseif startsWith(value,'连带')
        lSpinner.Enable = 'on'; mSpinner.Enable = 'on';
        xminEdit.Value = -0.99; xmaxEdit.Value = 0.99;
        lSpinner.Value = 4; mSpinner.Value = min(mSpinner.Value,max(1,mSpinner.Value));
        if mSpinner.Value > lSpinner.Value, mSpinner.Value = 1; end
        mSpinner.Limits = [0 lSpinner.Value];
        modeDD.Value = '实部 Re';
        zeroCheck.Value = true;
    elseif startsWith(value,'Bessel')
        nuSpinner.Enable = 'on';
        xminEdit.Value = 0.05; xmaxEdit.Value = 20;
        nuSpinner.Value = 3; modeDD.Value = '实部 Re';
        zeroCheck.Value = true;
    elseif startsWith(value,'Hankel')
        nuSpinner.Enable = 'on'; modeDD.Enable = 'on';
        xminEdit.Value = 0.08; xmaxEdit.Value = 20;
        nuSpinner.Value = 3; modeDD.Value = '模 |f|';
        zeroCheck.Value = false;
    elseif startsWith(value,'修正 Bessel')
        nuSpinner.Enable = 'on';
        xminEdit.Value = 0.12; xmaxEdit.Value = 8;
        nuSpinner.Value = 1.5; modeDD.Value = '实部 Re';
        zeroCheck.Value = false;
    elseif startsWith(value,'球 Bessel')
        lSpinner.Enable = 'on';
        xminEdit.Value = 0.08; xmaxEdit.Value = 20;
        lSpinner.Value = 2; modeDD.Value = '实部 Re';
        zeroCheck.Value = true;
    elseif startsWith(value,'半奇数')
        lSpinner.Enable = 'on';
        xminEdit.Value = 0.08; xmaxEdit.Value = 20;
        lSpinner.Value = 2; modeDD.Value = '实部 Re';
        zeroCheck.Value = true;
    elseif startsWith(value,'Gamma')
        xminEdit.Value = 0.12; xmaxEdit.Value = 8;
        modeDD.Value = '实部 Re'; zeroCheck.Value = false;
    elseif startsWith(value,'误差')
        xminEdit.Value = -3; xmaxEdit.Value = 3;
        modeDD.Value = '实部 Re'; zeroCheck.Value = true;
    end
    updatePlot();
end

% -------------------------------------------------------------------------
function controlsChanged(~,~)
    if startsWith(familyDD.Value,'连带')
        if lSpinner.Value < mSpinner.Value
            mSpinner.Value = lSpinner.Value;
        end
        mSpinner.Limits = [0 lSpinner.Value];
    end
    updatePlot();
end

% -------------------------------------------------------------------------
function resetDefaults(~,~)
    familyDD.Value = families{3};
    lSpinner.Value = 3;
    nuSpinner.Value = 3;
    mSpinner.Value = 1;
    complexMode = '实部 Re';
    modeDD.Value = complexMode;
    secondCheck.Value = true;
    zeroCheck.Value = true;
    derivativeCheck.Value = false;
    logCheck.Value = false;
    gridCheck.Value = true;
    sampleSpinner.Value = 1600;
    familyChanged([],[]);
end

% -------------------------------------------------------------------------
function updatePlot(~,~)
    if isempty(fig) || ~isvalid(fig), return; end
    statusLabel.Text = '正在计算…';
    drawnow limitrate

    xmin = double(xminEdit.Value);
    xmax = double(xmaxEdit.Value);
    if ~isfinite(xmin) || ~isfinite(xmax) || xmin >= xmax
        cla(ax);
        title(ax,'区间无效：请保证 xmin < xmax','Color',[0.75 0.1 0.1]);
        infoBox.Value = {'区间无效。','请令 x 最小值严格小于 x 最大值。'};
        statusLabel.Text = '输入错误';
        return;
    end
    N = max(200,round(sampleSpinner.Value));
    x = linspace(xmin,xmax,N);
    cla(ax);
    hold(ax,'on');

    y1 = []; y2 = []; name1 = ''; name2 = ''; yLabelText = '';
    propertyText = ''; equationText = '';
    isComplexFamily = false;
    family = familyDD.Value;

    try
        if startsWith(family,'Legendre')
            l = round(lSpinner.Value);
            y1 = legendrePint(l,x);
            y2 = legendreQint(l,x);
            name1 = sprintf('P_%d(x)',l);
            name2 = sprintf('Q_%d(x)',l);
            yLabelText = '函数值';
            equationText = '(1-x^2)y'''' - 2xy'' + l(l+1)y = 0';
            propertyText = sprintf([ ...
                '当前：l = %d。\n' ...
                'P_l(-x)=(-1)^l P_l(x)，P_l(1)=1。\n' ...
                'Q_l 在 x=±1 对数发散，球面有界问题舍去 Q_l。\n' ...
                '生成函数：(1-2xt+t^2)^(-1/2)=ΣP_l(x)t^l。'],l);
        elseif startsWith(family,'连带')
            l = round(lSpinner.Value);
            m = min(round(mSpinner.Value),l);
            y1 = associatedP(l,m,x);
            y2 = [];
            name1 = sprintf('P_%d^%d(x)',l,m);
            yLabelText = '函数值';
            equationText = '(1-x^2)y''''-2xy''+[l(l+1)-m^2/(1-x^2)]y=0';
            propertyText = sprintf([ ...
                '当前：l = %d，m = %d。\n' ...
                'P_l^m=(-1)^m(1-x^2)^(m/2) d^mP_l/dx^m。\n' ...
                'P_l^{-m}=(-1)^m (l-m)!/(l+m)! P_l^m。\n' ...
                'm≠0 时 P_l^m(±1)=0；极轴行为由 (1-x^2)^(m/2) 控制。'],l,m);
        elseif startsWith(family,'Bessel')
            nu = double(nuSpinner.Value);
            y1 = besselj(nu,x);
            y2 = bessely(nu,x);
            name1 = sprintf('J_{%.2g}(x)',nu);
            name2 = sprintf('N_{%.2g}(x)',nu);
            yLabelText = '函数值';
            equationText = 'x^2y''''+xy''+(x^2-ν^2)y=0';
            propertyText = sprintf([ ...
                '当前：ν = %.2f。\n' ...
                '原点：J_ν~（x/2)^ν/Γ(ν+1)，N_ν 在 x=0 奇异。\n' ...
                '递推：J_{ν-1}+J_{ν+1}=2νJ_ν/x。\n' ...
                'J_ν 零点决定圆膜频率；N_ν 用于圆环或外域。'],nu);
        elseif startsWith(family,'Hankel')
            nu = double(nuSpinner.Value);
            y1 = besselh(nu,1,x);
            y2 = besselh(nu,2,x);
            name1 = sprintf('H_{%.2g}^{(1)}(x)',nu);
            name2 = sprintf('H_{%.2g}^{(2)}(x)',nu);
            yLabelText = '按右侧显示方式变换后的值';
            isComplexFamily = true;
            equationText = 'H_ν^(1)=J_ν+iN_ν，H_ν^(2)=J_ν-iN_ν';
            propertyText = sprintf([ ...
                '当前：ν = %.2f。\n' ...
                'e^{-iωt}H_ν^(1) 表示出射柱面波。\n' ...
                'e^{-iωt}H_ν^(2) 表示入射/会聚柱面波。\n' ...
                '尝试切换“实部/虚部/模/相位”观察螺旋结构。'],nu);
        elseif startsWith(family,'修正 Bessel')
            nu = double(nuSpinner.Value);
            y1 = besseli(nu,x);
            y2 = besselk(nu,x);
            name1 = sprintf('I_{%.2g}(x)',nu);
            name2 = sprintf('K_{%.2g}(x)',nu);
            yLabelText = '函数值';
            equationText = 'x^2y''''+xy''-(x^2+ν^2)y=0';
            propertyText = sprintf([ ...
                '当前：ν = %.2f。\n' ...
                'I_ν 在 x>0 为正且增长；K_ν 在 x=0 奇异且衰减。\n' ...
                'I_ν 用于圆盘内正则解；K_ν 用于外域衰减解。\n' ...
                '尝试勾选对数纵轴看指数增长/衰减。'],nu);
        elseif startsWith(family,'球 Bessel')
            l = round(lSpinner.Value);
            [y1,y2] = sphericalJn(l,x);
            name1 = sprintf('j_%d(x)',l);
            name2 = sprintf('n_%d(x)',l);
            yLabelText = '函数值';
            equationText = 'x^2y''''+2xy''+[x^2-l(l+1)]y=0';
            propertyText = sprintf([ ...
                '当前：l = %d。\n' ...
                'j_l~x^l/(2l+1)!!（原点正则）；n_l~-(2l-1)!!/x^{l+1}。\n' ...
                '无穷远：振幅约 1/x 的驻波。\n' ...
                'j_l 零点给出球内 Helmholtz 模态。'],l);
        elseif startsWith(family,'半奇数')
            l = round(lSpinner.Value);
            nu = l + 0.5;
            y1 = besselj(nu,x);
            y2 = besselj(-nu,x);
            name1 = sprintf('J_{%g+1/2}(x)',l);
            name2 = sprintf('J_{-%g-1/2}(x)',l);
            yLabelText = '函数值';
            equationText = 'x^2y''''+xy''+[x^2-(l+1/2)^2]y=0';
            propertyText = sprintf([ ...
                '当前：l = %d，阶数 ν = %.1f。\n' ...
                'J_{1/2}=sqrt(2/(πx))sin x，J_{-1/2}=sqrt(2/(πx))cos x。\n' ...
                '任意半奇数阶都可由递推化为 sin x、cos x 与幂函数。'],l,nu);
        elseif startsWith(family,'Gamma')
            y1 = gamma(x);
            if exist('psi','file') == 2 || exist('psi','builtin') == 5
                y2 = psi(x);
            else
                y2 = numericalDigamma(x);
            end
            name1 = 'Γ(x)'; name2 = 'ψ(x)=Γ''(x)/Γ(x)';
            yLabelText = '函数值';
            equationText = 'Γ(x+1)=xΓ(x)，ψ(x+1)=ψ(x)+1/x';
            propertyText = [ ...
                'Gamma 在 x=0,-1,-2,… 有单极点；x>0 时 Γ>0。' char(10) ...
                'digamma ψ 是 lnΓ 的导数，在 x→0+ 时趋于 -∞。' char(10) ...
                '尝试 xmin<0 观察极点附近的符号与发散。'];
        elseif startsWith(family,'误差')
            y1 = erf(x); y2 = erfc(x);
            name1 = 'erf(x)'; name2 = 'erfc(x)';
            yLabelText = '函数值';
            equationText = 'erf(x)=2/sqrt(π) ∫_0^x e^{-t^2}dt';
            propertyText = [ ...
                'erf 为奇函数，erf(0)=0，erf(+∞)=1。' char(10) ...
                'erfc=1-erf，erfc(0)=1，erfc(+∞)=0。' char(10) ...
                '半无界热传导：u/u_0=erfc[x/(2sqrt(κt))]。'];
            isComplexFamily = false;
        end
    catch ME
        cla(ax);
        title(ax,'计算失败','Color',[0.75 0.1 0.1]);
        infoBox.Value = {'计算失败：',ME.message};
        statusLabel.Text = '计算失败';
        return;
    end

    if derivativeCheck.Value && ~isempty(y1)
        dydx = gradient(y1,x);
        if isComplexFamily
            dydxPlot = transformComplex(dydx,modeDD.Value);
        else
            dydxPlot = real(dydx);
        end
    else
        dydxPlot = [];
    end

    if isComplexFamily
        plot1 = transformComplex(y1,modeDD.Value);
        plot2 = transformComplex(y2,modeDD.Value);
    else
        plot1 = real(y1);
        plot2 = real(y2);
    end

    plot(ax,x,plot1,'LineWidth',2.2,'Color',[0.05 0.35 0.68], ...
        'DisplayName',name1);
    legendEntries = {name1};
    if secondCheck.Value && ~isempty(plot2)
        plot(ax,x,plot2,'LineWidth',1.7,'LineStyle','--', ...
            'Color',[0.86 0.32 0.12],'DisplayName',name2);
        legendEntries{end+1} = name2; %#ok<AGROW>
    end
    if ~isempty(dydxPlot)
        plot(ax,x,dydxPlot,'LineWidth',1.25,'LineStyle',':', ...
            'Color',[0.15 0.58 0.36],'DisplayName',['d/dx ',name1]);
        legendEntries{end+1} = ['d/dx ',name1]; %#ok<AGROW>
    end

    rootText = '本区间未找到可标注实零点';
    if zeroCheck.Value && ~isComplexFamily && isreal(y1)
        [roots1,residual] = findRealZeros(y1,x,12);
        good = isfinite(residual) & abs(residual) < 5e-4;
        roots1 = roots1(good);
        if ~isempty(roots1)
            yRoots = interp1(x,real(y1),roots1,'linear','extrap');
            plot(ax,roots1,yRoots,'o','MarkerSize',6, ...
                'MarkerFaceColor',[0.9 0.2 0.2], ...
                'MarkerEdgeColor',[0.55 0.05 0.05], ...
                'DisplayName','实零点');
            legendEntries{end+1} = '实零点';
            rootText = ['第一函数在区间内的前若干实零点：' ...
                strjoin(compose('%.4g',roots1(:).'),', ')];
        end
    end

    if gridCheck.Value
        grid(ax,'on');
    else
        grid(ax,'off');
    end
    xlabel(ax,'x');
    ylabel(ax,yLabelText);
    title(ax,family,'Interpreter','none');
    if numel(legendEntries) >= 1
        legend(ax,legendEntries,'Location','best','Interpreter','none');
    end

    finitePrimary = plot1(isfinite(plot1));
    if logCheck.Value && ~isComplexFamily && ~isempty(finitePrimary) ...
            && all(finitePrimary>0)
        ax.YScale = 'log';
        lo = min(finitePrimary); hi = max(finitePrimary);
        if lo < hi
            ax.YLim = [lo/1.08, hi*1.08];
        end
    else
        ax.YScale = 'linear';
        if ~isempty(finitePrimary)
            if startsWith(family,'Gamma') && numel(finitePrimary)>20
                sortedValues = sort(finitePrimary);
                i1 = max(1,round(0.04*numel(sortedValues)));
                i2 = min(numel(sortedValues),round(0.96*numel(sortedValues)));
                lo = sortedValues(i1); hi = sortedValues(i2);
            else
                lo = min(finitePrimary); hi = max(finitePrimary);
            end
            if isfinite(lo) && isfinite(hi)
                if lo == hi
                    pad = max(0.5,0.1*abs(lo));
                else
                    pad = 0.08*(hi-lo);
                end
                ax.YLim = [lo-pad, hi+pad];
            end
        end
        if logCheck.Value && ~isComplexFamily
            statusLabel.Text = '含非正值，已自动保持线性纵轴';
        end
    end
    hold(ax,'off');

    infoBox.Value = { ...
        ['方程 / 定义：' equationText]; ...
        propertyText; ...
        rootText; ...
        '操作建议：先固定 x 区间，再逐步改变阶数；观察 x→0、x→∞、奇偶性、零点与奇异性。'};
    if isempty(strfind(statusLabel.Text,'自动'))
        statusLabel.Text = sprintf('已更新：%s',family);
    end
end

% -------------------------------------------------------------------------
function y = transformComplex(z,mode)
    switch mode
        case '实部 Re', y = real(z);
        case '虚部 Im', y = imag(z);
        case '模 |f|', y = abs(z);
        case '相位 angle', y = angle(z);
        otherwise, y = real(z);
    end
end

% -------------------------------------------------------------------------
function [rootsOut,resOut] = findRealZeros(y,x,maxRoots)
    rootsOut = zeros(1,0); resOut = zeros(1,0);
    y = real(y);
    valid = isfinite(y);
    if nnz(valid) < 3, return; end
    idxCandidates = find(valid(1:end-1) & valid(2:end));
    for k = idxCandidates
        if y(k) == 0
            r = x(k); res = 0;
        elseif y(k)*y(k+1) < 0
            try
                r = fzero(@(xx) interp1(x,y,xx,'linear','extrap'), ...
                    [x(k) x(k+1)]);
                res = interp1(x,y,r,'linear','extrap');
            catch
                continue;
            end
        else
            continue;
        end
        if isempty(rootsOut) || abs(r-rootsOut(end)) > 1e-5*max(1,abs(r))
            rootsOut(end+1)=r; %#ok<AGROW>
            resOut(end+1)=res; %#ok<AGROW>
            if numel(rootsOut) >= maxRoots, break; end
        end
    end
end

% -------------------------------------------------------------------------
function saveImage(~,~)
    [file,path] = uiputfile( ...
        {'*.png','PNG 图像';'*.pdf','PDF 图像';'*.fig','MATLAB 图形'}, ...
        '保存特殊函数图像','special_function_plot');
    if isequal(file,0), return; end
    fullName = fullfile(path,file);
    try
        [~,~,ext] = fileparts(fullName);
        if strcmpi(ext,'.fig')
            error('saveSafe','请使用 PNG 或 PDF；当前图为界面坐标轴。');
        else
            exportgraphics(ax,fullName,'Resolution',220,'BackgroundColor','white');
        end
        statusLabel.Text = ['图像已保存：' fullName];
    catch ME
        uialert(fig,ME.message,'保存失败');
    end
end

% -------------------------------------------------------------------------
function showHelp(~,~)
    msg = [ ...
        '推荐观察顺序：' char(10) ...
        '1. Legendre：固定 l，观察 (-1)^l 对称性、l 个实零点与 Q_l 端点发散。' char(10) ...
        '2. 连带 Legendre：固定 l 改 m，观察极轴处趋零及多一个 (1-x²)^(m/2) 因子。' char(10) ...
        '3. Bessel：增大 ν，观察原点 x^ν 行为、Jν 与 Nν 相位差以及更多零点。' char(10) ...
        '4. 修正 Bessel：勾选对数纵轴，比较 Iν 的增长与 Kν 的衰减。' char(10) ...
        '5. Spherical Bessel：比较 l=0,1,2，原点附近分别为常数、x、x² 量级。' char(10) ...
        '6. Hankel：切换实部、虚部、模和相位，理解出射/入射柱面波。' char(10) ...
        '7. Gamma：把区间设为 xmin=-3，可观察负整数极点。'];
    uialert(fig,msg,'使用提示','Icon','info');
end

% -------------------------------------------------------------------------
function closeApp(~,~)
    delete(fig);
end

end

% ========================== 本地数值函数 ==================================

function p = legendrePint(n,x)
    x = double(x);
    if n == 0
        p = ones(size(x)); return;
    elseif n == 1
        p = x; return;
    end
    p0 = ones(size(x));
    p1 = x;
    for k = 1:n-1
        pk = ((2*k+1)*x.*p1-k*p0)/(k+1);
        p0 = p1; p1 = pk;
    end
    p = p1;
end

function q = legendreQint(n,x)
    x = double(x);
    % 实区间 [-1,1] 上的标准实值 Q_n；区间外的对数取绝对值。
    q0 = 0.5*log(abs((1+x)./(1-x)));
    if n == 0, q = q0; return; end
    q1 = x.*q0-1;
    if n == 1, q = q1; return; end
    qm1 = q0; qcur = q1;
    for k = 1:n-1
        qn = ((2*k+1)*x.*qcur-k*qm1)/(k+1);
        qm1 = qcur; qcur = qn;
    end
    q = qcur;
end

function p = associatedP(l,m,x)
    x = double(x);
    if m < 0 || m > l
        p = zeros(size(x)); return;
    end
    if m == 0
        p = legendrePint(l,x); return;
    end
    % Condon–Shortley 相位。
    pmm = ones(size(x));
    if m > 0
        factor = sqrt(max(0,1-x.^2));
        for k = 1:m
            pmm = -(2*k-1)*factor.*pmm;
        end
    end
    if l == m
        p = pmm; return;
    end
    pm1 = (2*m+1)*x.*pmm;
    if l == m+1
        p = pm1; return;
    end
    for k = m+2:l
        pk = ((2*k-1)*x.*pm1-(k+m-1)*pmm)/(k-m);
        pmm = pm1; pm1 = pk;
    end
    p = pm1;
end

function [j,n] = sphericalJn(l,x)
    x = double(x);
    nu = l+0.5;
    j = zeros(size(x)); n = zeros(size(x));
    pos = x > 0;
    if any(pos)
        pref = sqrt(pi./(2*x(pos)));
        j(pos) = pref.*besselj(nu,x(pos));
        n(pos) = pref.*bessely(nu,x(pos));
    end
    zero = ~pos;
    if any(zero)
        if l == 0
            j(zero) = 1;
        else
            j(zero) = 0;
        end
        n(zero) = -Inf;
    end
end

function y = numericalDigamma(x)
    % 仅在 MATLAB 找不到 psi 时使用。
    x = double(x);
    y = zeros(size(x));
    for k = 1:numel(x)
        z = x(k);
        if z > 0
            y(k) = centralDigamma(z);
        elseif abs(z-round(z)) < eps(max(1,abs(z)))
            y(k) = NaN;
        else
            y(k) = centralDigamma(z+ceil(1-z))- ...
                sum(1./(z:z+ceil(1-z)-1));
        end
    end
end

function v = centralDigamma(z)
    acc = 0;
    while z < 8
        acc = acc-1/z;
        z = z+1;
    end
    v = acc+log(z)-1/(2*z)-1/(12*z^2)+1/(120*z^4)-1/(252*z^6);
end
