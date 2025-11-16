# 🎨 Buildpack 自定义指南

## 📖 概述

本指南详细介绍了如何创建和自定义 Buildpack。Buildpack 是云原生应用构建的核心组件，负责检测应用类型、安装依赖、构建应用并创建可部署的镜像。

## 🎯 自定义场景

### 1. 语言运行时自定义
- **Node.js 版本定制**: 支持特定 Node.js 版本
- **Python 工具链集成**: 集成数据科学工具包
- **Java 构建优化**: 优化 Maven/Gradle 构建过程
- **多语言支持**: 单一 Buildpack 支持多种语言

### 2. 工具和依赖管理
- **自定义依赖源**: 使用私有包仓库
- **构建工具集成**: 集成特定构建工具
- **安全扫描**: 集成安全漏洞扫描
- **性能优化**: 构建缓存和优化策略

### 3. 部署和环境配置
- **环境特定配置**: 开发/测试/生产环境配置
- **监控集成**: 集成应用性能监控
- **日志配置**: 自定义日志格式和输出
- **健康检查**: 自定义健康检查端点

## 🛠️ 自定义步骤

### 步骤 1: 创建基础 Buildpack

```bash
# 使用工作坊工具创建基础 Buildpack
./scripts/create-buildpack.sh my-custom-buildpack -l nodejs -d "My Custom Node.js Buildpack"

# 目录结构
my-custom-buildpack/
├── buildpack.toml    # Buildpack 配置
├── bin/
│   ├── detect       # 检测器脚本
│   └── build       # 构建器脚本
└── README.md       # 说明文档
```

### 步骤 2: 自定义检测器 (detect)

检测器负责识别应用类型和需求：

```bash
#!/usr/bin/env bash
# bin/detect

# 检测 Node.js 应用
if [[ -f "package.json" ]]; then
    # 读取 Node.js 版本要求
    if NODE_VERSION=$(jq -r .engines.node package.json 2>/dev/null); then
        echo "nodejs:$NODE_VERSION"
    else
        echo "nodejs"
    fi
    exit 0
fi

# 检测 Python 应用
if [[ -f "requirements.txt" ]]; then
    echo "python"
    exit 0
fi

# 未知应用类型
exit 1
```

### 步骤 3: 自定义构建器 (build)

构建器负责安装依赖和构建应用：

```bash
#!/usr/bin/env bash
# bin/build

case "$APP_TYPE" in
    nodejs*)
        # 安装特定 Node.js 版本
        if [[ "$APP_TYPE" == nodejs:* ]]; then
            NODE_VERSION="${APP_TYPE#nodejs:}"
            echo "Installing Node.js $NODE_VERSION"
            # 使用 nvm 或直接下载特定版本
        fi
        
        # 安装依赖
        npm install --production
        ;;
    python)
        # 安装 Python 依赖
        pip install -r requirements.txt
        ;;
    *)
        echo "Unsupported app type: $APP_TYPE"
        exit 1
        ;;
esac
```

### 步骤 4: 配置 Buildpack (buildpack.toml)

```toml
[buildpack]
id = "my-custom-buildpack"
name = "My Custom Buildpack"
version = "0.1.0"
homepage = "https://github.com/my-org/my-buildpack"

[[stacks]]
id = "io.buildpacks.stacks.jammy"

[[stacks]]  
id = "io.buildpacks.stacks.bionic"

[metadata]
language = "nodejs"
maintainers = ["developer@example.com"]
keywords = ["nodejs", "custom", "optimized"]
```

## 🎨 高级自定义技巧

### 1. 环境变量配置

```bash
# 在构建器中使用环境变量
if [[ -n "$ENV_VAR" ]]; then
    echo "Using custom configuration"
    # 应用自定义配置
fi
```

### 2. 构建缓存优化

```bash
# 利用层缓存优化构建速度
if [[ -d "$layers_dir/node_modules" ]]; then
    echo "Using cached node_modules"
    cp -r "$layers_dir/node_modules" ./
else
    npm install --production
    cp -r node_modules "$layers_dir/"
fi
```

### 3. 多阶段构建

```bash
# 开发阶段构建
if [[ "$BP_DEV_MODE" == "true" ]]; then
    npm install # 安装所有依赖（包括开发依赖）
else
    npm install --production # 仅生产依赖
fi
```

### 4. 安全扫描集成

```bash
# 集成安全扫描工具
if command -v npm audit &>/dev/null; then
    echo "Running security audit..."
    npm audit --audit-level moderate
fi
```

## 🧪 测试自定义 Buildpack

### 单元测试

```bash
# 测试检测器
./bin/detect /path/to/test-app

# 测试构建器（模拟环境）
mkdir -p /tmp/layers /tmp/platform /tmp/env
APP_TYPE="nodejs" ./bin/build /tmp/layers /tmp/platform /tmp/env
```

### 集成测试

```bash
# 使用 pack CLI 测试
pack build test-app --buildpack ./my-custom-buildpack --path ./test-app

# 使用工作坊测试工具
./scripts/test-buildpack.sh ./my-custom-buildpack -t full
```

## 🚀 部署自定义 Buildpack

### 本地注册表

```bash
# 打包 Buildpack
pack buildpack package my-buildpack --format file

# 推送到本地注册表
pack buildpack register my-buildpack ./package.tgz
```

### 远程注册表

```bash
# 推送到 Docker Hub
pack buildpack package my-buildpack --format image
pack buildpack register my-buildpack my-dockerhub-username/my-buildpack
```

### CI/CD 集成

```yaml
# GitHub Actions 示例
name: Build and Test Buildpack

on: [push, pull_request]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - name: Setup Pack CLI
        uses: buildpacks/github-actions/setup-pack@v3
      - name: Test Buildpack
        run: ./scripts/test-buildpack.sh ./my-buildpack -t full
```

## 🔧 故障排除

### 常见问题

1. **检测器不工作**
   - 检查执行权限: `chmod +x bin/detect`
   - 验证应用检测逻辑

2. **构建失败**
   - 检查依赖安装命令
   - 验证环境变量配置

3. **打包问题**
   - 验证 `buildpack.toml` 配置
   - 检查文件权限和路径

### 调试技巧

```bash
# 启用详细输出
export BP_DEBUG=true

# 查看详细日志
pack build -v

# 检查层内容
pack inspect-image my-app
```

## 📚 学习资源

- [Buildpacks 官方文档](https://buildpacks.io/)
- [Buildpack 规范](https://github.com/buildpacks/spec)
- [示例 Buildpack](https://github.com/buildpacks/samples)
- [最佳实践指南](https://buildpacks.io/docs/best-practices/)

## 🎯 下一步

完成自定义后，建议：

1. **全面测试**: 使用多种应用进行测试
2. **性能优化**: 优化构建速度和缓存
3. **文档编写**: 创建详细的使用文档
4. **社区分享**: 贡献到 Buildpack 社区

---
*Happy Building! 🛠️*