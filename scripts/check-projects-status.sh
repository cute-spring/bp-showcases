#!/bin/bash

# 📊 Buildpack 学习项目状态检查脚本
# 描述: 检查所有项目的运行状态和依赖情况
# 作者: AI Trae Assistant
# 日期: 2024-11-15

echo "🔍 Buildpack 学习项目状态检查"
echo "=================================="

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 检查端口是否被占用
check_port() {
    local port=$1
    if lsof -Pi :$port -sTCP:LISTEN -t >/dev/null ; then
        echo -e "${GREEN}✅ 端口 $port 已被占用${NC}"
        return 0
    else
        echo -e "${RED}❌ 端口 $port 未被占用${NC}"
        return 1
    fi
}

# 检查项目状态
check_project_status() {
    local project_dir=$1
    local project_name=$2
    local port=$3
    
    echo -e "\n${BLUE}📋 检查 $project_name${NC}"
    echo "────────────────────────"
    
    if [ -d "$project_dir" ]; then
        echo -e "${GREEN}✅ 项目目录存在${NC}"
        
        # 检查package.json
        if [ -f "$project_dir/package.json" ]; then
            echo -e "${GREEN}✅ package.json 存在${NC}"
        else
            echo -e "${RED}❌ package.json 不存在${NC}"
        fi
        
        # 检查node_modules
        if [ -d "$project_dir/node_modules" ]; then
            echo -e "${GREEN}✅ 依赖已安装${NC}"
        else
            echo -e "${YELLOW}⚠️  依赖未安装，运行 npm install 安装${NC}"
        fi
        
        # 检查端口状态
        check_port $port
        
        # 检查是否在运行
        if [ -f "$project_dir/.dev-server.pid" ]; then
            pid=$(cat "$project_dir/.dev-server.pid")
            if kill -0 "$pid" 2>/dev/null; then
                echo -e "${GREEN}✅ 开发服务器正在运行 (PID: $pid)${NC}"
            else
                echo -e "${RED}❌ 开发服务器未运行${NC}"
                rm -f "$project_dir/.dev-server.pid"
            fi
        else
            echo -e "${YELLOW}⚠️  开发服务器未启动${NC}"
        fi
        
    else
        echo -e "${RED}❌ 项目目录不存在${NC}"
    fi
}

# 检查系统工具
check_system_tools() {
    echo -e "\n${BLUE}🛠️  系统工具检查${NC}"
    echo "────────────────────────"
    
    # 检查Node.js
    if command -v node &> /dev/null; then
        node_version=$(node --version)
        echo -e "${GREEN}✅ Node.js: $node_version${NC}"
    else
        echo -e "${RED}❌ Node.js 未安装${NC}"
    fi
    
    # 检查npm
    if command -v npm &> /dev/null; then
        npm_version=$(npm --version)
        echo -e "${GREEN}✅ npm: $npm_version${NC}"
    else
        echo -e "${RED}❌ npm 未安装${NC}"
    fi
    
    # 检查Docker
    if command -v docker &> /dev/null; then
        docker_version=$(docker --version)
        echo -e "${GREEN}✅ Docker: $docker_version${NC}"
    else
        echo -e "${YELLOW}⚠️  Docker 未安装（可选）${NC}"
    fi
}

# 显示总体状态
show_overall_status() {
    echo -e "\n${BLUE}📊 总体状态摘要${NC}"
    echo "────────────────────────"
    
    local running_projects=0
    local total_projects=5
    
    # 统计运行中的项目
    for project in buildpack-*; do
        if [ -d "$project" ] && [ -f "$project/.dev-server.pid" ]; then
            pid=$(cat "$project/.dev-server.pid")
            if kill -0 "$pid" 2>/dev/null; then
                ((running_projects++))
            fi
        fi
    done
    
    echo -e "项目总数: $total_projects"
    echo -e "运行中项目: $running_projects"
    
    if [ $running_projects -eq $total_projects ]; then
        echo -e "${GREEN}🎉 所有项目都在运行中！${NC}"
    elif [ $running_projects -gt 0 ]; then
        echo -e "${YELLOW}⚠️  部分项目在运行中${NC}"
    else
        echo -e "${RED}❌ 没有项目在运行${NC}"
    fi
}

# 显示使用建议
show_usage_tips() {
    echo -e "\n${BLUE}💡 使用建议${NC}"
    echo "────────────────────────"
    
    echo "启动所有项目:"
    echo "  ./scripts/start-all-projects.sh"
    echo ""
    echo "启动单个项目:"
    echo "  cd buildpack-first-glance && npm run dev"
    echo ""
    echo "查看学习指南:"
    echo "  打开 GETTING_STARTED_GUIDE.md"
    echo ""
    echo "访问项目:"
    echo "  项目1: http://localhost:8000"
    echo "  项目2: http://localhost:3001"
    echo "  项目3: http://localhost:3002"
    echo "  项目4: http://localhost:3003"
    echo "  项目5: http://localhost:3004"
}

# 主函数
main() {
    # 检查系统工具
    check_system_tools
    
    # 检查各个项目状态
    check_project_status "buildpack-first-glance" "Buildpack初识体验" "8000"
    check_project_status "buildpack-hello-languages" "多语言支持演示" "3001"
    check_project_status "buildpack-lifecycle-deepdive" "生命周期深入" "3002"
    check_project_status "buildpack-troubleshooting-lab" "故障排查实验室" "3003"
    check_project_status "buildpack-manual-lifecycle" "手动构建生命周期" "3004"
    
    # 显示总体状态
    show_overall_status
    
    # 显示使用建议
    show_usage_tips
}

# 执行主函数
main "$@"