class BuildpackTroubleshootingLab {
    constructor() {
        this.currentScenario = null;
        this.scenarios = {
            dependency: {
                title: '依赖解析失败',
                icon: 'fas fa-box',
                difficulty: 'easy',
                problem: 'Buildpack无法正确解析和下载应用依赖包',
                symptoms: [
                    '构建过程中出现"Package not found"错误',
                    '依赖版本冲突导致构建失败',
                    '包管理器(pnpm/npm/yarn)连接超时',
                    '依赖树解析异常'
                ],
                diagnosis: [
                    '检查package.json中的依赖声明',
                    '验证包管理器的网络连接',
                    '查看详细的错误日志信息',
                    '尝试清理包管理器缓存'
                ],
                solutions: [
                    {
                        title: '清理缓存并重试',
                        description: '清除包管理器缓存并重新安装依赖',
                        code: 'npm cache clean --force\nnpm install',
                        explanation: '清除缓存可以解决因缓存损坏导致的依赖解析问题'
                    },
                    {
                        title: '检查网络代理设置',
                        description: '配置正确的网络代理以确保能够访问包仓库',
                        code: 'npm config set proxy http://proxy.company.com:8080\nnpm config set https-proxy http://proxy.company.com:8080',
                        explanation: '企业网络环境可能需要配置代理才能访问外部包仓库'
                    },
                    {
                        title: '使用镜像源',
                        description: '切换到国内的包管理器镜像源加速下载',
                        code: 'npm config set registry https://registry.npmmirror.com',
                        explanation: '使用国内镜像源可以显著提高下载速度和稳定性'
                    }
                ]
            },
            environment: {
                title: '环境配置错误',
                icon: 'fas fa-cog',
                difficulty: 'medium',
                problem: '构建环境变量配置不正确或缺失',
                symptoms: [
                    '环境变量未正确设置导致构建失败',
                    '运行时环境与构建环境不匹配',
                    '缺少必要的系统依赖',
                    '权限配置错误'
                ],
                diagnosis: [
                    '检查Buildpack的环境变量配置',
                    '验证系统依赖的版本兼容性',
                    '查看环境相关的错误日志',
                    '确认运行时环境要求'
                ],
                solutions: [
                    {
                        title: '设置正确的环境变量',
                        description: '配置必要的构建和运行时环境变量',
                        code: 'export NODE_ENV=production\nexport NODE_OPTIONS=--max_old_space_size=4096',
                        explanation: '确保构建和运行时环境变量的一致性'
                    },
                    {
                        title: '安装系统依赖',
                        description: '确保系统层面安装了所有必要的依赖',
                        code: 'apt-get update && apt-get install -y \\\n    build-essential \\\n    python3 \\\n    make \\\n    g++',
                        explanation: '某些Buildpack需要特定的系统级依赖才能正常工作'
                    },
                    {
                        title: '检查权限配置',
                        description: '确保文件和目录具有正确的读写权限',
                        code: 'chmod -R 755 /app\nchown -R node:node /app',
                        explanation: '权限问题可能导致构建过程无法访问必要的文件'
                    }
                ]
            },
            network: {
                title: '网络连接问题',
                icon: 'fas fa-wifi',
                difficulty: 'hard',
                problem: '网络连接不稳定或无法访问外部资源',
                symptoms: [
                    '下载依赖包时连接超时',
                    'DNS解析失败',
                    'SSL证书验证错误',
                    '代理配置问题'
                ],
                diagnosis: [
                    '测试网络连接和DNS解析',
                    '检查防火墙和代理设置',
                    '验证SSL证书有效性',
                    '查看网络相关的错误信息'
                ],
                solutions: [
                    {
                        title: '配置网络超时设置',
                        description: '增加网络请求的超时时间',
                        code: 'npm config set timeout 600000',
                        explanation: '在网络不稳定的环境中增加超时时间可以避免因短暂网络问题导致的失败'
                    },
                    {
                        title: '跳过SSL验证(仅测试环境)',
                        description: '在测试环境中临时跳过SSL证书验证',
                        code: 'npm config set strict-ssl false',
                        explanation: '注意：这降低了安全性，仅适用于测试环境'
                    },
                    {
                        title: '使用离线模式',
                        description: '配置Buildpack使用离线模式避免网络请求',
                        code: 'export USE_OFFLINE_MODE=true\nexport OFFLINE_MIRROR=/path/to/mirror',
                        explanation: '离线模式可以完全避免网络依赖，适合严格隔离的环境'
                    }
                ]
            },
            runtime: {
                title: '运行时错误',
                icon: 'fas fa-play-circle',
                difficulty: 'expert',
                problem: '应用在运行时出现错误或异常行为',
                symptoms: [
                    '应用启动后立即崩溃',
                    '内存泄漏导致容器被终止',
                    '性能问题响应缓慢',
                    '运行时依赖缺失'
                ],
                diagnosis: [
                    '分析应用日志和堆栈跟踪',
                    '监控内存和CPU使用情况',
                    '检查运行时依赖的完整性',
                    '验证环境变量配置'
                ],
                solutions: [
                    {
                        title: '调整内存限制',
                        description: '为应用分配合适的内存资源',
                        code: 'export NODE_OPTIONS=--max_old_space_size=2048',
                        explanation: '内存不足是常见的运行时问题，需要合理配置'
                    },
                    {
                        title: '启用详细日志',
                        description: '配置应用输出详细的调试信息',
                        code: 'export DEBUG=*\nexport NODE_ENV=development',
                        explanation: '详细的日志可以帮助诊断复杂的运行时问题'
                    },
                    {
                        title: '检查运行时依赖',
                        description: '确保所有运行时依赖都已正确安装',
                        code: 'npm ls --production\nldd /app/node_modules/.bin/node',
                        explanation: '缺失的运行时依赖会导致应用无法正常启动'
                    }
                ]
            }
        };
        
        this.init();
    }

    init() {
        console.log('Buildpack故障排查实验室初始化完成');
        this.setupEventListeners();
    }

    setupEventListeners() {
        // 场景选择事件已经在HTML中通过onclick处理
    }

    selectScenario(scenarioId) {
        this.currentScenario = scenarioId;
        
        // 更新场景卡片选中状态
        document.querySelectorAll('.scenario-card').forEach(card => {
            card.classList.remove('selected');
        });
        document.querySelector(`[data-scenario="${scenarioId}"]`).classList.add('selected');
        
        // 显示诊断信息
        this.showDiagnosis(scenarioId);
        
        // 显示解决方案
        this.showSolutions(scenarioId);
    }

    showDiagnosis(scenarioId) {
        const scenario = this.scenarios[scenarioId];
        const diagnosisArea = document.getElementById('diagnosisArea');
        
        diagnosisArea.innerHTML = `
            <div class="diagnosis-content">
                <div class="diagnosis-header">
                    <div class="diagnosis-icon"><i class="${scenario.icon}"></i></div>
                    <h2 class="diagnosis-title">${scenario.title} - 诊断分析</h2>
                </div>
                
                <div class="problem-description">
                    <h4><i class="fas fa-exclamation-triangle"></i> 问题描述</h4>
                    <p>${scenario.problem}</p>
                </div>
                
                <div class="symptoms-list">
                    <h4><i class="fas fa-stethoscope"></i> 常见症状</h4>
                    <ul>
                        ${scenario.symptoms.map(symptom => `<li>${symptom}</li>`).join('')}
                    </ul>
                </div>
                
                <div class="diagnosis-steps">
                    <h4><i class="fas fa-search"></i> 诊断步骤</h4>
                    <ol>
                        ${scenario.diagnosis.map(step => `<li>${step}</li>`).join('')}
                    </ol>
                </div>
                
                <div class="button-group">
                    <button class="btn-primary" onclick="lab.runDiagnosis('${scenarioId}')">
                        <i class="fas fa-play"></i> 运行诊断
                    </button>
                    <button class="btn-secondary" onclick="lab.resetLab()">
                        <i class="fas fa-sync"></i> 重置
                    </button>
                </div>
            </div>
        `;
    }

    showSolutions(scenarioId) {
        const scenario = this.scenarios[scenarioId];
        const solutionsAccordion = document.getElementById('solutionsAccordion');
        
        solutionsAccordion.innerHTML = `
            <h3 style="margin-bottom: 20px; color: #2d3748;"><i class="fas fa-lightbulb"></i> 推荐解决方案</h3>
            ${scenario.solutions.map((solution, index) => `
                <div class="solution-box" style="margin-bottom: 20px; padding: 20px; border-radius: 8px; background: #f7fafc;">
                    <h4 style="color: #2d3748; margin-bottom: 10px;">
                        <span style="background: #667eea; color: white; padding: 4px 8px; border-radius: 4px; margin-right: 10px;">${index + 1}</span>
                        ${solution.title}
                    </h4>
                    <p style="color: #718096; margin-bottom: 15px;">${solution.description}</p>
                    
                    <div class="code-block" style="margin: 15px 0;">
                        <div style="color: #a0aec0; font-size: 0.8rem; margin-bottom: 5px;">命令:</div>
                        <pre style="margin: 0; white-space: pre-wrap;">${solution.code}</pre>
                    </div>
                    
                    <div style="background: #ebf8ff; padding: 12px; border-radius: 6px; border-left: 3px solid #4299e1;">
                        <strong>说明:</strong> ${solution.explanation}
                    </div>
                    
                    <button class="btn-primary" onclick="lab.applySolution(${index})" style="margin-top: 15px;">
                        <i class="fas fa-check"></i> 应用此方案
                    </button>
                </div>
            `).join('')}
        `;
    }

    runDiagnosis(scenarioId) {
        const diagnosisArea = document.getElementById('diagnosisArea');
        const scenario = this.scenarios[scenarioId];
        
        // 模拟诊断过程
        this.simulateDiagnosisProcess(scenario);
    }

    simulateDiagnosisProcess(scenario) {
        const diagnosisContent = document.querySelector('.diagnosis-content');
        const buttonGroup = diagnosisContent.querySelector('.button-group');
        
        // 禁用按钮防止重复点击
        buttonGroup.innerHTML = `
            <button class="btn-secondary" disabled>
                <i class="fas fa-spinner fa-spin"></i> 诊断中...
            </button>
        `;
        
        // 模拟诊断日志输出
        setTimeout(() => {
            this.showDiagnosisLog('开始诊断过程...');
        }, 1000);
        
        setTimeout(() => {
            this.showDiagnosisLog('检查系统环境配置...');
        }, 2000);
        
        setTimeout(() => {
            this.showDiagnosisLog('分析错误日志...');
        }, 3000);
        
        setTimeout(() => {
            this.showDiagnosisLog('验证网络连接...');
        }, 4000);
        
        setTimeout(() => {
            this.showDiagnosisLog('诊断完成！发现以下问题:', 'success');
            scenario.symptoms.forEach((symptom, index) => {
                setTimeout(() => {
                    this.showDiagnosisLog(`• ${symptom}`, 'warning');
                }, (index + 1) * 1000);
            });
            
            // 恢复按钮
            setTimeout(() => {
                buttonGroup.innerHTML = `
                    <button class="btn-primary" onclick="lab.runDiagnosis('${this.currentScenario}')">
                        <i class="fas fa-play"></i> 重新诊断
                    </button>
                    <button class="btn-secondary" onclick="lab.resetLab()">
                        <i class="fas fa-sync"></i> 重置
                    </button>
                `;
            }, (scenario.symptoms.length + 1) * 1000);
        }, 5000);
    }

    showDiagnosisLog(message, type = 'info') {
        const diagnosisContent = document.querySelector('.diagnosis-content');
        let logElement = diagnosisContent.querySelector('.diagnosis-log');
        
        if (!logElement) {
            logElement = document.createElement('div');
            logElement.className = 'diagnosis-log';
            logElement.style.marginTop = '20px';
            logElement.style.padding = '15px';
            logElement.style.background = '#f7fafc';
            logElement.style.border = '1px solid #e2e8f0';
            logElement.style.borderRadius = '8px';
            logElement.style.fontFamily = 'Monaco, Menlo, monospace';
            logElement.style.fontSize = '0.9rem';
            diagnosisContent.appendChild(logElement);
        }
        
        const timestamp = new Date().toLocaleTimeString();
        let logMessage = `[${timestamp}] ${message}`;
        
        if (type === 'success') {
            logMessage = `<span style="color: #38a169;">${logMessage}</span>`;
        } else if (type === 'warning') {
            logMessage = `<span style="color: #d69e2e;">${logMessage}</span>`;
        } else if (type === 'error') {
            logMessage = `<span style="color: #e53e3e;">${logMessage}</span>`;
        }
        
        logElement.innerHTML += logMessage + '<br>';
        logElement.scrollTop = logElement.scrollHeight;
    }

    applySolution(solutionIndex) {
        const scenario = this.scenarios[this.currentScenario];
        const solution = scenario.solutions[solutionIndex];
        
        this.showDiagnosisLog(`应用解决方案: ${solution.title}`, 'success');
        this.showDiagnosisLog('执行命令:', 'info');
        this.showDiagnosisLog(solution.code, 'info');
        
        // 模拟解决方案执行过程
        setTimeout(() => {
            this.showDiagnosisLog('解决方案执行成功！', 'success');
            this.showDiagnosisLog(solution.explanation, 'info');
        }, 2000);
    }

    openTool(toolId) {
        const modal = document.getElementById('toolModal');
        const modalBody = document.getElementById('modalBody');
        
        let toolContent = '';
        
        switch(toolId) {
            case 'logs':
                toolContent = `
                    <h3><i class="fas fa-file-alt"></i> 日志分析器</h3>
                    <p>分析Buildpack生成的日志文件，识别错误模式和常见问题。</p>
                    
                    <div class="code-block">
                        # 查看最近的构建日志<br>
                        cat /tmp/build.log | grep -i error<br>
                        tail -f /var/log/buildpack.log
                    </div>
                    
                    <div style="margin-top: 20px;">
                        <h4>常见日志模式:</h4>
                        <ul>
                            <li><code>ERR!</code> - 严重错误</li>
                            <li><code>WARN</code> - 警告信息</li>
                            <li><code>Timeout</code> - 网络超时</li>
                            <li><code>Permission denied</code> - 权限问题</li>
                        </ul>
                    </div>
                `;
                break;
                
            case 'env':
                toolContent = `
                    <h3><i class="fas fa-terminal"></i> 环境检查工具</h3>
                    <p>检查当前构建环境的所有相关配置和变量。</p>
                    
                    <div class="code-block">
                        # 查看所有环境变量<br>
                        printenv | sort<br>
                        <br>
                        # 检查系统信息<br>
                        uname -a<br>
                        df -h<br>
                        free -h
                    </div>
                    
                    <div style="margin-top: 20px;">
                        <h4>关键环境变量:</h4>
                        <ul>
                            <li><code>PATH</code> - 可执行文件路径</li>
                            <li><code>HOME</code> - 用户主目录</li>
                            <li><code>LANG</code> - 语言设置</li>
                            <li><code>TMPDIR</code> - 临时目录</li>
                        </ul>
                    </div>
                `;
                break;
                
            case 'deps':
                toolContent = `
                    <h3><i class="fas fa-project-diagram"></i> 依赖验证工具</h3>
                    <p>验证应用依赖的完整性和兼容性。</p>
                    
                    <div class="code-block">
                        # 检查Node.js依赖<br>
                        npm ls --production<br>
                        npm audit<br>
                        <br>
                        # 检查系统依赖<br>
                        ldd /app/node_modules/.bin/node<br>
                        which node
                    </div>
                    
                    <div style="margin-top: 20px;">
                        <h4>依赖检查要点:</h4>
                        <ul>
                            <li>版本兼容性</li>
                            <li>缺失的依赖</li>
                            <li>安全漏洞</li>
                            <li>循环依赖</li>
                        </ul>
                    </div>
                `;
                break;
                
            case 'security':
                toolContent = `
                    <h3><i class="fas fa-shield-alt"></i> 安全扫描工具</h3>
                    <p>扫描应用和依赖中的安全漏洞。</p>
                    
                    <div class="code-block">
                        # 安全扫描<br>
                        npm audit<br>
                        snyk test<br>
                        <br>
                        # 检查已知漏洞<br>
                        grype /app<br>
                        trivy filesystem /app
                    </div>
                    
                    <div style="margin-top: 20px;">
                        <h4>安全扫描项目:</h4>
                        <ul>
                            <li>已知漏洞(CVE)</li>
                            <li>配置错误</li>
                            <li>敏感信息泄露</li>
                            <li>权限提升风险</li>
                        </ul>
                    </div>
                `;
                break;
        }
        
        modalBody.innerHTML = toolContent;
        modal.style.display = 'block';
    }

    closeModal() {
        document.getElementById('toolModal').style.display = 'none';
    }

    resetLab() {
        this.currentScenario = null;
        
        // 重置场景选择
        document.querySelectorAll('.scenario-card').forEach(card => {
            card.classList.remove('selected');
        });
        
        // 重置诊断区域
        document.getElementById('diagnosisArea').innerHTML = `
            <div class="diagnosis-placeholder">
                <div class="placeholder-icon"><i class="fas fa-search"></i></div>
                <h3>选择一个故障场景开始诊断</h3>
                <p>点击上方的场景卡片来学习如何诊断和解决特定问题</p>
            </div>
        `;
        
        // 重置解决方案区域
        document.getElementById('solutionsAccordion').innerHTML = `
            <div class="solution-placeholder">
                <p>选择故障场景后显示相应的解决方案</p>
            </div>
        `;
        
        this.showDiagnosisLog('实验室已重置，请选择新的故障场景。', 'info');
    }

    showHelp() {
        this.openTool('help');
    }
}

// 全局实验室实例
const lab = new BuildpackTroubleshootingLab();

// 全局函数供HTML调用
function selectScenario(scenarioId) {
    lab.selectScenario(scenarioId);
}

function openTool(toolId) {
    lab.openTool(toolId);
}

function closeModal() {
    lab.closeModal();
}

function resetLab() {
    lab.resetLab();
}

function showHelp() {
    lab.showHelp();
}

// 点击模态框外部关闭
window.onclick = function(event) {
    const modal = document.getElementById('toolModal');
    if (event.target == modal) {
        closeModal();
    }
}