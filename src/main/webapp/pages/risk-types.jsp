<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>隐患类型 - 水利设施巡检平台</title>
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
            <a class="home-nav-item" data-role-only="ADMIN" data-admin-only href="${pageContext.request.contextPath}/pages/users.jsp" hidden><span>用户管理</span></a>
            <a class="home-nav-item" data-role-only="ADMIN" data-admin-only href="${pageContext.request.contextPath}/pages/facility-types.jsp" hidden><span>设施类型</span></a>
            <a class="home-nav-item" data-role-only="ADMIN" data-admin-only href="${pageContext.request.contextPath}/pages/locations.jsp" hidden><span>巡检地点</span></a>
            <a class="home-nav-item active" data-role-only="ADMIN" data-admin-only href="${pageContext.request.contextPath}/pages/risk-types.jsp" hidden><span>隐患类型</span></a>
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
                <p class="home-kicker">Risk Type</p>
                <h1>隐患类型</h1>
                <p>维护隐患类型字典。系统不做物理删除，停用后不再用于新业务选择，历史数据继续保留。</p>
            </div>
        </header>

        <section id="typeAlert" class="task-alert" hidden></section>

        <section class="task-table-panel">
            <div class="task-panel-toolbar">
                <div>
                    <h2>隐患类型列表</h2>
                    <p>可按编码、名称和启停状态筛选隐患类型。</p>
                </div>
                <div class="task-toolbar-actions">
                    <button id="createTypeBtn" class="task-primary-btn" type="button">新增隐患类型</button>
                    <button id="refreshTypeBtn" class="task-secondary-btn" type="button">刷新</button>
                </div>
            </div>

            <form id="filterForm" class="task-filter-bar">
                <label>
                    <span>编码或名称</span>
                    <input id="filterKeyword" name="keyword" placeholder="输入编码或名称">
                </label>
                <label>
                    <span>状态</span>
                    <select id="filterEnabled" name="enabled">
                        <option value="">全部状态</option>
                        <option value="1">启用</option>
                        <option value="0">停用</option>
                    </select>
                </label>
                <button class="task-secondary-btn" type="submit">查询</button>
                <button id="resetFilterBtn" class="task-ghost-btn" type="button">重置</button>
            </form>

            <div class="task-table-wrap">
                <table class="task-data-table">
                    <thead>
                    <tr>
                        <th>类型编码</th>
                        <th>类型名称</th>
                        <th>排序</th>
                        <th>状态</th>
                        <th>说明</th>
                        <th>操作</th>
                    </tr>
                    </thead>
                    <tbody id="typeTableBody">
                    <tr><td colspan="6" class="task-table-empty">正在加载隐患类型数据</td></tr>
                    </tbody>
                </table>
            </div>
            <div id="typePagination" class="list-pagination"></div>
        </section>
    </main>
</div>

<div id="typeModal" class="task-modal" hidden>
    <div class="task-modal-backdrop" data-close-modal></div>
    <section class="task-modal-panel" role="dialog" aria-modal="true" aria-labelledby="typeModalTitle">
        <header class="task-modal-header">
            <div>
                <h2 id="typeModalTitle">新增隐患类型</h2>
                <p id="typeModalHint">填写唯一编码、名称和排序后创建隐患类型。</p>
            </div>
            <button class="task-icon-btn" type="button" data-close-modal>关闭</button>
        </header>
        <form id="typeForm" class="task-modal-form">
            <div class="task-form-grid">
                <label>
                    <span>类型编码</span>
                    <input id="typeCode" name="typeCode" required placeholder="例如 CRACK">
                </label>
                <label>
                    <span>类型名称</span>
                    <input id="typeName" name="typeName" required>
                </label>
                <label>
                    <span>排序</span>
                    <input id="sortOrder" name="sortOrder" type="number" value="0">
                </label>
                <label>
                    <span>状态</span>
                    <select id="enabled" name="enabled">
                        <option value="1">启用</option>
                        <option value="0">停用</option>
                    </select>
                </label>
                <label class="task-form-full">
                    <span>说明</span>
                    <textarea id="description" name="description" maxlength="255"></textarea>
                </label>
            </div>
            <p id="typeMessage" class="task-form-message"></p>
            <footer class="task-modal-footer">
                <button class="task-ghost-btn" type="button" data-close-modal>取消</button>
                <button id="typeSubmitBtn" class="task-primary-btn" type="submit">保存</button>
            </footer>
        </form>
    </section>
</div>

<script src="${pageContext.request.contextPath}/assets/js/app.js?v=20260711-menu3"></script>
<script>
    const contextPath = '${pageContext.request.contextPath}';
    WaterInspection.contextPath = contextPath;
    let pageState = {page: 1, pageSize: 10, total: 0, totalPages: 0};

    const roleLabels = {ADMIN: '系统管理员', INSPECTOR: '巡检人员', HANDLER: '处置人员'};
    const reservedRiskTypes = {NORMAL: true, OTHER: true};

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
        const alert = byId('typeAlert');
        alert.hidden = false;
        alert.className = 'task-alert ' + (type || 'info');
        alert.textContent = message;
    }

    function clearAlert() {
        byId('typeAlert').hidden = true;
    }

    function buildQuery() {
        const params = new URLSearchParams();
        params.set('page', String(pageState.page));
        params.set('pageSize', String(pageState.pageSize));
        ['Keyword', 'Enabled'].forEach(function (name) {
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

    function renderTypes(types) {
        const tbody = byId('typeTableBody');
        tbody.innerHTML = '';
        if (!types.length) {
            tbody.innerHTML = '<tr><td colspan="6" class="task-table-empty">暂无隐患类型数据</td></tr>';
            return;
        }
        types.forEach(function (type) {
            const row = document.createElement('tr');
            ['typeCode', 'typeName', 'sortOrder'].forEach(function (name) {
                const cell = document.createElement('td');
                cell.textContent = type[name] !== null && type[name] !== undefined ? type[name] : '-';
                row.appendChild(cell);
            });
            const statusCell = document.createElement('td');
            const badge = document.createElement('span');
            badge.className = 'task-status-badge status-' + (type.enabled ? 'enabled' : 'disabled');
            badge.textContent = type.enabled ? '启用' : '停用';
            statusCell.appendChild(badge);
            row.appendChild(statusCell);
            const descriptionCell = document.createElement('td');
            descriptionCell.textContent = type.description || '-';
            row.appendChild(descriptionCell);
            const actionCell = document.createElement('td');
            const actions = document.createElement('div');
            actions.className = 'task-row-actions';
            actions.appendChild(createActionButton('编辑', 'task-link-btn', function () {
                openEditModal(type.typeCode);
            }));
            actions.appendChild(createActionButton(type.enabled ? '停用' : '启用', 'task-link-btn', function () {
                changeStatus(type);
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
                    WaterInspection.showForbiddenPage('当前用户无权限访问隐患类型管理页面。');
                    return null;
                }
                return result.data;
            }
            WaterInspection.renderCurrentUserFallback('登录状态未知');
            return null;
        });
    }

    function loadTypes() {
        clearAlert();
        byId('typeTableBody').innerHTML = '<tr><td colspan="6" class="task-table-empty">正在加载隐患类型数据</td></tr>';
        return requestJson('/api/risk-types?' + buildQuery()).then(function (result) {
            if (result.code !== 200) {
                renderTypes([]);
                WaterInspection.renderPagination(byId('typePagination'), pageState, onPageChange);
                setAlert(result.message || '隐患类型列表加载失败', 'error');
                return;
            }
            const pageData = WaterInspection.normalizePageData(result.data);
            if (pageData.page > 1 && pageData.total > 0 && pageData.list.length === 0) {
                pageState.page = pageData.page - 1;
                return loadTypes();
            }
            pageState = {
                page: pageData.page,
                pageSize: pageData.pageSize,
                total: pageData.total,
                totalPages: pageData.totalPages
            };
            renderTypes(pageData.list);
            WaterInspection.renderPagination(byId('typePagination'), pageState, onPageChange);
        });
    }

    function onPageChange(page, pageSize) {
        pageState.page = page;
        pageState.pageSize = pageSize;
        loadTypes();
    }

    function resetForm() {
        byId('typeForm').reset();
        byId('typeCode').disabled = false;
        byId('enabled').value = '1';
        byId('sortOrder').value = '0';
        byId('typeMessage').textContent = '';
    }

    function openCreateModal() {
        resetForm();
        byId('typeModalTitle').textContent = '新增隐患类型';
        byId('typeModalHint').textContent = '填写唯一编码、名称和排序后创建隐患类型。';
        byId('typeSubmitBtn').textContent = '创建隐患类型';
        byId('enabled').disabled = true;
        byId('typeModal').hidden = false;
    }

    function openEditModal(typeCode) {
        resetForm();
        byId('typeModalTitle').textContent = '编辑隐患类型';
        byId('typeModalHint').textContent = '编码已被业务数据引用后不建议修改，此处仅维护名称、说明、排序和状态。';
        byId('typeSubmitBtn').textContent = '保存修改';
        byId('typeCode').disabled = true;
        byId('enabled').disabled = false;
        byId('typeModal').hidden = false;
        requestJson('/api/risk-types/detail?typeCode=' + encodeURIComponent(typeCode)).then(function (result) {
            if (result.code !== 200) {
                byId('typeMessage').textContent = result.message || '隐患类型详情加载失败';
                return;
            }
            const type = result.data;
            byId('typeCode').value = type.typeCode || '';
            byId('typeName').value = type.typeName || '';
            byId('sortOrder').value = type.sortOrder || 0;
            byId('description').value = type.description || '';
            byId('enabled').value = type.enabled ? '1' : '0';
        });
    }

    function closeModal() {
        byId('typeModal').hidden = true;
    }

    function changeStatus(type) {
        const enabling = !type.enabled;
        let message = '确认' + (enabling ? '启用' : '停用') + '隐患类型 ' + type.typeName + ' 吗？';
        if (!enabling && reservedRiskTypes[type.typeCode]) {
            message = type.typeCode + ' 是系统保留类型，不建议停用。确认继续停用吗？';
        }
        if (!window.confirm(message)) {
            return;
        }
        postUrlEncoded('/api/risk-types/' + (enabling ? 'enable' : 'disable'), {typeCode: type.typeCode}).then(function (result) {
            if (result.code !== 200) {
                setAlert(result.message || '状态更新失败', 'error');
                return;
            }
            setAlert(result.message || '状态已更新', 'success');
            loadTypes();
        });
    }

    byId('createTypeBtn').addEventListener('click', openCreateModal);
    byId('refreshTypeBtn').addEventListener('click', loadTypes);
    byId('resetFilterBtn').addEventListener('click', function () {
        byId('filterForm').reset();
        pageState.page = 1;
        loadTypes();
    });
    byId('filterForm').addEventListener('submit', function (event) {
        event.preventDefault();
        pageState.page = 1;
        loadTypes();
    });
    Array.prototype.forEach.call(document.querySelectorAll('[data-close-modal]'), function (element) {
        element.addEventListener('click', closeModal);
    });

    byId('typeForm').addEventListener('submit', function (event) {
        event.preventDefault();
        const button = byId('typeSubmitBtn');
        if (button.disabled) {
            return;
        }
        if (!byId('typeCode').value.trim() || !byId('typeName').value.trim()) {
            byId('typeMessage').textContent = '类型编码和类型名称不能为空';
            return;
        }
        button.disabled = true;
        button.textContent = '提交中...';
        byId('typeMessage').textContent = '';
        const formData = new FormData(event.target);
        if (byId('typeCode').disabled) {
            formData.set('typeCode', byId('typeCode').value);
        }
        if (byId('enabled').disabled) {
            formData.delete('enabled');
        }
        const url = byId('typeCode').disabled ? '/api/risk-types/update' : '/api/risk-types/create';
        postUrlEncoded(url, formData).then(function (result) {
            byId('typeMessage').textContent = result.message || (result.code === 200 ? '保存成功' : '保存失败');
            if (result.code === 200) {
                closeModal();
                setAlert(result.message || '保存成功', 'success');
                loadTypes();
            }
        }).finally(function () {
            button.disabled = false;
            button.textContent = byId('typeCode').disabled ? '保存修改' : '创建隐患类型';
        });
    });

    WaterInspection.bindLogout();
    loadCurrentUser().then(function (user) {
        if (user) {
            loadTypes();
        }
    });
</script>
</body>
</html>
