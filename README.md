# ABI-DOS 简体中文汉化

把 Steam 游戏 **[ABI-DOS](https://store.steampowered.com/app/2180700/)**（appid 2180700）完整汉化，并且**可以在游戏菜单里随时切换中英文**。

> 非官方粉丝汉化。不修改游戏本体、不修改存档数据、不联网、不影响成就。

---

## 效果

游戏内 `SETUP → OPTIONS` 的语言按钮变成：

```
English      Spanish
French       中文        ← 韩语槽位让给中文
```

点「中文」= 全程中文；点 `English` = 原版英文。选择存进存档，重启后保持。

## 覆盖范围

| 类别 | 条数 |
|---|---|
| 界面标签、按钮、调试器面板 | 158 |
| 关卡名与标题 | 116 |
| 剧情信件（管理员 10 封信 + 开场 + 制作名单） | 13 |
| 图鉴说明（每个图标的说明卡） | 59 |
| 关卡任务说明书 | 67 |
| **合计** | **413 / 414** |

未译的 `level92` 原文本身是乱码彩蛋，保留原样。

## 安装

### 方式一：脚本（推荐，自动备份 + 哈希校验）

```powershell
powershell -ExecutionPolicy Bypass -File install.ps1
```

脚本会自动定位游戏目录（读注册表 Steam 路径 → 解析 `libraryfolders.vdf` → 遍历常见盘符）。
定位失败时手动指定：

```powershell
powershell -ExecutionPolicy Bypass -File install.ps1 -GamePath "D:\SteamLibrary\steamapps\common\ABI-DOS"
```

### 方式二：纯复制（不用脚本）

模组本质就是替换两个文件：

1. 找到游戏目录：Steam → 库 → 右键 ABI-DOS → 管理 → 浏览本地文件
2. **先备份**里面的 `language.ini` 和 `NanumGothic-ExtraBold.ttf`
3. 把本仓库的 `language.ini` 复制进去覆盖
4. 把 `zh-subset.ttf` **改名成 `NanumGothic-ExtraBold.ttf`** 后复制进去覆盖

> ⚠️ 第 4 步的文件名是关键。游戏按 `NanumGothic-ExtraBold.ttf` 这个名字加载字体，
> 把 `zh-subset.ttf` 原样丢进去不会被读取，结果是**中文全部空白**。

启动游戏 → `SETUP` → 点「中文」。

### 还原

把备份的两个文件覆盖回去即可。
最保险：Steam → 右键游戏 → 属性 → 已安装文件 → **验证文件完整性**。

## 原理

ABI-DOS 是 GameMaker 做的，但**全部文本都外置**在游戏目录的 `language.ini` 里
（4 个语言段、每段 414 个键）。字体方面，它为中日韩语言留了单独的字体通道：
韩语分支加载 `NanumGothic-ExtraBold.ttf`。

所以汉化不需要动 500MB 的 `data.win`，只需要两处替换：

| 文件 | 改动 |
|---|---|
| `language.ini` | `[korean]` 段换成中文（键名、键序、`[c=RRGGBB]` 颜色标签、`*` 断行全部保持原样） |
| `NanumGothic-ExtraBold.ttf` | 换成裁剪版中文字体（Noto Sans SC 子集，1,386 字形 / 308KB） |

文本格式是硬约束，不是风格问题：

| 标记 | 含义 | 约束 |
|---|---|---|
| `[c=RRGGBB]` | 切换文字颜色 | 数量与顺序必须与原文一致 |
| `*` | 换行 / 空行 | 分段数必须与原文一致 |
| `@` | 文本结束符 | 不显示，必须保留 |

## 踩过的坑（如果你也想汉化别的 GameMaker 游戏）

1. **中文必须补「断行空格」**——游戏的浮层按空格找断行点。英/西/法/韩都是空格分词的语言，中文整句没空格时，
   断行算法拿不到断点，行数/尺寸计算失控，内存几分钟涨到 **20GB+** 假死（CPU 却只有 3%）。
   判据：任一「连续无空格段」的显示宽度 ≤ 20 个半角宽（英文原文最长 21）。
2. **替换字体必须裁剪**——直接拿游戏自带的 `ARIALUNI.TTF`（50,377 字形）顶替，
   进关卡时按字形范围整批栅格化，同样吃 20GB+。裁到 1,386 字形后回到几百 MB。
3. **按钮名要按语言段分开写**——中文段写「中文」，英/西/法段必须写 `Chinese`。
   那几个语言用的 Baloo 字体没有汉字字形，GameMaker 对缺字形**直接画空白**，会变成空气按钮。
4. **字体授权**——最初从游戏自带的 `ARIALUNI.TTF`（Arial Unicode MS，商业字体）裁的，
   自己用没事、公开分发侵权。改用 **Noto Sans SC**（OFL 1.1）重建。

## 已知问题

**第 1 关教程面板的文字比右侧示意图略偏上 1–3px**，其他关卡、图鉴、菜单均正常。

实测三种改法全部无效：`hhea`/`OS/2` 度量整体平移、字形轮廓下移 150/1000 em、
只抬 ascent 把行高从 1.00 拉到 1.15 em。GameMaker 在这条路径上不读字体垂直度量，
行距与基线是游戏内写死的布局常量，只能改 `data.win`。不影响阅读，也不影响解谜。

## 授权

| 内容 | 授权 | 许可证文件 |
|---|---|---|
| `install.ps1`（脚本代码） | MIT | [LICENSE](LICENSE) |
| `zh-subset.ttf`（字体） | SIL Open Font License 1.1，基于 Noto Sans SC | [LICENSE-OFL.txt](LICENSE-OFL.txt) |
| 中文译文（`translations` / `language.ini` 的 `[korean]` 段中文） | CC BY-NC-SA 4.0（署名-非商业-相同方式共享） | [LICENSE-TRANSLATION.txt](LICENSE-TRANSLATION.txt) |
| ABI-DOS 游戏本体、英文原文、美术素材 | © **Fernando SM**，本仓库不主张任何权利 | — |

简单说：**脚本随便用；译文要署名、非商业、同协议；字体跟 OFL 走；游戏的一切权利归作者。**

> `language.ini` 是完整文件（含游戏原有的英/西/法语言段），仅为方便「拖进去覆盖」而提供。
> 那些段落的版权仍归游戏作者，**不得用于任何商业用途**。
> 若你是游戏作者并希望移除本仓库，请提 Issue，我会立即处理。

## 致谢

- **Fernando SM** —— ABI-DOS 作者
- **JW (intothereign)** —— 原版韩文翻译（韩语语言槽位与字体通道就是靠它才存在）
- **Google / Noto 项目** —— Noto Sans SC 字体
- **fonttools** —— 字体子集化

---

如果这个汉化帮到你，给个 ⭐ 就行。
