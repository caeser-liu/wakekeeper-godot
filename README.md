# 回潮灯  /  WAKEKEEPER

Godot · 困难弹幕射击 · 06031　｜　一份可独立发给答题者的委托，一份可从头开始玩的参考实现。

**60 秒快速验收**　有 Godot 4.5.1 Standard 后，在项目管理器中导入 reference/project.godot 并按 F5。H 阅读规则，Esc 返回，Enter 起航，向左移动一段，空格回收航路上的弹幕。P 暂停、Q 返回，V 查看 87 秒左右的示范。演示逐帧使用录下的按键，不需要视频播放器。如果已有结算，V 会改为播放上局，重启程序可再次看示范。

### 分发

- **答题方**　仅发 brief/request.md、starter/、materials/。starter 是可以运行的初始画布，只显示输入、计时、航区和起点。题目要求完整游戏，由答题方补齐实现。
- **评审方**　保留 reference/、tests/、proof/、RIGHTS.txt 和文件校验表。reference 是完整工程，离开同级文件夹也可以运行。tests/rubric.md 的手工步骤适用于任意结构的答题工程，参考版的自动测试只直接测试本包的游戏接口。
- **查证据**　proof/checks.txt 保留引擎的完整测试输出。proof/01 至 11 是实际游戏窗口截图，含暂停、成功和失败。proof/changes.md 记录自动试玩、改版和复现限制。

### 复现环境

使用 Godot 4.5.1.stable.official.f62fdbde1，Standard 非 .NET 版，GDScript，GL Compatibility。实测 Ubuntu 22.04.5 LTS x86_64，Mesa llvmpipe，1280×800，系统提供 Noto Sans CJK SC 与 Noto Serif CJK SC。其他平台应准备一种支持中文的系统字体，如微软雅黑或苹方。系统字体、机器和驱动差异会改变换行、字形与少量光栅细节。默认每秒 60 个物理步，不依赖插件、账号或网络。

引擎下载  https://godotengine.org/download/archive/4.5.1-stable/  
引擎许可  https://godotengine.org/license/  
引擎和字体不在题包内。预装好环境后可离线使用。以下命令从解压后的根目录执行，godot 可替换为本机二进制的完整路径。

```text
godot --version
godot --path starter
godot --path reference
godot --headless --path reference --script res://checks.gd
godot --path reference --script res://screens.gd
```

先退出两个交互窗口再跑下一条。Windows PowerShell 下路径若带空格，使用 & "完整的引擎路径" 后接参数。自动测试建议选控制台版本。最后一条是选做的窗口截图检查，需要图形显示器，结果写至 Godot 的 user://proof，不会覆盖本包文件。自动测试返回 0 且最后一行显示 RESULT 56 pass / 0 fail。proof/checks.txt 中输入带、分数、帧号均来自以上同版本 Linux 官方构建。

### 操作速查

|输入|用途|
|---|---|
|Enter / T|正式 / 练习。只在练习中免扣船灯|
|WASD 或方向键 / Shift|移动 / 慢速，白点半径 4，炮火自动发射|
|Space 或 X|蓄能满时收回两秒内轨迹附近的敌弹|
|H / V|主菜单查看指南 / 播放已结算上局或示范|
|P 或 Esc|暂停或恢复。失去焦点自动暂停|
|Q / R|回港 / 重开当前模式，回放中 R 开始相应模式的新局|
|M|开关音效。声音由运行时合成，游戏不含背景音乐|

### 工程索引

simulation.gd 实现固定步长的独立战斗状态。main.gd 负责菜单、输入、可重演记录与粒子。paint.gd 和 arena.gd 绘制海面、角色、弹体、预警和界面。sound.gd 在内存中合成短促操作与战斗音效。demo.gd 是首条试玩路径的按键游程对。pilot.gd 只产生测试输入，普通游玩不调用。checks.gd 为功能和试玩验收入口，screens.gd 用实际场景重现视觉证据。游戏内最好成绩和上一局记录只保留到本次进程退出。