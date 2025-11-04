# JellyMusic - 多端音乐播放应用

**基于开源 Jellyfin 多媒体系统的音乐模块开发，使用 Flutter 框架实现 Web、HarmonyOS 和 Android 三端兼容的完整音乐播放系统。**

------

##  **核心功能**

### **1. 音乐播放与管理**

- **多模式播放控制**：播放/暂停、倍速播放、进度调节
- **智能歌曲分类**：按专辑、歌手分类展示音乐
- **歌词同步**：实时显示歌词，支持滚动高亮

### **2. AI 翻唱系统（特色功能）**

- RVC 变声技术集成：
  - **歌手翻唱**：用户指定歌曲，AI 模拟指定歌手音色翻唱
  - 自动化流程：
    - 音频分离（UVR 技术）
    - 干声推理（RVC 模型）
    - 音频合并（FFmpeg）
  - 自定义参数：
    - 音色调节（音高、音色强度）

------
##  **界面展示**

<p float="left">
  <img src="Image/flutter_03.png" width="45%" alt="Flutter 03" />
  <img src="Image/flutter_04.png" width="45%" alt="Flutter 04" /> 
  <br>
  <img src="Image/flutter_05.png" width="45%" alt="Flutter 05" />
  <img src="Image/flutter_06.png" width="45%" alt="Flutter 06" /> 
  <br>
  <img src="Image/flutter_07.png" width="45%" alt="Flutter 07" />
  <img src="Image/flutter_08.png" width="45%" alt="Flutter 08" />
  <br>
  <img src="Image/flutter_09.png" width="45%" alt="Flutter 09" />
</p> 


## 音频演示

以下是项目中使用的音频示例，点击播放按钮即可试听：

### 1. 蒲公英的约定 - 原版
<audio controls>
  <source src="audio/蒲公英的约定.wav" type="audio/wav">
  您的浏览器不支持 WAV 音频格式。
</audio>

### 2. 蒲公英的约定 - 奶龙版
<audio controls>
  <source src="audio/蒲公英的约定-奶龙.wav" type="audio/wav">
  您的浏览器不支持 WAV 音频格式。
</audio>

##  **技术实现**

### **1. 系统架构**

- 后端：
  - **Jellyfin**：作为媒体服务器，管理音乐资源（支持本地/网络存储）
  - **RVC + UVR + FFmpeg**：AI 翻唱模块的音频处理引擎
- 前端：
  - **Flutter**：跨平台开发框架，支持 Web、HarmonyOS、Android
  - **GetX**：状态管理工具，实现高效数据绑定与页面导航
  - **Sqflite**：本地数据库，存储用户收藏、播放历史等数据

------

##  **安装与配置教程**

### **1. 环境准备**

- **Jellyfin 媒体服务器**

  1. 下载地址：Jellyfin 官网

  2. 安装后启动，Jellyfin 默认运行于本地 `8096` 端口

  3. 音乐资源目录结构示例：

     ```
     music/
     ├── 歌手1/
     │   ├── 专辑1/
     │   │   ├── 歌曲1.mp3
     │   │   └── 歌曲2.mp3
     │   └── 专辑2/
     │       ├── 歌曲1.mp3
     │       └── 歌曲2.mp3
     └── 歌手2/
         └── ...
     ```

- **RVC AI 翻唱模块**

  1. 获取文件：

     - 从项目根目录的

       ```
       Installation Steps
       ```

       文件夹中提取以下文件：

       - `net_service.py`
       - `start_rvc.bat`

  2. 配置步骤：

     - 将上述文件复制到 RVC 根目录
     - 启动 `go-web.bat`，启动 `start_rvc.bat`

  3. 功能说明：

     - `net_service.py`：封装音频分离、模型调用、合并的网络接口
     - `start_rvc.bat`：使用RVC自带的py环境一键启动 net_service.py 服务

### **2. 系统依赖**

- **Jellyfin**：确保 `8096` 端口开放
- **RVC**：确保 `9527` 端口开放
- **网络互通**：JellyMusic 需能访问 Jellyfin 和 RVC 的本地服务

------

##  **使用指南**

1. 播放音乐：

   - 通过 Jellyfin 接口获取音乐资源

2. AI 翻唱操作：

   - 选择目标歌曲与音色模型
   - 点击“生成翻唱”按钮，系统自动完成音频分离、推理、合并

   