#!/bin/bash

# 🛠️ Buildpack 手动构建生命周期脚本
# 这个脚本演示了如何在不使用 pack CLI 的情况下手动构建 Buildpack 生命周期

set -euo pipefail

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 日志函数
log_info() {
    echo -e "${BLUE}ℹ️  $1${NC}"
}

log_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

log_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

log_error() {
    echo -e "${RED}❌ $1${NC}"
}

# 检查依赖
check_dependencies() {
    log_info "检查系统依赖..."
    
    local missing_deps=()
    
    # 检查 Docker
    if ! command -v docker &> /dev/null; then
        missing_deps+=("docker")
    fi
    
    # 检查 jq (用于 JSON 处理)
    if ! command -v jq &> /dev/null; then
        missing_deps+=("jq")
    fi
    
    if [ ${#missing_deps[@]} -ne 0 ]; then
        log_error "缺少依赖: ${missing_deps[*]}"
        exit 1
    fi
    
    log_success "所有依赖已安装"
}

# 阶段 1: 检测器 (Detector)
detector_stage() {
    log_info "🚀 开始检测器阶段..."
    
    local app_dir="${1:-.}"
    
    if [ ! -d "$app_dir" ]; then
        log_error "应用程序目录不存在: $app_dir"
        return 1
    fi
    
    log_info "扫描应用程序目录: $app_dir"
    
    # 检测应用程序类型
    if [ -f "$app_dir/package.json" ]; then
        log_success "检测到 Node.js 应用程序"
        echo "nodejs"
    elif [ -f "$app_dir/requirements.txt" ]; then
        log_success "检测到 Python 应用程序"
        echo "python"
    elif [ -f "$app_dir/pom.xml" ]; then
        log_success "检测到 Java 应用程序"
        echo "java"
    else
        log_error "无法检测应用程序类型"
        return 1
    fi
    
    log_success "检测器阶段完成"
}

# 阶段 2: 分析器 (Analyzer)
analyzer_stage() {
    log_info "📊 开始分析器阶段..."
    
    local app_dir="${1:-.}"
    local app_type="${2:-}"
    
    # 创建构建计划
    local build_plan=$(cat <<EOF
{
  "processes": [
    {
      "type": "web",
      "command": "./start.sh",
      "args": []
    }
  ],
  "slices": [
    {
      "paths": ["app"]
    }
  ]
}
EOF
    )
    
    log_info "生成构建计划"
    echo "$build_plan" | jq .
    
    log_success "分析器阶段完成"
}

# 阶段 3: 构建器 (Builder)
builder_stage() {
    log_info "🏗️  开始构建器阶段..."
    
    local app_dir="${1:-.}"
    local app_type="${2:-}"
    local build_plan="${3:-}"
    
    # 根据应用程序类型执行构建
    case "$app_type" in
        "nodejs")
            log_info "构建 Node.js 应用程序..."
            
            # 安装依赖
            if [ -f "$app_dir/package.json" ]; then
                log_info "安装 npm 依赖..."
                (cd "$app_dir" && npm install --production)
            fi
            
            # 构建应用程序（如果有构建脚本）
            if [ -f "$app_dir/package.json" ] && grep -q "\"build\"" "$app_dir/package.json"; then
                log_info "执行构建脚本..."
                (cd "$app_dir" && npm run build)
            fi
            ;;
        "python")
            log_info "构建 Python 应用程序..."
            
            # 创建虚拟环境并安装依赖
            if [ -f "$app_dir/requirements.txt" ]; then
                log_info "安装 Python 依赖..."
                python -m venv "$app_dir/.venv"
                source "$app_dir/.venv/bin/activate"
                pip install -r "$app_dir/requirements.txt"
                deactivate
            fi
            ;;
        "java")
            log_info "构建 Java 应用程序..."
            
            # 使用 Maven 构建
            if [ -f "$app_dir/pom.xml" ]; then
                log_info "使用 Maven 构建..."
                (cd "$app_dir" && mvn clean package -DskipTests)
            fi
            ;;
        *)
            log_error "不支持的应用程序类型: $app_type"
            return 1
            ;;
    esac
    
    log_success "构建器阶段完成"
}

# 阶段 4: 导出器 (Exporter)
exporter_stage() {
    log_info "🚢 开始导出器阶段..."
    
    local app_dir="${1:-.}"
    local app_type="${2:-}"
    local output_image="${3:-manual-buildpack-app}"
    
    # 创建 Dockerfile
    local dockerfile=""
    
    case "$app_type" in
        "nodejs")
            dockerfile=$(cat <<EOF
FROM node:18-alpine
WORKDIR /app
COPY package*.json ./
RUN npm install --production
COPY . .
EXPOSE 3000
CMD ["npm", "start"]
EOF
            )
            ;;
        "python")
            dockerfile=$(cat <<EOF
FROM python:3.9-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install -r requirements.txt
COPY . .
EXPOSE 8000
CMD ["python", "-m", "http.server", "8000"]
EOF
            )
            ;;
        "java")
            dockerfile=$(cat <<EOF
FROM openjdk:17-jdk-slim
WORKDIR /app
COPY target/*.jar app.jar
EXPOSE 8080
CMD ["java", "-jar", "app.jar"]
EOF
            )
            ;;
        *)
            log_error "不支持的应用程序类型: $app_type"
            return 1
            ;;
    esac
    
    # 写入 Dockerfile
    echo "$dockerfile" > "$app_dir/Dockerfile"
    log_info "创建 Dockerfile"
    
    # 构建 Docker 镜像
    log_info "构建 Docker 镜像: $output_image"
    (cd "$app_dir" && docker build -t "$output_image" .)
    
    log_success "导出器阶段完成"
    log_success "Docker 镜像构建完成: $output_image"
}

# 完整的构建流程
manual_buildpack_build() {
    local app_dir="${1:-.}"
    local output_image="${2:-manual-buildpack-app}"
    
    log_info "🎯 开始手动 Buildpack 构建流程"
    log_info "应用程序目录: $app_dir"
    log_info "输出镜像: $output_image"
    
    # 检查依赖
    check_dependencies
    
    # 阶段 1: 检测器
    local app_type
    app_type=$(detector_stage "$app_dir")
    
    # 阶段 2: 分析器
    local build_plan
    build_plan=$(analyzer_stage "$app_dir" "$app_type")
    
    # 阶段 3: 构建器
    builder_stage "$app_dir" "$app_type" "$build_plan"
    
    # 阶段 4: 导出器
    exporter_stage "$app_dir" "$app_type" "$output_image"
    
    log_success "🎉 手动 Buildpack 构建流程完成！"
    log_info "运行应用程序: docker run -p 3000:3000 $output_image"
}

# 显示使用说明
show_usage() {
    cat <<EOF
Buildpack 手动构建生命周期脚本

用法: $0 [选项] <应用程序目录>

选项:
  -h, --help          显示帮助信息
  -o, --output IMAGE  指定输出镜像名称 (默认: manual-buildpack-app)
  --detector-only     只运行检测器阶段
  --analyzer-only     只运行分析器阶段
  --builder-only      只运行构建器阶段
  --exporter-only     只运行导出器阶段

示例:
  $0 .                     # 构建当前目录的应用程序
  $0 -o my-app ./app       # 构建指定目录并命名镜像为 my-app
  $0 --detector-only .     # 只运行检测器阶段
EOF
}

# 主函数
main() {
    local app_dir="."
    local output_image="manual-buildpack-app"
    local stage_only=""
    
    # 解析命令行参数
    while [[ $# -gt 0 ]]; do
        case "$1" in
            -h|--help)
                show_usage
                exit 0
                ;;
            -o|--output)
                output_image="$2"
                shift 2
                ;;
            --detector-only)
                stage_only="detector"
                shift
                ;;
            --analyzer-only)
                stage_only="analyzer"
                shift
                ;;
            --builder-only)
                stage_only="builder"
                shift
                ;;
            --exporter-only)
                stage_only="exporter"
                shift
                ;;
            -*)
                log_error "未知选项: $1"
                show_usage
                exit 1
                ;;
            *)
                app_dir="$1"
                shift
                ;;
        esac
    done
    
    # 执行指定的阶段或完整流程
    case "$stage_only" in
        "detector")
            detector_stage "$app_dir"
            ;;
        "analyzer")
            analyzer_stage "$app_dir"
            ;;
        "builder")
            builder_stage "$app_dir"
            ;;
        "exporter")
            exporter_stage "$app_dir"
            ;;
        *)
            manual_buildpack_build "$app_dir" "$output_image"
            ;;
    esac
}

# 如果是直接执行脚本，则运行主函数
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
fi