#!/bin/bash

# 📊 Buildpack 分析器阶段脚本
# 负责分析应用程序依赖和生成构建计划

set -euo pipefail

# 颜色定义
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

log_info() {
    echo -e "${BLUE}ℹ️  $1${NC}"
}

log_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

# 分析应用程序依赖
analyze_dependencies() {
    local app_dir="$1"
    local app_type="$2"
    
    log_info "分析 $app_type 应用程序依赖..."
    
    case "$app_type" in
        "nodejs")
            if [ -f "$app_dir/package.json" ]; then
                local deps_count=$(jq '.dependencies | length' "$app_dir/package.json")
                local dev_deps_count=$(jq '.devDependencies | length' "$app_dir/package.json")
                echo "$deps_count 个生产依赖, $dev_deps_count 个开发依赖"
            else
                echo "无 package.json 文件"
            fi
            ;;
        "python")
            if [ -f "$app_dir/requirements.txt" ]; then
                local deps_count=$(wc -l < "$app_dir/requirements.txt")
                echo "$deps_count 个 Python 依赖"
            else
                echo "无 requirements.txt 文件"
            fi
            ;;
        "java")
            if [ -f "$app_dir/pom.xml" ]; then
                local deps_count=$(grep -c "<dependency>" "$app_dir/pom.xml" || echo "0")
                echo "$deps_count 个 Maven 依赖"
            else
                echo "无 pom.xml 文件"
            fi
            ;;
        *)
            echo "未知依赖类型"
            ;;
    esac
}

# 分析构建配置
analyze_build_config() {
    local app_dir="$1"
    local app_type="$2"
    
    log_info "分析构建配置..."
    
    local build_scripts=""
    local start_command=""
    
    case "$app_type" in
        "nodejs")
            if [ -f "$app_dir/package.json" ]; then
                build_scripts=$(jq -r '.scripts | to_entries | map("\(.key): \(.value)") | join(", ")' "$app_dir/package.json")
                start_command=$(jq -r '.scripts.start // "npm start"' "$app_dir/package.json")
            fi
            ;;
        "python")
            start_command="python app.py"
            if [ -f "$app_dir/requirements.txt" ]; then
                build_scripts="pip install -r requirements.txt"
            fi
            ;;
        "java")
            start_command="java -jar target/*.jar"
            if [ -f "$app_dir/pom.xml" ]; then
                build_scripts="mvn clean package"
            fi
            ;;
    esac
    
    echo "构建脚本: $build_scripts"
    echo "启动命令: $start_command"
}

# 生成构建计划
generate_build_plan() {
    local app_dir="$1"
    local app_type="$2"
    local runtime_req="$3"
    
    log_info "生成构建计划..."
    
    local dependencies_info
    dependencies_info=$(analyze_dependencies "$app_dir" "$app_type")
    
    local build_config
    build_config=$(analyze_build_config "$app_dir" "$app_type")
    
    # 提取构建脚本和启动命令
    local build_scripts=$(echo "$build_config" | grep "构建脚本:" | cut -d':' -f2- | xargs)
    local start_command=$(echo "$build_config" | grep "启动命令:" | cut -d':' -f2- | xargs)
    
    # 创建详细的构建计划
    cat <<EOF
{
  "version": "0.1",
  "app_type": "$app_type",
  "runtime_requirements": "$runtime_req",
  "dependencies": "$dependencies_info",
  "build_scripts": "$build_scripts",
  "processes": [
    {
      "type": "web",
      "command": "$start_command",
      "args": [],
      "direct": false
    }
  ],
  "buildpacks": [
    {
      "id": "manual/$app_type",
      "version": "0.0.1"
    }
  ],
  "layers": [
    {
      "name": "app",
      "paths": ["$app_dir"],
      "launch": true,
      "build": true,
      "cache": false
    }
  ],
  "slices": [
    {
      "paths": ["app"]
    }
  ],
  "platform": {
    "os": "linux",
    "arch": "amd64"
  },
  "analyzed_at": "$(date -u +'%Y-%m-%dT%H:%M:%SZ')"
}
EOF
}

# 验证构建计划
validate_build_plan() {
    local build_plan="$1"
    
    log_info "验证构建计划..."
    
    # 检查必需字段
    local app_type=$(echo "$build_plan" | jq -r '.app_type')
    local start_command=$(echo "$build_plan" | jq -r '.processes[0].command')
    
    if [ -z "$app_type" ] || [ "$app_type" = "null" ]; then
        log_warning "构建计划缺少应用程序类型"
        return 1
    fi
    
    if [ -z "$start_command" ] || [ "$start_command" = "null" ]; then
        log_warning "构建计划缺少启动命令"
        return 1
    fi
    
    return 0
}

# 主函数
main() {
    local app_dir="${1:-.}"
    local app_type="${2:-}"
    local runtime_req="${3:-}"
    
    if [ ! -d "$app_dir" ]; then
        echo "错误: 应用程序目录不存在: $app_dir"
        exit 1
    fi
    
    if [ -z "$app_type" ]; then
        echo "错误: 需要应用程序类型参数"
        exit 1
    fi
    
    log_info "🚀 开始分析器阶段..."
    
    # 生成构建计划
    local build_plan
    build_plan=$(generate_build_plan "$app_dir" "$app_type" "$runtime_req")
    
    # 验证构建计划
    if ! validate_build_plan "$build_plan"; then
        echo "错误: 构建计划验证失败"
        exit 1
    fi
    
    echo "$build_plan" | jq .
    
    log_info "📋 构建计划摘要:"
    echo "应用程序类型: $(echo "$build_plan" | jq -r '.app_type')"
    echo "运行时要求: $(echo "$build_plan" | jq -r '.runtime_requirements')"
    echo "依赖信息: $(echo "$build_plan" | jq -r '.dependencies')"
    echo "构建脚本: $(echo "$build_plan" | jq -r '.build_scripts')"
    echo "启动命令: $(echo "$build_plan" | jq -r '.processes[0].command')"
    
    log_info "✅ 分析器阶段完成"
    
    # 输出构建计划供后续阶段使用
    echo "$build_plan"
}

# 如果是直接执行脚本，则运行主函数
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
fi