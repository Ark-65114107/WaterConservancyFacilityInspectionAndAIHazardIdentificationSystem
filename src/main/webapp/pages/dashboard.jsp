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

        <div class="home-sidebar-account">
            <div class="home-account-meta">
                <span id="currentRole" data-current-user-role>加载中</span>
                <strong id="currentUser" data-current-user-name>当前用户</strong>
            </div>
            <button class="home-logout-button" type="button" data-logout-button>退出登录</button>
        </div>
    </aside>

    <main class="home-main">
        <header class="home-topbar">
            <div>
                <p class="home-kicker">Inspection Console</p>
                <h1>控制台</h1>
            </div>
        </header>

        <section id="dashboardAlert" class="home-alert" hidden></section>

        <section class="home-panel home-dashboard-panel">
            <div class="home-panel-header">
                <div>
                    <h2>待办工单</h2>
                </div>
                <a href="${pageContext.request.contextPath}/pages/work-orders.jsp">查看全部</a>
            </div>
            <div id="todoList" class="home-todo-list">
                <article class="home-todo-row skeleton"></article>
                <article class="home-todo-row skeleton"></article>
                <article class="home-todo-row skeleton"></article>
            </div>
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
            WaterInspection.renderCurrentUser(result.data);
            WaterInspection.applyRoleVisibility(result.data);
            return;
        }
        WaterInspection.renderCurrentUserFallback('登录状态未知');
        showAlert(result.message || '登录状态读取失败，请重新登录。');
    }

    async function loadDashboardData() {
        const orderResult = await requestJson('/api/work-orders?pageSize=20');
        const orders = getPageRecords(orderResult);
        renderTodos(orders);

        if (!orderResult || orderResult.code !== 200) {
            showAlert(orderResult.message || '待办工单读取失败，请检查登录状态或后端接口。');
        }
    }

    WaterInspection.bindLogout();
    loadCurrentUser();
    loadDashboardData();
</script>
</body>
</html>
