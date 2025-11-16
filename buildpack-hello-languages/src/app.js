// Buildpack多语言体验 - 主应用逻辑
class BuildpackMultiLanguageDemo {
    constructor() {
        this.outputElement = document.getElementById('output');
        this.comparisonTable = document.getElementById('comparison-data');
        this.currentDemo = null;
        this.comparisonData = {};
        
        this.initialize();
    }

    initialize() {
        this.log('Buildpack多语言体验工具已初始化');
        this.log('选择一种语言开始演示构建过程');
        
        // 初始化比较数据
        this.initializeComparisonData();
    }

    initializeComparisonData() {
        const languages = ['nodejs', 'python', 'java', 'go', 'ruby'];
        languages.forEach(lang => {
            this.comparisonData[lang] = {
                detectTime: '-',
                buildTime: '-',
                imageSize: '-',
                complexity: '-',
                status: '待运行'
            };
        });
        this.updateComparisonTable();
    }

    async runDemo(language) {
        if (this.currentDemo) {
            this.log('⚠️ 请等待当前演示完成');
            return;
        }

        this.currentDemo = language;
        this.log(`🚀 开始 ${this.getLanguageName(language)} 构建演示...`);
        
        // 更新状态
        this.updateDemoStatus(language, 'running');
        
        try {
            // 模拟构建过程
            await this.simulateBuildProcess(language);
            
            // 生成随机性能数据（模拟真实构建结果）
            const results = this.generateDemoResults(language);
            
            // 更新比较数据
            this.comparisonData[language] = {
                detectTime: `${results.detectTime}ms`,
                buildTime: `${results.buildTime}s`,
                imageSize: `${results.imageSize}MB`,
                complexity: results.complexity,
                status: '已完成'
            };
            
            this.updateComparisonTable();
            this.log(`✅ ${this.getLanguageName(language)} 构建演示完成！`);
            this.log(`📊 检测时间: ${results.detectTime}ms | 构建时间: ${results.buildTime}s | 镜像大小: ${results.imageSize}MB`);
            
        } catch (error) {
            this.log(`❌ ${this.getLanguageName(language)} 构建失败: ${error.message}`);
            this.updateDemoStatus(language, 'error');
        } finally {
            this.currentDemo = null;
        }
    }

    async simulateBuildProcess(language) {
        const steps = this.getBuildSteps(language);
        
        for (const step of steps) {
            this.log(step.message);
            await this.delay(step.duration);
        }
    }

    getBuildSteps(language) {
        const baseSteps = [
            { message: '🔍 检测应用类型...', duration: 800 },
            { message: '📦 解析依赖关系...', duration: 1200 },
            { message: '🛠️  准备构建环境...', duration: 1500 }
        ];

        const languageSpecificSteps = {
            nodejs: [
                { message: '📦 安装Node.js依赖...', duration: 2000 },
                { message: '🔧 配置运行时环境...', duration: 1000 },
                { message: '🚀 启动应用服务器...', duration: 800 }
            ],
            python: [
                { message: '🐍 安装Python依赖...', duration: 1800 },
                { message: '🔧 配置虚拟环境...', duration: 1200 },
                { message: '🚀 启动WSGI服务器...', duration: 900 }
            ],
            java: [
                { message: '☕ 编译Java代码...', duration: 2500 },
                { message: '📦 打包JAR文件...', duration: 1500 },
                { message: '🚀 启动JVM应用...', duration: 1100 }
            ],
            go: [
                { message: '🐹 编译Go代码...', duration: 1200 },
                { message: '📦 构建静态二进制...', duration: 800 },
                { message: '🚀 启动可执行文件...', duration: 600 }
            ],
            ruby: [
                { message: '💎 安装Ruby gems...', duration: 2200 },
                { message: '🔧 配置Bundler...', duration: 1300 },
                { message: '🚀 启动Rack服务器...', duration: 1000 }
            ]
        };

        return [...baseSteps, ...(languageSpecificSteps[language] || [])];
    }

    generateDemoResults(language) {
        const ranges = {
            nodejs: { detect: [100, 300], build: [3, 8], size: [180, 250] },
            python: { detect: [80, 250], build: [4, 10], size: [150, 220] },
            java: { detect: [150, 400], build: [8, 15], size: [250, 350] },
            go: { detect: [50, 150], build: [1, 3], size: [10, 30] },
            ruby: { detect: [120, 350], build: [5, 12], size: [200, 280] }
        };

        const range = ranges[language] || ranges.nodejs;
        
        return {
            detectTime: this.randomInt(range.detect[0], range.detect[1]),
            buildTime: this.randomInt(range.build[0], range.build[1]),
            imageSize: this.randomInt(range.size[0], range.size[1]),
            complexity: this.getComplexityLevel(language)
        };
    }

    getComplexityLevel(language) {
        const levels = {
            nodejs: '中等',
            python: '简单',
            java: '复杂',
            go: '简单',
            ruby: '中等'
        };
        return levels[language] || '未知';
    }

    getLanguageName(language) {
        const names = {
            nodejs: 'Node.js',
            python: 'Python',
            java: 'Java',
            go: 'Go',
            ruby: 'Ruby'
        };
        return names[language] || language;
    }

    updateDemoStatus(language, status) {
        this.comparisonData[language].status = 
            status === 'running' ? '运行中' :
            status === 'error' ? '失败' :
            '已完成';
        this.updateComparisonTable();
    }

    updateComparisonTable() {
        const rows = Object.entries(this.comparisonData)
            .map(([lang, data]) => `
                <tr>
                    <td><strong>${this.getLanguageName(lang)}</strong></td>
                    <td>${data.detectTime}</td>
                    <td>${data.buildTime}</td>
                    <td>${data.imageSize}</td>
                    <td>${data.complexity}</td>
                    <td class="status-${data.status === '运行中' ? 'running' : data.status === '失败' ? 'error' : 'completed'}">
                        ${data.status}
                    </td>
                </tr>
            `).join('');

        this.comparisonTable.innerHTML = rows;
    }

    log(message) {
        const timestamp = new Date().toLocaleTimeString();
        this.outputElement.innerHTML += `[${timestamp}] ${message}\n`;
        this.outputElement.scrollTop = this.outputElement.scrollHeight;
    }

    clearLog() {
        this.outputElement.innerHTML = '';
    }

    delay(ms) {
        return new Promise(resolve => setTimeout(resolve, ms));
    }

    randomInt(min, max) {
        return Math.floor(Math.random() * (max - min + 1)) + min;
    }
}

// 全局函数供HTML调用
function runDemo(language) {
    if (!window.demoApp) {
        window.demoApp = new BuildpackMultiLanguageDemo();
    }
    window.demoApp.runDemo(language);
}

// 初始化应用
document.addEventListener('DOMContentLoaded', function() {
    window.demoApp = new BuildpackMultiLanguageDemo();
});