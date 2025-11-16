#!/bin/bash

# Buildpack多语言演示脚本
# 用法: ./run-demo.sh [language]

LANGUAGE=$1

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 语言配置
declare -A LANGUAGE_CONFIG=(
    ["nodejs"]="Node.js演示"
    ["python"]="Python演示"
    ["java"]="Java演示"
    ["go"]="Go演示"
    ["ruby"]="Ruby演示"
)

# 检查参数
if [ -z "$LANGUAGE" ]; then
    echo -e "${RED}错误: 请指定语言${NC}"
    echo "可用语言: nodejs, python, java, go, ruby"
    exit 1
fi

if [[ ! "${LANGUAGE_CONFIG[$LANGUAGE]+_}" ]]; then
    echo -e "${RED}错误: 不支持的语言 '$LANGUAGE'${NC}"
    echo "可用语言: ${!LANGUAGE_CONFIG[@]}"
    exit 1
fi

echo -e "${GREEN}🚀 开始 ${LANGUAGE_CONFIG[$LANGUAGE]}${NC}"
echo -e "${BLUE}========================================${NC}"

# 模拟构建过程
simulate_build() {
    local lang=$1
    
    echo -e "${YELLOW}🔍 检测应用类型...${NC}"
    sleep 1
    
    case $lang in
        "nodejs")
            echo "发现 package.json"
            echo "Node.js版本: 18.17.0"
            ;;
        "python")
            echo "发现 requirements.txt"
            echo "Python版本: 3.9"
            ;;
        "java")
            echo "发现 pom.xml"
            echo "Java版本: 17"
            ;;
        "go")
            echo "发现 go.mod"
            echo "Go版本: 1.21"
            ;;
        "ruby")
            echo "发现 Gemfile"
            echo "Ruby版本: 3.2"
            ;;
    esac
    
    echo -e "${YELLOW}📦 解析依赖关系...${NC}"
    sleep 2
    
    echo -e "${YELLOW}🛠️  准备构建环境...${NC}"
    sleep 1
    
    # 语言特定的构建步骤
    case $lang in
        "nodejs")
            echo "安装 npm 依赖包..."
            sleep 2
            echo "配置运行时环境..."
            ;;
        "python")
            echo "创建虚拟环境..."
            sleep 2
            echo "安装 pip 包..."
            ;;
        "java")
            echo "编译 Java 代码..."
            sleep 3
            echo "打包 JAR 文件..."
            ;;
        "go")
            echo "编译 Go 模块..."
            sleep 1
            echo "构建静态二进制..."
            ;;
        "ruby")
            echo "安装 Ruby gems..."
            sleep 2
            echo "配置 Bundler..."
            ;;
    esac
    
    sleep 1
    echo -e "${YELLOW}🚀 启动应用...${NC}"
    sleep 1
}

# 生成性能报告
generate_report() {
    local lang=$1
    
    # 模拟性能数据
    declare -A DETECT_TIMES=(
        ["nodejs"]="150ms"
        ["python"]="120ms"
        ["java"]="200ms"
        ["go"]="80ms"
        ["ruby"]="180ms"
    )
    
    declare -A BUILD_TIMES=(
        ["nodejs"]="5.2s"
        ["python"]="6.8s"
        ["java"]="12.3s"
        ["go"]="2.1s"
        ["ruby"]="8.5s"
    )
    
    declare -A IMAGE_SIZES=(
        ["nodejs"]="220MB"
        ["python"]="180MB"
        ["java"]="310MB"
        ["go"]="15MB"
        ["ruby"]="240MB"
    )
    
    echo -e "${GREEN}📊 构建报告${NC}"
    echo -e "${BLUE}=================${NC}"
    echo "检测时间: ${DETECT_TIMES[$lang]}"
    echo "构建时间: ${BUILD_TIMES[$lang]}"
    echo "镜像大小: ${IMAGE_SIZES[$lang]}"
    echo -e "${BLUE}=================${NC}"
}

# 执行构建
simulate_build $LANGUAGE

# 生成报告
generate_report $LANGUAGE

echo -e "${GREEN}✅ ${LANGUAGE_CONFIG[$LANGUAGE]} 完成！${NC}"
echo -e "${BLUE}========================================${NC}"

exit 0