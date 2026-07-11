<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>隐患工单</title>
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
            <a class="home-nav-item" data-role-only="ADMIN,INSPECTOR,HANDLER" href="${pageContext.request.contextPath}/pages/dashboard.jsp">
                <span>控制台</span>
            </a>
            <a class="home-nav-item" data-role-only="ADMIN,INSPECTOR" href="${pageContext.request.contextPath}/pages/tasks.jsp" hidden>
                <span>巡检任务</span>
            </a>
            <a class="home-nav-item" data-role-only="ADMIN,INSPECTOR" href="${pageContext.request.contextPath}/pages/records.jsp" hidden>
                <span>巡检记录</span>
            </a>
            <a class="home-nav-item active" data-role-only="ADMIN,HANDLER" href="${pageContext.request.contextPath}/pages/work-orders.jsp" hidden>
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

    <main class="task-admin-main work-order-main">
        <header class="task-admin-header">
            <div>
                <p class="home-kicker">Hazard Work Orders</p>
                <h1>隐患工单</h1>
                <p>隐患查询、分派、处置、验收与流转日志追踪</p>
            </div>
        </header>

        <section id="orderAlert" class="task-alert" hidden></section>

        <section class="task-table-panel">
            <div class="task-panel-toolbar">
                <div>
                    <h2>工单列表</h2>
                    <p>通过行操作查看详情、日志并完成工单流转。</p>
                </div>
                <div class="task-toolbar-actions">
                    <button id="openManualBtn" class="task-primary-btn" type="button" data-role-only="ADMIN">手动建单</button>
                    <button id="refreshBtn" class="task-secondary-btn" type="button">刷新</button>
                </div>
            </div>

            <div class="task-filter-bar work-order-filter-bar">
                <label>
                    <span>工单编号</span>
                    <input id="orderNoFilter" placeholder="输入工单编号">
                </label>
                <label>
                    <span>状态</span>
                    <select id="statusFilter">
                        <option value="">全部</option>
                        <option value="PENDING_ASSIGN">待分派</option>
                        <option value="PROCESSING">处理中</option>
                        <option value="PENDING_ACCEPTANCE">待验收</option>
                        <option value="REJECTED">已驳回</option>
                        <option value="CLOSED">已关闭</option>
                    </select>
                </label>
                <label>
                    <span>来源</span>
                    <select id="sourceFilter">
                        <option value="">全部</option>
                        <option value="AI_REVIEW">AI 复核</option>
                        <option value="MANUAL">人工创建</option>
                    </select>
                </label>
                <label>
                    <span>隐患类型</span>
                    <select id="riskTypeFilter">
                        <option value="">正在加载...</option>
                    </select>
                </label>
                <label>
                    <span>隐患等级</span>
                    <select id="riskLevelFilter">
                        <option value="">全部</option>
                        <option value="LOW">低</option>
                        <option value="MEDIUM">中</option>
                        <option value="HIGH">高</option>
                    </select>
                </label>
                <button id="searchBtn" class="task-secondary-btn" type="button">查询</button>
            </div>

            <div class="task-table-wrap">
                <table class="task-data-table work-order-table">
                    <thead>
                    <tr>
                        <th>工单编号</th>
                        <th>来源</th>
                        <th>设施名称</th>
                        <th>隐患类型</th>
                        <th>隐患等级</th>
                        <th>当前状态</th>
                        <th>处置人员</th>
                        <th>创建时间</th>
                        <th>操作</th>
                    </tr>
                    </thead>
                    <tbody id="orderTableBody">
                    <tr>
                        <td class="task-table-empty" colspan="9">正在加载工单</td>
                    </tr>
                    </tbody>
                </table>
            </div>
            <div id="orderPagination" class="list-pagination"></div>
        </section>
    </main>
</div>

<section id="detailModal" class="task-modal" hidden>
    <div class="task-modal-backdrop" data-close-modal></div>
    <div class="task-modal-panel work-order-detail-modal" role="dialog" aria-modal="true" aria-labelledby="detailModalTitle">
        <div class="task-modal-header">
            <div>
                <h2 id="detailModalTitle">工单详情</h2>
                <p id="detailModalSubtitle">查看完整隐患工单信息</p>
            </div>
            <button class="task-icon-btn" type="button" data-close-modal>关闭</button>
        </div>
        <div id="detailContent" class="task-modal-form"></div>
    </div>
</section>

<section id="logModal" class="task-modal" hidden>
    <div class="task-modal-backdrop" data-close-modal></div>
    <div class="task-modal-panel" role="dialog" aria-modal="true" aria-labelledby="logModalTitle">
        <div class="task-modal-header">
            <div>
                <h2 id="logModalTitle">流转日志</h2>
                <p id="logModalSubtitle">查看工单状态变化记录</p>
            </div>
            <button class="task-icon-btn" type="button" data-close-modal>关闭</button>
        </div>
        <div id="logContent" class="task-modal-form"></div>
    </div>
</section>

<section id="manualModal" class="task-modal" hidden>
    <div class="task-modal-backdrop" data-close-modal></div>
    <div class="task-modal-panel" role="dialog" aria-modal="true" aria-labelledby="manualModalTitle">
        <div class="task-modal-header">
            <div>
                <h2 id="manualModalTitle">手动创建工单</h2>
                <p>从已有巡检记录补充创建隐患工单。</p>
            </div>
            <button class="task-icon-btn" type="button" data-close-modal>关闭</button>
        </div>
        <form id="manualForm" class="task-modal-form">
            <div class="task-form-grid">
                <label>
                    <span>巡检记录 ID</span>
                    <input id="recordId" name="recordId" required>
                </label>
                <label>
                    <span>隐患类型</span>
                    <select id="riskType" name="riskType" required>
                        <option value="">正在加载...</option>
                    </select>
                </label>
                <label>
                    <span>隐患等级</span>
                    <select id="riskLevel" name="riskLevel" required>
                        <option value="LOW">低</option>
                        <option value="MEDIUM">中</option>
                        <option value="HIGH">高</option>
                    </select>
                </label>
                <label class="task-form-full">
                    <span>隐患描述</span>
                    <textarea id="riskDescription" name="riskDescription" rows="4" required></textarea>
                </label>
                <label class="task-form-full">
                    <span>整改建议</span>
                    <textarea id="rectificationSuggestion" name="rectificationSuggestion" rows="3"></textarea>
                </label>
            </div>
            <p id="manualMessage" class="task-form-message"></p>
            <div class="task-modal-footer">
                <button class="task-ghost-btn" type="button" data-close-modal>取消</button>
                <button class="task-primary-btn" type="submit">创建工单</button>
            </div>
        </form>
    </div>
</section>

<section id="assignModal" class="task-modal" hidden>
    <div class="task-modal-backdrop" data-close-modal></div>
    <div class="task-modal-panel task-modal-small" role="dialog" aria-modal="true" aria-labelledby="assignModalTitle">
        <div class="task-modal-header">
            <div>
                <h2 id="assignModalTitle">分派工单</h2>
                <p>选择处置人员后工单进入处理中。</p>
            </div>
            <button class="task-icon-btn" type="button" data-close-modal>关闭</button>
        </div>
        <form id="assignForm" class="task-modal-form">
            <input id="assignWorkOrderId" name="workOrderId" type="hidden">
            <div class="task-form-grid">
                <label class="task-form-full">
                    <span>当前工单</span>
                    <input id="assignOrderNo" readonly>
                </label>
                <label class="task-form-full">
                    <span>处置人员</span>
                    <select id="handlerId" name="handlerId" required>
                        <option value="">正在加载处置人员...</option>
                    </select>
                </label>
            </div>
            <p id="assignMessage" class="task-form-message"></p>
            <div class="task-modal-footer">
                <button class="task-ghost-btn" type="button" data-close-modal>取消</button>
                <button class="task-primary-btn" type="submit">确认分派</button>
            </div>
        </form>
    </div>
</section>

<section id="handleModal" class="task-modal" hidden>
    <div class="task-modal-backdrop" data-close-modal></div>
    <div class="task-modal-panel" role="dialog" aria-modal="true" aria-labelledby="handleModalTitle">
        <div class="task-modal-header">
            <div>
                <h2 id="handleModalTitle">提交处置</h2>
                <p>填写整改结果并上传整改照片。</p>
            </div>
            <button class="task-icon-btn" type="button" data-close-modal>关闭</button>
        </div>
        <form id="handleForm" class="task-modal-form" enctype="multipart/form-data">
            <input id="handleWorkOrderId" name="workOrderId" type="hidden">
            <div class="task-form-grid">
                <label class="task-form-full">
                    <span>当前工单</span>
                    <input id="handleOrderNo" readonly>
                </label>
                <label class="task-form-full">
                    <span>整改结果</span>
                    <textarea id="handleResult" name="handleResult" rows="4" required></textarea>
                </label>
                <label class="task-form-full">
                    <span>整改照片</span>
                    <input id="handlePhoto" name="handlePhoto" type="file" accept="image/jpeg,image/png,image/webp">
                    <small class="field-hint">支持 JPG、PNG、WEBP，最大 10MB。</small>
                </label>
            </div>
            <p id="handleMessage" class="task-form-message"></p>
            <div class="task-modal-footer">
                <button class="task-ghost-btn" type="button" data-close-modal>取消</button>
                <button class="task-primary-btn" type="submit">提交处置</button>
            </div>
        </form>
    </div>
</section>

<section id="acceptanceModal" class="task-modal" hidden>
    <div class="task-modal-backdrop" data-close-modal></div>
    <div class="task-modal-panel task-modal-small" role="dialog" aria-modal="true" aria-labelledby="acceptanceModalTitle">
        <div class="task-modal-header">
            <div>
                <h2 id="acceptanceModalTitle">验收工单</h2>
                <p>通过后关闭工单，驳回后回到处理中。</p>
            </div>
            <button class="task-icon-btn" type="button" data-close-modal>关闭</button>
        </div>
        <form id="acceptanceForm" class="task-modal-form">
            <input id="acceptWorkOrderId" name="workOrderId" type="hidden">
            <div class="task-form-grid">
                <label class="task-form-full">
                    <span>当前工单</span>
                    <input id="acceptOrderNo" readonly>
                </label>
                <label class="task-form-full">
                    <span>验收结果</span>
                    <select id="acceptResult" name="result" required>
                        <option value="PASS">通过</option>
                        <option value="REJECT">驳回</option>
                    </select>
                </label>
                <label class="task-form-full">
                    <span>验收意见</span>
                    <textarea id="acceptComment" name="comment" rows="3" placeholder="驳回时必须填写原因"></textarea>
                </label>
            </div>
            <p id="acceptMessage" class="task-form-message"></p>
            <div class="task-modal-footer">
                <button class="task-ghost-btn" type="button" data-close-modal>取消</button>
                <button class="task-primary-btn" type="submit">提交验收</button>
            </div>
        </form>
    </div>
</section>

<script src="${pageContext.request.contextPath}/assets/js/app.js?v=20260711-menu3"></script>
<script>
    const contextPath = '${pageContext.request.contextPath}';
    WaterInspection.contextPath = contextPath;

    const statusLabels = {
        PENDING_ASSIGN: '待分派',
        PROCESSING: '处理中',
        PENDING_ACCEPTANCE: '待验收',
        REJECTED: '已驳回',
        CLOSED: '已关闭',
        RETURNED_PROCESSING: '退回处理中'
    };
    const riskLevelLabels = {LOW: '低', MEDIUM: '中', HIGH: '高'};
    const sourceLabels = {AI_REVIEW: 'AI 复核', MANUAL: '人工创建'};
    const actionLabels = {
        CREATE: '创建工单',
        ASSIGN: '分派工单',
        HANDLE: '提交处置',
        ACCEPT_PASS: '验收通过',
        ACCEPT_REJECT: '验收驳回'
    };

    let riskTypeCache = [];
    let currentUser = null;
    let orderCache = new Map();
    let detailCache = new Map();
    let pageState = {page: 1, pageSize: 10, total: 0, totalPages: 0};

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

    function labelOf(map, value) {
        return map[value] || value || '-';
    }

    function riskTypeName(value) {
        if (!value) {
            return '-';
        }
        const hit = riskTypeCache.find(function (item) {
            return item.typeCode === value;
        });
        return hit ? hit.typeName : value;
    }

    function statusClass(value) {
        return 'status-' + String(value || 'unknown').toLowerCase().replace(/_/g, '-');
    }

    function badgeHtml(value) {
        return '<span class="task-status-badge ' + statusClass(value) + '">' + escapeHtml(labelOf(statusLabels, value)) + '</span>';
    }

    function setAlert(message, type) {
        const alert = byId('orderAlert');
        alert.hidden = false;
        alert.className = 'task-alert ' + (type || 'info');
        alert.textContent = message;
    }

    function clearAlert() {
        byId('orderAlert').hidden = true;
    }

    function userIdOf(user) {
        return user && (user.userId || user.id);
    }

    function canAssign(order) {
        return WaterInspection.isAdmin(currentUser) && order.status === 'PENDING_ASSIGN';
    }

    function canAccept(order) {
        return WaterInspection.isAdmin(currentUser) && order.status === 'PENDING_ACCEPTANCE';
    }

    function canHandle(order) {
        return WaterInspection.isHandler(currentUser)
            && order.status === 'PROCESSING'
            && String(order.handlerId || '') === String(userIdOf(currentUser) || '');
    }

    function openModal(id) {
        byId(id).hidden = false;
    }

    function closeModal(modal) {
        modal.hidden = true;
        const form = modal.querySelector('form');
        if (form) {
            form.reset();
        }
        Array.prototype.forEach.call(modal.querySelectorAll('.task-form-message'), function (message) {
            message.textContent = '';
        });
    }

    async function getJson(url) {
        const response = await fetch(contextPath + url);
        return WaterInspection.parseJsonResponse(response);
    }

    async function postForm(url, form, multipart) {
        const options = {method: 'POST'};
        if (multipart) {
            options.body = new FormData(form);
        } else {
            options.headers = {'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8'};
            options.body = new URLSearchParams(new FormData(form));
        }
        const response = await fetch(contextPath + url, options);
        return WaterInspection.parseJsonResponse(response);
    }

    async function withSubmitLock(form, messageElement, action) {
        const submitButton = form.querySelector('button[type="submit"]');
        if (submitButton && submitButton.disabled) {
            return;
        }
        if (submitButton) {
            submitButton.disabled = true;
            submitButton.dataset.originalText = submitButton.textContent;
            submitButton.textContent = '提交中...';
        }
        try {
            await action();
        } catch (error) {
            messageElement.textContent = '提交失败：网络或服务异常';
        } finally {
            if (submitButton) {
                submitButton.disabled = false;
                submitButton.textContent = submitButton.dataset.originalText || '提交';
            }
        }
    }

    function setRiskTypeControlsDisabled(message) {
        ['riskType', 'riskTypeFilter'].forEach(function (id) {
            const select = byId(id);
            select.innerHTML = '<option value="">' + escapeHtml(message) + '</option>';
            select.disabled = true;
        });
    }

    function renderRiskTypeControls() {
        const manualSelect = byId('riskType');
        const filterSelect = byId('riskTypeFilter');
        manualSelect.innerHTML = '<option value="">请选择隐患类型</option>';
        filterSelect.innerHTML = '<option value="">全部</option>';
        riskTypeCache.forEach(function (riskType) {
            const manualOption = document.createElement('option');
            manualOption.value = riskType.typeCode;
            manualOption.textContent = riskType.typeName || riskType.typeCode;
            manualSelect.appendChild(manualOption);

            const filterOption = document.createElement('option');
            filterOption.value = riskType.typeCode;
            filterOption.textContent = riskType.typeName || riskType.typeCode;
            filterSelect.appendChild(filterOption);
        });
        manualSelect.disabled = riskTypeCache.length === 0;
        filterSelect.disabled = false;
    }

    async function loadRiskTypes() {
        setRiskTypeControlsDisabled('正在加载...');
        try {
            const result = await getJson('/api/risk-types?enabled=1&pageSize=100');
            if (result.code !== 200 || !result.data) {
                riskTypeCache = [];
                setRiskTypeControlsDisabled('加载失败');
                setAlert(result.message || '隐患类型加载失败', 'error');
                return;
            }
            riskTypeCache = WaterInspection.normalizePageData(result.data).list;
            renderRiskTypeControls();
        } catch (error) {
            riskTypeCache = [];
            setRiskTypeControlsDisabled('加载失败');
            setAlert('隐患类型加载失败：网络或服务异常', 'error');
        }
    }

    async function loadCurrentUser() {
        const result = await getJson('/api/auth/current');
        if (result.code === 200 && result.data) {
            currentUser = result.data;
            WaterInspection.renderCurrentUser(currentUser);
            WaterInspection.applyRoleVisibility(currentUser);
            return;
        }
        WaterInspection.renderCurrentUserFallback('登录状态未知');
        WaterInspection.showForbiddenPage(result.message || '登录状态读取失败，请重新登录。');
    }

    function buildOrderParams() {
        const params = new URLSearchParams();
        params.set('page', String(pageState.page));
        params.set('pageSize', String(pageState.pageSize));
        ['orderNo', 'status', 'source', 'riskType', 'riskLevel'].forEach(function (key) {
            const value = byId(key + 'Filter').value.trim();
            if (value) {
                params.set(key, value);
            }
        });
        return params;
    }

    function renderActions(order) {
        const actions = [
            '<button class="task-link-btn" type="button" data-action="detail" data-id="' + order.id + '">详情</button>',
            '<button class="task-link-btn" type="button" data-action="logs" data-id="' + order.id + '">日志</button>'
        ];
        if (canAssign(order)) {
            actions.push('<button class="task-link-btn" type="button" data-action="assign" data-id="' + order.id + '">分派</button>');
        }
        if (canHandle(order)) {
            actions.push('<button class="task-link-btn" type="button" data-action="handle" data-id="' + order.id + '">提交处置</button>');
        }
        if (canAccept(order)) {
            actions.push('<button class="task-link-btn" type="button" data-action="acceptance" data-id="' + order.id + '">验收</button>');
        }
        return '<div class="task-row-actions work-order-row-actions">' + actions.join('') + '</div>';
    }

    function renderOrderRow(order) {
        return '<tr>'
            + '<td><strong>' + escapeHtml(order.orderNo || '未编号') + '</strong><span>ID ' + escapeHtml(order.id || '-') + '</span></td>'
            + '<td>' + escapeHtml(labelOf(sourceLabels, order.source)) + '</td>'
            + '<td>' + escapeHtml(order.facilityName || '-') + '</td>'
            + '<td>' + escapeHtml(riskTypeName(order.riskType)) + '</td>'
            + '<td>' + escapeHtml(labelOf(riskLevelLabels, order.riskLevel)) + '</td>'
            + '<td>' + badgeHtml(order.status) + '</td>'
            + '<td>' + escapeHtml(order.handlerName || '-') + '</td>'
            + '<td>' + escapeHtml(order.createdAt || '-') + '</td>'
            + '<td>' + renderActions(order) + '</td>'
            + '</tr>';
    }

    async function loadOrders() {
        clearAlert();
        const tableBody = byId('orderTableBody');
        tableBody.innerHTML = '<tr><td class="task-table-empty" colspan="9">正在加载工单</td></tr>';
        let result;
        try {
            result = await getJson('/api/work-orders?' + buildOrderParams().toString());
        } catch (error) {
            tableBody.innerHTML = '<tr><td class="task-table-empty" colspan="9">工单加载失败：网络或服务异常</td></tr>';
            setAlert('工单加载失败：网络或服务异常', 'error');
            return;
        }
        if (result.code !== 200 || !result.data) {
            tableBody.innerHTML = '<tr><td class="task-table-empty" colspan="9">工单加载失败：' + escapeHtml(result.message || '请检查登录状态或权限') + '</td></tr>';
            WaterInspection.renderPagination(byId('orderPagination'), pageState, onPageChange);
            setAlert(result.message || '工单加载失败，请检查登录状态或权限。', 'error');
            return;
        }
        const pageData = WaterInspection.normalizePageData(result.data);
        if (pageData.page > 1 && pageData.total > 0 && pageData.list.length === 0) {
            pageState.page = pageData.page - 1;
            return loadOrders();
        }
        pageState = {
            page: pageData.page,
            pageSize: pageData.pageSize,
            total: pageData.total,
            totalPages: pageData.totalPages
        };
        const records = pageData.list;
        orderCache = new Map(records.map(function (order) {
            return [String(order.id), order];
        }));
        tableBody.innerHTML = records.map(renderOrderRow).join('') || '<tr><td class="task-table-empty" colspan="9">暂无工单</td></tr>';
        WaterInspection.renderPagination(byId('orderPagination'), pageState, onPageChange);
    }

    function onPageChange(page, pageSize) {
        pageState.page = page;
        pageState.pageSize = pageSize;
        loadOrders();
    }

    async function fetchDetail(workOrderId) {
        const key = String(workOrderId);
        if (detailCache.has(key)) {
            return detailCache.get(key);
        }
        const result = await getJson('/api/work-orders/detail?workOrderId=' + encodeURIComponent(workOrderId));
        if (result.code !== 200 || !result.data) {
            throw new Error(result.message || '详情加载失败');
        }
        detailCache.set(key, result.data);
        return result.data;
    }

    function fieldHtml(label, value) {
        return '<div><span>' + escapeHtml(label) + '</span><strong>' + escapeHtml(value || '-') + '</strong></div>';
    }

    function linkHtml(label, path) {
        if (!path) {
            return fieldHtml(label, '-');
        }
        return '<div><span>' + escapeHtml(label) + '</span><strong><a href="' + contextPath + escapeHtml(path) + '" target="_blank" rel="noopener">查看图片</a></strong></div>';
    }

    async function openDetail(workOrderId) {
        byId('detailContent').innerHTML = '<div class="work-order-empty">正在加载工单详情</div>';
        openModal('detailModal');
        try {
            const order = await fetchDetail(workOrderId);
            byId('detailModalSubtitle').textContent = order.orderNo || '工单详情';
            byId('detailContent').innerHTML = '<div class="work-order-detail-grid">'
                + fieldHtml('工单编号', order.orderNo)
                + fieldHtml('工单来源', labelOf(sourceLabels, order.source))
                + fieldHtml('来源巡检记录 ID', order.recordId)
                + fieldHtml('AI 结果 ID', order.aiResultId)
                + fieldHtml('任务编号', order.taskNo || order.taskId)
                + fieldHtml('设施名称', order.facilityName)
                + fieldHtml('隐患类型', riskTypeName(order.riskType))
                + fieldHtml('隐患等级', labelOf(riskLevelLabels, order.riskLevel))
                + fieldHtml('当前状态', labelOf(statusLabels, order.status))
                + fieldHtml('创建人', order.manualCreatorName)
                + fieldHtml('确认人', order.confirmUserName)
                + fieldHtml('处置人员', order.handlerName)
                + fieldHtml('创建时间', order.createdAt)
                + fieldHtml('关闭时间', order.closedAt)
                + fieldHtml('隐患描述', order.riskDescription)
                + fieldHtml('整改建议', order.rectificationSuggestion)
                + fieldHtml('处置结果', order.handleResult)
                + fieldHtml('验收意见', order.acceptanceResult)
                + linkHtml('巡检照片链接', order.recordPhotoPath)
                + linkHtml('整改照片链接', order.handlePhotoPath)
                + '</div>';
        } catch (error) {
            byId('detailContent').innerHTML = '<div class="work-order-empty">详情加载失败：' + escapeHtml(error.message) + '</div>';
        }
    }

    function renderLogs(logs) {
        if (!logs || logs.length === 0) {
            return '<div class="work-order-empty">暂无流转日志</div>';
        }
        return '<div class="work-order-log-list">' + logs.map(function (log) {
            return '<article>'
                + '<div><strong>' + escapeHtml(labelOf(actionLabels, log.action)) + '</strong><span>' + escapeHtml(log.createdAt || '-') + '</span></div>'
                + '<p>' + escapeHtml(labelOf(statusLabels, log.fromStatus)) + ' → ' + escapeHtml(labelOf(statusLabels, log.toStatus)) + '</p>'
                + '<p>操作人：' + escapeHtml(log.operatorName || '系统') + '</p>'
                + '<p>备注：' + escapeHtml(log.comment || '-') + '</p>'
                + '</article>';
        }).join('') + '</div>';
    }

    async function openLogs(workOrderId) {
        byId('logContent').innerHTML = '<div class="work-order-empty">正在加载流转日志</div>';
        openModal('logModal');
        try {
            const order = await fetchDetail(workOrderId);
            byId('logModalSubtitle').textContent = order.orderNo || '流转日志';
            byId('logContent').innerHTML = renderLogs(order.logs || []);
        } catch (error) {
            byId('logContent').innerHTML = '<div class="work-order-empty">日志加载失败：' + escapeHtml(error.message) + '</div>';
        }
    }

    async function loadHandlers() {
        const select = byId('handlerId');
        select.innerHTML = '<option value="">正在加载处置人员...</option>';
        select.disabled = true;
        try {
            const result = await getJson('/api/users?role=HANDLER&status=ENABLED&pageSize=100');
            if (result.code !== 200 || !result.data) {
                select.innerHTML = '<option value="">处置人员加载失败</option>';
                byId('assignMessage').textContent = result.message || '处置人员加载失败';
                return;
            }
            const users = WaterInspection.normalizePageData(result.data).list;
            select.innerHTML = '<option value="">请选择处置人员</option>' + users.map(function (user) {
                return '<option value="' + escapeHtml(user.id) + '">' + escapeHtml(user.realName || user.username || ('用户 ' + user.id)) + '</option>';
            }).join('');
            select.disabled = users.length === 0;
            if (users.length === 0) {
                byId('assignMessage').textContent = '暂无可用处置人员';
            }
        } catch (error) {
            select.innerHTML = '<option value="">处置人员加载失败</option>';
            byId('assignMessage').textContent = '处置人员加载失败：网络或服务异常';
        }
    }

    async function openAssign(workOrderId) {
        const order = orderCache.get(String(workOrderId));
        byId('assignWorkOrderId').value = order.id || '';
        byId('assignOrderNo').value = order.orderNo || ('ID ' + order.id);
        byId('assignMessage').textContent = '';
        openModal('assignModal');
        await loadHandlers();
    }

    function openHandle(workOrderId) {
        const order = orderCache.get(String(workOrderId));
        byId('handleWorkOrderId').value = order.id || '';
        byId('handleOrderNo').value = order.orderNo || ('ID ' + order.id);
        byId('handleMessage').textContent = '';
        openModal('handleModal');
    }

    function openAcceptance(workOrderId) {
        const order = orderCache.get(String(workOrderId));
        byId('acceptWorkOrderId').value = order.id || '';
        byId('acceptOrderNo').value = order.orderNo || ('ID ' + order.id);
        byId('acceptMessage').textContent = '';
        openModal('acceptanceModal');
    }

    function invalidateDetails() {
        detailCache = new Map();
    }

    function handleSubmitSuccess(modalId, message) {
        setAlert(message, 'success');
        closeModal(byId(modalId));
        invalidateDetails();
        return loadOrders();
    }

    document.addEventListener('click', async function (event) {
        const closeTrigger = event.target.closest('[data-close-modal]');
        if (closeTrigger) {
            const modal = closeTrigger.closest('.task-modal');
            if (modal) {
                closeModal(modal);
            }
            return;
        }
        const actionButton = event.target.closest('[data-action]');
        if (!actionButton) {
            return;
        }
        const id = actionButton.getAttribute('data-id');
        const action = actionButton.getAttribute('data-action');
        if (action === 'detail') {
            await openDetail(id);
        } else if (action === 'logs') {
            await openLogs(id);
        } else if (action === 'assign') {
            await openAssign(id);
        } else if (action === 'handle') {
            openHandle(id);
        } else if (action === 'acceptance') {
            openAcceptance(id);
        }
    });

    byId('openManualBtn').addEventListener('click', function () {
        byId('manualMessage').textContent = '';
        openModal('manualModal');
    });

    byId('manualForm').addEventListener('submit', async function (event) {
        event.preventDefault();
        const form = event.target;
        const message = byId('manualMessage');
        message.textContent = '';
        await withSubmitLock(form, message, async function () {
            const result = await postForm('/api/work-orders/manual-create', form, false);
            const text = result.message || (result.code === 200 ? '工单创建成功' : '工单创建失败');
            message.textContent = text;
            if (result.code === 200) {
                await handleSubmitSuccess('manualModal', text);
            }
        });
    });

    byId('assignForm').addEventListener('submit', async function (event) {
        event.preventDefault();
        const form = event.target;
        const message = byId('assignMessage');
        message.textContent = '';
        await withSubmitLock(form, message, async function () {
            const result = await postForm('/api/work-orders/assign', form, false);
            const text = result.message || (result.code === 200 ? '工单分派成功' : '工单分派失败');
            message.textContent = text;
            if (result.code === 200) {
                await handleSubmitSuccess('assignModal', text);
            }
        });
    });

    byId('handleForm').addEventListener('submit', async function (event) {
        event.preventDefault();
        const form = event.target;
        const message = byId('handleMessage');
        message.textContent = '';
        const imageError = WaterInspection.validateImageFile(byId('handlePhoto').files[0], 10);
        if (imageError) {
            message.textContent = imageError;
            return;
        }
        await withSubmitLock(form, message, async function () {
            const result = await postForm('/api/work-orders/handle', form, true);
            const text = result.message || (result.code === 200 ? '处置结果已提交' : '处置提交失败');
            message.textContent = text;
            if (result.code === 200) {
                await handleSubmitSuccess('handleModal', text);
            }
        });
    });

    byId('acceptanceForm').addEventListener('submit', async function (event) {
        event.preventDefault();
        const form = event.target;
        const message = byId('acceptMessage');
        message.textContent = '';
        if (byId('acceptResult').value === 'REJECT' && !byId('acceptComment').value.trim()) {
            message.textContent = '驳回时必须填写验收意见';
            return;
        }
        await withSubmitLock(form, message, async function () {
            const result = await postForm('/api/work-orders/acceptance', form, false);
            const text = result.message || (result.code === 200 ? '验收结果已提交' : '验收提交失败');
            message.textContent = text;
            if (result.code === 200) {
                await handleSubmitSuccess('acceptanceModal', text);
            }
        });
    });

    byId('refreshBtn').addEventListener('click', function () {
        invalidateDetails();
        loadOrders();
    });
    byId('searchBtn').addEventListener('click', function () {
        pageState.page = 1;
        loadOrders();
    });
    ['statusFilter', 'sourceFilter', 'riskTypeFilter', 'riskLevelFilter'].forEach(function (id) {
        byId(id).addEventListener('change', function () {
            pageState.page = 1;
            loadOrders();
        });
    });
    byId('orderNoFilter').addEventListener('keydown', function (event) {
        if (event.key === 'Enter') {
            event.preventDefault();
            loadOrders();
        }
    });

    const initialRecordId = new URLSearchParams(window.location.search).get('recordId');
    if (initialRecordId) {
        byId('recordId').value = initialRecordId;
    }

    WaterInspection.bindLogout();
    loadCurrentUser().then(function () {
        return loadRiskTypes();
    }).then(function () {
        return loadOrders();
    });
</script>
</body>
</html>
