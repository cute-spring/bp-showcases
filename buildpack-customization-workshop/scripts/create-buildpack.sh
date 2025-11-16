#!/bin/bash

# Buildpack 创建脚本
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
    echo "用法: $0 <buildpack-name> [选项]"
    echo ""
    echo "选项:"
    echo "  -l, --language <language>    指定 Buildpack 语言 (nodejs, python, java, multi)"
    echo "  -d, --description <desc>      Buildpack 描述"
    echo "  -t, --template <template>     使用模板 (basic, advanced, custom)"
    echo "  -h, --help                   显示帮助信息"
    echo ""
    echo "示例:"
    echo "  $0 my-custom-buildpack"
    echo "  $0 nodejs-18-buildpack -l nodejs -d 'Custom Node.js 18 Buildpack'"
}

# 解析参数
BUILDPACK_NAME=""
LANGUAGE="multi"
DESCRIPTION="Custom Buildpack created with workshop tool"
TEMPLATE="basic"

while [[ $# -gt 0 ]]; do
    case $1 in
        -l|--language)
            LANGUAGE="$2"
            shift 2
            ;;
        -d|--description)
            DESCRIPTION="$2"
            shift 2
            ;;
        -t|--template)
            TEMPLATE="$2"
            shift 2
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
            if [[ -z "$BUILDPACK_NAME" ]]; then
                BUILDPACK_NAME="$1"
            else
                log_error "多余的参数: $1"
                usage
                exit 1
            fi
            shift
            ;;
    esac
done

if [[ -z "$BUILDPACK_NAME" ]]; then
    log_error "必须指定 Buildpack 名称"
    usage
    exit 1
fi

# 验证语言选项
VALID_LANGUAGES=("nodejs" "python" "java" "go" "ruby" "php" "multi")
if [[ ! " ${VALID_LANGUAGES[@]} " =~ " ${LANGUAGE} " ]]; then
    log_error "不支持的语言: $LANGUAGE. 有效选项: ${VALID_LANGUAGES[*]}"
    exit 1
fi

# 验证模板选项
VALID_TEMPLATES=("basic" "advanced" "custom")
if [[ ! " ${VALID_TEMPLATES[@]} " =~ " ${TEMPLATE} " ]]; then
    log_error "不支持的模板: $TEMPLATE. 有效选项: ${VALID_TEMPLATES[*]}"
    exit 1
fi

# 创建 Buildpack ID（标准化名称）
BUILDPACK_ID=$(echo "$BUILDPACK_NAME" | tr '[:upper:]' '[:lower:]' | sed 's/[^a-z0-9]/-/g' | sed 's/-\+/-/g' | sed 's/^-//' | sed 's/-$//')
BUILDPACK_DIR="../examples/custom-buildpacks/$BUILDPACK_ID"

log_info "创建 Buildpack: $BUILDPACK_NAME"
log_info "ID: $BUILDPACK_ID"
log_info "语言: $LANGUAGE"
log_info "模板: $TEMPLATE"

# 检查是否已存在
if [[ -d "$BUILDPACK_DIR" ]]; then
    log_warning "Buildpack '$BUILDPACK_ID' 已存在"
    read -p "是否覆盖? (y/N): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        log_info "取消创建"
        exit 0
    fi
    rm -rf "$BUILDPACK_DIR"
fi

# 创建目录结构
log_info "创建目录结构..."
mkdir -p "$BUILDPACK_DIR/bin"
mkdir -p "$BUILDPACK_DIR/buildpacks"
mkdir -p "$BUILDPACK_DIR/config"

# 创建 buildpack.toml
log_info "创建 buildpack.toml..."
cat > "$BUILDPACK_DIR/buildpack.toml" << EOF
[buildpack]
id = "$BUILDPACK_ID"
name = "$BUILDPACK_NAME"
version = "0.1.0"
homepage = "https://buildpacks.io"
description = "$DESCRIPTION"

[[stacks]]
id = "io.buildpacks.stacks.jammy"

[[stacks]]
id = "io.buildpacks.stacks.bionic"

[metadata]
language = "$LANGUAGE"
created = "$(date -u +'%Y-%m-%dT%H:%M:%SZ')"
workshop = "buildpack-customization-workshop"
EOF

# 创建检测器脚本
log_info "创建检测器脚本..."
cat > "$BUILDPACK_DIR/bin/detect" << 'EOF'
#!/usr/bin/env bash

# Buildpack 检测器脚本
set -euo pipefail

# 输出检测结果到临时文件
DETECTION_FILE="/tmp/buildpack-detection"

# 清理之前的检测结果
rm -f "$DETECTION_FILE"

# 检测应用类型
detect_application_type() {
    local app_dir="${1:-.}"
    
    echo "=== 应用类型检测 ===" >&2
    
    # Node.js 检测
    if [[ -f "$app_dir/package.json" ]]; then
        echo "📦 检测到 Node.js 应用" >&2
        echo "nodejs" > "$DETECTION_FILE"
        return 0
    fi
    
    # Python 检测
    if [[ -f "$app_dir/requirements.txt" ]] || [[ -f "$app_dir/Pipfile" ]] || [[ -f "$app_dir/pyproject.toml" ]]; then
        echo "🐍 检测到 Python 应用" >&2
        echo "python" > "$DETECTION_FILE"
        return 0
    fi
    
    # Java 检测
    if [[ -f "$app_dir/pom.xml" ]] || [[ -f "$app_dir/build.gradle" ]] || [[ -f "$app_dir/build.gradle.kts" ]]; then
        echo "☕ 检测到 Java 应用" >&2
        echo "java" > "$DETECTION_FILE"
        return 0
    fi
    
    # Go 检测
    if [[ -f "$app_dir/go.mod" ]] || [[ -f "$app_dir/main.go" ]]; then
        echo "🐹 检测到 Go 应用" >&2
        echo "go" > "$DETECTION_FILE"
        return 0
    fi
    
    # 未知类型
    echo "❓ 未知应用类型" >&2
    return 1
}

# 主检测逻辑
if detect_application_type "$1"; then
    cat "$DETECTION_FILE"
    exit 0
else
    exit 1
fi
EOF

# 创建构建器脚本
log_info "创建构建器脚本..."
cat > "$BUILDPACK_DIR/bin/build" << 'EOF'
#!/usr/bin/env bash

# Buildpack 构建器脚本
set -euo pipefail

# 读取平台和环境变量
layers_dir="$1"
platform_dir="$2"
env_dir="$3"

# 读取检测结果
if [[ ! -f "/tmp/buildpack-detection" ]]; then
    echo "❌ 未找到检测结果" >&2
    exit 1
fi

APP_TYPE=$(cat "/tmp/buildpack-detection")

echo "=== 开始构建 $APP_TYPE 应用 ===" >&2

# 根据应用类型执行构建
case "$APP_TYPE" in
    nodejs)
        echo "📦 安装 Node.js 依赖..." >&2
        if [[ -f "package.json" ]]; then
            npm install --production
            echo "✅ Node.js 依赖安装完成" >&2
        fi
        ;;
    python)
        echo "🐍 安装 Python 依赖..." >&2
        if [[ -f "requirements.txt" ]]; then
            pip install -r requirements.txt --no-cache-dir
            echo "✅ Python 依赖安装完成" >&2
        elif [[ -f "Pipfile" ]]; then
            pipenv install --system --deploy
            echo "✅ Pipenv 依赖安装完成" >&2
        fi
        ;;
    java)
        echo "☕ 构建 Java 应用..." >&2
        if [[ -f "pom.xml" ]]; then
            mvn clean package -DskipTests
            echo "✅ Maven 构建完成" >&2
        elif [[ -f "build.gradle" ]] || [[ -f "build.gradle.kts" ]]; then
            ./gradlew build -x test
            echo "✅ Gradle 构建完成" >&2
        fi
        ;;
    go)
        echo "🐹 构建 Go 应用..." >&2
        if [[ -f "go.mod" ]]; then
            go mod download
            go build -o build/app .
            echo "✅ Go 构建完成" >&2
        fi
        ;;
    *)
        echo "❌ 不支持的应用类型: $APP_TYPE" >&2
        exit 1
        ;;
esac

echo "✅ 构建完成!" >&2
EOF

# 设置执行权限
chmod +x "$BUILDPACK_DIR/bin/detect"
chmod +x "$BUILDPACK_DIR/bin/build"

# 创建 README.md
log_info "创建 README.md..."
cat > "$BUILDPACK_DIR/README.md" << EOF
# $BUILDPACK_NAME

$DESCRIPTION

## 🚀 特性

- ✅ 自动检测应用类型
- ✅ 支持 $LANGUAGE 应用构建
- ✅ 生产环境优化
- ✅ 依赖缓存支持

## 📦 使用方法

\`\`\`bash
# 使用 pack CLI 构建应用
pack build my-app --buildpack ./$BUILDPACK_ID

# 或使用自定义构建器
pack build my-app --builder my-custom-builder
\`\`\`

## 🛠️ 开发

\`\`\`bash
# 测试 Buildpack
./bin/detect /path/to/app

# 构建应用
./bin/build /layers /platform /env
\`\`\`

## 📝 配置

编辑 \`buildpack.toml\` 文件来自定义配置：

- \`id\`: Buildpack 标识符
- \`name\`: 显示名称
- \`version\`: 版本号
- \`stacks\`: 支持的堆栈

## 🤝 贡献

欢迎提交 Issue 和 Pull Request！

## 📄 许可证

MIT License

---

*由 Buildpack 自定义工作坊创建* 🎨
EOF

log_success "Buildpack '$BUILDPACK_NAME' 创建成功!"
log_success "位置: $BUILDPACK_DIR"
log_success "下一步: 运行测试脚本验证 Buildpack 功能"

echo
log_info "测试命令:"
echo "  ./scripts/test-buildpack.sh $BUILDPACK_DIR"
echo "  cd $BUILDPACK_DIR && ./bin/detect ."