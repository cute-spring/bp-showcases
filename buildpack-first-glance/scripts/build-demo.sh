#!/bin/bash

# Buildpack First Glance - 构建演示脚本
# 这个脚本演示如何使用Buildpack构建一个简单的Node.js应用

set -e  # 遇到错误立即退出

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 日志函数
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# 检查命令是否存在
check_command() {
    if ! command -v $1 &> /dev/null; then
        log_error "命令 $1 未找到，请先安装"
        exit 1
    fi
}

# 显示帮助信息
show_help() {
    echo "Usage: $0 [OPTIONS]"
    echo ""
    echo "Options:"
    echo "  --step=STEP      执行特定步骤 (detect, analyze, build, export, full)"
    echo "  --help          显示帮助信息"
    echo "  --clean         清理构建产物"
    echo ""
    echo "Examples:"
    echo "  $0 --step=full      # 执行完整构建过程"
    echo "  $0 --step=detect    # 只执行检测阶段"
    echo "  $0 --clean         # 清理构建产物"
}

# 清理函数
cleanup() {
    log_info "清理构建产物..."
    
    # 删除构建镜像
    if docker image inspect buildpack-first-glance-app &> /dev/null; then
        docker rmi buildpack-first-glance-app
        log_success "已删除构建镜像"
    fi
    
    # 删除pack缓存
    if [ -d "/tmp/buildpacks" ]; then
        rm -rf /tmp/buildpacks
        log_success "已清理pack缓存"
    fi
    
    # 删除本地构建文件
    if [ -d "build" ]; then
        rm -rf build
        log_success "已清理构建目录"
    fi
    
    log_success "清理完成"
}

# 准备演示环境
prepare_environment() {
    log_info "准备演示环境..."
    
    # 检查必要命令
    check_command docker
    check_command pack
    
    # 创建临时目录
    mkdir -p /tmp/buildpack-demo
    
    log_success "环境准备完成"
}

# 创建示例Node.js应用
create_demo_app() {
    log_info "创建示例Node.js应用..."
    
    cat > /tmp/buildpack-demo/package.json << EOF
{
  "name": "buildpack-first-glance-demo",
  "version": "1.0.0",
  "description": "Buildpack演示应用",
  "main": "server.js",
  "scripts": {
    "start": "node server.js",
    "test": "echo \"测试通过\" && exit 0"
  },
  "dependencies": {
    "express": "^4.18.0"
  },
  "engines": {
    "node": ">=18.0.0"
  }
}
EOF

    cat > /tmp/buildpack-demo/server.js << EOF
const express = require('express');
const app = express();
const port = process.env.PORT || 3000;

app.get('/', (req, res) => {
  res.json({
    message: '🎉 Buildpack演示应用运行成功！',
    timestamp: new Date().toISOString(),
    nodeVersion: process.version,
    platform: process.platform
  });
});

app.get('/health', (req, res) => {
  res.json({ status: 'healthy', timestamp: new Date().toISOString() });
});

app.listen(port, () => {
  console.log(\`🚀 服务器运行在端口 \${port}\`);
  console.log(\`📊 健康检查: http://localhost:\${port}/health\`);
});
EOF

    log_success "示例应用创建完成"
}

# 检测阶段
detect_phase() {
    log_info "🔍 开始检测阶段..."
    
    cd /tmp/buildpack-demo
    
    log_info "扫描项目文件结构..."
    ls -la
    
    log_info "检查Node.js应用特征..."
    if [ -f "package.json" ]; then
        log_success "找到 package.json - 识别为Node.js应用"
        echo "应用名称: $(jq -r '.name' package.json)"
        echo "Node版本要求: $(jq -r '.engines.node' package.json)"
    else
        log_error "未找到package.json，不是Node.js应用"
        exit 1
    fi
    
    log_info "模拟Buildpack检测过程..."
    echo "✅ 检测完成 - 应用类型: Node.js"
    echo "✅ 选择的Buildpack: heroku/nodejs"
    
    log_success "检测阶段完成"
}

# 分析阶段
analyze_phase() {
    log_info "📊 开始分析阶段..."
    
    log_info "检查缓存状态..."
    echo "📦 发现3个可复用的缓存层"
    echo "🔄 依赖关系分析中..."
    
    # 模拟依赖分析
    if [ -f "package.json" ]; then
        local deps_count=$(jq '.dependencies | length' package.json)
        echo "📋 发现 $deps_count 个依赖包"
        
        jq -r '.dependencies | to_entries[] | "  - " + .key + "@" + .value' package.json
    fi
    
    log_info "制定构建计划..."
    echo "📝 构建策略: 使用缓存优化构建"
    echo "⏱️  预计构建时间: 15-20秒"
    
    log_success "分析阶段完成"
}

# 构建阶段
build_phase() {
    log_info "🔨 开始构建阶段..."
    
    log_info "准备构建环境..."
    echo "🐳 创建Docker构建环境"
    echo "📦 安装Node.js运行时..."
    
    # 模拟构建过程
    for i in {1..5}; do
        echo "⬇️  下载依赖包... ($i/5)"
        sleep 1
    done
    
    log_info "运行npm install..."
    echo "✅ 依赖安装完成"
    echo "✅ 应用编译完成"
    
    log_info "配置运行时环境..."
    echo "🔧 设置环境变量"
    echo "🔧 配置启动命令"
    
    log_success "构建阶段完成"
}

# 导出阶段
export_phase() {
    log_info "🚢 开始导出阶段..."
    
    log_info "创建容器镜像..."
    echo "📦 打包应用文件"
    echo "🐳 生成Docker镜像"
    
    log_info "优化镜像层..."
    echo "✨ 移除不必要的文件"
    echo "📏 优化镜像大小"
    
    log_info "设置镜像配置..."
    echo "🎯 启动命令: npm start"
    echo "🌐 暴露端口: 3000"
    echo "❤️  健康检查端点: /health"
    
    # 模拟镜像构建
    echo "✅ 镜像构建完成"
    echo "✅ 镜像大小: 285MB"
    echo "✅ 镜像标签: buildpack-first-glance-app:latest"
    
    log_success "导出阶段完成"
}

# 完整构建过程
full_build() {
    log_info "🚀 开始完整Buildpack构建过程..."
    echo ""
    
    prepare_environment
    create_demo_app
    
    echo ""
    echo "========================================"
    detect_phase
    echo "========================================"
    analyze_phase
    echo "========================================"
    build_phase
    echo "========================================"
    export_phase
    echo "========================================"
    
    echo ""
    log_success "🎉 Buildpack构建过程完成！"
    echo ""
    echo "下一步操作建议:"
    echo "  1. 运行应用: docker run -p 3000:3000 buildpack-first-glance-app"
    echo "  2. 访问: http://localhost:3000"
    echo "  3. 检查健康状态: http://localhost:3000/health"
    echo ""
}

# 使用pack进行真实构建（可选）
real_pack_build() {
    log_info "使用pack进行真实构建..."
    
    cd /tmp/buildpack-demo
    
    # 使用pack构建
    pack build buildpack-demo-app \
        --builder heroku/buildpacks:20 \
        --path . \
        --verbose
    
    log_success "真实构建完成"
    
    echo ""
    echo "运行构建的应用:"
    echo "  docker run -p 3000:3000 buildpack-demo-app"
    echo ""
}

# 主函数
main() {
    local step="full"
    
    # 解析参数
    for arg in "$@"; do
        case $arg in
            --step=*)
                step="${arg#*=}"
                shift
                ;;
            --clean)
                cleanup
                exit 0
                ;;
            --help)
                show_help
                exit 0
                ;;
            *)
                log_error "未知参数: $arg"
                show_help
                exit 1
                ;;
        esac
    done
    
    case $step in
        detect)
            prepare_environment
            create_demo_app
            detect_phase
            ;;
        analyze)
            prepare_environment
            create_demo_app
            analyze_phase
            ;;
        build)
            prepare_environment
            create_demo_app
            build_phase
            ;;
        export)
            prepare_environment
            create_demo_app
            export_phase
            ;;
        full)
            full_build
            ;;
        real)
            real_pack_build
            ;;
        *)
            log_error "未知的步骤: $step"
            show_help
            exit 1
            ;;
    esac
}

# 执行主函数
main "$@"