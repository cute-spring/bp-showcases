# 📖 从零创建Buildpack指南

## 🎯 概述

本指南将带领您从零开始创建一个完整的Cloud Native Buildpack。通过本指南，您将学习Buildpack的核心概念、创建流程、测试方法和部署策略。

## 📋 先决条件

### 必备工具
- Docker 20.10+
- pack CLI (最新版本)
- Git
- 文本编辑器 (VS Code, Vim等)

### 可选工具
- Node.js (用于测试应用)
- Python 3.8+
- Java 11+
- Go 1.18+

## 🏗️ Buildpack结构

### 标准目录结构
```
my-buildpack/
├── bin/                 # 可执行脚本
│   ├── detect          # 检测脚本
│   └── build           # 构建脚本
├── buildpack.toml       # 配置文件
├── buildpack.toml.d/    # 配置片段目录
└── README.md           # 项目说明
```

### buildpack.toml 示例
```toml
api = "0.8"

[buildpack]
id = "my-nodejs-buildpack"
name = "My Node.js Buildpack"
version = "0.1.0"
homepage = "https://buildpacks.io"
description = "A Buildpack for Node.js applications"

[[buildpack.licenses]]
type = "MIT"

[[buildpack.stacks]]
id = "io.buildpacks.stacks.jammy"

[[order]]

[[order.group]]
id = "nodejs"
version = "18.*"
```

## 🛠️ 创建流程

### 步骤1: 创建项目结构

```bash
# 创建项目目录
mkdir my-buildpack
cd my-buildpack

# 创建标准目录结构
mkdir -p bin buildpack.toml.d
```

### 步骤2: 编写检测脚本 (bin/detect)

检测脚本负责识别应用程序类型：

```bash
#!/usr/bin/env bash
set -euo pipefail

# 检查Node.js应用
if [[ -f "$1/package.json" ]]; then
    echo "nodejs"
    exit 0
fi

# 检查Python应用
if [[ -f "$1/requirements.txt" ]] || [[ -f "$1/Pipfile" ]]; then
    echo "python"
    exit 0
fi

# 未检测到支持的应用类型
echo "no"
exit 1
```

### 步骤3: 编写构建脚本 (bin/build)

构建脚本负责安装依赖和构建应用：

```bash
#!/usr/bin/env bash
set -euo pipefail

APP_DIR="$1"
LAYERS_DIR="$2"
PLAN_PATH="$3"

# 读取检测结果
DETECTED_TYPE="$(cat /dev/stdin)"

log() {
    echo "-----> $1"
}

case "$DETECTED_TYPE" in
    nodejs)
        log "Building Node.js application"
        cd "$APP_DIR"
        npm install --production
        
        # 创建启动命令
        echo "web: npm start" > "$LAYERS_DIR/launch.toml"
        ;;
    
    python)
        log "Building Python application"
        pip install -r "$APP_DIR/requirements.txt"
        
        echo "web: python app.py" > "$LAYERS_DIR/launch.toml"
        ;;
    
    *)
        log "Unsupported application type: $DETECTED_TYPE"
        exit 1
        ;;
esac

log "Build completed successfully"
exit 0
```

### 步骤4: 配置buildpack.toml

创建完整的配置文件：

```toml
api = "0.8"

[buildpack]
id = "my-buildpack"
name = "My Custom Buildpack"
version = "0.1.0"
homepage = "https://buildpacks.io"
description = "A custom Buildpack for demonstration"

[[buildpack.licenses]]
type = "MIT"

[[buildpack.stacks]]
id = "io.buildpacks.stacks.jammy"

[[order]]

[[order.group]]
id = "nodejs"
version = "18.*"
```

### 步骤5: 设置执行权限

```bash
chmod +x bin/detect
chmod +x bin/build
```

## 🧪 测试Buildpack

### 本地测试

```bash
# 测试检测脚本
./bin/detect /path/to/nodejs/app

# 测试构建脚本
echo "nodejs" | ./bin/build /path/to/app /layers /plan
```

### 使用pack CLI测试

```bash
# 使用Buildpack构建应用
pack build my-app --buildpack ./my-buildpack

# 运行应用
docker run -p 3000:3000 my-app
```

### 自动化测试

使用提供的测试脚本：

```bash
# 运行基本测试
./scripts/test-buildpack.sh ./my-buildpack

# 运行完整测试
./scripts/test-buildpack.sh ./my-buildpack --type all --verbose
```

## 🚀 部署Buildpack

### 打包为镜像

```bash
# 打包Buildpack
pack buildpack package my-buildpack-image --format image

# 推送到仓库
docker tag my-buildpack-image my-registry/my-buildpack:latest
docker push my-registry/my-buildpack:latest
```

### 使用部署脚本

```bash
# 部署到Docker Hub
./scripts/deploy-buildpack.sh ./my-buildpack --push

# 部署到自定义仓库
./scripts/deploy-buildpack.sh ./my-buildpack \
  --registry ghcr.io \
  --namespace my-org \
  --tag v1.0.0 \
  --push
```

## 📊 最佳实践

### 1. 错误处理

```bash
# 使用严格的错误处理
set -euo pipefail

# 添加详细的错误信息
log_error() {
    echo "ERROR: $1" >&2
    exit 1
}

# 验证输入参数
if [[ $# -eq 0 ]]; then
    log_error "Application directory required"
fi
```

### 2. 日志输出

```bash
# 使用标准化的日志格式
log() {
    echo "-----> $1"
}

log_info() {
    echo "       $1"
}

log "Starting build process"
log_info "App directory: $APP_DIR"
```

### 3. 缓存优化

```bash
# 使用层缓存
if [[ ! -f "$LAYERS_DIR/nodejs/.skip-install" ]]; then
    npm install --production
    touch "$LAYERS_DIR/nodejs/.skip-install"
fi
```

### 4. 多阶段支持

```bash
# 支持多种语言
case "$DETECTED_TYPE" in
    nodejs)
        # Node.js构建逻辑
        ;;
    python)
        # Python构建逻辑
        ;;
    java)
        # Java构建逻辑
        ;;
    *)
        log_error "Unsupported language: $DETECTED_TYPE"
        ;;
esac
```

## 🔧 故障排除

### 常见问题

1. **检测脚本不工作**
   - 检查文件权限: `chmod +x bin/detect`
   - 验证shebang: `#!/usr/bin/env bash`
   - 测试路径存在: `[[ -f "$1/package.json" ]]`

2. **构建失败**
   - 检查依赖安装
   - 验证环境变量
   - 查看详细日志: 添加 `set -x`

3. **pack CLI错误**
   - 更新pack版本: `pack update`
   - 检查Docker运行状态
   - 验证网络连接

### 调试技巧

```bash
# 启用详细输出
set -x

# 检查环境变量
env | sort

# 查看文件结构
ls -la "$APP_DIR"

# 测试单个命令
npm install --production --verbose
```

## 📈 高级特性

### 1. 环境变量配置

```bash
# 读取构建配置
if [[ -n "$BP_NODE_VERSION" ]]; then
    NODE_VERSION="$BP_NODE_VERSION"
else
    NODE_VERSION="18"
fi
```

### 2. 自定义构建计划

```toml
# 在buildpack.toml中定义构建计划
[[order]]

[[order.group]]
id = "nodejs"
version = "18.*"

[[order.group]]
id = "npm"
version = "8.*"
```

### 3. 安全扫描

```bash
# 集成安全扫描
if command -v npm audit &> /dev/null; then
    npm audit --production
fi
```

### 4. 性能监控

```bash
# 记录构建时间
START_TIME=$(date +%s)
# ... 构建过程 ...
END_TIME=$(date +%s)
echo "Build time: $((END_TIME - START_TIME)) seconds"
```

## 🎓 学习路径

### 初级阶段
1. 创建简单的Node.js Buildpack
2. 测试基本功能
3. 打包和部署

### 中级阶段  
1. 添加多语言支持
2. 实现缓存优化
3. 集成安全扫描

### 高级阶段
1. 创建企业级Buildpack
2. 实现CI/CD集成
3. 性能调优和监控

## 📚 资源

### 官方文档
- [Buildpacks 官方文档](https://buildpacks.io)
- [Cloud Native Buildpacks Spec](https://github.com/buildpacks/spec)
- [pack CLI 文档](https://buildpacks.io/docs/tools/pack/)

### 社区资源
- [Buildpacks Slack 社区](https://slack.buildpacks.io)
- [GitHub 示例](https://github.com/buildpacks/samples)
- [Awesome Buildpacks](https://github.com/buildpacks/awesome-buildpacks)

### 工具和库
- [pack](https://github.com/buildpacks/pack) - Buildpack CLI工具
- [libcnb](https://github.com/buildpacks/libcnb) - Buildpack库
- [kpack](https://github.com/pivotal/kpack) - Kubernetes上的Buildpack

---

**快乐构建！** 🚀

如果您遇到任何问题，请查看文档或提交Issue。