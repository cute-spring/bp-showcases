#!/bin/bash

# 🚀 Buildpack 学习项目批量启动脚本
# 描述: 一键启动所有Buildpack学习项目的开发服务器
# 作者: AI Trae Assistant
# 日期: 2024-11-15

echo "🎯 Buildpack 学习项目批量启动"
echo "================================"

# 检查必需工具
check_tools() {
    echo "🔍 检查必需工具..."
    
    if ! command -v node &> /dev/null; then
        echo "❌ Node.js 未安装，请先安装 Node.js"
        exit 1
    fi
    
    if ! command -v npm &> /dev/null; then
        echo "❌ npm 未安装，请先安装 npm"
        exit 1
    fi
    
    echo "✅ Node.js 和 npm 已安装"
}

# 启动单个项目
start_project() {
    local project_dir=$1
    local project_name=$2
    local port=$3
    
    if [ -d "$project_dir" ]; then
        echo "🚀 启动 $project_name..."
        cd "$project_dir"
        
        # 检查并安装依赖
        if [ ! -d "node_modules" ]; then
            echo "📦 安装 $project_name 依赖..."
            npm install --silent
        fi
        
        # 启动开发服务器（后台运行）
        npm run dev &
        
        # 记录进程ID
        echo $! > ".dev-server.pid"
        
        echo "✅ $project_name 已启动 (端口: $port)"
        cd ..
    else
        echo "⚠️  项目目录 $project_dir 不存在"
    fi
}

# 显示启动信息
show_startup_info() {
    echo ""
    echo "🎉 所有项目启动完成！"
    echo "======================"
    echo "📊 项目访问信息:"
    echo "  项目1 (初识体验): http://localhost:8000"
    echo "  项目2 (多语言):   http://localhost:3001"  
    echo "  项目3 (生命周期): http://localhost:3002"
    echo "  项目4 (故障排查): http://localhost:3003"
    echo "  项目5 (手动构建): http://localhost:3004"
    echo ""
    echo "💡 提示:"
    echo "  - 按 Ctrl+C 停止所有服务器"
    echo "  - 查看具体项目文档获取详细使用指南"
    echo "  - 访问 GETTING_STARTED_GUIDE.md 查看完整学习指南"
    echo ""
}

# 清理函数（Ctrl+C时调用）
cleanup() {
    echo ""
    echo "🛑 正在停止所有开发服务器..."
    
    # 停止所有后台进程
    for project in buildpack-*; do
        if [ -d "$project" ] && [ -f "$project/.dev-server.pid" ]; then
            pid=$(cat "$project/.dev-server.pid")
            if kill -0 "$pid" 2>/dev/null; then
                kill "$pid"
                echo "✅ 已停止 $project"
            fi
            rm -f "$project/.dev-server.pid"
        fi
    done
    
    echo "👋 所有服务器已停止，再见！"
    exit 0
}

# 设置Ctrl+C信号处理
trap cleanup SIGINT SIGTERM

# 主执行流程
main() {
    echo "📋 启动检查..."
    check_tools
    
    echo ""
    echo "🔧 开始启动项目..."
    
    # 启动各个项目
    start_project "buildpack-first-glance" "Buildpack初识体验" "8000"
    sleep 2  # 短暂延迟避免端口冲突
    
    start_project "buildpack-hello-languages" "多语言支持演示" "3001"
    sleep 2
    
    start_project "buildpack-lifecycle-deepdive" "生命周期深入" "3002"
    sleep 2
    
    start_project "buildpack-troubleshooting-lab" "故障排查实验室" "3003"
    sleep 2
    
    start_project "buildpack-manual-lifecycle" "手动构建生命周期" "3004"
    
    # 显示启动信息
    show_startup_info
    
    # 等待用户中断
    echo "⏳ 服务器运行中... (按 Ctrl+C 停止)"
    wait
}

# 执行主函数
main "$@"