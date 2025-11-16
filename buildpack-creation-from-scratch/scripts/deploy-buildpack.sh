#!/bin/bash

# 🚀 从零创建Buildpack - 部署脚本

set -euo pipefail

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 日志函数
log_info() {
    echo -e "${BLUE}ℹ️  INFO:${NC} $1"
}

log_success() {
    echo -e "${GREEN}✅ SUCCESS:${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}⚠️  WARNING:${NC} $1"
}

log_error() {
    echo -e "${RED}❌ ERROR:${NC} $1"
    exit 1
}

# 显示用法
show_usage() {
    echo "用法: $0 <buildpack-path> [选项]"
    echo ""
    echo "选项:"
    echo "  --registry, -r    容器镜像仓库 默认: docker.io"
    echo "  --namespace, -n   命名空间 默认: my-buildpacks"
    echo "  --tag, -t         镜像标签 默认: latest"
    echo "  --push, -p        推送到仓库"
    echo "  --help, -h       显示帮助信息"
    echo ""
    echo "示例:"
    echo "  $0 ./buildpacks/my-buildpack"
    echo "  $0 ./buildpacks/my-buildpack --registry ghcr.io --namespace myorg --push"
}

# 解析参数
BUILDPACK_PATH=""
REGISTRY="docker.io"
NAMESPACE="my-buildpacks"
TAG="latest"
PUSH=false

while [[ $# -gt 0 ]]; do
    case $1 in
        --registry|-r)
            REGISTRY="$2"
            shift 2
            ;;
        --namespace|-n)
            NAMESPACE="$2"
            shift 2
            ;;
        --tag|-t)
            TAG="$2"
            shift 2
            ;;
        --push|-p)
            PUSH=true
            shift
            ;;
        --help|-h)
            show_usage
            exit 0
            ;;
        -*)
            log_error "未知选项: $1"
            show_usage
            exit 1
            ;;
        *)
            if [[ -z "$BUILDPACK_PATH" ]]; then
                BUILDPACK_PATH="$1"
                shift
            else
                log_error "多余的参数: $1"
                show_usage
                exit 1
            fi
            ;;
    esac
done

# 验证参数
if [[ -z "$BUILDPACK_PATH" ]]; then
    log_error "必须提供Buildpack路径"
    show_usage
    exit 1
fi

if [[ ! -d "$BUILDPACK_PATH" ]]; then
    log_error "Buildpack目录不存在: $BUILDPACK_PATH"
    exit 1
fi

# 检查pack CLI
if ! command -v pack &> /dev/null; then
    log_error "未找到pack CLI。请先安装: https://buildpacks.io/docs/tools/pack/"
    exit 1
fi

# 检查Docker
if ! command -v docker &> /dev/null; then
    log_error "未找到Docker。请先安装Docker"
    exit 1
fi

# 获取Buildpack名称
BUILDPACK_NAME="$(basename "$BUILDPACK_PATH")"

# 构建完整的镜像名称
IMAGE_NAME="$REGISTRY/$NAMESPACE/$BUILDPACK_NAME:$TAG"

log_info "开始部署Buildpack: $BUILDPACK_NAME"
log_info "目标镜像: $IMAGE_NAME"

# 1. 测试Buildpack
log_info "步骤 1/4: 测试Buildpack..."
if [[ -f "./scripts/test-buildpack.sh" ]]; then
    if ! ./scripts/test-buildpack.sh "$BUILDPACK_PATH" --type basic; then
        log_error "Buildpack测试失败，请先修复问题"
        exit 1
    fi
else
    log_warning "未找到测试脚本，跳过测试"
fi

# 2. 打包Buildpack
log_info "步骤 2/4: 打包Buildpack..."
if ! pack buildpack package "$IMAGE_NAME" \
    --path "$BUILDPACK_PATH" \
    --format image; then
    log_error "Buildpack打包失败"
    exit 1
fi

log_success "Buildpack打包成功: $IMAGE_NAME"

# 3. 验证镜像
log_info "步骤 3/4: 验证镜像..."
if ! docker inspect "$IMAGE_NAME" &> /dev/null; then
    log_error "镜像验证失败"
    exit 1
fi

# 检查镜像大小
IMAGE_SIZE="$(docker inspect "$IMAGE_NAME" --format='{{.Size}}' | numfmt --to=si)"
log_info "镜像大小: $IMAGE_SIZE"

# 4. 推送到仓库（如果启用）
if $PUSH; then
    log_info "步骤 4/4: 推送到仓库..."
    
    # 检查是否登录到仓库
    if ! docker info 2>/dev/null | grep -q "Username:"; then
        log_warning "未登录到Docker registry，请先运行: docker login"
        read -p "是否继续尝试推送? (y/N): " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            log_info "推送取消"
            PUSH=false
        fi
    fi
    
    if $PUSH; then
        if ! docker push "$IMAGE_NAME"; then
            log_error "镜像推送失败"
            exit 1
        fi
        log_success "镜像推送成功: $IMAGE_NAME"
    fi
else
    log_info "步骤 4/4: 跳过推送（使用 --push 选项启用）"
fi

# 生成使用说明
cat > "$BUILDPACK_PATH/DEPLOYMENT.md" << EOF
# 🚀 $BUILDPACK_NAME 部署说明

## 📦 镜像信息

- **镜像名称**: $IMAGE_NAME
- **构建时间**: $(date)
- **镜像大小**: $IMAGE_SIZE

## 🛠️ 使用方法

### 1. 使用pack CLI
\`\`\`bash
# 使用本地构建的Buildpack
pack build my-app --buildpack $BUILDPACK_PATH

# 使用打包的镜像
pack build my-app --buildpack $IMAGE_NAME
\`\`\`

### 2. 在project.toml中配置
\`\`\`toml
[[build.buildpacks]]
id = "$BUILDPACK_NAME"
uri = "$IMAGE_NAME"
\`\`\`

### 3. 在Dockerfile中使用
\`\`\`dockerfile
FROM $IMAGE_NAME as buildpack
# ... 其他配置
\`\`\`

## 📋 验证部署

\`\`\`bash
# 验证镜像
docker pull $IMAGE_NAME

# 运行测试
docker run --rm $IMAGE_NAME /bin/true

# 检查镜像内容
docker run --rm $IMAGE_NAME ls -la /cnb/buildpacks
\`\`\`

## 🔧 更新流程

1. 修改Buildpack代码
2. 重新打包: \`pack buildpack package $IMAGE_NAME --path $BUILDPACK_PATH\`
3. 推送更新: \`docker push $IMAGE_NAME\`
4. 验证更新: \`docker pull $IMAGE_NAME\`

## 📊 监控和日志

- 检查镜像大小: \`docker inspect $IMAGE_NAME --format='{{.Size}}'\`
- 查看构建历史: \`docker history $IMAGE_NAME\`
- 检查漏洞: \`docker scan $IMAGE_NAME\`

## 🆘 故障排除

### 常见问题

1. **权限拒绝**
   - 运行 \`docker login\` 登录到registry

2. **镜像推送失败**
   - 检查网络连接
   - 验证registry地址

3. **构建失败**
   - 检查Buildpack配置
   - 验证依赖项

### 获取帮助

- 查看Buildpack文档: $BUILDPACK_PATH/README.md
- 检查打包日志: 添加 \`--verbose\` 标志
- 提交Issue: [项目仓库]

## 📈 性能指标

- **构建时间**: $(date +%s)
- **镜像层数**: $(docker inspect "$IMAGE_NAME" --format='{{.RootFS.Layers}}' | wc -w)
- **压缩率**: TODO

---

**部署完成时间**: $(date)
**状态**: ✅ 成功
EOF

log_success "部署完成!"
log_info ""
log_info "📋 部署摘要:"
log_info "  Buildpack: $BUILDPACK_NAME"
log_info "  镜像: $IMAGE_NAME"
log_info "  大小: $IMAGE_SIZE"
log_info "  推送: $([ $PUSH = true ] && echo "是" || echo "否")"
log_info ""
log_info "📚 使用说明已保存到: $BUILDPACK_PATH/DEPLOYMENT.md"
log_info ""
log_info "🚀 下一步行动:"
log_info "  1. 测试Buildpack: pack build test-app --buildpack $IMAGE_NAME"
log_info "  2. 集成到CI/CD: 添加构建和推送步骤"
log_info "  3. 更新文档: 记录部署流程"

# 显示快速测试命令
echo ""
echo "快速测试:"
echo "  pack build test-app --buildpack $IMAGE_NAME --path ./test-apps/nodejs-app"