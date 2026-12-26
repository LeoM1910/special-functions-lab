# Special Functions Interactive Lab

数学物理方程特殊函数可视化与公式数值验证工具。项目以**免安装离线网页版**为主，同时保留 MATLAB 版本。

> 仓库只包含程序代码、使用说明和界面截图，不包含课程讲义、试卷 PDF 或扫描题面。

## 在线演示

推送到 GitHub 并启用 Pages 后，网页版可直接在线访问：

```text
https://<你的 GitHub 用户名>.github.io/special-functions-lab/
```

Pages 工作流已配置在 `.github/workflows/pages.yml`。

## 功能

### 1. 函数曲线探索

可实时调整整数阶 \(l\)、实数阶 \(\nu\)、次数 \(m\)、观察区间和复函数显示方式：

- Legendre：\(P_l,Q_l\)
- 连带 Legendre：\(P_l^m\)
- Bessel：\(J_\nu,N_\nu\)
- Hankel：\(H_\nu^{(1)},H_\nu^{(2)}\)
- 修正 Bessel：\(I_\nu,K_\nu\)
- 球 Bessel：\(j_l,n_l\)
- 半奇数阶 Bessel 函数
- Gamma 与 digamma
- 误差函数 erf 与 erfc

支持显示第二解、实零点、一阶导数、对数纵轴，以及 Hankel 函数的实部、虚部、模和相位。

### 2. 重要公式图像验证

网页版的“公式验证”模式比较恒等式左右两边，并在下图给出对数绝对残差：

\[
\text{residual}(x)=\left|L(x)-R(x)\right|.
\]

目前验证项目：

- Legendre 三项递推
- Legendre 导数公式
- Legendre 生成函数截断收敛
- 连带 Legendre 相邻阶递推和镜像对称
- Bessel 相邻阶递推、乘幂导数和 \(J_\nu,N_\nu\) Wronskian
- Hankel Wronskian 和模恒等式
- 修正 Bessel 递推和 \(I_\nu,K_\nu\) Wronskian
- 球 Bessel 相邻阶递推和原点渐近
- 半奇数阶 Bessel 初等形式
- Gamma 递推和反射公式
- erf/erfc 互补关系和奇偶性

## 快速运行

### 浏览器：无需 MATLAB

直接双击：

```text
index.html
```

整个应用是单个离线 HTML 文件，不需要联网、不需要 MATLAB、不需要安装依赖。建议使用 Edge 或 Chrome。

URL 参数可保存一个观察状态，例如：

```text
index.html?mode=verify&family=bessel&identity=rec&nu=3&xmin=0.3&xmax=15
```

### MATLAB R2024b

进入 ``，在 MATLAB 中运行：

```matlab
SpecialFunctionsExplorer
```

或在 Windows 上双击 `启动特殊函数实验室.bat`。程序使用 MATLAB 自带的 `besselj`、`bessely`、`besseli`、`besselk`、`gamma`、`erf` 等函数，不依赖 Simulink。

## 界面

### MATLAB 版

![MATLAB preview](matlab-preview.png)

### 免安装网页版

![Web preview](web-preview.png)

### 公式数值验证

![Formula verification](formula-verification.png)

## 目录结构

```text
special-functions-lab/
├─ web/
│  └─ index.html
├─ 
│  ├─ SpecialFunctionsExplorer.m
│  └─ 启动特殊函数实验室.bat
├─ 
├─ .github/workflows/pages.yml
├─ LICENSE
└─ README.md
```

## 数值方法说明

网页版不依赖外部数值库：

- Legendre、连带 Legendre：稳定三项递推与 Condon–Shortley 相位；
- \(J_\nu,I_\nu\)：幂级数；
- \(N_\nu\)：非整数阶用 \(J_\nu,J_{-\nu}\) 组合，整数阶用极限展开；
- \(K_\nu\)：非整数阶用 \(I_{-\nu},I_\nu\) 组合，整数阶用积分表示；
- \(\Gamma,\psi\)：Lanczos 近似、递推和反射公式；
- erf：Abramowitz–Stegun 高精度有理近似；
- 导数型恒等式：中心差分；
- 所有残差图使用数值采样，因此应处于浮点误差范围，而不是严格为零。

Hankel、Neumann、修正 Bessel 和 Gamma 的奇异点附近可能出现大残差或尖峰，这是函数发散及浮点消去造成的，应避开精确奇点观察恒等式。

## 浏览器兼容性

目标浏览器：当前版本 Microsoft Edge、Google Chrome、Firefox。

## License

MIT License，见 `LICENSE`。
