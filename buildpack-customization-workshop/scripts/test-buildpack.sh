#!/bin/bash

# Buildpack 测试脚本
set -euo pipefail

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 打印带颜色的消息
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
    exit 1
}

# 显示用法
usage() {
    echo "用法: $0 <buildpack-path> [选项]"
    echo ""
    echo "选项:"
    echo "  -a, --app <app-path>         测试用的应用路径"
    echo "  -t, --test-type <type>       测试类型 (basic, integration, full)"
    echo "  -v, --verbose               详细输出"
    echo "  -h, --help                  显示帮助信息"
    echo ""
    echo "示例:"
    echo "  $0 ../examples/custom-buildpacks/my-buildpack"
    echo "  $0 ./my-buildpack -a ../test-apps/nodejs-app -t full"
}

# 解析参数
BUILDPACK_PATH=""
APP_PATH="../test-apps"
TEST_TYPE="basic"
VERBOSE=false

while [[ $# -gt 0 ]]; do
    case $1 in
        -a|--app)
            APP_PATH="$2"
            shift 2
            ;;
        -t|--test-type)
            TEST_TYPE="$2"
            shift 2
            ;;
        -v|--verbose)
            VERBOSE=true
            shift
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        -*)
            log_error "未知选项: $1"
            usage
            exit 1
            ;;
        *)
            if [[ -z "$BUILDPACK_PATH" ]]; then
                BUILDPACK_PATH="$1"
            else
                log_error "多余的参数: $1"
                usage
                exit 1
            fi
            shift
            ;;
    esac
done

if [[ -z "$BUILDPACK_PATH" ]]; then
    log_error "必须指定 Buildpack 路径"
    usage
    exit 1
fi

# 验证 Buildpack 路径
if [[ ! -d "$BUILDPACK_PATH" ]]; then
    log_error "Buildpack 路径不存在: $BUILDPACK_PATH"
    exit 1
fi

# 验证测试应用路径
if [[ ! -d "$APP_PATH" ]]; then
    log_warning "测试应用路径不存在: $APP_PATH"
    log_info "创建默认测试应用..."
    mkdir -p "$APP_PATH"
fi

# 验证测试类型
VALID_TEST_TYPES=("basic" "integration" "full")
if [[ ! " ${VALID_TEST_TYPES[@]} " =~ " ${TEST_TYPE} " ]]; then
    log_error "不支持的测试类型: $TEST_TYPE. 有效选项: ${VALID_TEST_TYPES[*]}"
    exit 1
fi

log_info "测试 Buildpack: $BUILDPACK_PATH"
log_info "测试类型: $TEST_TYPE"
log_info "应用路径: $APP_PATH"

# 检查必需文件
check_required_files() {
    local bp_path="$1"
    
    local missing_files=()
    
    if [[ ! -f "$bp_path/buildpack.toml" ]]; then
        missing_files+=("buildpack.toml")
    fi
    
    if [[ ! -f "$bp_path/bin/detect" ]]; then
        missing_files+=("bin/detect")
    fi
    
    if [[ ! -f "$bp_path/bin/build" ]]; then
        missing_files+=("bin/build")
    fi
    
    if [[ ${#missing_files[@]} -gt 0 ]]; then
        log_error "缺少必需文件: ${missing_files[*]}"
        return 1
    fi
    
    return 0
}

# 检查执行权限
check_executable_permissions() {
    local bp_path="$1"
    
    if [[ ! -x "$bp_path/bin/detect" ]]; then
        log_error "检测器脚本没有执行权限"
        return 1
    fi
    
    if [[ ! -x "$bp_path/bin/build" ]]; then
        log_error "构建器脚本没有执行权限"
        return 1
    fi
    
    return 0
}

# 基本语法测试
test_basic_syntax() {
    local bp_path="$1"
    
    log_info "运行基本语法测试..."
    
    # 检查 TOML 语法
    if command -v toml &>/dev/null; then
        if toml validate "$bp_path/buildpack.toml" 2>/dev/null; then
            log_success "buildpack.toml 语法正确"
        else
            log_warning "buildpack.toml 语法检查失败 (跳过)"
        fi
    fi
    
    # 检查 shell 语法
    if bash -n "$bp_path/bin/detect" 2>/dev/null; then
        log_success "检测器脚本语法正确"
    else
        log_error "检测器脚本语法错误"
        return 1
    fi
    
    if bash -n "$bp_path/bin/build" 2>/dev/null; then
        log_success "构建器脚本语法正确"
    else
        log_error "构建器脚本语法错误"
        return 1
    fi
    
    return 0
}

# 检测器功能测试
test_detector_functionality() {
    local bp_path="$1"
    local app_path="$2"
    
    log_info "运行检测器功能测试..."
    
    # 创建测试应用
    local test_apps=(
        "$app_path/nodejs-app"
        "$app_path/python-app" 
        "$app_path/java-app"
    )
    
    # 确保测试应用存在
    for test_app in "${test_apps[@]}"; do
        if [[ ! -d "$test_app" ]]; then
            mkdir -p "$test_app"
        fi
    done
    
    # 创建 Node.js 测试应用
    cat > "${test_apps[0]}/package.json" << 'EOF'
{
  "name": "test-nodejs-app",
  "version": "1.0.0",
  "description": "Test Node.js application",
  "main": "app.js",
  "scripts": {
    "start": "node app.js"
  },
  "dependencies": {
    "express": "^4.18.2"
  }
}
EOF
    
    # 创建 Python 测试应用
    cat > "${test_apps[1]}/requirements.txt" << 'EOF'
flask==2.3.3
requests==2.31.0
EOF
    
    # 创建 Java 测试应用
    cat > "${test_apps[2]}/pom.xml" << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<project xmlns="http://maven.apache.org/POM/4.0.0"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 
         http://maven.apache.org/xsd/maven-4.0.0.xsd">
    <modelVersion>4.0.0</modelVersion>
    
    <groupId>com.example</groupId>
    <artifactId>test-java-app</artifactId>
    <version>1.0.0</version>
    
    <properties>
        <maven.compiler.source>11</maven.compiler.source>
        <maven.compiler.target>11</maven.compiler.target>
    </properties>
</project>
EOF
    
    # 测试检测器
    local detection_tests=0
    local detection_success=0
    
    for test_app in "${test_apps[@]}"; do
        ((detection_tests++))
        
        if "$bp_path/bin/detect" "$test_app" 2>/dev/null; then
            log_success "检测器成功检测: $(basename "$test_app")"
            ((detection_success++))
        else
            log_warning "检测器失败: $(basename "$test_app")"
        fi
    done
    
    if [[ $detection_success -eq $detection_tests ]]; then
        log_success "所有检测器测试通过 ($detection_success/$detection_tests)"
        return 0
    else
        log_warning "检测器测试部分通过 ($detection_success/$detection_tests)"
        return 1
    fi
}

# 集成测试
test_integration() {
    local bp_path="$1"
    
    log_info "运行集成测试..."
    
    # 模拟构建环境
    local temp_dir=$(mktemp -d)
    local layers_dir="$temp_dir/layers"
    local platform_dir="$temp_dir/platform" 
    local env_dir="$temp_dir/env"
    
    mkdir -p "$layers_dir" "$platform_dir" "$env_dir"
    
    # 测试构建器（模拟环境）
    if (cd "$APP_PATH/nodejs-app" && 
        "$bp_path/bin/detect" . >/dev/null 2>&1 && 
        "$bp_path/bin/build" "$layers_dir" "$platform_dir" "$env_dir" 2>/dev/null); then
        log_success "集成测试通过"
        rm -rf "$temp_dir"
        return 0
    else
        log_warning "集成测试失败"
        rm -rf "$temp_dir"
        return 1
    fi
}

# 主测试函数
run_tests() {
    local bp_path="$1"
    local test_type="$2"
    
    local tests_passed=0
    local tests_total=0
    
    log_info "=== 开始 Buildpack 测试 ==="
    
    # 检查必需文件
    ((tests_total++))
    if check_required_files "$bp_path"; then
        log_success "必需文件检查通过"
        ((tests_passed++))
    else
        log_error "必需文件检查失败"
        return 1
    fi
    
    # 检查执行权限
    ((tests_total++))
    if check_executable_permissions "$bp_path"; then
        log_success "执行权限检查通过"
        ((tests_passed++))
    else
        log_error "执行权限检查失败"
        return 1
    fi
    
    # 基本语法测试
    ((tests_total++))
    if test_basic_syntax "$bp_path"; then
        log_success "基本语法测试通过"
        ((tests_passed++))
    else
        log_error "基本语法测试失败"
        return 1
    fi
    
    # 根据测试类型运行额外测试
    case "$test_type" in
        integration|full)
            # 检测器功能测试
            ((tests_total++))
            if test_detector_functionality "$bp_path" "$APP_PATH"; then
                log_success "检测器功能测试通过"
                ((tests_passed++))
            else
                log_warning "检测器功能测试部分失败"
            fi
            ;;&
        full)
            # 集成测试
            ((tests_total++))
            if test_integration "$bp_path"; then
                log_success "集成测试通过"
                ((tests_passed++))
            else
                log_warning "集成测试失败"
            fi
            ;;
    esac
    
    # 输出测试结果
    echo
    log_info "=== 测试结果 ==="
    log_info "总测试数: $tests_total"
    log_info "通过测试: $tests_passed"
    
    local success_rate=$((tests_passed * 100 / tests_total))
    
    if [[ $success_rate -ge 80 ]]; then
        log_success "测试通过率: $success_rate%"
        return 0
    elif [[ $success_rate -ge 50 ]]; then
        log_warning "测试通过率: $success_rate% (需要改进)"
        return 1
    else
        log_error "测试通过率: $success_rate% (严重问题)"
        return 1
    fi
}

# 运行测试
if run_tests "$BUILDPACK_PATH" "$TEST_TYPE"; then
    log_success "🎉 Buildpack 测试成功!"
    echo
    log_info "下一步建议:"
    echo "  - 运行完整测试: $0 $BUILDPACK_PATH -t full"
    echo "  - 部署 Buildpack: ./scripts/deploy-buildpack.sh $BUILDPACK_PATH"
    echo "  - 创建示例应用进行实际测试"
else
    log_error "💥 Buildpack 测试失败!"
    exit 1
fi