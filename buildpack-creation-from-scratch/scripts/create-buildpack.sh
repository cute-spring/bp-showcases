#!/bin/bash

# 🛠️ 从零创建Buildpack - 创建脚本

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
    echo "用法: $0 <buildpack-name> [选项]"
    echo ""
    echo "选项:"
    echo "  --language, -l   编程语言 (nodejs, python, java, go) 默认: nodejs"
    echo "  --description, -d Buildpack描述"
    echo "  --version, -v    版本号 默认: 0.1.0"
    echo "  --output, -o     输出目录 默认: ./buildpacks"
    echo "  --help, -h      显示帮助信息"
    echo ""
    echo "示例:"
    echo "  $0 my-nodejs-buildpack --language nodejs"
    echo "  $0 my-python-buildpack -l python -d 'Python应用Buildpack'"
}

# 解析参数
BUILDPACK_NAME=""
LANGUAGE="nodejs"
DESCRIPTION=""
VERSION="0.1.0"
OUTPUT_DIR="./buildpacks"

while [[ $# -gt 0 ]]; do
    case $1 in
        --language|-l)
            LANGUAGE="$2"
            shift 2
            ;;
        --description|-d)
            DESCRIPTION="$2"
            shift 2
            ;;
        --version|-v)
            VERSION="$2"
            shift 2
            ;;
        --output|-o)
            OUTPUT_DIR="$2"
            shift 2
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
            if [[ -z "$BUILDPACK_NAME" ]]; then
                BUILDPACK_NAME="$1"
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
if [[ -z "$BUILDPACK_NAME" ]]; then
    log_error "必须提供Buildpack名称"
    show_usage
    exit 1
fi

# 验证语言支持
case "$LANGUAGE" in
    nodejs|python|java|go)
        # 有效语言
        ;;
    *)
        log_error "不支持的语言: $LANGUAGE. 支持的语言: nodejs, python, java, go"
        exit 1
        ;;
esac

# 设置默认描述
if [[ -z "$DESCRIPTION" ]]; then
    case "$LANGUAGE" in
        nodejs) DESCRIPTION="A Buildpack for Node.js applications" ;;
        python) DESCRIPTION="A Buildpack for Python applications" ;;
        java) DESCRIPTION="A Buildpack for Java applications" ;;
        go) DESCRIPTION="A Buildpack for Go applications" ;;
    esac
fi

# 创建输出目录
mkdir -p "$OUTPUT_DIR"
BUILDPACK_DIR="$OUTPUT_DIR/$BUILDPACK_NAME"

if [[ -d "$BUILDPACK_DIR" ]]; then
    log_warning "Buildpack目录已存在: $BUILDPACK_DIR"
    read -p "是否覆盖? (y/N): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        log_info "操作取消"
        exit 0
    fi
    rm -rf "$BUILDPACK_DIR"
fi

log_info "创建Buildpack: $BUILDPACK_NAME"
log_info "语言: $LANGUAGE"
log_info "版本: $VERSION"

# 创建目录结构
mkdir -p "$BUILDPACK_DIR/bin"
mkdir -p "$BUILDPACK_DIR/buildpack.toml.d"

# 创建buildpack.toml
cat > "$BUILDPACK_DIR/buildpack.toml" << EOF
# Buildpack 配置
api = "0.8"

[buildpack]
id = "$BUILDPACK_NAME"
name = "$BUILDPACK_NAME"
version = "$VERSION"
homepage = "https://buildpacks.io"
description = "$DESCRIPTION"

[[buildpack.licenses]]
type = "MIT"

[[buildpack.stacks]]
id = "io.buildpacks.stacks.jammy"

# 顺序配置
[[order]]

[[order.group]]
id = "$LANGUAGE"
version = "$(case $LANGUAGE in
    nodejs) echo "18.*" ;;
    python) echo "3.10.*" ;;
    java) echo "11.*" ;;
    go) echo "1.20.*" ;;
    *) echo "*" ;;
esac)"
EOF

# 创建detect脚本
cat > "$BUILDPACK_DIR/bin/detect" << 'EOF'
#!/usr/bin/env bash

set -euo pipefail

# 检测脚本 - 识别应用类型

# 检查Node.js应用
if [[ -f "$1/package.json" ]]; then
    echo "nodejs"
    exit 0
fi

# 检查Python应用
if [[ -f "$1/requirements.txt" ]] || [[ -f "$1/Pipfile" ]] || [[ -f "$1/setup.py" ]]; then
    echo "python"
    exit 0
fi

# 检查Java应用
if [[ -f "$1/pom.xml" ]] || [[ -f "$1/build.gradle" ]] || [[ -f "$1/build.gradle.kts" ]]; then
    echo "java"
    exit 0
fi

# 检查Go应用
if [[ -f "$1/go.mod" ]] || [[ -f "$1/main.go" ]]; then
    echo "go"
    exit 0
fi

# 未检测到支持的应用类型
echo "no"
exit 1
EOF

# 创建build脚本
cat > "$BUILDPACK_DIR/bin/build" << 'EOF'
#!/usr/bin/env bash

set -euo pipefail

# 构建脚本 - 根据检测结果构建应用

APP_DIR="$1"
LAYERS_DIR="$2"
PLAN_PATH="$3"

# 读取检测结果
DETECTED_TYPE="$(cat /dev/stdin)"

log() {
    echo "-----> $1"
}

# 创建层目录
mkdir -p "$LAYERS_DIR"

case "$DETECTED_TYPE" in
    nodejs)
        log "Building Node.js application"
        
        # 创建Node.js层
        NODEJS_LAYER="$LAYERS_DIR/nodejs"
        mkdir -p "$NODEJS_LAYER"
        
        # 安装依赖
        if [[ -f "$APP_DIR/package.json" ]]; then
            log "Installing Node.js dependencies"
            cd "$APP_DIR"
            npm install --production
            
            # 创建启动命令
            if [[ -f "package.json" ]] && jq -e '.scripts.start' package.json > /dev/null; then
                START_COMMAND="npm start"
            else
                START_COMMAND="node server.js"
            fi
            
            echo "web: $START_COMMAND" > "$LAYERS_DIR/launch.toml"
        fi
        ;;
    
    python)
        log "Building Python application"
        
        # 创建Python层
        PYTHON_LAYER="$LAYERS_DIR/python"
        mkdir -p "$PYTHON_LAYER"
        
        # 安装依赖
        if [[ -f "$APP_DIR/requirements.txt" ]]; then
            log "Installing Python dependencies"
            pip install -r "$APP_DIR/requirements.txt" --target="$PYTHON_LAYER"
            
            # 创建启动命令
            if [[ -f "$APP_DIR/app.py" ]]; then
                START_COMMAND="python app.py"
            elif [[ -f "$APP_DIR/main.py" ]]; then
                START_COMMAND="python main.py"
            else
                START_COMMAND="python -m http.server 8080"
            fi
            
            echo "web: $START_COMMAND" > "$LAYERS_DIR/launch.toml"
        fi
        ;;
    
    java)
        log "Building Java application"
        
        # 创建Java层
        JAVA_LAYER="$LAYERS_DIR/java"
        mkdir -p "$JAVA_LAYER"
        
        # 构建应用
        if [[ -f "$APP_DIR/pom.xml" ]]; then
            log "Building with Maven"
            mvn -f "$APP_DIR/pom.xml" clean package -DskipTests
            
            # 查找生成的JAR文件
            JAR_FILE="$(find "$APP_DIR/target" -name "*.jar" -not -name "*original*" | head -1)"
            if [[ -n "$JAR_FILE" ]]; then
                echo "web: java -jar $JAR_FILE" > "$LAYERS_DIR/launch.toml"
            fi
            
        elif [[ -f "$APP_DIR/build.gradle" ]] || [[ -f "$APP_DIR/build.gradle.kts" ]]; then
            log "Building with Gradle"
            ./gradlew build -x test
            
            # 查找生成的JAR文件
            JAR_FILE="$(find "$APP_DIR/build/libs" -name "*.jar" -not -name "*original*" | head -1)"
            if [[ -n "$JAR_FILE" ]]; then
                echo "web: java -jar $JAR_FILE" > "$LAYERS_DIR/launch.toml"
            fi
        fi
        ;;
    
    go)
        log "Building Go application"
        
        # 创建Go层
        GO_LAYER="$LAYERS_DIR/go"
        mkdir -p "$GO_LAYER"
        
        # 构建应用
        if [[ -f "$APP_DIR/go.mod" ]] || [[ -f "$APP_DIR/main.go" ]]; then
            log "Building Go binary"
            go build -o "$GO_LAYER/app" ./...
            
            echo "web: $GO_LAYER/app" > "$LAYERS_DIR/launch.toml"
        fi
        ;;
    
    *)
        log "Unsupported application type: $DETECTED_TYPE"
        exit 1
        ;;
esac

log "Build completed successfully"
exit 0
EOF

# 设置执行权限
chmod +x "$BUILDPACK_DIR/bin/detect"
chmod +x "$BUILDPACK_DIR/bin/build"

# 创建README.md
cat > "$BUILDPACK_DIR/README.md" << EOF
# $BUILDPACK_NAME

$DESCRIPTION

## 🚀 特性

- 自动检测 $LANGUAGE 应用程序
- 自动安装依赖
- 生成优化的容器镜像
- 支持标准的Buildpack生命周期

## 📦 使用

### 使用pack CLI
\`\`\`bash
pack build my-app --buildpack ./$BUILDPACK_NAME
\`\`\`

### 使用Docker
\`\`\`bash
docker build -t my-app -f Dockerfile .
\`\`\`

## 🔧 配置

### buildpack.toml
\`\`\`toml
$(cat "$BUILDPACK_DIR/buildpack.toml")
\`\`\`

## 📋 支持的应用

- $LANGUAGE 应用程序
- 标准项目结构

## 🛠️ 开发

### 测试Buildpack
\`\`\`bash
./bin/detect /path/to/app
./bin/build /path/to/app /layers /plan
\`\`\`

### 创建包
\`\`\`bash
pack buildpack package $BUILDPACK_NAME --format image
\`\`\`

## 📄 许可证

MIT License

## 🤝 贡献

欢迎提交Issue和Pull Request！
EOF

log_success "Buildpack创建成功: $BUILDPACK_DIR"
log_info "文件结构:"
tree "$BUILDPACK_DIR"

log_info ""
log_info "下一步:"
log_info "1. 测试Buildpack: ./scripts/test-buildpack.sh $BUILDPACK_DIR"
log_info "2. 使用Buildpack: pack build my-app --buildpack $BUILDPACK_DIR"
log_info "3. 部署Buildpack: ./scripts/deploy-buildpack.sh $BUILDPACK_DIR"