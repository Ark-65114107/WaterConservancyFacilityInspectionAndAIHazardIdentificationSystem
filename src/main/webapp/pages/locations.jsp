<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>巡检地点 - 水利设施巡检平台</title>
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
            <a class="home-nav-item active" data-role-only="ADMIN" data-admin-only href="${pageContext.request.contextPath}/pages/locations.jsp" hidden><span>巡检地点</span></a>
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
                <p class="home-kicker">Inspection Location</p>
                <h1>巡检地点</h1>
                <p>维护巡检点位基础资料。系统不做物理删除，停用后保留历史数据，后续新建业务不再选择该地点。</p>
            </div>
        </header>

        <section id="locationAlert" class="task-alert" hidden></section>

        <section class="task-table-panel">
            <div class="task-panel-toolbar">
                <div>
                    <h2>巡检地点列表</h2>
                    <p>可按地点编码、地点名称、设施名称、地址、设施类型和启用状态筛选。</p>
                </div>
                <div class="task-toolbar-actions">
                    <button id="createLocationBtn" class="task-primary-btn" type="button">新增巡检地点</button>
                    <button id="refreshLocationBtn" class="task-secondary-btn" type="button">刷新</button>
                </div>
            </div>

            <form id="filterForm" class="task-filter-bar location-filter-bar">
                <label>
                    <span>关键词</span>
                    <input id="filterKeyword" name="keyword" placeholder="编码、名称、设施或地址">
                </label>
                <label>
                    <span>设施类型</span>
                    <select id="filterFacilityType" name="facilityType">
                        <option value="">全部设施类型</option>
                    </select>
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
                <table class="task-data-table location-data-table">
                    <thead>
                    <tr>
                        <th>地点编码</th>
                        <th>地点名称</th>
                        <th>设施</th>
                        <th>区域/地址</th>
                        <th>坐标</th>
                        <th>状态</th>
                        <th>操作</th>
                    </tr>
                    </thead>
                    <tbody id="locationTableBody">
                    <tr><td colspan="7" class="task-table-empty">正在加载巡检地点数据</td></tr>
                    </tbody>
                </table>
            </div>
            <div id="locationPagination" class="list-pagination"></div>
        </section>
    </main>
</div>

<div id="locationModal" class="task-modal" hidden>
    <div class="task-modal-backdrop" data-close-modal></div>
    <section class="task-modal-panel" role="dialog" aria-modal="true" aria-labelledby="locationModalTitle">
        <header class="task-modal-header">
            <div>
                <h2 id="locationModalTitle">新增巡检地点</h2>
                <p id="locationModalHint">填写唯一地点编码，并选择启用的设施类型。</p>
            </div>
            <button class="task-icon-btn" type="button" data-close-modal>关闭</button>
        </header>
        <form id="locationForm" class="task-modal-form">
            <input id="locationId" name="id" type="hidden">
            <div class="task-form-grid">
                <label>
                    <span>地点编码</span>
                    <input id="locationCode" name="locationCode" required placeholder="例如 LOC-DAM-001">
                </label>
                <label>
                    <span>地点名称</span>
                    <input id="locationName" name="locationName" required>
                </label>
                <label>
                    <span>设施类型</span>
                    <select id="facilityType" name="facilityType" required>
                        <option value="">请选择设施类型</option>
                    </select>
                </label>
                <label>
                    <span>设施名称</span>
                    <input id="facilityName" name="facilityName" required>
                </label>
                <label>
                    <span>管理片区</span>
                    <input id="administrativeArea" name="administrativeArea">
                </label>
                <label>
                    <span>状态</span>
                    <select id="enabled" name="enabled">
                        <option value="1">启用</option>
                        <option value="0">停用</option>
                    </select>
                </label>
                <label>
                    <span>经度</span>
                    <input id="longitude" name="longitude" inputmode="decimal" placeholder="120.123456">
                </label>
                <label>
                    <span>纬度</span>
                    <input id="latitude" name="latitude" inputmode="decimal" placeholder="30.123456">
                </label>
                <label class="task-form-full">
                    <span>详细地址</span>
                    <input id="address" name="address" required>
                </label>
                <label class="task-form-full">
                    <span>说明</span>
                    <textarea id="description" name="description" maxlength="500"></textarea>
                </label>
            </div>
            <p id="locationMessage" class="task-form-message"></p>
            <footer class="task-modal-footer">
                <button class="task-ghost-btn" type="button" data-close-modal>取消</button>
                <button id="locationSubmitBtn" class="task-primary-btn" type="submit">保存</button>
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
    let facilityTypes = [];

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
        const alert = byId('locationAlert');
        alert.hidden = false;
        alert.className = 'task-alert ' + (type || 'info');
        alert.textContent = message;
    }

    function clearAlert() {
        byId('locationAlert').hidden = true;
    }

    function buildQuery() {
        const params = new URLSearchParams();
        params.set('page', String(pageState.page));
        params.set('pageSize', String(pageState.pageSize));
        ['Keyword', 'FacilityType', 'Enabled'].forEach(function (name) {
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

    function facilityTypeName(code) {
        const matched = facilityTypes.find(function (type) {
            return type.typeCode === code;
        });
        return matched ? matched.typeName : code;
    }

    function renderLocations(locations) {
        const tbody = byId('locationTableBody');
        tbody.innerHTML = '';
        if (!locations.length) {
            tbody.innerHTML = '<tr><td colspan="7" class="task-table-empty">暂无巡检地点数据</td></tr>';
            return;
        }
        locations.forEach(function (location) {
            const row = document.createElement('tr');
            appendCell(row, location.locationCode || '-');
            appendCell(row, location.locationName || '-');
            appendCell(row, location.facilityName || '-', facilityTypeName(location.facilityType));
            appendCell(row, location.administrativeArea || '-', location.address || '-');
            appendCell(row, formatCoordinate(location.longitude, location.latitude));

            const statusCell = document.createElement('td');
            const badge = document.createElement('span');
            badge.className = 'task-status-badge status-' + (location.enabled ? 'enabled' : 'disabled');
            badge.textContent = location.enabled ? '启用' : '停用';
            statusCell.appendChild(badge);
            row.appendChild(statusCell);

            const actionCell = document.createElement('td');
            const actions = document.createElement('div');
            actions.className = 'task-row-actions location-row-actions';
            actions.appendChild(createActionButton('详情', 'task-link-btn', function () {
                openEditModal(location.id, true);
            }));
            actions.appendChild(createActionButton('编辑', 'task-link-btn', function () {
                openEditModal(location.id, false);
            }));
            actions.appendChild(createActionButton(location.enabled ? '停用' : '启用', 'task-link-btn', function () {
                changeStatus(location);
            }));
            actionCell.appendChild(actions);
            row.appendChild(actionCell);
            tbody.appendChild(row);
        });
    }

    function appendCell(row, main, sub) {
        const cell = document.createElement('td');
        const strong = document.createElement('strong');
        strong.textContent = main;
        cell.appendChild(strong);
        if (sub) {
            const span = document.createElement('span');
            span.textContent = sub;
            cell.appendChild(span);
        }
        row.appendChild(cell);
    }

    function formatCoordinate(longitude, latitude) {
        if (longitude === null && latitude === null) {
            return '-';
        }
        return (longitude !== null && longitude !== undefined ? longitude : '-') + ', '
                + (latitude !== null && latitude !== undefined ? latitude : '-');
    }

    function loadCurrentUser() {
        return requestJson('/api/auth/current').then(function (result) {
            if (result.code === 200 && result.data) {
                WaterInspection.renderCurrentUser(result.data);
                WaterInspection.applyRoleVisibility(result.data);
                if (!WaterInspection.isAdmin(result.data)) {
                    WaterInspection.showForbiddenPage('当前用户无权限访问巡检地点管理页面。');
                    return null;
                }
                return result.data;
            }
            WaterInspection.renderCurrentUserFallback('登录状态未知');
            return null;
        });
    }

    function loadFacilityTypes() {
        return requestJson('/api/facility-types?enabled=1&pageSize=100').then(function (result) {
            if (result.code !== 200) {
                setAlert(result.message || '设施类型加载失败', 'error');
                facilityTypes = [];
                fillFacilityTypeOptions();
                return;
            }
            facilityTypes = WaterInspection.normalizePageData(result.data).list;
            fillFacilityTypeOptions();
        });
    }

    function fillFacilityTypeOptions() {
        const options = ['<option value="">全部设施类型</option>'].concat(facilityTypes.map(function (type) {
            return '<option value="' + escapeHtml(type.typeCode) + '">' + escapeHtml(type.typeName) + '</option>';
        }));
        byId('filterFacilityType').innerHTML = options.join('');
        const formOptions = ['<option value="">请选择设施类型</option>'].concat(facilityTypes.map(function (type) {
            return '<option value="' + escapeHtml(type.typeCode) + '">' + escapeHtml(type.typeName) + '</option>';
        }));
        byId('facilityType').innerHTML = formOptions.join('');
    }

    function escapeHtml(value) {
        return String(value || '').replace(/[&<>"']/g, function (char) {
            return {'&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;'}[char];
        });
    }

    function loadLocations() {
        clearAlert();
        byId('locationTableBody').innerHTML = '<tr><td colspan="7" class="task-table-empty">正在加载巡检地点数据</td></tr>';
        return requestJson('/api/locations?' + buildQuery()).then(function (result) {
            if (result.code !== 200) {
                renderLocations([]);
                WaterInspection.renderPagination(byId('locationPagination'), pageState, onPageChange);
                setAlert(result.message || '巡检地点列表加载失败', 'error');
                return;
            }
            const pageData = WaterInspection.normalizePageData(result.data);
            if (pageData.page > 1 && pageData.total > 0 && pageData.list.length === 0) {
                pageState.page = pageData.page - 1;
                return loadLocations();
            }
            pageState = {
                page: pageData.page,
                pageSize: pageData.pageSize,
                total: pageData.total,
                totalPages: pageData.totalPages
            };
            renderLocations(pageData.list);
            WaterInspection.renderPagination(byId('locationPagination'), pageState, onPageChange);
        });
    }

    function onPageChange(page, pageSize) {
        pageState.page = page;
        pageState.pageSize = pageSize;
        loadLocations();
    }

    function resetForm() {
        byId('locationForm').reset();
        byId('locationId').value = '';
        byId('locationMessage').textContent = '';
        setFormDisabled(false);
        byId('enabled').value = '1';
        byId('enabled').disabled = true;
    }

    function openCreateModal() {
        resetForm();
        byId('locationModalTitle').textContent = '新增巡检地点';
        byId('locationModalHint').textContent = '填写唯一地点编码，并选择启用的设施类型。';
        byId('locationSubmitBtn').textContent = '创建巡检地点';
        byId('locationSubmitBtn').hidden = false;
        byId('locationModal').hidden = false;
    }

    function openEditModal(id, readonly) {
        resetForm();
        byId('locationModalTitle').textContent = readonly ? '巡检地点详情' : '编辑巡检地点';
        byId('locationModalHint').textContent = readonly ? '查看巡检地点基础资料。' : '维护地点资料和启用状态。';
        byId('locationSubmitBtn').textContent = '保存修改';
        byId('locationSubmitBtn').hidden = readonly;
        byId('enabled').disabled = readonly;
        byId('locationModal').hidden = false;
        requestJson('/api/locations/detail?id=' + encodeURIComponent(id)).then(function (result) {
            if (result.code !== 200) {
                byId('locationMessage').textContent = result.message || '巡检地点详情加载失败';
                return;
            }
            fillForm(result.data);
            setFormDisabled(readonly);
        });
    }

    function fillForm(location) {
        ['id', 'locationCode', 'locationName', 'facilityType', 'facilityName', 'administrativeArea',
            'address', 'longitude', 'latitude', 'description'].forEach(function (name) {
            const field = name === 'id' ? byId('locationId') : byId(name);
            field.value = location[name] !== null && location[name] !== undefined ? location[name] : '';
        });
        byId('enabled').value = location.enabled ? '1' : '0';
        byId('enabled').disabled = false;
    }

    function setFormDisabled(disabled) {
        Array.prototype.forEach.call(byId('locationForm').elements, function (element) {
            if (element.id !== 'locationSubmitBtn' && element.type !== 'hidden') {
                element.disabled = disabled;
            }
        });
    }

    function closeModal() {
        byId('locationModal').hidden = true;
    }

    function changeStatus(location) {
        const enabling = !location.enabled;
        if (!window.confirm('确认' + (enabling ? '启用' : '停用') + '巡检地点 ' + location.locationName + ' 吗？')) {
            return;
        }
        postUrlEncoded('/api/locations/' + (enabling ? 'enable' : 'disable'), {id: location.id}).then(function (result) {
            if (result.code !== 200) {
                setAlert(result.message || '状态更新失败', 'error');
                return;
            }
            setAlert(result.message || '状态已更新', 'success');
            loadLocations();
        });
    }

    function validateForm() {
        const requiredIds = ['locationCode', 'locationName', 'facilityType', 'facilityName', 'address'];
        for (let i = 0; i < requiredIds.length; i++) {
            if (!byId(requiredIds[i]).value.trim()) {
                return '地点编码、地点名称、设施类型、设施名称和详细地址不能为空';
            }
        }
        if (!isBlankOrNumber(byId('longitude').value) || !isBlankOrNumber(byId('latitude').value)) {
            return '经纬度必须是数字';
        }
        return '';
    }

    function isBlankOrNumber(value) {
        return !value.trim() || !Number.isNaN(Number(value.trim()));
    }

    byId('createLocationBtn').addEventListener('click', openCreateModal);
    byId('refreshLocationBtn').addEventListener('click', loadLocations);
    byId('resetFilterBtn').addEventListener('click', function () {
        byId('filterForm').reset();
        pageState.page = 1;
        loadLocations();
    });
    byId('filterForm').addEventListener('submit', function (event) {
        event.preventDefault();
        pageState.page = 1;
        loadLocations();
    });
    Array.prototype.forEach.call(document.querySelectorAll('[data-close-modal]'), function (element) {
        element.addEventListener('click', closeModal);
    });

    byId('locationForm').addEventListener('submit', function (event) {
        event.preventDefault();
        const button = byId('locationSubmitBtn');
        if (button.disabled) {
            return;
        }
        const error = validateForm();
        if (error) {
            byId('locationMessage').textContent = error;
            return;
        }
        button.disabled = true;
        button.textContent = '提交中...';
        byId('locationMessage').textContent = '';
        const formData = new FormData(event.target);
        if (byId('enabled').disabled) {
            formData.delete('enabled');
        }
        const editing = !!byId('locationId').value;
        const url = editing ? '/api/locations/update' : '/api/locations/create';
        postUrlEncoded(url, formData).then(function (result) {
            byId('locationMessage').textContent = result.message || (result.code === 200 ? '保存成功' : '保存失败');
            if (result.code === 200) {
                closeModal();
                setAlert(result.message || '保存成功', 'success');
                loadLocations();
            }
        }).finally(function () {
            button.disabled = false;
            button.textContent = editing ? '保存修改' : '创建巡检地点';
        });
    });

    WaterInspection.bindLogout();
    loadCurrentUser().then(function (user) {
        if (user) {
            loadFacilityTypes().then(loadLocations);
        }
    });
</script>
</body>
</html>
