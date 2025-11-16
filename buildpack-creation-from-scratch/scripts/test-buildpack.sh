#!/bin/bash

# 🧪 从零创建Buildpack - 测试脚本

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
}

# 显示用法
show_usage() {
    echo "用法: $0 <buildpack-path> [选项]"
    echo ""
    echo "选项:"
    echo "  --app, -a       测试应用路径 默认: ./test-apps"
    echo "  --type, -t      测试类型 (basic, integration, all) 默认: basic"
    echo "  --verbose, -v   详细输出"
    echo "  --help, -h     显示帮助信息"
    echo ""
    echo "示例:"
    echo "  $0 ./buildpacks/my-buildpack"
    echo "  $0 ./buildpacks/my-buildpack --type integration --verbose"
}

# 解析参数
BUILDPACK_PATH=""
TEST_APP_DIR="./test-apps"
TEST_TYPE="basic"
VERBOSE=false

while [[ $# -gt 0 ]]; do
    case $1 in
        --app|-a)
            TEST_APP_DIR="$2"
            shift 2
            ;;
        --type|-t)
            TEST_TYPE="$2"
            shift 2
            ;;
        --verbose|-v)
            VERBOSE=true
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

# 验证测试类型
case "$TEST_TYPE" in
    basic|integration|all)
        # 有效类型
        ;;
    *)
        log_error "无效的测试类型: $TEST_TYPE. 支持的类型: basic, integration, all"
        exit 1
        ;;
esac

# 创建测试目录
mkdir -p "$TEST_APP_DIR"

# 测试计数器
TOTAL_TESTS=0
PASSED_TESTS=0
FAILED_TESTS=0

# 运行测试
run_test() {
    local test_name="$1"
    local command="$2"
    
    TOTAL_TESTS=$((TOTAL_TESTS + 1))
    
    log_info "运行测试: $test_name"
    
    if $VERBOSE; then
        echo "命令: $command"
    fi
    
    if eval "$command"; then
        log_success "测试通过: $test_name"
        PASSED_TESTS=$((PASSED_TESTS + 1))
        return 0
    else
        log_error "测试失败: $test_name"
        FAILED_TESTS=$((FAILED_TESTS + 1))
        return 1
    fi
}

# 检查Buildpack文件结构
test_buildpack_structure() {
    local bp_path="$1"
    
    run_test "检查buildpack.toml" "[[ -f \"$bp_path/buildpack.toml\" ]]"
    run_test "检查detect脚本" "[[ -f \"$bp_path/bin/detect\" ]]"
    run_test "检查build脚本" "[[ -f \"$bp_path/bin/build\" ]]"
    run_test "检查detect可执行" "[[ -x \"$bp_path/bin/detect\" ]]"
    run_test "检查build可执行" "[[ -x \"$bp_path/bin/build\" ]]"
}

# 检查buildpack.toml语法
test_toml_syntax() {
    local bp_path="$1"
    
    if command -v tomlq &> /dev/null; then
        run_test "验证buildpack.toml语法" "tomlq . \"$bp_path/buildpack.toml\" > /dev/null"
    else
        run_test "基本TOML验证" "grep -q 'api =' \"$bp_path/buildpack.toml\" && grep -q 'buildpack' \"$bp_path/buildpack.toml\""
    fi
}

# 测试detect脚本
test_detect_script() {
    local bp_path="$1"
    
    # 创建临时测试目录
    local temp_dir="$(mktemp -d)"
    
    # 测试Node.js检测
    echo '{"name": "test", "version": "1.0.0"}' > "$temp_dir/package.json"
    run_test "检测Node.js应用" "echo \"$temp_dir\" | \"$bp_path/bin/detect\" | grep -q nodejs"
    
    # 测试Python检测
    rm -rf "$temp_dir/*"
    echo "flask==2.3.3" > "$temp_dir/requirements.txt"
    run_test "检测Python应用" "echo \"$temp_dir\" | \"$bp_path/bin/detect\" | grep -q python"
    
    # 测试Java检测
    rm -rf "$temp_dir/*"
    echo '<project></project>' > "$temp_dir/pom.xml"
    run_test "检测Java应用" "echo \"$temp_dir\" | \"$bp_path/bin/detect\" | grep -q java"
    
    # 测试未知应用
    rm -rf "$temp_dir/*"
    run_test "检测未知应用" "echo \"$temp_dir\" | \"$bp_path/bin/detect\" | grep -q no"
    
    # 清理
    rm -rf "$temp_dir"
}

# 测试build脚本语法
test_build_script_syntax() {
    local bp_path="$1"
    
    run_test "检查build脚本语法" "bash -n \"$bp_path/bin/build\""
}

# 创建测试应用
create_test_app() {
    local app_type="$1"
    local app_dir="$TEST_APP_DIR/$app_type-app"
    
    mkdir -p "$app_dir"
    
    case "$app_type" in
        nodejs)
            cat > "$app_dir/package.json" << EOF
{
  "name": "test-nodejs-app",
  "version": "1.0.0",
  "description": "Test Node.js application",
  "main": "server.js",
  "scripts": {
    "start": "node server.js"
  },
  "dependencies": {
    "express": "^4.18.2"
  }
}
EOF
            
            cat > "$app_dir/server.js" << EOF
const express = require('express');
const app = express();
const PORT = process.env.PORT || 3000;

app.get('/', (req, res) => {
  res.send('Hello from Node.js!');
});

app.listen(PORT, () => {
  console.log(\`Server running on port \${PORT}\`);
});
EOF
            ;;
        
        python)
            cat > "$app_dir/requirements.txt" << EOF
flask==2.3.3
EOF
            
            cat > "$app_dir/app.py" << EOF
from flask import Flask
app = Flask(__name__)

@app.route('/')
def hello():
    return 'Hello from Python!'

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=3000)
EOF
            ;;
        
        java)
            cat > "$app_dir/pom.xml" << EOF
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
    
    <dependencies>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-web</artifactId>
            <version>2.7.0</version>
        </dependency>
    </dependencies>
</project>
EOF
            ;;
    esac
    
    echo "$app_dir"
}

# 集成测试
test_integration() {
    local bp_path="$1"
    
    log_info "运行集成测试..."
    
    # 测试Node.js应用
    local nodejs_app="$(create_test_app nodejs)"
    run_test "Node.js集成测试" "echo \"$nodejs_app\" | \"$bp_path/bin/detect\" | grep -q nodejs"
    
    # 测试Python应用  
    local python_app="$(create_test_app python)"
    run_test "Python集成测试" "echo \"$python_app\" | \"$bp_path/bin/detect\" | grep -q python"
    
    # 测试Java应用
    local java_app="$(create_test_app java)"
    run_test "Java集成测试" "echo \"$java_app\" | \"$bp_path/bin/detect\" | grep -q java"
}

# 主测试函数
main() {
    log_info "开始测试Buildpack: $BUILDPACK_PATH"
    log_info "测试类型: $TEST_TYPE"
    
    # 基本测试
    test_buildpack_structure "$BUILDPACK_PATH"
    test_toml_syntax "$BUILDPACK_PATH"
    test_detect_script "$BUILDPACK_PATH"
    test_build_script_syntax "$BUILDPACK_PATH"
    
    # 集成测试
    if [[ "$TEST_TYPE" == "integration" || "$TEST_TYPE" == "all" ]]; then
        test_integration "$BUILDPACK_PATH"
    fi
    
    # 输出测试结果
    echo ""
    log_info "测试完成!"
    log_info "总测试数: $TOTAL_TESTS"
    log_info "通过: $PASSED_TESTS"
    log_info "失败: $FAILED_TESTS"
    
    local success_rate=0
    if [[ $TOTAL_TESTS -gt 0 ]]; then
        success_rate=$((PASSED_TESTS * 100 / TOTAL_TESTS))
    fi
    
    log_info "成功率: $success_rate%"
    
    if [[ $FAILED_TESTS -eq 0 ]]; then
        log_success "所有测试通过! 🎉"
        echo ""
        log_info "下一步建议:"
        log_info "1. 使用Buildpack构建应用: pack build my-app --buildpack $BUILDPACK_PATH"
        log_info "2. 部署Buildpack: ./scripts/deploy-buildpack.sh $BUILDPACK_PATH"
        log_info "3. 添加到CI/CD流水线"
    else
        log_error "有 $FAILED_TESTS 个测试失败"
        exit 1
    fi
}

# 运行主函数
main "$@"