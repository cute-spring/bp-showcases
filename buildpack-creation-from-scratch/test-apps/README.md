# 🧪 测试应用集合

本目录包含用于测试Buildpack的各种示例应用。这些应用设计简单但功能完整，适合用于验证Buildpack的检测和构建功能。

## 📋 可用应用

### 1. Node.js 示例应用
**位置**: `nodejs-sample/`

**特性**:
- Express.js web框架
- REST API端点
- 健康检查接口
- 环境信息展示
- 错误处理中间件

**测试方法**:
```bash
cd nodejs-sample
npm install
npm start
# 访问 http://localhost:3000
```

### 2. Python 示例应用  
**位置**: `python-sample/`

**特性**:
- Flask web框架
- Gunicorn生产服务器支持
- REST API端点
- 健康检查接口
- 开发和生产环境配置

**测试方法**:
```bash
cd python-sample
pip install -r requirements.txt
# 开发环境
FLASK_ENV=development python app.py
# 生产环境  
FLASK_ENV=production python app.py
# 访问 http://localhost:3000
```

### 3. Java 示例应用
**位置**: `java-sample/`

**特性**:
- Spring Boot框架
- Maven构建工具
- REST API端点
- Actuator健康检查
- 生产就绪配置

**测试方法**:
```bash
cd java-sample
# 编译和运行
mvn clean package
java -jar target/java-sample-app-1.0.0.jar
# 或者使用Maven运行
mvn spring-boot:run
# 访问 http://localhost:8080
```

## 🎯 测试场景

### 1. 检测功能测试
确保Buildpack能正确识别应用类型：
- Node.js应用: 检查`package.json`存在
- Python应用: 检查`requirements.txt`或`Pipfile`存在  
- Java应用: 检查`pom.xml`或`build.gradle`存在

### 2. 构建功能测试
验证Buildpack能正确构建应用：
- Node.js: 运行`npm install --production`
- Python: 运行`pip install -r requirements.txt`
- Java: 运行`mvn clean package`或编译步骤

### 3. 运行时测试
确认应用能正常启动和运行：
- 检查应用监听正确端口
- 验证健康检查端点响应
- 测试主要API功能

## 🛠️ 使用指南

### 使用测试脚本
项目提供了自动化测试脚本：

```bash
# 测试特定Buildpack
./scripts/test-buildpack.sh /path/to/your-buildpack

# 测试特定应用类型
./scripts/test-buildpack.sh /path/to/your-buildpack --type nodejs
./scripts/test-buildpack.sh /path/to/your-buildpack --type python  
./scripts/test-buildpack.sh /path/to/your-buildpack --type java

# 详细模式
./scripts/test-buildpack.sh /path/to/your-buildpack --verbose
```

### 手动测试

1. **准备Buildpack**:
```bash
# 确保Buildpack有执行权限
chmod +x /path/to/your-buildpack/bin/*
```

2. **测试检测功能**:
```bash
# 测试Node.js应用检测
/path/to/your-buildpack/bin/detect ./nodejs-sample

# 测试Python应用检测  
/path/to/your-buildpack/bin/detect ./python-sample

# 测试Java应用检测
/path/to/your-buildpack/bin/detect ./java-sample
```

3. **测试构建功能**:
```bash
# 创建临时目录结构
mkdir -p /tmp/layers /tmp/plan

# 测试Node.js构建
echo "nodejs" | /path/to/your-buildpack/bin/build ./nodejs-sample /tmp/layers /tmp/plan

# 测试Python构建
echo "python" | /path/to/your-buildpack/bin/build ./python-sample /tmp/layers /tmp/plan

# 测试Java构建
echo "java" | /path/to/your-buildpack/bin/build ./java-sample /tmp/layers /tmp/plan
```

## 📊 预期结果

### 检测脚本应返回:
- Node.js应用: `nodejs`
- Python应用: `python`  
- Java应用: `java`
- 不支持的应用: `no` (退出码1)

### 构建脚本应:
- 成功安装依赖
- 创建必要的启动配置
- 返回退出码0表示成功
- 提供清晰的日志输出

## 🔧 故障排除

### 常见问题

1. **检测失败**
   - 检查应用目录结构
   - 验证检测脚本的文件检查逻辑
   - 确保脚本有执行权限

2. **构建失败**
   - 检查依赖安装命令
   - 验证环境变量设置
   - 查看详细错误日志

3. **运行时问题**
   - 检查端口冲突
   - 验证启动命令格式
   - 检查应用日志输出

### 调试技巧

```bash
# 启用详细日志
set -x

# 检查文件权限
ls -la /path/to/your-buildpack/bin/

# 测试单个命令
cd ./nodejs-sample && npm install --production

# 查看环境变量
env | sort
```

## 📝 添加新测试应用

要添加新的测试应用：

1. 创建新的应用目录
2. 实现标准的功能端点:
   - `/` - 主页面
   - `/health` - 健康检查  
   - `/info` - 应用信息
   - `/env` - 环境变量
3. 提供清晰的构建说明
4. 更新此README文档

## 📚 资源

- [Buildpacks 官方文档](https://buildpacks.io)
- [pack CLI 使用指南](https://buildpacks.io/docs/tools/pack/)
- [示例Buildpacks](https://github.com/buildpacks/samples)

---

**快乐测试！** 🧪

如果遇到问题，请查看详细日志或提交Issue。