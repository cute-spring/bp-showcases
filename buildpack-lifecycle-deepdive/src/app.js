// Buildpack 生命周期演示应用
class BuildpackLifecycleDemo {
    constructor() {
        this.currentPhase = null;
        this.phases = ['detect', 'analyze', 'build', 'export'];
        this.isRunning = false;
        this.init();
    }

    init() {
        this.setupEventListeners();
        this.renderPhaseDetails();
        console.log('Buildpack 生命周期演示应用已初始化');
    }

    setupEventListeners() {
        // 阶段卡片点击事件
        document.querySelectorAll('.phase-card').forEach(card => {
            card.addEventListener('click', (e) => {
                const phase = card.dataset.phase;
                this.selectPhase(phase);
            });
        });

        // 完整流程运行按钮
        const runBtn = document.querySelector('.run-full-process-btn');
        if (runBtn) {
            runBtn.addEventListener('click', () => {
                this.runFullProcess();
            });
        }
    }

    selectPhase(phase) {
        if (this.isRunning) return;
        
        this.currentPhase = phase;
        
        // 更新UI状态
        this.updatePhaseSelection(phase);
        this.renderPhaseDetails(phase);
        
        console.log(`选择了阶段: ${phase}`);
    }

    updatePhaseSelection(phase) {
        // 移除所有激活状态
        document.querySelectorAll('.phase-card').forEach(card => {
            card.classList.remove('active');
        });

        document.querySelectorAll('.process-step').forEach(step => {
            step.classList.remove('active');
        });

        // 添加激活状态
        const selectedCard = document.querySelector(`[data-phase="${phase}"]`);
        const selectedStep = document.querySelector(`.process-step[data-step="${phase}"]`);
        
        if (selectedCard) selectedCard.classList.add('active');
        if (selectedStep) selectedStep.classList.add('active');
    }

    renderPhaseDetails(phase = null) {
        const detailsContainer = document.getElementById('phaseDetails');
        
        if (!phase) {
            detailsContainer.innerHTML = `
                <div class="details-placeholder">
                    <div class="placeholder-icon">👆</div>
                    <h3>选择一个阶段开始探索</h3>
                    <p>点击上方的阶段卡片来深入了解每个Buildpack生命周期阶段</p>
                </div>
            `;
            return;
        }

        const phaseContent = this.getPhaseContent(phase);
        detailsContainer.innerHTML = phaseContent;
        
        // 设置新添加的按钮事件
        this.setupDemoButtons(phase);
    }

    getPhaseContent(phase) {
        const phaseConfig = {
            detect: {
                title: '🔎 Detect 检测阶段',
                description: '识别应用类型和确定适用的Buildpack',
                keyPoints: [
                    '扫描应用目录结构',
                    '检查配置文件(package.json, requirements.txt等)',
                    '匹配可用的Buildpack',
                    '确定构建计划和顺序'
                ],
                demoSteps: [
                    '开始检测应用类型...',
                    '扫描到 package.json - 识别为 Node.js 应用',
                    '检查到 requirements.txt - 识别为 Python 应用',
                    '发现 pom.xml - 识别为 Java 应用',
                    '检测到 go.mod - 识别为 Go 应用',
                    '找到 Gemfile - 识别为 Ruby 应用',
                    '✅ 检测完成: 确定使用 nodejs Buildpack'
                ]
            },
            analyze: {
                title: '📊 Analyze 分析阶段',
                description: '分析依赖关系和构建环境配置',
                keyPoints: [
                    '解析依赖声明文件',
                    '检查缓存层和重用可能性',
                    '确定构建参数和环境变量',
                    '准备构建上下文和环境'
                ],
                demoSteps: [
                    '开始分析依赖关系...',
                    '解析 package.json 依赖',
                    '检查 node_modules 缓存状态',
                    '分析环境变量配置',
                    '确定构建参数: NODE_ENV=production',
                    '准备构建层: 缓存依赖安装',
                    '✅ 分析完成: 确定构建计划和依赖关系'
                ]
            },
            build: {
                title: '🏗️ Build 构建阶段',
                description: '执行实际的构建过程和依赖安装',
                keyPoints: [
                    '安装运行时和构建工具',
                    '下载和安装依赖包',
                    '执行编译和构建脚本',
                    '配置应用启动命令'
                ],
                demoSteps: [
                    '开始构建过程...',
                    '安装 Node.js 运行时环境',
                    '下载 npm 依赖包',
                    '运行 npm install --production',
                    '执行构建脚本: npm run build',
                    '配置启动命令: node server.js',
                    '✅ 构建完成: 应用已成功构建'
                ]
            },
            export: {
                title: '📦 Export 导出阶段',
                description: '生成最终的可运行容器镜像',
                keyPoints: [
                    '创建最终的运行镜像',
                    '设置镜像元数据和标签',
                    '优化镜像层和大小',
                    '生成镜像摘要和构建报告'
                ],
                demoSteps: [
                    '开始导出镜像...',
                    '创建最终运行层',
                    '设置镜像元数据',
                    '优化镜像层结构',
                    '生成镜像摘要',
                    '创建构建报告',
                    '✅ 导出完成: 镜像已成功创建 ready-to-run'
                ]
            }
        };

        const config = phaseConfig[phase];
        
        return `
            <div class="phase-content active">
                <div class="phase-header">
                    <h3>${config.title}</h3>
                    <p class="phase-description">${config.description}</p>
                </div>

                <div class="phase-demo">
                    <div class="demo-controls">
                        <button class="demo-btn primary" onclick="app.runDemo('${phase}')">
                            ▶️ 运行演示
                        </button>
                        <button class="demo-btn secondary" onclick="app.clearLogs()">
                            🧹 清除日志
                        </button>
                    </div>
                    <div class="log-output" id="${phase}-logs">
                        # 点击"运行演示"开始...
                    </div>
                </div>

                <div class="phase-info">
                    <div class="info-card">
                        <h4>🎯 主要任务</h4>
                        <p>${config.description}</p>
                    </div>
                    
                    <div class="info-card">
                        <h4>📋 关键步骤</h4>
                        <ul>
                            ${config.keyPoints.map(point => `<li>${point}</li>`).join('')}
                        </ul>
                    </div>
                    
                    <div class="info-card">
                        <h4>⚡ 性能考虑</h4>
                        <p>缓存策略、层优化、并行处理</p>
                    </div>
                    
                    <div class="info-card">
                        <h4>🔧 工具支持</h4>
                        <p>pack CLI、Docker、Buildpack API</p>
                    </div>
                </div>
            </div>
        `;
    }

    setupDemoButtons(phase) {
        // 演示按钮事件已经在HTML中通过onclick绑定
    }

    async runDemo(phase) {
        if (this.isRunning) return;
        
        this.isRunning = true;
        const logContainer = document.getElementById(`${phase}-logs`);
        
        if (!logContainer) return;
        
        const phaseConfig = {
            detect: [
                '开始检测应用类型...',
                '扫描到 package.json - 识别为 Node.js 应用',
                '检查到 requirements.txt - 识别为 Python 应用',
                '发现 pom.xml - 识别为 Java 应用',
                '检测到 go.mod - 识别为 Go 应用',
                '找到 Gemfile - 识别为 Ruby 应用',
                '✅ 检测完成: 确定使用 nodejs Buildpack'
            ],
            analyze: [
                '开始分析依赖关系...',
                '解析 package.json 依赖',
                '检查 node_modules 缓存状态',
                '分析环境变量配置',
                '确定构建参数: NODE_ENV=production',
                '准备构建层: 缓存依赖安装',
                '✅ 分析完成: 确定构建计划和依赖关系'
            ],
            build: [
                '开始构建过程...',
                '安装 Node.js 运行时环境',
                '下载 npm 依赖包',
                '运行 npm install --production',
                '执行构建脚本: npm run build',
                '配置启动命令: node server.js',
                '✅ 构建完成: 应用已成功构建'
            ],
            export: [
                '开始导出镜像...',
                '创建最终运行层',
                '设置镜像元数据',
                '优化镜像层结构',
                '生成镜像摘要',
                '创建构建报告',
                '✅ 导出完成: 镜像已成功创建 ready-to-run'
            ]
        };

        const steps = phaseConfig[phase];
        logContainer.innerHTML = '';
        
        for (let i = 0; i < steps.length; i++) {
            await this.typeText(logContainer, steps[i]);
            await this.delay(800); // 步骤间延迟
        }
        
        this.isRunning = false;
    }

    async runFullProcess() {
        if (this.isRunning) return;
        
        this.isRunning = true;
        
        // 清除现有详情显示
        this.renderPhaseDetails();
        
        // 依次运行所有阶段
        for (const phase of this.phases) {
            this.updatePhaseSelection(phase);
            await this.delay(1000);
            
            // 模拟该阶段的执行
            console.log(`执行阶段: ${phase}`);
            
            // 高亮显示当前阶段
            const step = document.querySelector(`.process-step[data-step="${phase}"]`);
            if (step) {
                step.classList.add('highlight');
                setTimeout(() => step.classList.remove('highlight'), 1000);
            }
            
            await this.delay(1500);
        }
        
        // 显示完整流程完成消息
        this.showCompletionMessage();
        this.isRunning = false;
    }

    showCompletionMessage() {
        const detailsContainer = document.getElementById('phaseDetails');
        detailsContainer.innerHTML = `
            <div class="phase-content active">
                <div class="phase-header">
                    <h3>🎉 完整生命周期完成!</h3>
                    <p class="phase-description">Buildpack 所有四个阶段已成功执行</p>
                </div>
                
                <div style="text-align: center; padding: 40px;">
                    <div style="font-size: 4rem; margin-bottom: 20px;">✅</div>
                    <h4>构建成功!</h4>
                    <p>应用已成功构建并打包为容器镜像</p>
                    
                    <div style="margin-top: 30px; background: #f8f9fa; padding: 20px; border-radius: 10px;">
                        <h5>📊 构建报告</h5>
                        <p>• 检测: 成功识别 Node.js 应用</p>
                        <p>• 分析: 解析 15 个依赖包</p>
                        <p>• 构建: 安装完成，构建时间 45s</p>
                        <p>• 导出: 镜像大小 280MB</p>
                    </div>
                </div>
            </div>
        `;

        // 更新数据传递可视化
        this.updateDataFlowDiagram();
    }

    updateDataFlowDiagram() {
        const diagramContainer = document.getElementById('dataFlowDiagram');
        diagramContainer.innerHTML = `
            <div style="text-align: center; padding: 20px;">
                <h4>🔄 阶段间数据传递</h4>
                
                <div style="display: grid; grid-template-columns: repeat(4, 1fr); gap: 10px; margin: 20px 0;">
                    <div style="background: #e3f2fd; padding: 10px; border-radius: 5px;">
                        <strong>Detect →</strong><br>
                        应用类型
                    </div>
                    <div style="background: #e8f5e8; padding: 10px; border-radius: 5px;">
                        <strong>Analyze →</strong><br>
                        依赖关系
                    </div>
                    <div style="background: #fff3e0; padding: 10px; border-radius: 5px;">
                        <strong>Build →</strong><br>
                        构建产物
                    </div>
                    <div style="background: #fce4ec; padding: 10px; border-radius: 5px;">
                        <strong>Export</strong><br>
                        最终镜像
                    </div>
                </div>
                
                <p>✅ 数据在阶段间成功传递和转换</p>
            </div>
        `;
    }

    clearLogs() {
        const phase = this.currentPhase;
        if (phase) {
            const logContainer = document.getElementById(`${phase}-logs`);
            if (logContainer) {
                logContainer.innerHTML = '# 日志已清除';
            }
        }
    }

    async typeText(element, text) {
        const currentText = element.textContent;
        if (currentText !== '# 点击"运行演示"开始...' && currentText !== '# 日志已清除') {
            element.textContent += '\n';
        } else {
            element.textContent = '';
        }
        
        for (let i = 0; i < text.length; i++) {
            element.textContent += text[i];
            await this.delay(20 + Math.random() * 30); // 随机延迟模拟打字效果
        }
    }

    delay(ms) {
        return new Promise(resolve => setTimeout(resolve, ms));
    }
}

// 全局应用实例
const app = new BuildpackLifecycleDemo();

// 全局函数供HTML调用
window.selectPhase = (phase) => app.selectPhase(phase);
window.runFullProcess = () => app.runFullProcess();

console.log('Buildpack 生命周期演示应用已加载完成');