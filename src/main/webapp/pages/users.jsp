<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>用户管理 - 水利设施巡检平台</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/app.css?v=20260711-hidden">
</head>
<body class="home-body">
<div class="home-shell task-admin-shell">
    <aside class="home-sidebar" aria-label="系统导航">
        <div class="home-brand">
            <span class="home-brand-mark">水</span>
            <div>
                <strong>水利巡检平台</strong>
                <small>Inspection Console</small>
            </div>
        </div>
        <nav class="home-nav">
            <a class="home-nav-item" data-role-only="ADMIN,INSPECTOR,HANDLER" href="${pageContext.request.contextPath}/pages/dashboard.jsp"><span>控制台</span></a>
            <a class="home-nav-item" data-role-only="ADMIN,INSPECTOR" href="${pageContext.request.contextPath}/pages/tasks.jsp" hidden><span>巡检任务</span></a>
            <a class="home-nav-item" data-role-only="ADMIN,INSPECTOR" href="${pageContext.request.contextPath}/pages/records.jsp" hidden><span>巡检记录</span></a>
            <a class="home-nav-item" data-role-only="ADMIN,HANDLER" href="${pageContext.request.contextPath}/pages/work-orders.jsp" hidden><span>隐患工单</span></a>
            <a class="home-nav-item active" data-role-only="ADMIN" data-admin-only href="${pageContext.request.contextPath}/pages/users.jsp" hidden><span>用户管理</span></a>
            <a class="home-nav-item" data-role-only="ADMIN" data-admin-only href="${pageContext.request.contextPath}/pages/facility-types.jsp" hidden><span>设施类型</span></a>
            <a class="home-nav-item" data-role-only="ADMIN" data-admin-only href="${pageContext.request.contextPath}/pages/locations.jsp" hidden><span>巡检地点</span></a>
            <a class="home-nav-item" data-role-only="ADMIN" data-admin-only href="${pageContext.request.contextPath}/pages/risk-types.jsp" hidden><span>隐患类型</span></a>
        </nav>
        <div class="home-sidebar-account">
            <div class="home-account-meta">
                <span id="currentRole" data-current-user-role>加载中</span>
                <strong id="currentUser" data-current-user-name>当前用户</strong>
            </div>
            <button class="home-logout-button" type="button" data-logout-button>退出登录</button>
        </div>
    </aside>

    <main class="task-admin-main">
        <header class="task-admin-header">
            <div>
                <p class="home-kicker">User Management</p>
                <h1>用户管理</h1>
                <p>维护系统用户账号、角色和启停状态。停用账号不再允许登录，历史业务数据继续保留。</p>
            </div>
        </header>

        <section id="userAlert" class="task-alert" hidden></section>

        <section class="task-table-panel">
            <div class="task-panel-toolbar">
                <div>
                    <h2>用户列表</h2>
                    <p>可按账号、姓名、角色和状态筛选用户。</p>
                </div>
                <div class="task-toolbar-actions">
                    <button id="createUserBtn" class="task-primary-btn" type="button">新增用户</button>
                    <button id="refreshUserBtn" class="task-secondary-btn" type="button">刷新</button>
                </div>
            </div>

            <form id="filterForm" class="task-filter-bar">
                <label>
                    <span>账号或姓名</span>
                    <input id="filterKeyword" name="keyword" placeholder="输入账号或姓名">
                </label>
                <label>
                    <span>角色</span>
                    <select id="filterRole" name="role">
                        <option value="">全部角色</option>
                        <option value="ADMIN">系统管理员</option>
                        <option value="INSPECTOR">巡检人员</option>
                        <option value="HANDLER">处置人员</option>
                    </select>
                </label>
                <label>
                    <span>状态</span>
                    <select id="filterStatus" name="status">
                        <option value="">全部状态</option>
                        <option value="ENABLED">启用</option>
                        <option value="DISABLED">停用</option>
                    </select>
                </label>
                <button class="task-secondary-btn" type="submit">查询</button>
                <button id="resetFilterBtn" class="task-ghost-btn" type="button">重置</button>
            </form>

            <div class="task-table-wrap">
                <table class="task-data-table">
                    <thead>
                    <tr>
                        <th>账号</th>
                        <th>姓名</th>
                        <th>角色</th>
                        <th>电话</th>
                        <th>状态</th>
                        <th>更新时间</th>
                        <th>操作</th>
                    </tr>
                    </thead>
                    <tbody id="userTableBody">
                    <tr><td colspan="7" class="task-table-empty">正在加载用户数据</td></tr>
                    </tbody>
                </table>
            </div>
            <div id="userPagination" class="list-pagination"></div>
        </section>
    </main>
</div>

<div id="userModal" class="task-modal" hidden>
    <div class="task-modal-backdrop" data-close-modal></div>
    <section class="task-modal-panel" role="dialog" aria-modal="true" aria-labelledby="userModalTitle">
        <header class="task-modal-header">
            <div>
                <h2 id="userModalTitle">新增用户</h2>
                <p id="userModalHint">填写账号、初始密码、姓名和角色后创建用户。</p>
            </div>
            <button class="task-icon-btn" type="button" data-close-modal>关闭</button>
        </header>
        <form id="userForm" class="task-modal-form">
            <input id="userId" name="id" type="hidden">
            <div class="task-form-grid">
                <label>
                    <span>账号</span>
                    <input id="username" name="username" required>
                </label>
                <label id="passwordRow">
                    <span>初始密码</span>
                    <input id="password" name="password" type="password" required>
                </label>
                <label>
                    <span>姓名</span>
                    <input id="realName" name="realName" required>
                </label>
                <label>
                    <span>角色</span>
                    <select id="role" name="role" required>
                        <option value="">请选择</option>
                        <option value="ADMIN">系统管理员</option>
                        <option value="INSPECTOR">巡检人员</option>
                        <option value="HANDLER">处置人员</option>
                    </select>
                </label>
                <label>
                    <span>电话</span>
                    <input id="phone" name="phone">
                </label>
                <label>
                    <span>状态</span>
                    <input id="statusView" disabled>
                </label>
            </div>
            <p id="userMessage" class="task-form-message"></p>
            <footer class="task-modal-footer">
                <button class="task-ghost-btn" type="button" data-close-modal>取消</button>
                <button id="userSubmitBtn" class="task-primary-btn" type="submit">保存</button>
            </footer>
        </form>
    </section>
</div>

<script src="${pageContext.request.contextPath}/assets/js/app.js?v=20260711-menu3"></script>
<script>
    const contextPath = '${pageContext.request.contextPath}';
    WaterInspection.contextPath = contextPath;

    const roleLabels = {ADMIN: '系统管理员', INSPECTOR: '巡检人员', HANDLER: '处置人员'};
    const statusLabels = {ENABLED: '启用', DISABLED: '停用'};
    let userCache = [];
    let pageState = {page: 1, pageSize: 10, total: 0, totalPages: 0};

    function byId(id) {
        return document.getElementById(id);
    }

    function requestJson(url, options) {
        return fetch(contextPath + url, options).then(function (response) {
            return WaterInspection.parseJsonResponse(response);
        }).catch(function () {
            return {code: 500, message: '网络或服务异常，请稍后重试', data: null};
        });
    }

    function postUrlEncoded(url, data) {
        return requestJson(url, {
            method: 'POST',
            headers: {'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8'},
            body: new URLSearchParams(data)
        });
    }

    function setAlert(message, type) {
        const alert = byId('userAlert');
        alert.hidden = false;
        alert.className = 'task-alert ' + (type || 'info');
        alert.textContent = message;
    }

    function clearAlert() {
        byId('userAlert').hidden = true;
    }

    function formatDateTime(value) {
        return value ? String(value).replace('T', ' ') : '-';
    }

    function buildQuery() {
        const params = new URLSearchParams();
        params.set('page', String(pageState.page));
        params.set('pageSize', String(pageState.pageSize));
        ['Keyword', 'Role', 'Status'].forEach(function (name) {
            const field = byId('filter' + name);
            if (field.value.trim()) {
                params.set(field.name, field.value.trim());
            }
        });
        return params.toString();
    }

    function createActionButton(text, className, handler) {
        const button = document.createElement('button');
        button.type = 'button';
        button.className = className;
        button.textContent = text;
        button.addEventListener('click', handler);
        return button;
    }

    function renderUsers(users) {
        const tbody = byId('userTableBody');
        tbody.innerHTML = '';
        if (!users.length) {
            tbody.innerHTML = '<tr><td colspan="7" class="task-table-empty">暂无用户数据</td></tr>';
            return;
        }
        users.forEach(function (user) {
            const row = document.createElement('tr');
            ['username', 'realName'].forEach(function (name) {
                const cell = document.createElement('td');
                cell.textContent = user[name] || '-';
                row.appendChild(cell);
            });
            const roleCell = document.createElement('td');
            roleCell.textContent = roleLabels[user.role] || user.role || '-';
            row.appendChild(roleCell);
            const phoneCell = document.createElement('td');
            phoneCell.textContent = user.phone || '-';
            row.appendChild(phoneCell);
            const statusCell = document.createElement('td');
            const badge = document.createElement('span');
            badge.className = 'task-status-badge status-' + String(user.status || '').toLowerCase();
            badge.textContent = statusLabels[user.status] || user.status || '-';
            statusCell.appendChild(badge);
            row.appendChild(statusCell);
            const updatedCell = document.createElement('td');
            updatedCell.textContent = formatDateTime(user.updatedAt);
            row.appendChild(updatedCell);
            const actionCell = document.createElement('td');
            const actions = document.createElement('div');
            actions.className = 'task-row-actions';
            actions.appendChild(createActionButton('编辑', 'task-link-btn', function () {
                openEditModal(user.id);
            }));
            actions.appendChild(createActionButton(user.status === 'ENABLED' ? '停用' : '启用', 'task-link-btn', function () {
                changeStatus(user);
            }));
            actions.appendChild(createActionButton('重置密码', 'task-danger-btn', function () {
                resetPassword(user);
            }));
            actionCell.appendChild(actions);
            row.appendChild(actionCell);
            tbody.appendChild(row);
        });
    }

    function loadCurrentUser() {
        return requestJson('/api/auth/current').then(function (result) {
            if (result.code === 200 && result.data) {
                WaterInspection.renderCurrentUser(result.data);
                WaterInspection.applyRoleVisibility(result.data);
                if (!WaterInspection.isAdmin(result.data)) {
                    WaterInspection.showForbiddenPage('当前用户无权限访问用户管理页面。');
                    return null;
                }
                return result.data;
            }
            WaterInspection.renderCurrentUserFallback('登录状态未知');
            return null;
        });
    }

    function loadUsers() {
        clearAlert();
        byId('userTableBody').innerHTML = '<tr><td colspan="7" class="task-table-empty">正在加载用户数据</td></tr>';
        return requestJson('/api/users?' + buildQuery()).then(function (result) {
            if (result.code !== 200) {
                userCache = [];
                renderUsers([]);
                WaterInspection.renderPagination(byId('userPagination'), pageState, onPageChange);
                setAlert(result.message || '用户列表加载失败', 'error');
                return;
            }
            const pageData = WaterInspection.normalizePageData(result.data);
            if (pageData.page > 1 && pageData.total > 0 && pageData.list.length === 0) {
                pageState.page = pageData.page - 1;
                return loadUsers();
            }
            pageState = {
                page: pageData.page,
                pageSize: pageData.pageSize,
                total: pageData.total,
                totalPages: pageData.totalPages
            };
            userCache = pageData.list;
            renderUsers(userCache);
            WaterInspection.renderPagination(byId('userPagination'), pageState, onPageChange);
        });
    }

    function onPageChange(page, pageSize) {
        pageState.page = page;
        pageState.pageSize = pageSize;
        loadUsers();
    }

    function resetForm() {
        byId('userForm').reset();
        byId('userId').value = '';
        byId('statusView').value = '';
        byId('userMessage').textContent = '';
        byId('passwordRow').hidden = false;
        byId('password').disabled = false;
        byId('password').required = true;
    }

    function openCreateModal() {
        resetForm();
        byId('userModalTitle').textContent = '新增用户';
        byId('userModalHint').textContent = '填写账号、初始密码、姓名和角色后创建用户。';
        byId('userSubmitBtn').textContent = '创建用户';
        byId('userModal').hidden = false;
    }

    function openEditModal(id) {
        resetForm();
        byId('userModalTitle').textContent = '编辑用户';
        byId('userModalHint').textContent = '编辑账号、姓名、角色和电话，密码请使用重置功能。';
        byId('passwordRow').hidden = true;
        byId('password').disabled = true;
        byId('password').required = false;
        byId('userSubmitBtn').textContent = '保存修改';
        byId('userModal').hidden = false;
        requestJson('/api/users/detail?id=' + encodeURIComponent(id)).then(function (result) {
            if (result.code !== 200) {
                byId('userMessage').textContent = result.message || '用户详情加载失败';
                return;
            }
            const user = result.data;
            byId('userId').value = user.id || '';
            byId('username').value = user.username || '';
            byId('realName').value = user.realName || '';
            byId('role').value = user.role || '';
            byId('phone').value = user.phone || '';
            byId('statusView').value = statusLabels[user.status] || user.status || '';
        });
    }

    function closeModal() {
        byId('userModal').hidden = true;
    }

    function changeStatus(user) {
        const enabling = user.status !== 'ENABLED';
        if (!window.confirm('确认' + (enabling ? '启用' : '停用') + '用户 ' + user.username + ' 吗？')) {
            return;
        }
        postUrlEncoded('/api/users/' + (enabling ? 'enable' : 'disable'), {id: user.id}).then(function (result) {
            if (result.code !== 200) {
                setAlert(result.message || '状态更新失败', 'error');
                return;
            }
            setAlert(result.message || '状态已更新', 'success');
            loadUsers();
        });
    }

    function resetPassword(user) {
        if (!window.confirm('确认将用户 ' + user.username + ' 的密码重置为默认密码吗？')) {
            return;
        }
        postUrlEncoded('/api/users/reset-password', {id: user.id}).then(function (result) {
            if (result.code !== 200) {
                setAlert(result.message || '密码重置失败', 'error');
                return;
            }
            setAlert(result.message || '密码已重置', 'success');
        });
    }

    byId('createUserBtn').addEventListener('click', openCreateModal);
    byId('refreshUserBtn').addEventListener('click', loadUsers);
    byId('resetFilterBtn').addEventListener('click', function () {
        byId('filterForm').reset();
        pageState.page = 1;
        loadUsers();
    });
    byId('filterForm').addEventListener('submit', function (event) {
        event.preventDefault();
        pageState.page = 1;
        loadUsers();
    });
    Array.prototype.forEach.call(document.querySelectorAll('[data-close-modal]'), function (element) {
        element.addEventListener('click', closeModal);
    });

    byId('userForm').addEventListener('submit', function (event) {
        event.preventDefault();
        const button = byId('userSubmitBtn');
        if (button.disabled) {
            return;
        }
        button.disabled = true;
        byId('userMessage').textContent = '';
        const id = byId('userId').value;
        const url = id ? '/api/users/update' : '/api/users/create';
        postUrlEncoded(url, new FormData(event.target)).then(function (result) {
            byId('userMessage').textContent = result.message || (result.code === 200 ? '保存成功' : '保存失败');
            if (result.code === 200) {
                closeModal();
                setAlert(result.message || '保存成功', 'success');
                loadUsers();
            }
        }).finally(function () {
            button.disabled = false;
        });
    });

    WaterInspection.bindLogout();
    loadCurrentUser().then(function (user) {
        if (user) {
            loadUsers();
        }
    });
</script>
</body>
</html>
