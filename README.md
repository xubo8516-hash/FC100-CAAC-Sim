# 民飞航空 · FC100 CAAC 飞行考试仿真

Godot 4.7.2 制作的多旋翼飞行考试仿真程序，用于 CAAC 视距内实操流程练习。当前版本 **1.0.0**。

## 下载

- **完整源码（含第三方素材）**：[FC100_CAAC_Sim_Source_1.0.0.zip](https://aka.doubaocdn.com/s/jldXLprr6k)  
  SHA-256：`8230F4CC7BB4D11543B0631C22D7243A18F4B97CD6DC97C16D15A6DC2191A821`
- **纯代码包（不含大体积素材）**：[FC100_CAAC_Sim_Code_Only_1.0.0.zip](https://aka.doubaocdn.com/s/V3qt28Hsvf)  
  SHA-256：`285F213D1D2CDE1ED65DECC7511609E26CCD6FB9C2AA6285F63C15277DC18DBD`
- **Windows 安装包**：[FC100_CAAC_Sim_Setup_1.0.0.exe](https://aka.doubaocdn.com/s/1KDpF39LXC)  
  SHA-256：`CABDFFFA35EBA1628676C104F65F856783F02B140878A8032C73443EE5DEF892`

安装包未做 Authenticode 签名，Windows SmartScreen 可能提示“未知发布者”。

## 功能

- 固定考位：中心桶正南 **9 m**、眼高 **1.70 m**，FOV 56°，俯仰限制 -14°~+12°。
- 科目：悬停、自旋、水平 8 字、综合考试；学员/教员两套标准。
- 考试中按 `Esc` 可返回菜单并暂停计时，继续后从原状态恢复。
- 操纵灵敏度 0.60–1.40× 可调，俯仰/横滚/偏航缩放，油门保持 1:1。
- 综合考试未通过后不自动复位、不自动重开，保留失败画面。
- 场景：程序化旧水泥 8 字场地、草坪顶视贴图 + 约 2,200 张边缘草卡、Poly Haven CC0 树木/岩石/建筑、动态天气与时间。
- 支持键盘、SM600/RealFlight/PhoenixRC/FrSky 等 USB 模拟器遥控器，逐通道校准。

## 运行与构建

- 发布版：Windows 10/11，需 OpenGL 3.3；解压或安装后直接运行，无需安装 Godot。
- 源码：用 Godot 4.7.2 打开 `sim/project.godot`；导出预设见 `sim/export_presets.cfg`。
- 安装包使用 NSIS 3.11 构建；完整源码压缩包内包含工程、素材、README 与许可文件。

## 仓库内容

GitHub 网页内保留核心入口代码（项目配置和固定考位相机），完整脚本、场景、素材与导出配置请下载上方源码包；源码包是 `git archive` 快照，不含 `.git` 历史和本地开发工具。

## 许可

- 代码、脚本、shader、项目配置：**MIT**，见 [LICENSE](LICENSE)。
- `sim/assets` 中第三方模型、贴图、音频不自动适用 MIT；来源与再分发提示见 [ASSET_LICENSES.md](ASSET_LICENSES.md)。
- 公开再分发或商用前，请自行确认 FC100 机体、锥桶、草地贴图、提示音频等素材的授权。
