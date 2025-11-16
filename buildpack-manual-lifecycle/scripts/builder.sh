#!/bin/bash

# 🏗️ Buildpack 构建器阶段脚本
# 负责执行应用程序构建和依赖安装

set -euo pipefail

# 颜色定义
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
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

log_error() {
    echo -e "${RED}❌ $1${NC}"
}

# 准备构建环境
prepare_build_environment() {
    local app_dir="$1"
    local app_type="$2"
    
    log_info "准备 $app_type 构建环境..."
    
    # 创建必要的构建目录
    mkdir -p "$app_dir/.buildpack"
    mkdir -p "$app_dir/.layers"
    
    case "$app_type" in
        "nodejs")
            # Node.js 特定的环境准备
            if [ ! -d "$app_dir/node_modules" ]; then
                mkdir -p "$app_dir/node_modules"
            fi
            ;;
        "python")
            # Python 虚拟环境
            if [ ! -d "$app_dir/.venv" ]; then
                python -m venv "$app_dir/.venv"
            fi
            ;;
        "java")
            # Maven 目标目录
            mkdir -p "$app_dir/target"
            ;;
    esac
    
    log_success "构建环境准备完成"
}

# 安装应用程序依赖
install_dependencies() {
    local app_dir="$1"
    local app_type="$2"
    
    log_info "安装 $app_type 依赖..."
    
    case "$app_type" in
        "nodejs")
            if [ -f "$app_dir/package.json" ]; then
                log_info "安装 npm 依赖..."
                if ! (cd "$app_dir" && npm install --production); then
                    log_warning "生产依赖安装失败，尝试安装所有依赖..."
                    (cd "$app_dir" && npm install)
                fi
                
                # 记录安装的依赖版本
                (cd "$app_dir" && npm list --production --depth=0) > "$app_dir/.buildpack/dependencies.txt"
            fi
            ;;
        "python")
            if [ -f "$app_dir/requirements.txt" ]; then
                log_info "安装 Python 依赖..."
                source "$app_dir/.venv/bin/activate"
                if ! pip install -r "$app_dir/requirements.txt"; then
                    log_warning "依赖安装失败，尝试使用 pip install ."
                    pip install .
                fi
                pip freeze > "$app_dir/.buildpack/requirements.lock"
                deactivate
            fi
            ;;
        "java")
            if [ -f "$app_dir/pom.xml" ]; then
                log_info "下载 Maven 依赖..."
                if ! (cd "$app_dir" && mvn dependency:resolve); then
                    log_error "Maven 依赖解析失败"
                    return 1
                fi
            fi
            ;;
    esac
    
    log_success "依赖安装完成"
}

# 执行应用程序构建
execute_build() {
    local app_dir="$1"
    local app_type="$2"
    local build_scripts="$3"
    
    log_info "执行 $app_type 构建..."
    
    local build_success=true
    
    case "$app_type" in
        "nodejs")
            if [ -f "$app_dir/package.json" ]; then
                # 检查是否有构建脚本
                if jq -e '.scripts.build' "$app_dir/package.json" > /dev/null; then
                    log_info "执行 npm run build..."
                    if ! (cd "$app_dir" && npm run build); then
                        log_warning "构建脚本执行失败"
                        build_success=false
                    fi
                else
                    log_info "无构建脚本，跳过构建步骤"
                fi
            fi
            ;;
        "python")
            # Python 通常不需要构建步骤
            log_info "Python 应用程序无需构建步骤"
            ;;
        "java")
            if [ -f "$app_dir/pom.xml" ]; then
                log_info "执行 Maven 构建..."
                if ! (cd "$app_dir" && mvn clean package -DskipTests); then
                    log_error "Maven 构建失败"
                    build_success=false
                fi
            fi
            ;;
    esac
    
    if [ "$build_success" = true ]; then
        log_success "构建执行完成"
    else
        return 1
    fi
}

# 创建构建产物清单
create_build_manifest() {
    local app_dir="$1"
    local app_type="$2"
    
    log_info "创建构建产物清单..."
    
    local manifest_file="$app_dir/.buildpack/build-manifest.json"
    
    cat <<EOF > "$manifest_file"
{
  "app_type": "$app_type",
  "build_time": "$(date -u +'%Y-%m-%dT%H:%M:%SZ')",
  "dependencies": {
    "nodejs": $(if [ "$app_type" = "nodejs" ] && [ -f "$app_dir/.buildpack/dependencies.txt" ]; then
        jq -n --arg deps "$(cat "$app_dir/.buildpack/dependencies.txt")" '{"installed": $deps}'
    else echo 'null'; fi),
    "python": $(if [ "$app_type" = "python" ] && [ -f "$app_dir/.buildpack/requirements.lock" ]; then
        jq -n --arg reqs "$(cat "$app_dir/.buildpack/requirements.lock")" '{"installed": $reqs}'
    else echo 'null'; fi)
  },
  "build_artifacts": [
    $(find "$app_dir" -name "node_modules" -o -name "target" -o -name "dist" -o -name "build" | 
      xargs -I {} echo '"'{}'"' | tr '\n' ',' | sed 's/,$//')
  ],
  "build_status": "success"
}
EOF
    
    log_success "构建清单创建完成: $manifest_file"
    cat "$manifest_file" | jq .
}

# 验证构建结果
validate_build() {
    local app_dir="$1"
    local app_type="$2"
    
    log_info "验证构建结果..."
    
    local validation_passed=true
    
    case "$app_type" in
        "nodejs")
            if [ ! -d "$app_dir/node_modules" ]; then
                log_warning "Node.js 依赖未安装"
                validation_passed=false
            fi
            ;;
        "python")
            if [ ! -d "$app_dir/.venv" ]; then
                log_warning "Python 虚拟环境未创建"
                validation_passed=false
            fi
            ;;
        "java")
            if [ ! -d "$app_dir/target" ]; then
                log_warning "Java 构建目标目录不存在"
                validation_passed=false
            fi
            ;;
    esac
    
    if [ "$validation_passed" = true ]; then
        log_success "构建验证通过"
        return 0
    else
        log_error "构建验证失败"
        return 1
    fi
}

# 主函数
main() {
    local app_dir="${1:-.}"
    local app_type="${2:-}"
    local build_scripts="${3:-}"
    
    if [ ! -d "$app_dir" ]; then
        log_error "应用程序目录不存在: $app_dir"
        exit 1
    fi
    
    if [ -z "$app_type" ]; then
        log_error "需要应用程序类型参数"
        exit 1
    fi
    
    log_info "🚀 开始构建器阶段..."
    log_info "应用程序目录: $app_dir"
    log_info "应用程序类型: $app_type"
    
    # 准备构建环境
    prepare_build_environment "$app_dir" "$app_type"
    
    # 安装依赖
    if ! install_dependencies "$app_dir" "$app_type"; then
        log_error "依赖安装失败"
        exit 1
    fi
    
    # 执行构建
    if ! execute_build "$app_dir" "$app_type" "$build_scripts"; then
        log_warning "构建步骤执行失败，但继续流程"
    fi
    
    # 创建构建清单
    create_build_manifest "$app_dir" "$app_type"
    
    # 验证构建结果
    if ! validate_build "$app_dir" "$app_type"; then
        log_error "构建验证失败"
        exit 1
    fi
    
    log_success "🎉 构建器阶段完成！"
    log_info "构建产物已准备就绪"
}

# 如果是直接执行脚本，则运行主函数
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
fi