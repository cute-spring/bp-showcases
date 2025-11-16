// Buildpack 构建过程可视化 - 交互逻辑

class BuildpackVisualizer {
    constructor() {
        this.currentStep = 0;
        this.steps = ['detect', 'analyze', 'build', 'export'];
        this.isRunning = false;
        this.logData = [];
        
        this.initializeEventListeners();
        this.loadExplanationContent();
    }
    
    initializeEventListeners() {
        document.getElementById('start-btn').addEventListener('click', () => this.startDemo());
        document.getElementById('step-btn').addEventListener('click', () => this.nextStep());
        document.getElementById('reset-btn').addEventListener('click', () => this.resetDemo());
        document.getElementById('explain-btn').addEventListener('click', () => this.explainCurrentStep());
        
        // 日志过滤器
        const filters = document.querySelectorAll('input[name="log-level"]');
        filters.forEach(filter => {
            filter.addEventListener('change', () => this.filterLogs());
        });
    }
    
    loadExplanationContent() {
        this.explanations = {
            detect: `
                <h4>🔎 检测阶段 (Detect)</h4>
                <p><strong>目的：</strong>识别应用程序类型并选择合适的Buildpack</p>
                
                <h5>🤔 发生了什么？</h5>
                <ul>
                    <li>扫描项目文件结构</li>
                    <li>检查常见的配置文件（package.json, requirements.txt等）</li>
                    <li>匹配最适合的Buildpack</li>
                    <li>确定构建策略和运行时环境</li>
                </ul>
                
                <h5>👀 观察要点：</h5>
                <ul>
                    <li>识别到的应用类型（Node.js, Python, Java等）</li>
                    <li>选择的Buildpack名称和版本</li>
                    <li>检测过程的耗时</li>
                </ul>
                
                <h5>💡 技术细节：</h5>
                <p>Buildpack通过检测器(detector)组件分析项目文件，使用模式匹配算法来确定应用类型。</p>
            `,
            
            analyze: `
                <h4>📊 分析阶段 (Analyze)</h4>
                <p><strong>目的：</strong>分析现有层缓存并制定构建计划</p>
                
                <h5>🤔 发生了什么？</h5>
                <ul>
                    <li>检查之前的构建缓存</li>
                    <li>分析依赖关系变化</li>
                    <li>确定哪些层可以复用</li>
                    <li>制定最优构建策略</li>
                </ul>
                
                <h5>👀 观察要点：</h5>
                <ul>
                    <li>缓存命中率信息</li>
                    <li>依赖分析结果</li>
                    <li>构建计划详情</li>
                </ul>
                
                <h5>💡 技术细节：</h5>
                <p>分析器(analyzer)比较当前项目状态与缓存状态，智能决定哪些部分需要重新构建。</p>
            `,
            
            build: `
                <h4>🔨 构建阶段 (Build)</h4>
                <p><strong>目的：</strong>执行实际的构建操作，安装依赖并编译应用</p>
                
                <h5>🤔 发生了什么？</h5>
                <ul>
                    <li>安装运行时环境</li>
                    <li>下载和安装依赖包</li>
                    <li>编译源代码（如需要）</li>
                    <li>配置应用环境变量</li>
                </ul>
                
                <h5>👀 观察要点：</h5>
                <ul>
                    <li>依赖安装进度</li>
                    <li>编译输出信息</li>
                    <li>构建耗时统计</li>
                    <li>可能出现的警告或错误</li>
                </ul>
                
                <h5>💡 技术细节：</h5>
                <p>构建器(builder)在隔离的环境中执行构建脚本，确保环境一致性和安全性。</p>
            `,
            
            export: `
                <h4>🚢 导出阶段 (Export)</h4>
                <p><strong>目的：</strong>创建最终的可运行镜像并设置启动配置</p>
                
                <h5>🤔 发生了什么？</h5>
                <ul>
                    <li>创建Docker/OCI兼容镜像</li>
                    <li>设置默认启动命令</li>
                    <li>配置运行时参数</li>
                    <li>生成镜像元数据</li>
                </ul>
                
                <h5>👀 观察要点：</h5>
                <ul>
                    <li>镜像生成进度</li>
                    <li>最终镜像大小</li>
                    <li>启动命令配置</li>
                    <li>导出耗时统计</li>
                </ul>
                
                <h5>💡 技术细节：</h5>
                <p>导出器(exporter)将构建结果打包成标准容器镜像，包含所有必要的运行时配置。</p>
            `
        };
    }
    
    async startDemo() {
        if (this.isRunning) return;
        
        this.isRunning = true;
        this.currentStep = 0;
        this.logData = [];
        
        this.updateButtonState();
        this.clearLogs();
        this.resetAllSteps();
        
        this.addLog('🚀 开始Buildpack构建演示', 'info');
        this.addLog('准备执行构建生命周期...', 'info');
        
        // 自动执行所有步骤
        for (let i = 0; i < this.steps.length; i++) {
            if (!this.isRunning) break;
            await this.executeStep(this.steps[i]);
        }
        
        if (this.isRunning) {
            this.addLog('✅ 构建过程完成！', 'success');
            this.addLog('🎉 应用程序已成功构建并打包为容器镜像', 'success');
        }
        
        this.isRunning = false;
        this.updateButtonState();
    }
    
    async nextStep() {
        if (this.isRunning || this.currentStep >= this.steps.length) return;
        
        this.isRunning = true;
        this.updateButtonState();
        
        const step = this.steps[this.currentStep];
        await this.executeStep(step);
        this.currentStep++;
        
        this.isRunning = false;
        this.updateButtonState();
    }
    
    async executeStep(step) {
        this.setStepStatus(step, 'running');
        
        // 模拟该阶段的日志输出
        const stepLogs = this.generateStepLogs(step);
        
        for (const log of stepLogs) {
            if (!this.isRunning) break;
            await this.delay(this.getRandomDelay(200, 800));
            this.addLog(log.message, log.level);
        }
        
        if (this.isRunning) {
            this.setStepStatus(step, 'completed');
        }
    }
    
    generateStepLogs(step) {
        const logs = [];
        
        switch (step) {
            case 'detect':
                logs.push(
                    { message: '🔍 开始检测阶段...', level: 'info' },
                    { message: '扫描项目文件结构', level: 'info' },
                    { message: '找到 package.json', level: 'success' },
                    { message: '识别为 Node.js 应用程序', level: 'success' },
                    { message: '选择 nodejs Buildpack v18', level: 'info' },
                    { message: '✅ 检测完成 - 应用类型: Node.js', level: 'success' }
                );
                break;
                
            case 'analyze':
                logs.push(
                    { message: '📊 开始分析阶段...', level: 'info' },
                    { message: '检查缓存层状态', level: 'info' },
                    { message: '找到 3 个可复用的缓存层', level: 'success' },
                    { message: '分析依赖关系变化', level: 'info' },
                    { message: 'package.json 未变化，依赖可缓存', level: 'success' },
                    { message: '✅ 分析完成 - 缓存命中率: 85%', level: 'success' }
                );
                break;
                
            case 'build':
                logs.push(
                    { message: '🔨 开始构建阶段...', level: 'info' },
                    { message: '创建构建环境', level: 'info' },
                    { message: '安装 Node.js 运行时 v18', level: 'info' },
                    { message: '下载依赖包...', level: 'info' },
                    { message: '已下载 42 个依赖包', level: 'success' },
                    { message: '运行 npm install', level: 'info' },
                    { message: '依赖安装完成', level: 'success' },
                    { message: '配置环境变量', level: 'info' },
                    { message: '✅ 构建完成 - 耗时: 15.2s', level: 'success' }
                );
                break;
                
            case 'export':
                logs.push(
                    { message: '🚢 开始导出阶段...', level: 'info' },
                    { message: '创建容器镜像', level: 'info' },
                    { message: '设置启动命令: npm start', level: 'info' },
                    { message: '配置健康检查端点', level: 'info' },
                    { message: '优化镜像层', level: 'info' },
                    { message: '最终镜像大小: 285MB', level: 'success' },
                    { message: '生成镜像摘要', level: 'info' },
                    { message: '✅ 导出完成 - 镜像已就绪', level: 'success' }
                );
                break;
        }
        
        return logs;
    }
    
    resetDemo() {
        this.isRunning = false;
        this.currentStep = 0;
        this.logData = [];
        
        this.updateButtonState();
        this.clearLogs();
        this.resetAllSteps();
        
        this.addLog('🔄 演示已重置', 'info');
        this.addLog('准备开始新的构建过程...', 'info');
    }
    
    explainCurrentStep() {
        if (this.currentStep < this.steps.length) {
            const currentStep = this.steps[this.currentStep];
            this.showExplanation(currentStep);
        } else {
            this.showExplanation('complete');
        }
    }
    
    showExplanation(step) {
        const panel = document.querySelector('.explanation-content');
        
        if (step === 'complete') {
            panel.innerHTML = `
                <h4>🎉 构建过程完成</h4>
                <p><strong>恭喜！</strong>您已经完成了完整的Buildpack构建生命周期。</p>
                
                <h5>📊 构建总结：</h5>
                <ul>
                    <li>成功识别应用程序类型</li>
                    <li>有效利用缓存优化构建</li>
                    <li>正确安装所有依赖</li>
                    <li>生成可运行的容器镜像</li>
                </ul>
                
                <h5>🚀 下一步学习：</h5>
                <p>尝试不同的应用程序类型，观察Buildpack如何适配各种技术栈。</p>
            `;
        } else if (this.explanations[step]) {
            panel.innerHTML = this.explanations[step];
        }
        
        // 高亮显示当前解释
        panel.classList.add('highlight');
        setTimeout(() => panel.classList.remove('highlight'), 2000);
    }
    
    setStepStatus(step, status) {
        const stepElement = document.querySelector(`[data-step="${step}"] .step-status`);
        if (stepElement) {
            stepElement.textContent = this.getStatusText(status);
            stepElement.className = 'step-status ' + this.getStatusClass(status);
        }
    }
    
    getStatusText(status) {
        const texts = {
            'waiting': '等待',
            'running': '运行中',
            'completed': '完成',
            'failed': '失败'
        };
        return texts[status] || status;
    }
    
    getStatusClass(status) {
        const classes = {
            'waiting': 'status-waiting',
            'running': 'status-running',
            'completed': 'status-completed',
            'failed': 'status-failed'
        };
        return classes[status] || '';
    }
    
    resetAllSteps() {
        this.steps.forEach(step => {
            this.setStepStatus(step, 'waiting');
        });
    }
    
    addLog(message, level = 'info') {
        const timestamp = new Date().toLocaleTimeString();
        const logEntry = {
            message: `[${timestamp}] ${message}`,
            level: level,
            timestamp: Date.now()
        };
        
        this.logData.push(logEntry);
        this.displayLog(logEntry);
    }
    
    displayLog(logEntry) {
        const logOutput = document.getElementById('log-output');
        const logElement = document.createElement('div');
        logElement.className = `log-entry ${logEntry.level}`;
        logElement.textContent = logEntry.message;
        
        logOutput.appendChild(logElement);
        logOutput.scrollTop = logOutput.scrollHeight;
    }
    
    clearLogs() {
        const logOutput = document.getElementById('log-output');
        logOutput.innerHTML = '';
    }
    
    filterLogs() {
        const visibleLevels = Array.from(
            document.querySelectorAll('input[name="log-level"]:checked')
        ).map(input => input.value);
        
        const logOutput = document.getElementById('log-output');
        logOutput.innerHTML = '';
        
        this.logData.forEach(log => {
            if (visibleLevels.includes(log.level)) {
                this.displayLog(log);
            }
        });
    }
    
    updateButtonState() {
        const startBtn = document.getElementById('start-btn');
        const stepBtn = document.getElementById('step-btn');
        
        startBtn.disabled = this.isRunning;
        stepBtn.disabled = this.isRunning || this.currentStep >= this.steps.length;
        
        startBtn.textContent = this.isRunning ? '⏳ 构建中...' : '🚀 开始构建演示';
        stepBtn.textContent = this.currentStep >= this.steps.length ? '✅ 已完成' : '⏭️ 下一步';
    }
    
    delay(ms) {
        return new Promise(resolve => setTimeout(resolve, ms));
    }
    
    getRandomDelay(min, max) {
        return Math.floor(Math.random() * (max - min + 1)) + min;
    }
}

// 初始化应用
document.addEventListener('DOMContentLoaded', () => {
    new BuildpackVisualizer();
});