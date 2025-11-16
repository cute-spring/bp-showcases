#!/bin/bash

# 🔍 Buildpack 检测器阶段脚本
# 负责检测应用程序类型和运行时要求

set -euo pipefail

# 颜色定义
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

log_info() {
    echo -e "${BLUE}ℹ️  $1${NC}"
}

log_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

# 检测应用程序类型
detect_app_type() {
    local app_dir="$1"
    
    log_info "扫描应用程序目录: $app_dir"
    
    # 检查各种应用程序类型的标识文件
    if [ -f "$app_dir/package.json" ]; then
        log_success "检测到 Node.js 应用程序"
        echo "nodejs"
        return 0
    elif [ -f "$app_dir/requirements.txt" ]; then
        log_success "检测到 Python 应用程序"
        echo "python"
        return 0
    elif [ -f "$app_dir/pom.xml" ]; then
        log_success "检测到 Java 应用程序"
        echo "java"
        return 0
    elif [ -f "$app_dir/go.mod" ]; then
        log_success "检测到 Go 应用程序"
        echo "go"
        return 0
    elif [ -f "$app_dir/Gemfile" ]; then
        log_success "检测到 Ruby 应用程序"
        echo "ruby"
        return 0
    elif [ -f "$app_dir/composer.json" ]; then
        log_success "检测到 PHP 应用程序"
        echo "php"
        return 0
    else
        echo "unknown"
        return 1
    fi
}

# 检测运行时版本要求
detect_runtime_requirements() {
    local app_dir="$1"
    local app_type="$2"
    
    log_info "检测运行时要求..."
    
    case "$app_type" in
        "nodejs")
            if [ -f "$app_dir/package.json" ]; then
                local node_version=$(jq -r '.engines.node // empty' "$app_dir/package.json")
                if [ -n "$node_version" ]; then
                    echo "Node.js $node_version"
                else
                    echo "Node.js >= 14"
                fi
            fi
            ;;
        "python")
            if [ -f "$app_dir/requirements.txt" ]; then
                # 检查 Python 版本要求
                local python_version=$(grep -i "python" "$app_dir/requirements.txt" | head -1 || echo "Python 3.8+")
                echo "$python_version"
            fi
            ;;
        "java")
            if [ -f "$app_dir/pom.xml" ]; then
                local java_version=$(grep -o '<java.version>[^<]*' "$app_dir/pom.xml" | cut -d'>' -f2 || echo "Java 11+")
                echo "Java $java_version"
            fi
            ;;
        *)
            echo "默认运行时"
            ;;
    esac
}

# 生成检测报告
generate_detection_report() {
    local app_dir="$1"
    local app_type="$2"
    local runtime_req="$3"
    
    cat <<EOF
{
  "app_type": "$app_type",
  "runtime_requirements": "$runtime_req",
  "detected_files": [
    $(find "$app_dir" -maxdepth 1 -type f -name "*.json" -o -name "*.txt" -o -name "*.xml" -o -name "*.mod" -o -name "Gemfile" | 
      xargs -I {} echo '"'{}'"' | tr '\n' ',' | sed 's/,$//')
  ],
  "timestamp": "$(date -u +'%Y-%m-%dT%H:%M:%SZ')"
}
EOF
}

# 主函数
main() {
    local app_dir="${1:-.}"
    
    if [ ! -d "$app_dir" ]; then
        echo "错误: 应用程序目录不存在: $app_dir"
        exit 1
    fi
    
    log_info "🚀 开始检测器阶段..."
    
    # 检测应用程序类型
    local app_type
    app_type=$(detect_app_type "$app_dir")
    
    if [ "$app_type" = "unknown" ]; then
        echo "错误: 无法检测应用程序类型"
        exit 1
    fi
    
    # 检测运行时要求
    local runtime_req
    runtime_req=$(detect_runtime_requirements "$app_dir" "$app_type")
    
    # 生成检测报告
    local report
    report=$(generate_detection_report "$app_dir" "$app_type" "$runtime_req")
    
    echo "$report" | jq .
    
    log_success "检测器阶段完成"
    log_success "应用程序类型: $app_type"
    log_success "运行时要求: $runtime_req"
}

# 如果是直接执行脚本，则运行主函数
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
fi