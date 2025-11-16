#!/bin/bash

# 📊 Buildpack 学习进度报告生成脚本
# 描述: 生成详细的学习进度报告
# 作者: AI Trae Assistant
# 日期: 2024-11-15

echo "📊 生成 Buildpack 学习进度报告"
echo "=================================="

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 获取当前日期
CURRENT_DATE=$(date +"%Y-%m-%d %H:%M:%S")

# 项目定义
PROJECTS=(
    "buildpack-first-glance:Buildpack初识体验:第一阶段:8000"
    "buildpack-hello-languages:多语言支持演示:第一阶段:3001"
    "buildpack-lifecycle-deepdive:生命周期深入:第二阶段:3002"
    "buildpack-troubleshooting-lab:故障排查实验室:第二阶段:3003"
    "buildpack-manual-lifecycle:手动构建生命周期:第三阶段:3004"
    "buildpack-customization-workshop:自定义工作坊:第三阶段:3005"
    "buildpack-creation-from-scratch:从零创建:第三阶段:3006"
    "buildpack-enterprise-patterns:企业模式:第四阶段:3007"
    "buildpack-ecosystem-integration:生态集成:第四阶段:3008"
)

# 检查项目状态
check_project_status() {
    local project_dir=$1
    local project_name=$2
    
    local status="${RED}❌ 未开始${NC}"
    local running="${RED}未运行${NC}"
    
    if [ -d "$project_dir" ]; then
        if [ -f "$project_dir/package.json" ]; then
            if [ -d "$project_dir/node_modules" ]; then
                status="${GREEN}✅ 已完成${NC}"
            else
                status="${YELLOW}🔄 进行中${NC}"
            fi
        else
            status="${YELLOW}📁 已创建${NC}"
        fi
        
        # 检查是否在运行
        if [ -f "$project_dir/.dev-server.pid" ]; then
            pid=$(cat "$project_dir/.dev-server.pid")
            if kill -0 "$pid" 2>/dev/null; then
                running="${GREEN}运行中${NC}"
            fi
        fi
    fi
    
    echo "$status" "$running"
}

# 生成进度报告
generate_report() {
    local report_file="progress-report-$CURRENT_DATE.md"
    
    echo "# 📊 Buildpack 学习进度报告" > "$report_file"
    echo "生成时间: $CURRENT_DATE" >> "$report_file"
    echo "" >> "$report_file"
    
    echo "## 📈 总体进度概览" >> "$report_file"
    echo "" >> "$report_file"
    
    # 计算总体进度
    local total_projects=9
    local completed_projects=0
    local in_progress_projects=0
    local not_started_projects=0
    
    for project_info in "${PROJECTS[@]}"; do
        IFS=':' read -r project_dir project_name stage port <<< "$project_info"
        
        if [ -d "$project_dir" ] && [ -d "$project_dir/node_modules" ]; then
            ((completed_projects++))
        elif [ -d "$project_dir" ]; then
            ((in_progress_projects++))
        else
            ((not_started_projects++))
        fi
    done
    
    local completion_rate=$((completed_projects * 100 / total_projects))
    
    echo "| 指标 | 数量 | 百分比 |" >> "$report_file"
    echo "|------|------|--------|" >> "$report_file"
    echo "| 总项目数 | $total_projects | 100% |" >> "$report_file"
    echo "| 已完成项目 | $completed_projects | $completion_rate% |" >> "$report_file"
    echo "| 进行中项目 | $in_progress_projects | $((in_progress_projects * 100 / total_projects))% |" >> "$report_file"
    echo "| 未开始项目 | $not_started_projects | $((not_started_projects * 100 / total_projects))% |" >> "$report_file"
    echo "" >> "$report_file"
    
    echo "## 🗂️ 项目详细状态" >> "$report_file"
    echo "" >> "$report_file"
    
    echo "| 阶段 | 项目名称 | 状态 | 运行状态 | 访问地址 |" >> "$report_file"
    echo "|------|----------|------|----------|----------|" >> "$report_file"
    
    for project_info in "${PROJECTS[@]}"; do
        IFS=':' read -r project_dir project_name stage port <<< "$project_info"
        
        read -r status running <<< "$(check_project_status "$project_dir" "$project_name")"
        
        echo "| $stage | $project_name | $status | $running | http://localhost:$port |" >> "$report_file"
    done
    
    echo "" >> "$report_file"
    echo "## 🎯 下一步建议" >> "$report_file"
    echo "" >> "$report_file"
    
    # 基于当前状态提供建议
    if [ $completed_projects -eq 0 ]; then
        echo "- 🚀 开始第一个项目: buildpack-first-glance" >> "$report_file"
        echo "- 📚 阅读 GETTING_STARTED_GUIDE.md 了解入门指南" >> "$report_file"
    elif [ $completed_projects -lt 4 ]; then
        echo "- 🔄 继续当前阶段的项目" >> "$report_file"
        echo "- 📖 查看 LEARNING_PATH.md 了解学习路径" >> "$report_file"
    else
        echo "- 🎯 开始下一个阶段的项目" >> "$report_file"
        echo "- 📊 运行学习目标验证脚本: ./scripts/verify-learning-objectives.sh" >> "$report_file"
    fi
    
    echo "" >> "$report_file"
    echo "## 📋 检查命令" >> "$report_file"
    echo "" >> "$report_file"
    echo "\`\`\`bash" >> "$report_file"
    echo "# 检查项目状态" >> "$report_file"
    echo "./scripts/check-projects-status.sh" >> "$report_file"
    echo "" >> "$report_file"
    echo "# 验证学习目标" >> "$report_file"
    echo "./scripts/verify-learning-objectives.sh" >> "$report_file"
    echo "" >> "$report_file"
    echo "# 启动所有项目" >> "$report_file"
    echo "./scripts/start-all-projects.sh" >> "$report_file"
    echo "\`\`\`" >> "$report_file"
    
    echo "" >> "$report_file"
    echo "---" >> "$report_file"
    echo "*报告自动生成于 $CURRENT_DATE*" >> "$report_file"
    echo "*使用 ./scripts/generate-progress-report.sh 重新生成*" >> "$report_file"
    
    echo -e "${GREEN}✅ 进度报告已生成: $report_file${NC}"
}

# 显示控制台报告
show_console_report() {
    echo -e "\n${BLUE}📊 控制台进度报告${NC}"
    echo "────────────────────────"
    
    echo -e "${BLUE}🏆 项目完成情况:${NC}"
    
    for project_info in "${PROJECTS[@]}"; do
        IFS=':' read -r project_dir project_name stage port <<< "$project_info"
        
        read -r status running <<< "$(check_project_status "$project_dir" "$project_name")"
        
        echo -e "$stage - $project_name: $status ($running)"
    done
    
    echo -e "\n${BLUE}🚀 建议下一步:${NC}"
    
    # 检查哪个项目应该继续
    for project_info in "${PROJECTS[@]}"; do
        IFS=':' read -r project_dir project_name stage port <<< "$project_info"
        
        if [ -d "$project_dir" ] && [ ! -d "$project_dir/node_modules" ]; then
            echo -e "- 继续完成: $project_name"
            break
        elif [ ! -d "$project_dir" ]; then
            echo -e "- 开始新项目: $project_name"
            break
        fi
    done
}

# 主函数
main() {
    # 生成详细报告文件
    generate_report
    
    # 显示控制台摘要
    show_console_report
    
    echo -e "\n${GREEN}🎯 使用以下命令管理学习进度:${NC}"
    echo -e "  ${BLUE}./scripts/check-projects-status.sh${NC}    - 检查项目状态"
    echo -e "  ${BLUE}./scripts/verify-learning-objectives.sh${NC} - 验证学习目标"
    echo -e "  ${BLUE}./scripts/generate-progress-report.sh${NC}  - 生成进度报告"
}

# 执行主函数
main "$@"