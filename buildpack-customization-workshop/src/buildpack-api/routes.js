const express = require('express');
const router = express.Router();
const fs = require('fs').promises;
const path = require('path');

// 获取所有 Buildpack 模板
router.get('/templates', async (req, res) => {
  try {
    const templates = [
      {
        id: 'nodejs-basic',
        name: 'Node.js 基础 Buildpack',
        description: '支持 Node.js 应用的基础 Buildpack',
        language: 'nodejs',
        complexity: 'beginner'
      },
      {
        id: 'python-data-science',
        name: 'Python 数据科学 Buildpack',
        description: '集成数据科学工具的 Python Buildpack',
        language: 'python',
        complexity: 'intermediate'
      },
      {
        id: 'java-springboot',
        name: 'Java Spring Boot Buildpack',
        description: '针对 Spring Boot 应用的优化 Buildpack',
        language: 'java',
        complexity: 'intermediate'
      },
      {
        id: 'multi-language',
        name: '多语言 Buildpack',
        description: '支持多种编程语言的通用 Buildpack',
        language: 'multi',
        complexity: 'advanced'
      }
    ];
    
    res.json(templates);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// 创建新的 Buildpack
router.post('/create', async (req, res) => {
  try {
    const { name, template, language, description } = req.body;
    
    if (!name || !template) {
      return res.status(400).json({ error: 'Name and template are required' });
    }
    
    const buildpackId = name.toLowerCase().replace(/\s+/g, '-');
    const buildpackPath = path.join(__dirname, '..', '..', 'examples', 'custom-buildpacks', buildpackId);
    
    // 创建 Buildpack 目录结构
    await fs.mkdir(buildpackPath, { recursive: true });
    await fs.mkdir(path.join(buildpackPath, 'bin'), { recursive: true });
    
    // 创建 buildpack.toml
    const buildpackToml = `
[buildpack]
id = "${buildpackId}"
name = "${name}"
version = "0.0.1"
homepage = "https://buildpacks.io"

[[stacks]]
id = "io.buildpacks.stacks.jammy"

[metadata]
description = "${description || 'Custom Buildpack created in workshop'}"
language = "${language || 'multi'}"
`;
    
    await fs.writeFile(path.join(buildpackPath, 'buildpack.toml'), buildpackToml.trim());
    
    // 创建检测器脚本
    const detectScript = `#!/usr/bin/env bash

# 检测器脚本 - 检测应用类型
set -euo pipefail

# 检查是否存在特定文件来确定应用类型
if [[ -f "package.json" ]]; then
    echo "nodejs"
    exit 0
elif [[ -f "requirements.txt" ]] || [[ -f "Pipfile" ]] || [[ -f "pyproject.toml" ]]; then
    echo "python"
    exit 0
elif [[ -f "pom.xml" ]] || [[ -f "build.gradle" ]] || [[ -f "build.gradle.kts" ]]; then
    echo "java"
    exit 0
else
    echo "unknown"
    exit 1
fi
`;
    
    await fs.writeFile(path.join(buildpackPath, 'bin', 'detect'), detectScript);
    await fs.chmod(path.join(buildpackPath, 'bin', 'detect'), 0o755);
    
    // 创建构建器脚本
    const buildScript = `#!/usr/bin/env bash

# 构建器脚本 - 构建应用
set -euo pipefail

# 读取平台和环境变量
layers_dir="$1"
platform_dir="$2"
env_dir="$3"

# 根据检测到的语言构建应用
case "$(cat /tmp/buildpack-detection)" in
    nodejs)
        echo "--- 构建 Node.js 应用 ---"
        npm install --production
        ;;
    python)
        echo "--- 构建 Python 应用 ---"
        pip install -r requirements.txt --no-cache-dir
        ;;
    java)
        echo "--- 构建 Java 应用 ---"
        if [[ -f "pom.xml" ]]; then
            mvn clean package -DskipTests
        fi
        ;;
    *)
        echo "未知应用类型"
        exit 1
        ;;
esac
`;
    
    await fs.writeFile(path.join(buildpackPath, 'bin', 'build'), buildScript);
    await fs.chmod(path.join(buildpackPath, 'bin', 'build'), 0o755);
    
    res.json({
      success: true,
      message: `Buildpack ${name} 创建成功`,
      buildpackId,
      path: buildpackPath
    });
    
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// 测试 Buildpack
router.post('/test/:buildpackId', async (req, res) => {
  try {
    const { buildpackId } = req.params;
    const buildpackPath = path.join(__dirname, '..', '..', 'examples', 'custom-buildpacks', buildpackId);
    
    if (!await fs.access(buildpackPath).then(() => true).catch(() => false)) {
      return res.status(404).json({ error: 'Buildpack not found' });
    }
    
    // 模拟测试结果
    const testResults = {
      buildpackId,
      tests: [
        { name: '语法检查', status: 'passed', duration: '0.5s' },
        { name: '结构验证', status: 'passed', duration: '0.3s' },
        { name: '功能测试', status: 'running', duration: '2.1s' },
        { name: '兼容性测试', status: 'pending', duration: '0s' }
      ],
      overallStatus: 'running',
      score: 0
    };
    
    res.json(testResults);
    
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// 获取 Buildpack 详情
router.get('/:buildpackId', async (req, res) => {
  try {
    const { buildpackId } = req.params;
    const buildpackPath = path.join(__dirname, '..', '..', 'examples', 'custom-buildpacks', buildpackId);
    
    if (!await fs.access(buildpackPath).then(() => true).catch(() => false)) {
      return res.status(404).json({ error: 'Buildpack not found' });
    }
    
    const buildpackInfo = {
      id: buildpackId,
      name: buildpackId.split('-').map(word => word.charAt(0).toUpperCase() + word.slice(1)).join(' '),
      path: buildpackPath,
      createdAt: new Date().toISOString(),
      files: await getBuildpackFiles(buildpackPath)
    };
    
    res.json(buildpackInfo);
    
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// 辅助函数：获取 Buildpack 文件列表
async function getBuildpackFiles(buildpackPath) {
  try {
    const files = [];
    const items = await fs.readdir(buildpackPath, { withFileTypes: true });
    
    for (const item of items) {
      if (item.isDirectory()) {
        const subFiles = await getBuildpackFiles(path.join(buildpackPath, item.name));
        files.push(...subFiles.map(f => ({ ...f, path: item.name + '/' + f.path })));
      } else {
        files.push({
          name: item.name,
          path: item.name,
          type: 'file',
          size: (await fs.stat(path.join(buildpackPath, item.name))).size
        });
      }
    }
    
    return files;
  } catch (error) {
    return [];
  }
}

module.exports = router;