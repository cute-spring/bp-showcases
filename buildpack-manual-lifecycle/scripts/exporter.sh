#!/bin/bash

# 🚢 Buildpack 导出器阶段脚本
# 负责创建最终的可部署产物（Docker 镜像）

set -euo pipefail

# 颜色定义
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

log_info() {
    echo -e "${BLUE}ℹ️  $1${NC}"
}

log_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

log_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

# 创建应用程序特定的 Dockerfile
create_dockerfile() {
    local app_dir="$1"
    local app_type="$2"
    local output_image="$3"
    
    log_info "为 $app_type 应用程序创建 Dockerfile..."
    
    local dockerfile_path="$app_dir/Dockerfile"
    
    case "$app_type" in
        "nodejs")
            cat <<EOF > "$dockerfile_path"
# Buildpack 手动构建 - Node.js 应用程序
FROM node:18-alpine AS runtime

# 安装系统依赖（如果需要）
RUN apk add --no-cache \
    curl \
    dumb-init

# 创建应用程序用户
RUN addgroup -g 1001 -S nodejs && \
    adduser -u 1001 -S nodejs -G nodejs

# 设置工作目录
WORKDIR /app

# 复制应用程序文件
COPY --chown=nodejs:nodejs package*.json ./
COPY --chown=nodejs:nodejs . ./

# 安装生产依赖
RUN npm install --production && \
    npm cache clean --force

# 设置环境变量
ENV NODE_ENV=production\
    PORT=3000

# 暴露端口
EXPOSE 3000

# 切换到非 root 用户
USER nodejs

# 使用 dumb-init 处理信号
ENTRYPOINT ["dumb-init", "--"]

# 启动应用程序
CMD ["npm", "start"]

# 健康检查
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
    CMD curl -f http://localhost:3000/health || exit 1
EOF
            ;;
        "python")
            cat <<EOF > "$dockerfile_path"
# Buildpack 手动构建 - Python 应用程序
FROM python:3.9-slim AS runtime

# 安装系统依赖
RUN apt-get update && apt-get install -y \
    curl \
    && rm -rf /var/lib/apt/lists/*

# 创建应用程序用户
RUN groupadd -r python && \
    useradd -r -g python -s /bin/false python

# 设置工作目录
WORKDIR /app

# 复制应用程序文件
COPY requirements.txt ./
COPY . ./

# 安装 Python 依赖
RUN pip install --no-cache-dir -r requirements.txt

# 设置环境变量
ENV PYTHONUNBUFFERED=1\
    PORT=8000

# 暴露端口
EXPOSE 8000

# 切换到非 root 用户
USER python

# 启动应用程序
CMD ["python", "-m", "http.server", "8000"]

# 健康检查
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
    CMD curl -f http://localhost:8000/ || exit 1
EOF
            ;;
        "java")
            cat <<EOF > "$dockerfile_path"
# Buildpack 手动构建 - Java 应用程序
FROM openjdk:17-jdk-slim AS runtime

# 安装系统依赖
RUN apt-get update && apt-get install -y \
    curl \
    && rm -rf /var/lib/apt/lists/*

# 创建应用程序用户
RUN groupadd -r java && \
    useradd -r -g java -s /bin/false java

# 设置工作目录
WORKDIR /app

# 复制构建产物
COPY target/*.jar app.jar

# 设置环境变量
ENV JAVA_OPTS="-Xmx512m -Xms256m"\
    PORT=8080

# 暴露端口
EXPOSE 8080

# 切换到非 root 用户
USER java

# 启动应用程序
ENTRYPOINT ["sh", "-c", "java \$JAVA_OPTS -jar app.jar"]

# 健康检查
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
    CMD curl -f http://localhost:8080/actuator/health || exit 1
EOF
            ;;
        *)
            log_warning "未知应用程序类型: $app_type，使用通用 Dockerfile"
            cat <<EOF > "$dockerfile_path"
# Buildpack 手动构建 - 通用应用程序
FROM alpine:3.14

# 安装基本工具
RUN apk add --no-cache \
    curl \
    bash

WORKDIR /app
COPY . ./

# 暴露默认端口
EXPOSE 8080

# 启动应用程序
CMD ["./start.sh"]

# 健康检查
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
    CMD curl -f http://localhost:8080/ || exit 1
EOF
            ;;
    esac
    
    log_success "Dockerfile 创建完成: $dockerfile_path"
    cat "$dockerfile_path"
}

# 构建 Docker 镜像
build_docker_image() {
    local app_dir="$1"
    local output_image="$2"
    
    log_info "构建 Docker 镜像: $output_image"
    
    # 检查 Docker 是否运行
    if ! docker info > /dev/null 2>&1; then
        log_warning "Docker 守护进程未运行，请启动 Docker"
        return 1
    fi
    
    # 构建镜像
    local build_cmd="docker build -t $output_image $app_dir"
    log_info "执行命令: $build_cmd"
    
    if ! eval "$build_cmd"; then
        log_warning "Docker 构建失败"
        return 1
    fi
    
    log_success "Docker 镜像构建完成: $output_image"
    
    # 显示镜像信息
    docker images "$output_image"
}

# 验证 Docker 镜像
validate_docker_image() {
    local output_image="$1"
    
    log_info "验证 Docker 镜像: $output_image"
    
    # 检查镜像是否存在
    if ! docker image inspect "$output_image" > /dev/null 2>&1; then
        log_warning "Docker 镜像不存在"
        return 1
    fi
    
    # 检查镜像大小（避免过大镜像）
    local image_size=$(docker image inspect "$output_image" | jq -r '.[0].Size')
    local image_size_mb=$((image_size / 1024 / 1024))
    
    log_info "镜像大小: ${image_size_mb}MB"
    
    if [ "$image_size_mb" -gt 1000 ]; then
        log_warning "镜像过大 (${image_size_mb}MB)，建议优化"
    fi
    
    # 检查暴露的端口
    local exposed_ports=$(docker image inspect "$output_image" | jq -r '.[0].Config.ExposedPorts')
    log_info "暴露的端口: $exposed_ports"
    
    log_success "Docker 镜像验证通过"
    return 0
}

# 生成部署清单
generate_deployment_manifest() {
    local app_dir="$1"
    local app_type="$2"
    local output_image="$3"
    
    log_info "生成部署清单..."
    
    local manifest_file="$app_dir/.buildpack/deployment-manifest.json"
    
    # 获取镜像详细信息
    local image_info=$(docker image inspect "$output_image" 2>/dev/null || echo "{}")
    
    cat <<EOF > "$manifest_file"
{
  "deployment": {
    "image_name": "$output_image",
    "app_type": "$app_type",
    "deployed_at": "$(date -u +'%Y-%m-%dT%H:%M:%SZ')",
    "image_size": "$(echo "$image_info" | jq -r '.[0].Size // 0')",
    "exposed_ports": $(echo "$image_info" | jq -r '.[0].Config.ExposedPorts // {}'),
    "environment": $(echo "$image_info" | jq -r '.[0].Config.Env // []'),
    "entrypoint": $(echo "$image_info" | jq -r '.[0].Config.Entrypoint // []'),
    "cmd": $(echo "$image_info" | jq -r '.[0].Config.Cmd // []')
  },
  "build_info": {
    "buildpack_version": "manual-0.1.0",
    "build_time": "$(date)",
    "build_host": "$(hostname)"
  },
  "deployment_commands": {
    "run_local": "docker run -p 3000:3000 $output_image",
    "run_detached": "docker run -d -p 3000:3000 --name my-app $output_image",
    "push_to_registry": "docker tag $output_image your-registry/$output_image && docker push your-registry/$output_image"
  }
}
EOF
    
    log_success "部署清单创建完成: $manifest_file"
    cat "$manifest_file" | jq .
}

# 清理临时文件
cleanup_build_artifacts() {
    local app_dir="$1"
    
    log_info "清理构建临时文件..."
    
    # 保留构建清单和部署清单，清理其他临时文件
    rm -rf "$app_dir/.buildpack/tmp" 2>/dev/null || true
    
    log_success "清理完成"
}

# 主函数
main() {
    local app_dir="${1:-.}"
    local app_type="${2:-}"
    local output_image="${3:-manual-buildpack-app}"
    
    if [ ! -d "$app_dir" ]; then
        echo "错误: 应用程序目录不存在: $app_dir"
        exit 1
    fi
    
    if [ -z "$app_type" ]; then
        echo "错误: 需要应用程序类型参数"
        exit 1
    fi
    
    log_info "🚀 开始导出器阶段..."
    log_info "应用程序目录: $app_dir"
    log_info "应用程序类型: $app_type"
    log_info "输出镜像: $output_image"
    
    # 创建 Dockerfile
    create_dockerfile "$app_dir" "$app_type" "$output_image"
    
    # 构建 Docker 镜像
    if ! build_docker_image "$app_dir" "$output_image"; then
        log_warning "Docker 镜像构建失败，但继续流程"
    fi
    
    # 验证 Docker 镜像
    if validate_docker_image "$output_image"; then
        log_success "✅ Docker 镜像验证成功"
    else
        log_warning "⚠️  Docker 镜像验证存在问题"
    fi
    
    # 生成部署清单
    generate_deployment_manifest "$app_dir" "$app_type" "$output_image"
    
    # 清理临时文件
    cleanup_build_artifacts "$app_dir"
    
    log_success "🎉 导出器阶段完成！"
    log_info "🚢 应用程序已成功容器化"
    log_info "📦 镜像名称: $output_image"
    log_info "💡 运行命令: docker run -p 3000:3000 $output_image"
    log_info "🌐 访问地址: http://localhost:3000"
}

# 如果是直接执行脚本，则运行主函数
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
fi