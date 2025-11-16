#!/bin/bash

# 📚 Buildpack 学习目标验证脚本
# 描述: 验证每个项目的学习目标达成情况
# 作者: AI Trae Assistant
# 日期: 2024-11-15

echo "🎯 Buildpack 学习目标验证"
echo "=================================="

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 学习目标定义
LEARNING_OBJECTIVES=(
    "buildpack-first-glance:理解Buildpack基本概念和工作原理"
    "buildpack-first-glance:掌握pack CLI的基本使用方法"
    "buildpack-first-glance:能够创建和运行简单的Buildpack应用"
    
    "buildpack-hello-languages:了解Buildpack的多语言支持能力"
    "buildpack-hello-languages:掌握不同语言的构建配置"
    "buildpack-hello-languages:能够为不同语言创建Buildpack配置"
    
    "buildpack-lifecycle-deepdive:深入理解Buildpack生命周期"
    "buildpack-lifecycle-deepdive:掌握Detector、Analyzer、Builder、Exporter各阶段"
    "buildpack-lifecycle-deepdive:能够调试和优化构建过程"
    
    "buildpack-troubleshooting-lab:掌握Buildpack常见问题的诊断方法"
    "buildpack-troubleshooting-lab:学会使用调试工具和技巧"
    "buildpack-troubleshooting-lab:能够解决构建过程中的各种问题"
    
    "buildpack-manual-lifecycle:理解手动构建生命周期的原理"
    "buildpack-manual-lifecycle:掌握不使用pack CLI的构建方法"
    "buildpack-manual-lifecycle:能够手动实现完整的构建流程"
    
    "buildpack-customization-workshop:学会自定义和扩展Buildpack"
    "buildpack-customization-workshop:掌握Buildpack的定制化方法"
    "buildpack-customization-workshop:能够创建满足特定需求的Buildpack"
    
    "buildpack-creation-from-scratch:掌握从零创建Buildpack的技能"
    "buildpack-creation-from-scratch:理解Buildpack的内部结构"
    "buildpack-creation-from-scratch:能够独立开发完整的Buildpack"
    
    "buildpack-enterprise-patterns:了解企业级Buildpack应用模式"
    "buildpack-enterprise-patterns:掌握大规模部署的最佳实践"
    "buildpack-enterprise-patterns:能够设计企业级的Buildpack解决方案"
    
    "buildpack-ecosystem-integration:掌握Buildpack与CI/CD的集成"
    "buildpack-ecosystem-integration:了解Kubernetes集成方法"
    "buildpack-ecosystem-integration:能够将Buildpack集成到完整的开发流程中"
)

# 检查项目学习目标达成情况
check_project_objectives() {
    local project_name=$1
    local project_dir=$2
    
    echo -e "\n${BLUE}📚 检查 $project_name 学习目标${NC}"
    echo "────────────────────────"
    
    local objectives=()
    for objective in "${LEARNING_OBJECTIVES[@]}"; do
        if [[ "$objective" == "$project_name:"* ]]; then
            objectives+=("${objective#*:}")
        fi
    done
    
    if [ ${#objectives[@]} -eq 0 ]; then
        echo -e "${YELLOW}⚠️  未找到该项目的学习目标定义${NC}"
        return 1
    fi
    
    local completed=0
    for objective in "${objectives[@]}"; do
        # 检查目标达成标记文件
        if [ -f "$project_dir/.learning-objectives" ]; then
            if grep -q "$objective" "$project_dir/.learning-objectives"; then
                echo -e "${GREEN}✅ $objective${NC}"
                ((completed++))
            else
                echo -e "${YELLOW}⏳ $objective${NC}"
            fi
        else
            echo -e "${YELLOW}⏳ $objective${NC}"
        fi
    done
    
    local total=${#objectives[@]}
    local percentage=$((completed * 100 / total))
    
    echo -e "\n${BLUE}📊 完成度: $completed/$total ($percentage%)${NC}"
    
    if [ $completed -eq $total ]; then
        echo -e "${GREEN}🎉 所有学习目标已完成！${NC}"
        return 0
    else
        echo -e "${YELLOW}⚠️  还有学习目标待完成${NC}"
        return 1
    fi
}

# 显示总体学习进度
show_learning_progress() {
    echo -e "\n${BLUE}📈 总体学习进度${NC}"
    echo "────────────────────────"
    
    local total_objectives=0
    local completed_objectives=0
    
    for objective in "${LEARNING_OBJECTIVES[@]}"; do
        local project_name="${objective%%:*}"
        local objective_text="${objective#*:}"
        
        if [ -f "$project_name/.learning-objectives" ]; then
            if grep -q "$objective_text" "$project_name/.learning-objectives"; then
                ((completed_objectives++))
            fi
        fi
        ((total_objectives++))
    done
    
    local percentage=$((completed_objectives * 100 / total_objectives))
    
    echo -e "总学习目标: $total_objectives"
    echo -e "已完成目标: $completed_objectives"
    echo -e "总体完成度: ${GREEN}$percentage%${NC}"
    
    if [ $completed_objectives -eq $total_objectives ]; then
        echo -e "${GREEN}🎉 恭喜！所有学习目标都已完成！${NC}"
    fi
}

# 主函数
main() {
    # 检查各个项目的学习目标
    check_project_objectives "buildpack-first-glance" "buildpack-first-glance"
    check_project_objectives "buildpack-hello-languages" "buildpack-hello-languages"
    check_project_objectives "buildpack-lifecycle-deepdive" "buildpack-lifecycle-deepdive"
    check_project_objectives "buildpack-troubleshooting-lab" "buildpack-troubleshooting-lab"
    check_project_objectives "buildpack-manual-lifecycle" "buildpack-manual-lifecycle"
    
    # 显示总体学习进度
    show_learning_progress
    
    # 提供学习建议
    echo -e "\n${BLUE}💡 学习建议${NC}"
    echo "────────────────────────"
    echo "1. 运行项目演示来巩固学习成果"
    echo "2. 查看项目文档深入了解细节"
    echo "3. 尝试修改代码来验证理解程度"
    echo "4. 记录学习心得和遇到的问题"
}

# 执行主函数
main "$@"