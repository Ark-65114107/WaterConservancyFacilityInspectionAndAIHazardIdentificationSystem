<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>控制台 - 水利设施巡检工单管理平台</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/app.css?v=20260711-hidden">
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
            <a class="home-nav-item active" data-role-only="ADMIN,INSPECTOR,HANDLER" href="${pageContext.request.contextPath}/pages/dashboard.jsp">
                <span>控制台</span>
            </a>
            <a class="home-nav-item" data-role-only="ADMIN,INSPECTOR" href="${pageContext.request.contextPath}/pages/tasks.jsp" hidden>
                <span>巡检任务</span>
            </a>
            <a class="home-nav-item" data-role-only="ADMIN,INSPECTOR" href="${pageContext.request.contextPath}/pages/records.jsp" hidden>
                <span>巡检记录</span>
            </a>
            <a class="home-nav-item" data-role-only="ADMIN,HANDLER" href="${pageContext.request.contextPath}/pages/work-orders.jsp" hidden>
                <span>隐患工单</span>
            </a>
            <a class="home-nav-item" data-role-only="ADMIN" data-admin-only href="${pageContext.request.contextPath}/pages/users.jsp" hidden>
                <span>用户管理</span>
            </a>
            <a class="home-nav-item" data-role-only="ADMIN" data-admin-only href="${pageContext.request.contextPath}/pages/facility-types.jsp" hidden>
                <span>设施类型</span>
            </a>
            <a class="home-nav-item" data-role-only="ADMIN" data-admin-only href="${pageContext.request.contextPath}/pages/locations.jsp" hidden>
                <span>巡检地点</span>
            </a>
            <a class="home-nav-item" data-role-only="ADMIN" data-admin-only href="${pageContext.request.contextPath}/pages/risk-types.jsp" hidden>
                <span>隐患类型</span>
            </a>
        </nav>

        <div class="home-sidebar-account">
            <div class="home-account-meta">
                <span id="currentRole" data-current-user-role>加载中</span>
                <strong id="currentUser" data-current-user-name>当前用户</strong>
            </div>
            <button class="home-logout-button" type="button" data-logout-button>退出登录</button>
        </div>
    </aside>

    <main class="home-main dashboard-main">
        <header class="home-topbar dashboard-topbar">
            <div>
                <p class="home-kicker">Dashboard</p>
                <h1>控制台 / 工作台</h1>
                <p class="dashboard-greeting" id="dashboardGreeting">正在读取当前工作状态</p>
            </div>
            <div class="dashboard-runtime" aria-label="系统状态">
                <span id="dashboardDate">--</span>
                <strong id="dashboardStatus">运行状态读取中</strong>
            </div>
        </header>

        <section id="dashboardAlert" class="home-alert" hidden></section>

        <section class="dashboard-metric-grid" aria-label="关键业务数据">
            <article class="dashboard-metric-card">
                <span>待领取巡检任务</span>
                <strong id="metricPendingAccept">--</strong>
                <small>分派后等待确认</small>
            </article>
            <article class="dashboard-metric-card">
                <span>今日待巡检任务</span>
                <strong id="metricTodayInspection">--</strong>
                <small>今日需打卡或提交</small>
            </article>
            <article class="dashboard-metric-card">
                <span>待复核 AI 结果</span>
                <strong id="metricPendingAi">--</strong>
                <small>待人工确认隐患</small>
            </article>
            <article class="dashboard-metric-card">
                <span>待处理隐患工单</span>
                <strong id="metricPendingOrders">--</strong>
                <small>待分派或待处置</small>
            </article>
            <article class="dashboard-metric-card">
                <span>整改中工单</span>
                <strong id="metricProcessingOrders">--</strong>
                <small>处置人员正在处理</small>
            </article>
            <article class="dashboard-metric-card">
                <span>待验收工单</span>
                <strong id="metricPendingAcceptance">--</strong>
                <small>整改结果待确认</small>
            </article>
        </section>

        <section class="dashboard-layout">
            <article class="dashboard-panel dashboard-todo-panel">
                <div class="dashboard-panel-header">
                    <div>
                        <h2>待办工作</h2>
                        <p id="todoScope">按当前角色展示最需要处理的事项</p>
                    </div>
                    <a id="todoMoreLink" href="${pageContext.request.contextPath}/pages/tasks.jsp">查看全部</a>
                </div>
                <div id="todoList" class="dashboard-list" aria-live="polite">
                    <article class="dashboard-row skeleton"></article>
                    <article class="dashboard-row skeleton"></article>
                    <article class="dashboard-row skeleton"></article>
                </div>
            </article>

            <aside class="dashboard-side">
                <article class="dashboard-panel">
                    <div class="dashboard-panel-header">
                        <div>
                            <h2>快捷操作</h2>
                            <p>围绕当前未完成工作</p>
                        </div>
                    </div>
                    <div id="quickActions" class="dashboard-action-grid"></div>
                </article>

                <article class="dashboard-panel">
                    <div class="dashboard-panel-header">
                        <div>
                            <h2>最近动态</h2>
                            <p>巡检记录、AI 识别与工单流转</p>
                        </div>
                    </div>
                    <div id="activityList" class="dashboard-activity-list" aria-live="polite">
                        <article class="dashboard-activity skeleton"></article>
                        <article class="dashboard-activity skeleton"></article>
                        <article class="dashboard-activity skeleton"></article>
                    </div>
                </article>
            </aside>
        </section>
    </main>
</div>

<script src="${pageContext.request.contextPath}/assets/js/app.js?v=20260711-menu3"></script>
<script>
    const contextPath = '${pageContext.request.contextPath}';
    WaterInspection.contextPath = contextPath;

    const roleLabels = {
        ADMIN: '系统管理员',
        INSPECTOR: '巡检人员',
        HANDLER: '处置人员'
    };

    const todoScopes = {
        ADMIN: '待派发任务、待复核隐患、待验收工单',
        INSPECTOR: '待领取任务、待打卡任务、待提交记录任务',
        HANDLER: '待处理工单、整改中工单'
    };

    const quickActionMap = {
        ADMIN: [
            {text: '创建巡检任务', href: '/pages/tasks.jsp'},
            {text: '派发任务', href: '/pages/tasks.jsp?status=PENDING_ASSIGN'},
            {text: '查看待复核', href: '/pages/records.jsp'},
            {text: '查看待验收', href: '/pages/work-orders.jsp?status=PENDING_ACCEPTANCE'}
        ],
        INSPECTOR: [
            {text: '领取任务', href: '/pages/tasks.jsp?status=PENDING_ACCEPT'},
            {text: '提交巡检记录', href: '/pages/tasks.jsp?status=CHECKED_IN'},
            {text: '查看我的任务', href: '/pages/tasks.jsp'}
        ],
        HANDLER: [
            {text: '查看待处理工单', href: '/pages/work-orders.jsp?status=PROCESSING'},
            {text: '提交整改结果', href: '/pages/work-orders.jsp?status=PROCESSING'}
        ]
    };

    function byId(id) {
        return document.getElementById(id);
    }

    function escapeHtml(value) {
        return String(value == null ? '' : value)
            .replace(/&/g, '&amp;')
            .replace(/</g, '&lt;')
            .replace(/>/g, '&gt;')
            .replace(/"/g, '&quot;')
            .replace(/'/g, '&#39;');
    }

    function showAlert(message) {
        const alert = byId('dashboardAlert');
        alert.hidden = false;
        alert.textContent = message;
    }

    async function requestJson(url) {
        try {
            const response = await fetch(contextPath + url);
            return WaterInspection.parseJsonResponse(response);
        } catch (error) {
            return {code: 500, message: '网络或服务异常，请稍后重试', data: null};
        }
    }

    function metric(id, value) {
        byId(id).textContent = String(value == null ? 0 : value);
    }

    function renderSummary(summary) {
        metric('metricPendingAccept', summary.pendingAcceptTasks);
        metric('metricTodayInspection', summary.todayInspectionTasks);
        metric('metricPendingAi', summary.pendingAiReviews);
        metric('metricPendingOrders', summary.pendingWorkOrders);
        metric('metricProcessingOrders', summary.processingWorkOrders);
        metric('metricPendingAcceptance', summary.pendingAcceptanceWorkOrders);
        byId('dashboardDate').textContent = summary.currentDate || '--';
        byId('dashboardStatus').textContent = summary.systemStatus || '运行中';
    }

    function statusClass(value) {
        return 'status-' + String(value || 'unknown').toLowerCase().replace(/_/g, '-');
    }

    function buildUrl(url) {
        return contextPath + (url || '/pages/dashboard.jsp');
    }

    function renderTodos(todos) {
        const list = byId('todoList');
        if (!Array.isArray(todos) || todos.length === 0) {
            list.innerHTML = '<article class="dashboard-empty"><strong>暂无待办工作</strong><span>当前角色没有需要立即处理的事项。</span></article>';
            return;
        }

        list.innerHTML = todos.map(function (todo) {
            return '<article class="dashboard-row">'
                + '<div class="dashboard-row-main">'
                + '<div class="dashboard-row-title">'
                + '<strong>' + escapeHtml(todo.title) + '</strong>'
                + '<span class="task-status-badge ' + statusClass(todo.status) + '">' + escapeHtml(todo.statusText) + '</span>'
                + '</div>'
                + '<p>' + escapeHtml(todo.description) + '</p>'
                + '<div class="dashboard-row-meta">'
                + '<span>' + escapeHtml(todo.source) + '</span>'
                + '<span>' + escapeHtml(todo.timeText) + '</span>'
                + '</div>'
                + '</div>'
                + '<a class="dashboard-row-action" href="' + buildUrl(todo.url) + '">' + escapeHtml(todo.actionText || '查看') + '</a>'
                + '</article>';
        }).join('');
    }

    function renderActivities(activities) {
        const list = byId('activityList');
        if (!Array.isArray(activities) || activities.length === 0) {
            list.innerHTML = '<article class="dashboard-empty compact"><strong>暂无最近动态</strong><span>有巡检记录、AI 识别或工单流转后会在这里显示。</span></article>';
            return;
        }

        list.innerHTML = activities.map(function (activity) {
            return '<a class="dashboard-activity" href="' + buildUrl(activity.url) + '">'
                + '<div>'
                + '<strong>' + escapeHtml(activity.title) + '</strong>'
                + '<span>' + escapeHtml(activity.description) + '</span>'
                + '</div>'
                + '<p><span class="task-status-badge ' + statusClass(activity.status) + '">' + escapeHtml(activity.statusText) + '</span>'
                + '<time>' + escapeHtml(activity.timeText) + '</time></p>'
                + '</a>';
        }).join('');
    }

    function renderQuickActions(user) {
        const actions = quickActionMap[user && user.role] || [];
        byId('quickActions').innerHTML = actions.map(function (action) {
            return '<a class="dashboard-action" href="' + buildUrl(action.href) + '">' + escapeHtml(action.text) + '</a>';
        }).join('');
    }

    async function loadCurrentUser() {
        const result = await requestJson('/api/auth/current');
        if (result.code === 200 && result.data) {
            WaterInspection.renderCurrentUser(result.data);
            WaterInspection.applyRoleVisibility(result.data);
            const name = result.data.realName || result.data.username || '当前用户';
            const role = roleLabels[result.data.role] || result.data.role || '已登录';
            byId('dashboardGreeting').textContent = name + '，' + role + '工作台已就绪';
            byId('todoScope').textContent = todoScopes[result.data.role] || '按当前角色展示未完成事项';
            byId('todoMoreLink').href = contextPath + (result.data.role === 'HANDLER' ? '/pages/work-orders.jsp' : '/pages/tasks.jsp');
            renderQuickActions(result.data);
            return result.data;
        }
        WaterInspection.renderCurrentUserFallback('登录状态未知');
        renderQuickActions(null);
        showAlert(result.message || '登录状态读取失败，请重新登录。');
        return null;
    }

    async function loadDashboard() {
        const results = await Promise.all([
            requestJson('/api/dashboard/summary'),
            requestJson('/api/dashboard/todos'),
            requestJson('/api/dashboard/activities')
        ]);

        if (results[0].code === 200 && results[0].data) {
            renderSummary(results[0].data);
        } else {
            showAlert(results[0].message || '关键数据读取失败。');
        }

        if (results[1].code === 200) {
            renderTodos(results[1].data || []);
        } else {
            renderTodos([]);
            showAlert(results[1].message || '待办工作读取失败。');
        }

        if (results[2].code === 200) {
            renderActivities(results[2].data || []);
        } else {
            renderActivities([]);
            showAlert(results[2].message || '最近动态读取失败。');
        }
    }

    WaterInspection.bindLogout();
    loadCurrentUser().then(function () {
        loadDashboard();
    });
</script>
</body>
</html>
