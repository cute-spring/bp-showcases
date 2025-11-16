#!/bin/bash

# AI Trae Session Restore Script
# 在重新对话时自动恢复工作状态

echo "🔍 检查Buildpack学习项目状态..."

# 检查项目目录结构
if [ -d "buildpack-first-glance" ]; then
    echo "✅ 项目1: buildpack-first-glance 存在"
    
    # 检查HTTP服务器是否运行
    if ps aux | grep -v grep | grep "http.server 8000" > /dev/null; then
        echo "✅ HTTP服务器运行中: http://localhost:8000"
    else
        echo "⚠️  HTTP服务器未运行，正在启动..."
        cd buildpack-first-glance/src && python3 -m http.server 8000 &
        cd ../..
    fi
else
    echo "❌ 项目1目录不存在"
fi

# 检查项目计划文件
if [ -f "PROJECT_PLAN.md" ]; then
    echo "✅ 项目计划文件存在"
    CURRENT_PROJECT=$(grep -A 2 "待开始" PROJECT_PLAN.md | head -3 | grep "项目2" | cut -d':' -f1 | tr -d '[:space:][]')
    if [ -n "$CURRENT_PROJECT" ]; then
        echo "📋 当前项目: $CURRENT_PROJECT"
    fi
fi

# 检查Docker状态
if command -v docker &> /dev/null; then
    echo "✅ Docker已安装"
    if docker info &> /dev/null; then
        echo "✅ Docker服务运行正常"
    else
        echo "❌ Docker服务未运行"
    fi
else
    echo "❌ Docker未安装"
fi

echo ""
echo "🎯 下一步行动:"
echo "1. 访问可视化界面: http://localhost:8000"
echo "2. 开始项目2: buildpack-hello-languages"
echo "3. 检查学习进度"
echo ""
echo "💡 使用 'bash restore-session.sh' 重新检查状态"