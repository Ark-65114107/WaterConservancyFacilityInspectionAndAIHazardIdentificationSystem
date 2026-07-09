<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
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
        </nav>

        <div class="home-sidebar-note">
            <strong>工单闭环</strong>
            <span>人工确认后建单，经过分派、整改、验收后关闭。</span>
        </div>
    </aside>

<main class="task-admin-main">
    <header class="page-header">
        <div>
            <h1>隐患工单</h1>
            <p>隐患建单、分派、处置、验收与流转日志跟踪</p>
        </div>
        <a class="link-button" href="${pageContext.request.contextPath}/pages/dashboard.jsp">返回首页</a>
    </header>

    <section class="task-layout">
        <form id="manualForm" class="panel">
            <h2>手动创建工单</h2>
            <div class="form-row">
                <label for="recordId">巡检记录 ID</label>
                <input id="recordId" name="recordId" required>
            </div>
            <div class="form-row">
                <label for="riskType">隐患类型</label>
                <select id="riskType" name="riskType" required>
                    <option value="CRACK">裂缝</option>
                    <option value="RUST">锈蚀</option>
                    <option value="SEEPAGE">渗漏</option>
                    <option value="DEFORMATION">变形</option>
                    <option value="BLOCKAGE">堵塞</option>
                    <option value="OTHER">其他</option>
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
            <button type="submit">创建工单</button>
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
                <label for="riskLevelFilter">隐患等级筛选</label>
                <select id="riskLevelFilter">
                    <option value="">全部</option>
                    <option value="LOW">低</option>
                    <option value="MEDIUM">中</option>
                    <option value="HIGH">高</option>
                </select>
            </div>
            <button id="refreshBtn" type="button">刷新</button>
            <div id="orderList" class="table-list"></div>
        </section>
    </section>

    <section class="task-layout">
        <form id="assignForm" class="panel">
            <h2>分派工单</h2>
            <div class="form-row">
                <label for="assignWorkOrderId">工单 ID</label>
                <input id="assignWorkOrderId" name="workOrderId" required>
            </div>
            <div class="form-row">
                <label for="handlerId">处置人员 ID</label>
                <input id="handlerId" name="handlerId" required>
            </div>
            <button type="submit">分派</button>
            <p id="assignMessage" class="message"></p>
        </form>

        <form id="handleForm" class="panel" enctype="multipart/form-data">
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
            </div>
            <button type="submit">提交处置</button>
            <p id="handleMessage" class="message"></p>
        </form>
    </section>

    <section class="task-layout">
        <form id="acceptanceForm" class="panel">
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
                <textarea id="acceptComment" name="comment" rows="3"></textarea>
            </div>
            <button type="submit">提交验收</button>
            <p id="acceptMessage" class="message"></p>
        </form>

        <section class="panel">
            <h2>工单详情</h2>
            <div id="orderDetail" class="table-list"></div>
        </section>
    </section>
</main>
</div>
<script src="${pageContext.request.contextPath}/assets/js/app.js"></script>
<script>
    const contextPath = '${pageContext.request.contextPath}';
    const params = new URLSearchParams(window.location.search);
    if (params.get('recordId')) {
        document.getElementById('recordId').value = params.get('recordId');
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

    function renderOrder(order) {
        return `
            <article class="list-row">
                <strong>${order.orderNo} / ID ${order.id}</strong>
                <span>${order.facilityName || ''} / ${order.riskType} / ${order.riskLevel}</span>
                <span>来源：${order.source}，状态：${order.status}</span>
                <span>处置人：${order.handlerName || '-'}</span>
                <button type="button" onclick="loadDetail(${order.id})">详情</button>
            </article>
        `;
    }

    async function loadOrders() {
        const params = new URLSearchParams();
        params.set('pageSize', '20');
        const status = document.getElementById('statusFilter').value;
        const source = document.getElementById('sourceFilter').value;
        const riskLevel = document.getElementById('riskLevelFilter').value;
        if (status) {
            params.set('status', status);
        }
        if (source) {
            params.set('source', source);
        }
        if (riskLevel) {
            params.set('riskLevel', riskLevel);
        }
        const response = await fetch(contextPath + '/api/work-orders?' + params.toString());
        const result = await WaterInspection.parseJsonResponse(response);
        const orderList = document.getElementById('orderList');
        if (result.code !== 200) {
            orderList.textContent = result.message || '加载失败';
            return;
        }
        orderList.innerHTML = result.data.records.map(renderOrder).join('') || '<article class="list-row">暂无工单</article>';
    }

    async function loadDetail(workOrderId) {
        const response = await fetch(contextPath + '/api/work-orders/detail?workOrderId=' + workOrderId);
        const result = await WaterInspection.parseJsonResponse(response);
        const detail = document.getElementById('orderDetail');
        if (result.code !== 200) {
            detail.textContent = result.message || '加载失败';
            return;
        }
        const order = result.data;
        const logs = (order.logs || []).map(log => `
            <article class="list-row">
                <strong>${log.action}</strong>
                <span>${log.fromStatus || '-'} -> ${log.toStatus || '-'}</span>
                <span>${log.operatorName || ''} / ${log.createdAt || ''}</span>
                <span>${log.comment || ''}</span>
            </article>
        `).join('');
        detail.innerHTML = `
            <article class="list-row">
                <strong>${order.orderNo}</strong>
                <span>${order.riskDescription || ''}</span>
                <span>整改建议：${order.rectificationSuggestion || '-'}</span>
                <span>处置结果：${order.handleResult || '-'}</span>
                <span>验收意见：${order.acceptanceResult || '-'}</span>
                ${order.recordPhotoPath ? `<a href="${contextPath}${order.recordPhotoPath}" target="_blank">查看巡检照片</a>` : ''}
                ${order.handlePhotoPath ? `<a href="${contextPath}${order.handlePhotoPath}" target="_blank">查看整改照片</a>` : ''}
            </article>
            <h3>流转日志</h3>
            ${logs || '<article class="list-row">暂无日志</article>'}
        `;
    }

    document.getElementById('manualForm').addEventListener('submit', async function (event) {
        event.preventDefault();
        const result = await postForm('/api/work-orders/manual-create', event.target, false);
        document.getElementById('manualMessage').textContent = result.message;
        if (result.code === 200) {
            event.target.reset();
            await loadOrders();
        }
    });

    document.getElementById('assignForm').addEventListener('submit', async function (event) {
        event.preventDefault();
        const result = await postForm('/api/work-orders/assign', event.target, false);
        document.getElementById('assignMessage').textContent = result.message;
        if (result.code === 200) {
            await loadOrders();
            await loadDetail(result.data.id);
        }
    });

    document.getElementById('handleForm').addEventListener('submit', async function (event) {
        event.preventDefault();
        const result = await postForm('/api/work-orders/handle', event.target, true);
        document.getElementById('handleMessage').textContent = result.message;
        if (result.code === 200) {
            await loadOrders();
            await loadDetail(result.data.id);
        }
    });

    document.getElementById('acceptanceForm').addEventListener('submit', async function (event) {
        event.preventDefault();
        const result = await postForm('/api/work-orders/acceptance', event.target, false);
        document.getElementById('acceptMessage').textContent = result.message;
        if (result.code === 200) {
            await loadOrders();
            await loadDetail(result.data.id);
        }
    });

    document.getElementById('refreshBtn').addEventListener('click', loadOrders);
    document.getElementById('statusFilter').addEventListener('change', loadOrders);
    document.getElementById('sourceFilter').addEventListener('change', loadOrders);
    document.getElementById('riskLevelFilter').addEventListener('change', loadOrders);
    loadOrders();
</script>
</body>
</html>
