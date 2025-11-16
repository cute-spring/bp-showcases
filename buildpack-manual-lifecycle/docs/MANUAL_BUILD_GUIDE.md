# 🛠️ Buildpack 手动构建指南

## 📖 概述

本指南详细介绍了如何在不使用 `pack` CLI 的情况下手动构建 Buildpack 生命周期。通过这种方式，您可以更深入地理解 Buildpack 的内部工作原理，并掌握在自定义环境中集成 Buildpack 的能力。

## 🎯 学习目标

完成本指南后，您将能够：
- ✅ 理解 Buildpack 生命周期的四个核心阶段
- ✅ 手动实现每个阶段的构建逻辑
- ✅ 创建生产就绪的 Docker 镜像
- ✅ 集成到 CI/CD 流水线中
- ✅ 处理平台特定的构建需求

## 🔧 核心概念

### 1. 检测器 (Detector)
**职责**: 识别应用程序类型和依赖
- 扫描项目目录结构
- 检测应用程序框架（Node.js、Python、Java等）
- 识别构建配置文件（package.json、requirements.txt等）

### 2. 分析器 (Analyzer)  
**职责**: 分析应用程序元数据和生成构建计划
- 读取缓存信息
- 确定依赖关系
- 生成构建策略
- 创建层(layers)配置

### 3. 构建器 (Builder)
**职责**: 执行实际的构建过程
- 安装运行时依赖
- 编译应用程序
- 执行构建脚本
- 优化构建产物

### 4. 导出器 (Exporter)
**职责**: 打包和导出最终镜像
- 创建 Docker 镜像
- 配置运行时环境
- 设置启动命令
- 添加元数据

## 🚀 快速开始

### 环境要求
- Docker 20.10+
- Node.js 18+（用于示例应用程序）
- Bash shell

### 手动构建示例

1. **克隆示例应用程序**
```bash
cd examples/simple-node-app
```

2. **运行完整构建流程**
```bash
../../scripts/manual-build.sh .
```

3. **运行应用程序**
```bash
docker run -p 3000:3000 manual-buildpack-app
```

### 分阶段执行

您可以单独运行每个阶段来深入理解：

```bash
# 只运行检测器阶段
../../scripts/manual-build.sh --detector-only .

# 只运行分析器阶段  
../../scripts/manual-build.sh --analyzer-only .

# 只运行构建器阶段
../../scripts/manual-build.sh --builder-only .

# 只运行导出器阶段
../../scripts/manual-build.sh --exporter-only .
```

## 📋 详细实现

### 检测器阶段实现

```bash
# 检测应用程序类型
if [ -f "package.json" ]; then
    echo "nodejs"
elif [ -f "requirements.txt" ]; then
    echo "python"  
elif [ -f "pom.xml" ]; then
    echo "java"
else
    echo "unknown"
    exit 1
fi
```

### 分析器阶段实现

```bash
# 生成构建计划
build_plan='{
  "processes": [{
    "type": "web",
    "command": "npm start",
    "args": []
  }],
  "slices": [{
    "paths": ["app"]
  }]
}'
```

### 构建器阶段实现

```bash
# Node.js 应用程序构建
npm install --production
npm run build  # 如果存在构建脚本

# Python 应用程序构建  
python -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
deactivate

# Java 应用程序构建
mvn clean package -DskipTests
```

### 导出器阶段实现

```bash
# 创建多阶段 Dockerfile
cat > Dockerfile << EOF
FROM node:18-alpine AS builder
WORKDIR /app
COPY package*.json ./
RUN npm ci --only=production
COPY . .

FROM node:18-alpine AS runtime
WORKDIR /app
COPY --from=builder /app/node_modules ./node_modules
COPY --from=builder /app ./
EXPOSE 3000
CMD ["npm", "start"]
EOF

# 构建 Docker 镜像
docker build -t manual-buildpack-app .
```

## 🏗️ 平台集成

### Kubernetes 集成

```yaml
apiVersion: batch/v1
kind: Job
metadata:
  name: manual-buildpack-build
spec:
  template:
    spec:
      containers:
      - name: builder
        image: node:18-alpine
        command: ["/bin/sh", "-c"]
        args:
        - |
          apk add bash docker jq
          git clone https://github.com/your-repo/app.git /app
          cd /app
          /scripts/manual-build.sh .
          docker push your-registry/manual-buildpack-app:latest
        volumeMounts:
        - name: docker-sock
          mountPath: /var/run/docker.sock
      volumes:
      - name: docker-sock
        hostPath:
          path: /var/run/docker.sock
      restartPolicy: Never
```

### CI/CD 集成

```yaml
# GitHub Actions 示例
name: Manual Buildpack Build

on: [push]

jobs:
  build:
    runs-on: ubuntu-latest
    
    services:
      docker:
        image: docker:dind
        options: --privileged
    
    steps:
    - uses: actions/checkout@v4
    
    - name: Set up Docker
      run: |
        docker version
        
    - name: Run manual buildpack build
      run: |
        chmod +x scripts/manual-build.sh
        ./scripts/manual-build.sh .
        
    - name: Push to registry
      run: |
        docker tag manual-buildpack-app your-registry/manual-buildpack-app:${{ github.sha }}
        docker push your-registry/manual-buildpack-app:${{ github.sha }}
```

## 🔍 高级主题

### 缓存优化

```bash
# 使用 Docker 构建缓存
docker build \
  --cache-from your-registry/manual-buildpack-app:cache \
  --tag manual-buildpack-app \
  .

# 推送缓存镜像
docker push your-registry/manual-buildpack-app:cache
```

### 多架构支持

```bash
# 构建多架构镜像
docker buildx build \
  --platform linux/amd64,linux/arm64 \
  --tag multi-arch-app \
  .
```

### 安全加固

```bash
# 使用非root用户
RUN addgroup -g 1001 -S appuser && \
    adduser -S appuser -u 1001
USER appuser

# 减少镜像层数
RUN apt-get update && \
    apt-get install -y required-packages && \
    rm -rf /var/lib/apt/lists/*
```

## 🛠️ 故障排除

### 常见问题

1. **依赖检测失败**
   ```bash
   # 检查项目文件
   ls -la
   # 确保存在构建配置文件
   ```

2. **构建权限问题**
   ```bash
   # 添加执行权限
   chmod +x scripts/manual-build.sh
   ```

3. **Docker 连接问题**
   ```bash
   # 检查 Docker 服务
   docker info
   ```

### 调试模式

```bash
# 启用详细日志
export DEBUG=true
./scripts/manual-build.sh .

# 或者使用 bash 调试模式
bash -x ./scripts/manual-build.sh .
```

## 📚 扩展阅读

- [Buildpack 官方文档](https://buildpacks.io/docs/)
- [Docker 多阶段构建](https://docs.docker.com/build/building/multi-stage/)
- [CNCF Buildpacks 规范](https://github.com/buildpacks/spec)
- [云原生构建最佳实践](https://12factor.net/build-release-run)

## 🎓 学习路径

1. **初级阶段**: 运行示例应用程序，理解各个阶段
2. **中级阶段**: 修改构建脚本，支持新的应用程序类型
3. **高级阶段**: 集成到现有平台，实现自动化构建
4. **专家阶段**: 贡献代码，优化构建性能和安全性

## 🤝 社区支持

- 提交 Issue: [GitHub Issues](https://github.com/your-repo/issues)
- 讨论区: [Discussions](https://github.com/your-repo/discussions)
- 文档贡献: 提交 Pull Request

---

**下一步**: 尝试修改示例应用程序，添加新的功能，并观察构建过程的变化！