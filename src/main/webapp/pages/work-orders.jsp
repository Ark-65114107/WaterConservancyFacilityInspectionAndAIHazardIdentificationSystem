<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>隐患工单</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/app.css">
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
            <a class="home-nav-item" href="${pageContext.request.contextPath}/pages/dashboard.jsp">
                <span>控制台</span>
            </a>
            <a class="home-nav-item" href="${pageContext.request.contextPath}/pages/tasks.jsp">
                <span>巡检任务</span>
            </a>
            <a class="home-nav-item" href="${pageContext.request.contextPath}/pages/records.jsp">
                <span>巡检记录</span>
            </a>
            <a class="home-nav-item active" href="${pageContext.request.contextPath}/pages/work-orders.jsp">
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

<main class="task-admin-main">
    <header class="task-admin-header">
        <div>
            <p class="home-kicker">Hazard Work Orders</p>
            <h1>隐患工单</h1>
            <p>隐患建单、分派、处置、验收与流转日志跟踪</p>
        </div>
    </header>

    <section id="orderAlert" class="task-alert" hidden></section>

    <section class="task-layout">
        <form id="manualForm" class="panel" data-role-only="ADMIN">
            <h2>手动创建工单</h2>
            <div class="form-row">
                <label for="recordId">巡检记录 ID</label>
                <input id="recordId" name="recordId" required>
            </div>
            <div class="form-row">
                <label for="riskType">隐患类型</label>
                <select id="riskType" name="riskType" required>
                    <option value="">正在加载隐患类型...</option>
                </select>
            </div>
            <div class="form-row">
                <label for="riskLevel">隐患等级</label>
                <select id="riskLevel" name="riskLevel" required>
                    <option value="LOW">低</option>
                    <option value="MEDIUM">中</option>
                    <option value="HIGH">高</option>
                </select>
            </div>
            <div class="form-row">
                <label for="riskDescription">隐患描述</label>
                <textarea id="riskDescription" name="riskDescription" rows="4" required></textarea>
            </div>
            <div class="form-row">
                <label for="rectificationSuggestion">整改建议</label>
                <textarea id="rectificationSuggestion" name="rectificationSuggestion" rows="3"></textarea>
            </div>
            <button class="task-primary-btn" type="submit">创建工单</button>
            <p id="manualMessage" class="message"></p>
        </form>

        <section class="panel">
            <h2>工单列表</h2>
            <div class="form-row">
                <label for="statusFilter">状态筛选</label>
                <select id="statusFilter">
                    <option value="">全部</option>
                    <option value="PENDING_ASSIGN">待分派</option>
                    <option value="PROCESSING">处理中</option>
                    <option value="PENDING_ACCEPTANCE">待验收</option>
                    <option value="REJECTED">已驳回</option>
                    <option value="CLOSED">已关闭</option>
                </select>
            </div>
            <div class="form-row">
                <label for="sourceFilter">来源筛选</label>
                <select id="sourceFilter">
                    <option value="">全部</option>
                    <option value="AI_REVIEW">AI 复核</option>
                    <option value="MANUAL">人工识别</option>
                </select>
            </div>
            <div class="form-row">
                <label for="riskTypeFilter">隐患类型筛选</label>
                <select id="riskTypeFilter">
                    <option value="">正在加载隐患类型...</option>
                </select>
            </div>
            <div class="form-row">
                <label for="riskLevelFilter">隐患等级筛选</label>
                <select id="riskLevelFilter">
                    <option value="">全部</option>
                    <option value="LOW">低</option>
                    <option value="MEDIUM">中</option>
                    <option value="HIGH">高</option>
                </select>
            </div>
            <button id="refreshBtn" class="task-secondary-btn" type="button">刷新</button>
            <div id="orderList" class="table-list">
                <article class="list-row">正在加载工单</article>
            </div>
        </section>
    </section>

    <section class="task-layout">
        <form id="assignForm" class="panel" data-role-only="ADMIN">
            <h2>分派工单</h2>
            <div class="form-row">
                <label for="assignWorkOrderId">工单 ID</label>
                <input id="assignWorkOrderId" name="workOrderId" required>
            </div>
            <div class="form-row">
                <label for="handlerId">处置人员 ID</label>
                <input id="handlerId" name="handlerId" required>
            </div>
            <button class="task-primary-btn" type="submit">分派</button>
            <p id="assignMessage" class="message"></p>
        </form>

        <form id="handleForm" class="panel" data-role-only="HANDLER" enctype="multipart/form-data">
            <h2>提交处置结果</h2>
            <div class="form-row">
                <label for="handleWorkOrderId">工单 ID</label>
                <input id="handleWorkOrderId" name="workOrderId" required>
            </div>
            <div class="form-row">
                <label for="handleResult">处置说明</label>
                <textarea id="handleResult" name="handleResult" rows="4" required></textarea>
            </div>
            <div class="form-row">
                <label for="handlePhoto">整改照片</label>
                <input id="handlePhoto" name="handlePhoto" type="file" accept="image/jpeg,image/png,image/webp">
                <small class="field-hint">支持 JPG、PNG、WEBP，最大 10MB。</small>
            </div>
            <button class="task-primary-btn" type="submit">提交处置</button>
            <p id="handleMessage" class="message"></p>
        </form>
    </section>

    <section class="task-layout">
        <form id="acceptanceForm" class="panel" data-role-only="ADMIN">
            <h2>验收工单</h2>
            <div class="form-row">
                <label for="acceptWorkOrderId">工单 ID</label>
                <input id="acceptWorkOrderId" name="workOrderId" required>
            </div>
            <div class="form-row">
                <label for="acceptResult">验收结果</label>
                <select id="acceptResult" name="result" required>
                    <option value="PASS">通过并关闭</option>
                    <option value="REJECT">驳回继续整改</option>
                </select>
            </div>
            <div class="form-row">
                <label for="acceptComment">验收意见</label>
                <textarea id="acceptComment" name="comment" rows="3" placeholder="验收不通过时必须填写原因"></textarea>
            </div>
            <button class="task-primary-btn" type="submit">提交验收</button>
            <p id="acceptMessage" class="message"></p>
        </form>

        <section class="panel">
            <h2>工单详情</h2>
            <div id="orderDetail" class="table-list">
                <article class="list-row">请选择工单查看详情和流转日志</article>
            </div>
        </section>
    </section>
</main>
</div>
<script src="${pageContext.request.contextPath}/assets/js/app.js"></script>
<script>
    const contextPath = '${pageContext.request.contextPath}';
    WaterInspection.contextPath = contextPath;
    const params = new URLSearchParams(window.location.search);
    if (params.get('recordId')) {
        document.getElementById('recordId').value = params.get('recordId');
    }

    const workOrderStatusLabels = {
        PENDING_ASSIGN: '待分派',
        PROCESSING: '处理中',
        PENDING_ACCEPTANCE: '待验收',
        CLOSED: '已关闭',
        REJECTED: '已驳回',
        RETURNED_PROCESSING: '退回处理中'
    };

    const riskTypeLabels = {
        CRACK: '裂缝',
        RUST: '锈蚀',
        SEEPAGE: '渗漏',
        DEFORMATION: '变形',
        BLOCKAGE: '堵塞',
        OTHER: '其他'
    };

    const riskLevelLabels = {
        LOW: '低',
        MEDIUM: '中',
        HIGH: '高'
    };

    const sourceLabels = {
        AI_REVIEW: 'AI 复核',
        MANUAL: '人工识别'
    };

    let riskTypeCache = [];
    let currentUser = null;

    function byId(id) {
        return document.getElementById(id);
    }

    function labelOf(map, value) {
        return map[value] || value || '-';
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

    function statusClass(value) {
        return 'status-' + String(value || 'unknown').toLowerCase().replace(/_/g, '-');
    }

    function escapeHtml(value) {
        return String(value == null ? '' : value)
            .replace(/&/g, '&amp;')
            .replace(/</g, '&lt;')
            .replace(/>/g, '&gt;')
            .replace(/"/g, '&quot;')
            .replace(/'/g, '&#39;');
    }

    function badgeHtml(value) {
        return '<span class="task-status-badge ' + statusClass(value) + '">' + escapeHtml(labelOf(workOrderStatusLabels, value)) + '</span>';
    }

    function validateImage(file, messageElement) {
        const error = WaterInspection.validateImageFile(file, 10);
        if (error) {
            messageElement.textContent = error;
            return false;
        }
        return true;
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
            setAlert('提交失败：网络或服务异常。', 'error');
        } finally {
            if (submitButton) {
                submitButton.disabled = false;
                submitButton.textContent = submitButton.dataset.originalText || '提交';
            }
        }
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

    async function getJson(url) {
        const response = await fetch(contextPath + url);
        return WaterInspection.parseJsonResponse(response);
    }

    function riskTypeName(riskType) {
        return riskType.typeName || riskTypeLabels[riskType.typeCode] || riskType.typeCode || '-';
    }

    function setRiskTypeControlsDisabled(message) {
        ['riskType', 'riskTypeFilter'].forEach(function (id) {
            const select = byId(id);
            select.innerHTML = '';
            const option = document.createElement('option');
            option.value = '';
            option.textContent = message;
            select.appendChild(option);
            select.disabled = true;
        });
    }

    function renderRiskTypeControls() {
        const manualSelect = byId('riskType');
        const filterSelect = byId('riskTypeFilter');
        manualSelect.innerHTML = '';
        filterSelect.innerHTML = '<option value="">全部</option>';
        riskTypeCache.forEach(function (riskType) {
            const manualOption = document.createElement('option');
            manualOption.value = riskType.typeCode;
            manualOption.textContent = riskTypeName(riskType);
            manualSelect.appendChild(manualOption);

            const filterOption = document.createElement('option');
            filterOption.value = riskType.typeCode;
            filterOption.textContent = riskTypeName(riskType);
            filterSelect.appendChild(filterOption);
        });
        manualSelect.disabled = riskTypeCache.length === 0;
        filterSelect.disabled = riskTypeCache.length === 0;
    }

    async function loadRiskTypes() {
        setRiskTypeControlsDisabled('正在加载隐患类型...');
        let result;
        try {
            const response = await fetch(contextPath + '/api/risk-types?enabled=1');
            result = await WaterInspection.parseJsonResponse(response);
        } catch (error) {
            riskTypeCache = [];
            setRiskTypeControlsDisabled('隐患类型加载失败');
            setAlert('隐患类型加载失败：网络或服务异常。', 'error');
            return;
        }
        if (result.code !== 200 || !result.data) {
            riskTypeCache = [];
            setRiskTypeControlsDisabled('隐患类型加载失败');
            setAlert(result.message || '隐患类型加载失败，请刷新后重试。', 'error');
            return;
        }
        riskTypeCache = Array.isArray(result.data.records) ? result.data.records : [];
        riskTypeCache.forEach(function (riskType) {
            riskTypeLabels[riskType.typeCode] = riskTypeName(riskType);
        });
        if (riskTypeCache.length === 0) {
            setRiskTypeControlsDisabled('暂无可用隐患类型');
            setAlert('暂无可用隐患类型，手动创建工单暂不可提交。', 'info');
            return;
        }
        renderRiskTypeControls();
    }

    async function loadCurrentUser() {
        const result = await getJson('/api/auth/current');
        if (result.code === 200 && result.data) {
            currentUser = result.data;
            WaterInspection.applyRoleVisibility(currentUser);
            return;
        }
        setAlert(result.message || '登录状态读取失败，请重新登录。', 'error');
    }

    function renderOrder(order) {
        return ''
            + '<article class="list-row">'
            + '<strong>' + escapeHtml(order.orderNo || '未编号') + ' / ID ' + escapeHtml(order.id || '-') + '</strong>'
            + '<span>' + escapeHtml(order.facilityName || '-') + ' / ' + escapeHtml(labelOf(riskTypeLabels, order.riskType)) + ' / ' + escapeHtml(labelOf(riskLevelLabels, order.riskLevel)) + '</span>'
            + '<span>来源：' + escapeHtml(labelOf(sourceLabels, order.source)) + '</span>'
            + badgeHtml(order.status)
            + '<span>处置人：' + escapeHtml(order.handlerName || '-') + '</span>'
            + '<button class="task-link-btn" type="button" onclick="loadDetail(' + (Number(order.id) || 0) + ')">详情</button>'
            + '</article>';
    }

    async function loadOrders() {
        const params = new URLSearchParams();
        params.set('pageSize', '20');
        const status = document.getElementById('statusFilter').value;
        const source = document.getElementById('sourceFilter').value;
        const riskType = document.getElementById('riskTypeFilter').value;
        const riskLevel = document.getElementById('riskLevelFilter').value;
        if (status) {
            params.set('status', status);
        }
        if (source) {
            params.set('source', source);
        }
        if (riskType) {
            params.set('riskType', riskType);
        }
        if (riskLevel) {
            params.set('riskLevel', riskLevel);
        }
        clearAlert();
        const orderList = byId('orderList');
        orderList.innerHTML = '<article class="list-row">正在加载工单</article>';
        let result;
        try {
            const response = await fetch(contextPath + '/api/work-orders?' + params.toString());
            result = await WaterInspection.parseJsonResponse(response);
        } catch (error) {
            orderList.innerHTML = '<article class="list-row">工单加载失败：网络或服务异常</article>';
            setAlert('工单加载失败：网络或服务异常。', 'error');
            return;
        }
        if (result.code !== 200 || !result.data) {
            orderList.innerHTML = '<article class="list-row">工单加载失败：' + escapeHtml(result.message || '请检查登录状态或当前用户权限') + '</article>';
            setAlert(result.message || '工单加载失败，请检查登录状态或当前用户权限。', 'error');
            return;
        }
        const records = result.data && Array.isArray(result.data.records) ? result.data.records : [];
        orderList.innerHTML = records.map(renderOrder).join('') || '<article class="list-row">暂无工单</article>';
    }

    async function loadDetail(workOrderId) {
        const detail = byId('orderDetail');
        detail.innerHTML = '<article class="list-row">正在加载工单详情</article>';
        let result;
        try {
            const response = await fetch(contextPath + '/api/work-orders/detail?workOrderId=' + encodeURIComponent(workOrderId));
            result = await WaterInspection.parseJsonResponse(response);
        } catch (error) {
            detail.innerHTML = '<article class="list-row">详情加载失败：网络或服务异常</article>';
            setAlert('详情加载失败：网络或服务异常。', 'error');
            return;
        }
        if (result.code !== 200 || !result.data) {
            detail.innerHTML = '<article class="list-row">详情加载失败：' + escapeHtml(result.message || '请确认当前用户是否有权限查看该工单') + '</article>';
            setAlert(result.message || '详情加载失败，请确认当前用户是否有权限查看该工单。', 'error');
            return;
        }
        const order = result.data;
        byId('assignWorkOrderId').value = order.id || '';
        byId('handleWorkOrderId').value = order.id || '';
        byId('acceptWorkOrderId').value = order.id || '';
        const logs = (order.logs || []).map(function (log) {
            return ''
                + '<article class="list-row">'
                + '<strong>' + escapeHtml(log.action || '状态流转') + '</strong>'
                + '<span>' + escapeHtml(labelOf(workOrderStatusLabels, log.fromStatus)) + ' -> ' + escapeHtml(labelOf(workOrderStatusLabels, log.toStatus)) + '</span>'
                + '<span>' + escapeHtml(log.operatorName || '系统') + ' / ' + escapeHtml(log.createdAt || '') + '</span>'
                + '<span>' + escapeHtml(log.comment || '') + '</span>'
                + '</article>';
        }).join('');
        const recordPhotoLink = order.recordPhotoPath
            ? '<a href="' + contextPath + escapeHtml(order.recordPhotoPath) + '" target="_blank" rel="noopener">查看巡检照片</a>'
            : '';
        const handlePhotoLink = order.handlePhotoPath
            ? '<a href="' + contextPath + escapeHtml(order.handlePhotoPath) + '" target="_blank" rel="noopener">查看整改照片</a>'
            : '';
        detail.innerHTML = ''
            + '<article class="list-row">'
            + '<strong>' + escapeHtml(order.orderNo || '未编号') + '</strong>'
            + badgeHtml(order.status)
            + '<span>' + escapeHtml(order.riskDescription || '暂无隐患描述') + '</span>'
            + '<span>整改建议：' + escapeHtml(order.rectificationSuggestion || '-') + '</span>'
            + '<span>处置结果：' + escapeHtml(order.handleResult || '-') + '</span>'
            + '<span>验收意见：' + escapeHtml(order.acceptanceResult || '-') + '</span>'
            + recordPhotoLink
            + handlePhotoLink
            + '</article>'
            + '<h3>流转日志</h3>'
            + (logs || '<article class="list-row">暂无日志</article>');
    }

    byId('manualForm').addEventListener('submit', async function (event) {
        event.preventDefault();
        const form = event.target;
        const message = byId('manualMessage');
        message.textContent = '';
        await withSubmitLock(form, message, async function () {
            const result = await postForm('/api/work-orders/manual-create', form, false);
            message.textContent = result.message || (result.code === 200 ? '工单创建成功' : '工单创建失败');
            if (result.code === 200) {
                form.reset();
                setAlert(message.textContent, 'success');
                await loadOrders();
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
            message.textContent = result.message || (result.code === 200 ? '工单分派成功' : '工单分派失败');
            if (result.code === 200) {
                setAlert(message.textContent, 'success');
                await loadOrders();
                await loadDetail(result.data.id);
            }
        });
    });

    byId('handleForm').addEventListener('submit', async function (event) {
        event.preventDefault();
        const form = event.target;
        const message = byId('handleMessage');
        message.textContent = '';
        if (!validateImage(byId('handlePhoto').files[0], message)) {
            return;
        }
        await withSubmitLock(form, message, async function () {
            const result = await postForm('/api/work-orders/handle', form, true);
            message.textContent = result.message || (result.code === 200 ? '处置结果已提交' : '处置提交失败');
            if (result.code === 200) {
                setAlert(message.textContent, 'success');
                await loadOrders();
                await loadDetail(result.data.id);
            }
        });
    });

    byId('acceptanceForm').addEventListener('submit', async function (event) {
        event.preventDefault();
        const form = event.target;
        const message = byId('acceptMessage');
        message.textContent = '';
        if (byId('acceptResult').value === 'REJECT' && !byId('acceptComment').value.trim()) {
            message.textContent = '验收不通过时必须填写原因';
            return;
        }
        await withSubmitLock(form, message, async function () {
            const result = await postForm('/api/work-orders/acceptance', form, false);
            message.textContent = result.message || (result.code === 200 ? '验收结果已提交' : '验收提交失败');
            if (result.code === 200) {
                setAlert(message.textContent, 'success');
                await loadOrders();
                await loadDetail(result.data.id);
            }
        });
    });

    byId('refreshBtn').addEventListener('click', loadOrders);
    byId('statusFilter').addEventListener('change', loadOrders);
    byId('sourceFilter').addEventListener('change', loadOrders);
    byId('riskTypeFilter').addEventListener('change', loadOrders);
    byId('riskLevelFilter').addEventListener('change', loadOrders);
    loadCurrentUser().then(function () {
        loadRiskTypes();
        loadOrders();
    });
</script>
</body>
</html>
