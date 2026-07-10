<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>系统首页 - 水利设施巡检工单管理平台</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/app.css">
</head>
<body class="home-body">
<div class="home-shell">
    <aside class="home-sidebar" aria-label="系统导航">
        <div class="home-brand">
            <span class="home-brand-mark">水</span>
            <div>
                <strong>水利巡检平台</strong>
                <small>Inspection Console</small>
            </div>
        </div>

        <nav class="home-nav">
            <a class="home-nav-item active" href="${pageContext.request.contextPath}/pages/dashboard.jsp">
                <span>控制台</span>
            </a>
            <a class="home-nav-item" href="${pageContext.request.contextPath}/pages/tasks.jsp">
                <span>巡检任务</span>
            </a>
            <a class="home-nav-item" href="${pageContext.request.contextPath}/pages/records.jsp">
                <span>巡检记录</span>
            </a>
            <a class="home-nav-item" href="${pageContext.request.contextPath}/pages/work-orders.jsp">
                <span>隐患工单</span>
            </a>
            <a class="home-nav-item" data-admin-only href="${pageContext.request.contextPath}/pages/users.jsp">
                <span>用户管理</span>
            </a>
            <a class="home-nav-item" data-admin-only href="${pageContext.request.contextPath}/pages/facility-types.jsp">
                <span>设施类型</span>
            </a>
            <a class="home-nav-item" data-admin-only href="${pageContext.request.contextPath}/pages/locations.jsp">
                <span>巡检地点</span>
            </a>
            <a class="home-nav-item" data-admin-only href="${pageContext.request.contextPath}/pages/risk-types.jsp">
                <span>隐患类型</span>
            </a>
        </nav>

        <div class="home-sidebar-note">
            <strong>记录闭环</strong>
            <span>现场记录提交后自动触发 AI 识别，复核与手动建单统一在记录详情完成。</span>
        </div>
    </aside>

    <main class="home-main">
        <header class="home-topbar">
            <div>
                <p class="home-kicker">水利设施巡检与隐患工单系统</p>
                <h1>工单管理首页</h1>
                <p class="home-subtitle">面向水库、泵站、闸门、堤坝等设施的巡检任务、巡检记录、人工复核与整改闭环管理。</p>
            </div>
            <div class="home-user-card">
                <span id="userRole" class="home-role">加载中</span>
                <strong id="userName">当前用户</strong>
                <button id="logoutBtn" class="home-ghost-button" type="button">退出登录</button>
            </div>
        </header>

        <section id="dashboardAlert" class="home-alert" hidden></section>

        <section class="home-hero">
            <div class="home-hero-copy">
                <span class="home-status-dot"></span>
                <span>今日工作台</span>
                <h2>聚焦巡检记录和隐患工单</h2>
                <p>巡检人员提交记录和现场照片后，系统自动关联 AI 识别结果；复核与建单统一回到巡检记录详情页完成。</p>
            </div>
            <div class="home-hero-actions">
                <a class="home-primary-button" data-role-only="ADMIN" href="${pageContext.request.contextPath}/pages/tasks.jsp">创建巡检任务</a>
                <a class="home-secondary-button" data-role-only="ADMIN,INSPECTOR" href="${pageContext.request.contextPath}/pages/records.jsp">提交巡检记录</a>
            </div>
        </section>

        <section class="home-metrics" aria-label="业务指标">
            <article class="home-metric-card">
                <span>巡检任务总数</span>
                <strong id="taskTotal">--</strong>
                <small id="taskSummary">正在读取任务接口</small>
            </article>
            <article class="home-metric-card">
                <span>巡检记录总数</span>
                <strong id="recordTotal">--</strong>
                <small id="recordSummary">正在读取记录接口</small>
            </article>
            <article class="home-metric-card">
                <span>隐患工单总数</span>
                <strong id="orderTotal">--</strong>
                <small id="orderSummary">正在读取工单接口</small>
            </article>
            <article class="home-metric-card accent">
                <span>待闭环工单</span>
                <strong id="openOrderTotal">--</strong>
                <small>处理中、待分派、待验收</small>
            </article>
        </section>

        <section class="home-content-grid">
            <section class="home-panel home-module-panel">
                <div class="home-panel-header">
                    <div>
                        <h2>业务入口</h2>
                        <p>按日常操作频率组织核心功能</p>
                    </div>
                </div>
                <div class="home-module-grid">
                    <a class="home-module-card" href="${pageContext.request.contextPath}/pages/tasks.jsp">
                        <strong>巡检任务管理</strong>
                        <span>创建、派发、领取和现场打卡</span>
                    </a>
                    <a class="home-module-card" href="${pageContext.request.contextPath}/pages/records.jsp">
                        <strong>巡检记录上报</strong>
                        <span>提交文字记录、定位信息和现场照片</span>
                    </a>
                    <a class="home-module-card" href="${pageContext.request.contextPath}/pages/work-orders.jsp">
                        <strong>隐患工单闭环</strong>
                        <span>建单、分派、整改、验收和日志追踪</span>
                    </a>
                </div>
            </section>

            <section class="home-panel">
                <div class="home-panel-header">
                    <div>
                        <h2>待办队列</h2>
                        <p>来自现有工单接口的最近数据</p>
                    </div>
                    <a href="${pageContext.request.contextPath}/pages/work-orders.jsp">查看全部</a>
                </div>
                <div id="todoList" class="home-todo-list">
                    <article class="home-todo-row skeleton"></article>
                    <article class="home-todo-row skeleton"></article>
                    <article class="home-todo-row skeleton"></article>
                </div>
            </section>
        </section>

        <section class="home-panel home-flow-panel">
            <div class="home-panel-header">
                <div>
                    <h2>巡检闭环流程</h2>
                    <p>沿用当前 Servlet 接口的业务链路</p>
                </div>
            </div>
            <ol class="home-flow">
                <li><strong>任务派发</strong><span>管理员创建巡检任务并指定人员</span></li>
                <li><strong>现场记录</strong><span>巡检人员提交记录和照片，后端自动触发 AI 识别</span></li>
                <li><strong>详情复核</strong><span>在巡检记录详情查看 AI 结果并人工确认</span></li>
                <li><strong>工单整改</strong><span>复核确认或手动新增后进入工单处理</span></li>
                <li><strong>验收归档</strong><span>管理员验收，形成闭环台账</span></li>
            </ol>
        </section>
    </main>
</div>

<script src="${pageContext.request.contextPath}/assets/js/app.js"></script>
<script>
    const contextPath = '${pageContext.request.contextPath}';
    WaterInspection.contextPath = contextPath;

    const statusLabels = {
        PENDING_ASSIGN: '待分派',
        PENDING_ACCEPT: '待领取',
        ACCEPTED: '已领取',
        CHECKED_IN: '已打卡',
        COMPLETED: '已完成',
        CANCELLED: '已取消',
        PROCESSING: '处理中',
        PENDING_ACCEPTANCE: '待验收',
        REJECTED: '已驳回',
        CLOSED: '已关闭'
    };

    const roleLabels = {
        ADMIN: '系统管理员',
        INSPECTOR: '巡检人员',
        HANDLER: '处置人员'
    };

    function byId(id) {
        return document.getElementById(id);
    }

    function setText(id, value) {
        byId(id).textContent = value;
    }

    function showAlert(message) {
        const alert = byId('dashboardAlert');
        alert.hidden = false;
        alert.textContent = message;
    }

    function getPageRecords(result) {
        if (!result || result.code !== 200 || !result.data) {
            return [];
        }
        return Array.isArray(result.data.records) ? result.data.records : [];
    }

    function getPageTotal(result) {
        if (!result || result.code !== 200 || !result.data) {
            return 0;
        }
        return typeof result.data.total === 'number' ? result.data.total : getPageRecords(result).length;
    }

    function labelOf(value) {
        return statusLabels[value] || value || '未知';
    }

    function renderTodos(orders) {
        const todoList = byId('todoList');
        const activeOrders = orders.filter(function (order) {
            return order.status !== 'CLOSED';
        }).slice(0, 5);

        if (activeOrders.length === 0) {
            todoList.innerHTML = '<article class="home-empty">暂无待处理隐患工单</article>';
            return;
        }

        todoList.innerHTML = '';
        activeOrders.forEach(function (order) {
            const row = document.createElement('article');
            row.className = 'home-todo-row';

            const main = document.createElement('div');
            const title = document.createElement('strong');
            title.textContent = order.orderNo || ('工单 ID ' + order.id);
            const desc = document.createElement('span');
            desc.textContent = (order.facilityName || '未命名设施') + ' / ' + (order.riskType || '未知隐患');
            main.appendChild(title);
            main.appendChild(desc);

            const badge = document.createElement('span');
            badge.className = 'home-status-badge';
            badge.textContent = labelOf(order.status);

            row.appendChild(main);
            row.appendChild(badge);
            todoList.appendChild(row);
        });
    }

    async function requestJson(url) {
        try {
            const response = await fetch(contextPath + url);
            return WaterInspection.parseJsonResponse(response);
        } catch (error) {
            return {code: 500, message: '网络或服务异常，请稍后重试', data: null};
        }
    }

    async function loadCurrentUser() {
        const result = await requestJson('/api/auth/current');
        if (result.code === 200 && result.data) {
            setText('userName', result.data.realName || result.data.username || '当前用户');
            setText('userRole', roleLabels[result.data.role] || result.data.role || '已登录');
            WaterInspection.applyRoleVisibility(result.data);
            return;
        }
        setText('userRole', '未登录');
        showAlert(result.message || '登录状态读取失败，请重新登录。');
    }

    async function loadDashboardData() {
        const results = await Promise.all([
            requestJson('/api/tasks?pageSize=10'),
            requestJson('/api/records?pageSize=10'),
            requestJson('/api/work-orders?pageSize=20')
        ]);

        const taskResult = results[0];
        const recordResult = results[1];
        const orderResult = results[2];
        const tasks = getPageRecords(taskResult);
        const orders = getPageRecords(orderResult);
        const activeOrders = orders.filter(function (order) {
            return order.status !== 'CLOSED';
        });

        setText('taskTotal', String(getPageTotal(taskResult)));
        setText('recordTotal', String(getPageTotal(recordResult)));
        setText('orderTotal', String(getPageTotal(orderResult)));
        setText('openOrderTotal', String(activeOrders.length));
        setText('taskSummary', '最近加载 ' + tasks.length + ' 条任务');
        setText('recordSummary', '最近加载 ' + getPageRecords(recordResult).length + ' 条记录');
        setText('orderSummary', '最近加载 ' + orders.length + ' 条工单');
        renderTodos(orders);

        const failed = results.filter(function (result) {
            return !result || result.code !== 200;
        });
        if (failed.length > 0) {
            showAlert('部分概览数据读取失败：' + (failed[0].message || '请检查登录状态或后端接口。'));
        }
    }

    byId('logoutBtn').addEventListener('click', async function () {
        const response = await fetch(contextPath + '/api/auth/logout', {method: 'POST'});
        await WaterInspection.parseJsonResponse(response);
        window.location.href = contextPath + '/pages/login.jsp';
    });

    loadCurrentUser();
    loadDashboardData();
</script>
</body>
</html>
