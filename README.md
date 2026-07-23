# 诗云 Poetry Cloud

> "诗与宇宙的融合" — 灵感源自刘慈欣《诗云》

[![HarmonyOS](https://img.shields.io/badge/HarmonyOS-NEXT%20API%2012-FF6600?logo=harmonyos)](https://developer.harmonyos.com/)
[![License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

**诗云** 是一个基于 HarmonyOS NEXT 的诗词与宇宙天文有机融合的沉浸式体验应用。你将化身星海旅人，在浩瀚的宇宙中探索中国古典诗词之美——朝代是星系，诗人是恒星，诗篇是行星。

<p align="center">
  <em>大唐星河 · 大宋星云 · 大元星海 · 大明星空 · 大清星域</em>
</p>

---

## ✨ 核心特色

### 🌌 宇宙可视化
不是呆板的文字列表！整个应用是一个可探索的宇宙空间：
- **拖拽平移** 漫游宇宙，**双指缩放** 进入星系深处
- **星系** 按形态呈现（螺旋、椭圆、不规则、环形）
- **恒星** 按诗人级别闪烁（超巨星、巨星、主序星、中子星）
- **行星** 按诗词风格定制纹理（类地、气态巨星、冰世界、熔岩世界）

### 📜 经典诗词
内置近 **1000首** 经典诗词，跨越 5 个朝代：
- 🌀 **大唐星河** — 李白、杜甫、王维、白居易、李商隐、杜牧、孟浩然、王昌龄
- 🥚 **大宋星河** — 苏轼、李清照、辛弃疾、陆游、柳永
- 🌪️ **大元星河** — 马致远、关汉卿、白朴、王实甫
- 🌀 **大明星河** — 杨慎、于谦、唐寅
- 🥚 **大清星河** — 纳兰性德、郑板桥、龚自珍、袁枚

### ✍️ 诗词创作
- 输入你的原创诗词，即刻化为星辰
- 创作的诗会自动组成你的**个人星系**（环形星系形态）
- 行星类型根据内容自动推断，每种类型有独特视觉效果

### 🏆 排行榜
- 热门诗词以 **璀璨星云** 形式呈现
- 综合点赞数、时效性、诗词质量计算热度分数
- 支持按朝代/用户创作筛选

### ❤️ 点赞系统
- 为喜爱的诗词点亮星光
- 点赞数影响诗词在宇宙中的亮度

---

## 🎨 宇宙隐喻

| 概念 | 天文隐喻 | 视觉呈现 |
|------|----------|----------|
| 朝代 | 星系 | 螺旋/椭圆/不规则/环形星系 |
| 诗人 | 恒星 | 发光星体，超巨星闪烁 |
| 诗词 | 行星 | 不同纹理，轨道路径 |
| 用户创作 | 你的星系 | 环形粉色星系 |
| 热门排行 | 璀璨星云 | 高亮发光区域 |

---

## 🛠 技术栈

| 技术 | 说明 |
|------|------|
| **平台** | HarmonyOS NEXT (API 12+) |
| **语言** | ArkTS |
| **UI 框架** | ArkUI (Stage 模型) |
| **渲染引擎** | Canvas 2D + 60fps 动画循环 |
| **数据库** | RelationalStore (SQLite) |
| **架构** | MVVM + Service Layer |
| **IDE** | DevEco Studio 5.0+ |

### 架构概览

```
Pages (View)
  └── ViewModels (@Observed)
       └── Services (Business Logic)
            └── DAOs (Data Access)
                 └── RelationalStore (SQLite)
```

### Canvas 渲染管线（7层）

| 层 | 内容 | 技术 |
|-----|------|------|
| 1 | 深层星空 | 静态星点 + 视差 |
| 2 | 星云气体 | radialGradient 软光晕 |
| 3 | 星系群 | 粒子螺旋/椭圆臂 |
| 4 | 恒星 | 径向渐变发光 + 脉冲动画 |
| 5 | 行星 | 表面纹理 + 环 + 彩虹闪烁 |
| 6 | 人气星云 | 高亮区域 |
| 7 | 标签 | strokeText + fillText |

---

## 📁 项目结构

```
PoetryCloud/
├── AppScope/                    # 应用全局配置
├── entry/src/main/
│   ├── ets/
│   │   ├── entryability/        # EntryAbility
│   │   ├── pages/               # 8个页面
│   │   │   ├── SplashPage.ets           # 启动页
│   │   │   ├── CosmosMainPage.ets       # ★ 主宇宙场景
│   │   │   ├── GalaxyDetailPage.ets     # 星系详情
│   │   │   ├── StarDetailPage.ets       # 恒星详情
│   │   │   ├── PlanetDetailPage.ets     # 行星/诗词详情
│   │   │   ├── PoemCreationPage.ets     # 诗词创作
│   │   │   ├── UserGalaxyPage.ets       # 用户星系
│   │   │   └── CategoryRankingPage.ets  # 排行榜
│   │   ├── viewmodel/           # MVVM ViewModels
│   │   ├── model/               # 数据实体
│   │   ├── components/cosmic/   # 宇宙可视化引擎
│   │   │   ├── CosmicCanvas.ets         # 主渲染器
│   │   │   ├── GalaxyRenderer.ets       # 星系渲染
│   │   │   ├── ParticleSystem.ets       # 粒子引擎
│   │   │   └── CosmicTouchHandler.ets   # 手势交互
│   │   ├── common/
│   │   │   ├── constants/       # 常量
│   │   │   ├── utils/           # 工具（投影器等）
│   │   │   └── database/        # DAO层
│   │   └── service/             # 业务逻辑
│   └── resources/
│       └── rawfile/data/        # 诗词JSON数据集
├── .gitignore
├── README.md
└── LICENSE
```

---

## 🚀 快速开始

### 前置条件

1. **DevEco Studio 5.0+** — [下载地址](https://developer.harmonyos.com/cn/develop/deveco-studio)
2. **HarmonyOS NEXT 设备或模拟器** (API 12+)

### 运行步骤

```bash
# 1. 克隆仓库
git clone https://github.com/YOUR_USERNAME/PoetryCloud.git

# 2. 使用 DevEco Studio 打开项目
# File → Open → 选择 PoetryCloud 目录

# 3. 配置签名
# File → Project Structure → Signing Configs
# 使用华为开发者账号配置自动签名

# 4. 运行
# 选择目标设备（模拟器或真机）
# 点击 Run 按钮
```

---

## 🎯 功能截图

> 在此处添加应用截图

- **宇宙主界面**: 5个星系在星空画布中展示，支持手势导航
- **星系详情**: 诗人恒星以网格布局呈现
- **诗歌展示**: 行星背景 + 优美排版
- **创作页面**: 简单的诗词输入表单
- **个人星系**: 用户创作的诗歌在环形星系中展示
- **排行榜**: 按热度排序的星云视图

---

## 📊 数据来源

内置古诗词数据来源于公有领域的经典作品整理，涵盖：
- 《全唐诗》、《全宋词》等公开数据集
- 诗词鉴赏内容为文学常识性描述

用户创作的诗篇存储在本地，不涉及上传或共享。

---

## 🤝 贡献

欢迎提交 Issue 和 Pull Request！

贡献方向：
- 🐛 Bug 修复
- ✨ 新功能（更多朝代、更丰富的行星纹理）
- 🎨 视觉优化（星云效果、动画提升）
- 📊 诗词数据补充

---

## 📄 许可

本项目采用 [MIT License](LICENSE)。

---

## 💡 灵感

本项目灵感来源于 **刘慈欣** 的科幻小说《诗云》（收录于《三体系列》）。

> 在小说中，一种超级文明试图用穷举法写出所有可能的诗，并将其编码在物质宇宙中。受此启发，我们将诗词与宇宙在视觉上有机融合——每首诗都是浩瀚星海中的一颗星辰。

---

<p align="center">
  <strong>🌌 诗意浩瀚，星辰无穷 🌌</strong>
</p>

<p align="center">
  <sub>Built with ❤️ for HarmonyOS NEXT</sub>
</p>
