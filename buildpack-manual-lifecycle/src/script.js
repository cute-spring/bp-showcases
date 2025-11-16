/* 🛠️ Buildpack 手动构建生命周期 - 主脚本文件 */

class ManualBuildpackLifecycle {
    constructor() {
        this.currentStep = 0;
        this.buildStatus = {
            detector: 'pending',
            analyzer: 'pending',
            builder: 'pending',
            exporter: 'pending'
        };
        this.logs = [];
        this.isBuilding = false;
        
        this.initialize();
    }

    initialize() {
        this.bindEvents();
        this.showStep(0);
        this.updateStatusIndicators();
    }

    bindEvents() {
        // 学习路径导航
        document.querySelectorAll('.path-step').forEach((step, index) => {
            step.addEventListener('click', () => this.showStep(index));
        });

        // 构建控制按钮
        document.getElementById('start-build').addEventListener('click', () => this.startManualBuild());
        document.getElementById('reset-build').addEventListener('click', () => this.resetBuild());
        document.getElementById('show-logs').addEventListener('click', () => this.toggleLogs());

        // 阶段运行按钮
        document.querySelectorAll('.btn-run').forEach(btn => {
            btn.addEventListener('click', (e) => {
                const stage = e.target.closest('.build-stage').dataset.stage;
                this.runStage(stage);
            });
        });

        // 控制选项
        document.querySelectorAll('input[type="checkbox"]').forEach(checkbox => {
            checkbox.addEventListener('change', (e) => {
                this.updateBuildOptions(e.target.id, e.target.checked);
            });
        });

        // 滚动动画
        this.initializeScrollAnimations();
    }

    showStep(stepIndex) {
        // 更新导航状态
        document.querySelectorAll('.path-step').forEach((step, index) => {
            step.classList.toggle('active', index === stepIndex);
        });

        // 更新内容显示
        document.querySelectorAll('.content-section').forEach((section, index) => {
            section.classList.toggle('active', index === stepIndex);
        });

        this.currentStep = stepIndex;
    }

    async startManualBuild() {
        if (this.isBuilding) return;
        
        this.isBuilding = true;
        this.resetBuild();
        this.addLog('🚀 开始手动构建 Buildpack 生命周期', 'info');

        try {
            // 按顺序执行各个阶段
            await this.runStage('detector');
            await this.runStage('analyzer');
            await this.runStage('builder');
            await this.runStage('exporter');

            this.addLog('✅ 手动构建完成！所有阶段执行成功', 'success');
            this.showSuccessAnimation();
        } catch (error) {
            this.addLog(`❌ 构建失败: ${error.message}`, 'error');
        } finally {
            this.isBuilding = false;
        }
    }

    async runStage(stage) {
        if (this.buildStatus[stage] === 'running') return;

        this.buildStatus[stage] = 'running';
        this.updateStatusIndicators();
        this.updateStageUI(stage, 'running');

        const stageElement = document.querySelector(`[data-stage="${stage}"]`);
        const codeElement = stageElement.querySelector('.code-block');
        
        this.addLog(`🔄 开始执行 ${this.getStageName(stage)} 阶段`, 'info');

        try {
            // 模拟执行时间
            await this.delay(this.getRandomDelay(1000, 3000));

            // 执行阶段特定的逻辑
            await this.executeStageLogic(stage);

            this.buildStatus[stage] = 'completed';
            this.addLog(`✅ ${this.getStageName(stage)} 阶段完成`, 'success');
            this.updateStageUI(stage, 'completed');
        } catch (error) {
            this.buildStatus[stage] = 'failed';
            this.addLog(`❌ ${this.getStageName(stage)} 阶段失败: ${error.message}`, 'error');
            this.updateStageUI(stage, 'failed');
            throw error;
        }
    }

    async executeStageLogic(stage) {
        switch (stage) {
            case 'detector':
                return this.executeDetector();
            case 'analyzer':
                return this.executeAnalyzer();
            case 'builder':
                return this.executeBuilder();
            case 'exporter':
                return this.executeExporter();
        }
    }

    async executeDetector() {
        this.addLog('🔍 检测应用程序类型和依赖', 'info');
        this.addLog('📁 扫描项目目录结构', 'info');
        this.addLog('📋 识别到: Node.js 应用程序', 'success');
        this.addLog('📋 识别到: package.json 文件', 'success');
        this.addLog('📋 识别到: 需要 node_modules', 'success');
    }

    async executeAnalyzer() {
        this.addLog('📊 分析应用程序元数据', 'info');
        this.addLog('💾 读取缓存信息', 'info');
        this.addLog('📝 生成构建计划', 'success');
        this.addLog('🔗 确定依赖关系', 'success');
    }

    async executeBuilder() {
        this.addLog('🏗️ 执行构建过程', 'info');
        this.addLog('📦 安装 npm 依赖', 'info');
        this.addLog('🔧 编译应用程序', 'info');
        this.addLog('✅ 构建产物生成完成', 'success');
    }

    async executeExporter() {
        this.addLog('🚢 导出应用程序镜像', 'info');
        this.addLog('🐳 创建 Docker 镜像', 'info');
        this.addLog('📦 打包应用程序', 'info');
        this.addLog('✅ 镜像导出完成', 'success');
    }

    updateStageUI(stage, status) {
        const stageElement = document.querySelector(`[data-stage="${stage}"]`);
        if (stageElement) {
            stageElement.className = `build-stage ${status}`;
            
            const statusText = stageElement.querySelector('.stage-status');
            if (statusText) {
                statusText.textContent = this.getStatusText(status);
                statusText.className = `stage-status ${status}`;
            }
        }
    }

    updateStatusIndicators() {
        Object.entries(this.buildStatus).forEach(([stage, status]) => {
            const indicator = document.querySelector(`[data-stage="${stage}"]`);
            if (indicator) {
                indicator.className = `status-item ${status}`;
                
                const statusText = indicator.querySelector('.status-text');
                if (statusText) {
                    statusText.textContent = this.getStatusText(status);
                }
            }
        });
    }

    getStatusText(status) {
        const statusMap = {
            'pending': '等待中',
            'running': '运行中',
            'completed': '已完成',
            'failed': '失败'
        };
        return statusMap[status] || status;
    }

    getStageName(stage) {
        const stageNames = {
            'detector': '检测器 (Detector)',
            'analyzer': '分析器 (Analyzer)',
            'builder': '构建器 (Builder)',
            'exporter': '导出器 (Exporter)'
        };
        return stageNames[stage] || stage;
    }

    addLog(message, type = 'info') {
        const timestamp = new Date().toLocaleTimeString();
        const logEntry = {
            timestamp,
            message,
            type
        };

        this.logs.push(logEntry);
        this.updateLogDisplay();
    }

    updateLogDisplay() {
        const logContainer = document.getElementById('log-output');
        if (logContainer) {
            logContainer.innerHTML = this.logs
                .map(log => `
                    <div class="log-entry ${log.type}">
                        [${log.timestamp}] ${log.message}
                    </div>
                `)
                .join('');
            logContainer.scrollTop = logContainer.scrollHeight;
        }
    }

    resetBuild() {
        Object.keys(this.buildStatus).forEach(stage => {
            this.buildStatus[stage] = 'pending';
            this.updateStageUI(stage, 'pending');
        });
        
        this.logs = [];
        this.updateLogDisplay();
        this.updateStatusIndicators();
        
        this.addLog('🔄 构建状态已重置', 'info');
    }

    toggleLogs() {
        const logContainer = document.getElementById('log-output');
        logContainer.classList.toggle('hidden');
    }

    updateBuildOptions(optionId, enabled) {
        this.addLog(`⚙️ 更新构建选项: ${optionId} = ${enabled}`, 'info');
    }

    initializeScrollAnimations() {
        const observer = new IntersectionObserver((entries) => {
            entries.forEach(entry => {
                if (entry.isIntersecting) {
                    entry.target.classList.add('visible');
                }
            });
        }, { threshold: 0.1 });

        document.querySelectorAll('.animate-on-scroll').forEach(el => {
            observer.observe(el);
        });
    }

    showSuccessAnimation() {
        // 可以添加一些庆祝动画效果
        document.body.classList.add('build-success');
        setTimeout(() => {
            document.body.classList.remove('build-success');
        }, 2000);
    }

    delay(ms) {
        return new Promise(resolve => setTimeout(resolve, ms));
    }

    getRandomDelay(min, max) {
        return Math.floor(Math.random() * (max - min + 1)) + min;
    }
}

// 工具函数
function formatCode(code) {
    return code.replace(/</g, '&lt;').replace(/>/g, '&gt;');
}

function copyToClipboard(text) {
    navigator.clipboard.writeText(text).then(() => {
        console.log('代码已复制到剪贴板');
    }).catch(err => {
        console.error('复制失败:', err);
    });
}

// 页面加载完成后初始化
document.addEventListener('DOMContentLoaded', () => {
    window.buildpackApp = new ManualBuildpackLifecycle();
    
    // 添加代码复制功能
    document.querySelectorAll('.code-block').forEach(block => {
        const copyBtn = document.createElement('button');
        copyBtn.className = 'btn btn-secondary';
        copyBtn.innerHTML = '📋 复制代码';
        copyBtn.style.marginTop = '10px';
        copyBtn.onclick = () => {
            const code = block.querySelector('pre').textContent;
            copyToClipboard(code);
            copyBtn.innerHTML = '✅ 已复制';
            setTimeout(() => {
                copyBtn.innerHTML = '📋 复制代码';
            }, 2000);
        };
        block.parentNode.insertBefore(copyBtn, block.nextSibling);
    });

    // 添加键盘快捷键
    document.addEventListener('keydown', (e) => {
        if (e.ctrlKey || e.metaKey) {
            switch(e.key) {
                case '1': case '2': case '3': case '4': case '5':
                    e.preventDefault();
                    const step = parseInt(e.key) - 1;
                    window.buildpackApp.showStep(step);
                    break;
                case 'r':
                    e.preventDefault();
                    window.buildpackApp.resetBuild();
                    break;
                case 's':
                    e.preventDefault();
                    window.buildpackApp.startManualBuild();
                    break;
            }
        }
    });
});

// 导出供其他模块使用
if (typeof module !== 'undefined' && module.exports) {
    module.exports = { ManualBuildpackLifecycle };
}