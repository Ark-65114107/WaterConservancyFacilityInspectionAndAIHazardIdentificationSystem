<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>巡检记录 - 水利设施巡检工单管理平台</title>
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
            <a class="home-nav-item active" href="${pageContext.request.contextPath}/pages/records.jsp">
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

    <main class="task-admin-main record-admin-main">
        <header class="task-admin-header">
            <div>
                <p class="home-kicker">Inspection Record Review</p>
                <h1>巡检记录管理</h1>
                <p>查看巡检记录、现场照片和 AI 识别结果，在详情中完成人工复核；AI 未识别或人工发现问题时，可继续手动新增隐患工单。</p>
            </div>
            <div class="task-admin-user">
                <span id="currentRole">加载中</span>
                <strong id="currentUser">当前用户</strong>
            </div>
        </header>

        <section id="recordAlert" class="task-alert" hidden></section>

        <section class="record-submit-panel" data-role-only="INSPECTOR">
            <div class="task-panel-toolbar">
                <div>
                    <h2>提交巡检记录</h2>
                    <p>提交成功后，后端会基于现场照片自动发起 AI 隐患识别。</p>
                </div>
            </div>
            <form id="recordForm" class="record-submit-form" enctype="multipart/form-data">
                <label>
                    <span>任务 ID</span>
                    <input id="taskId" name="taskId" required placeholder="从巡检任务进入时自动带入">
                </label>
                <label class="record-form-wide">
                    <span>巡检文字记录</span>
                    <textarea id="content" name="content" rows="3" required placeholder="填写现场巡检情况、发现的问题或正常状态"></textarea>
                </label>
                <label>
                    <span>现场照片</span>
                    <input id="photo" name="photo" type="file" accept="image/jpeg,image/png,image/webp" required>
                </label>
                <label>
                    <span>记录地点</span>
                    <input id="checkInLocation" name="checkInLocation" placeholder="如：东闸门右岸平台">
                </label>
                <label>
                    <span>备注</span>
                    <input id="remark" name="remark" placeholder="可选">
                </label>
                <button class="task-primary-btn" type="submit">提交记录</button>
            </form>
            <p id="recordMessage" class="task-form-message"></p>
        </section>

        <section class="task-table-panel">
            <div class="task-panel-toolbar">
                <div>
                    <h2>巡检记录列表</h2>
                    <p>设施类型、AI 状态和时间范围筛选控件已预留；当前后端记录列表仅支持任务 ID、巡检人员 ID、设施名称和分页。</p>
                </div>
                <div class="task-toolbar-actions">
                    <button id="refreshBtn" class="task-secondary-btn" type="button">刷新</button>
                </div>
            </div>

            <form id="filterForm" class="record-filter-bar">
                <label>
                    <span>关键词</span>
                    <input id="filterKeyword" name="keyword" placeholder="记录编号 / 设施名称 / 任务 ID">
                </label>
                <label>
                    <span>设施类型</span>
                    <select id="filterFacilityType" name="facilityType">
                        <option value="">全部类型</option>
                        <option value="DAM">堤坝</option>
                        <option value="GATE">闸门</option>
                        <option value="PUMP_STATION">泵站</option>
                        <option value="CHANNEL">渠道</option>
                        <option value="RESERVOIR">水库</option>
                        <option value="CULVERT">涵洞</option>
                        <option value="OTHER">其他</option>
                    </select>
                </label>
                <label>
                    <span>AI 识别状态</span>
                    <select id="filterAiStatus" name="aiStatus">
                        <option value="">全部状态</option>
                        <option value="PENDING_REVIEW">待复核</option>
                        <option value="CONFIRMED">已确认为隐患</option>
                        <option value="NORMAL">已确认无隐患</option>
                        <option value="REJECTED">误报</option>
                        <option value="FAILED">识别失败</option>
                        <option value="NO_RESULT">暂无结果</option>
                    </select>
                </label>
                <label>
                    <span>开始时间</span>
                    <input id="filterStartTime" name="startTime" type="date">
                </label>
                <label>
                    <span>结束时间</span>
                    <input id="filterEndTime" name="endTime" type="date">
                </label>
                <button class="task-secondary-btn" type="submit">查询</button>
                <button id="resetFilterBtn" class="task-ghost-btn" type="button">重置</button>
            </form>

            <div class="task-table-wrap">
                <table class="task-data-table record-data-table">
                    <thead>
                    <tr>
                        <th>记录编号 / 任务信息</th>
                        <th>设施名称或类型</th>
                        <th>巡检人员</th>
                        <th>巡检时间</th>
                        <th>记录状态</th>
                        <th>AI 识别状态</th>
                        <th>操作</th>
                    </tr>
                    </thead>
                    <tbody id="recordTableBody">
                    <tr>
                        <td colspan="7" class="task-table-empty">正在加载巡检记录</td>
                    </tr>
                    </tbody>
                </table>
            </div>
        </section>

    </main>
</div>

<section id="recordDetailModal" class="task-modal record-modal" hidden>
    <div class="task-modal-backdrop" data-modal-close></div>
    <div class="task-modal-panel record-modal-panel" role="dialog" aria-modal="true" aria-labelledby="recordDetailTitle">
        <header class="task-modal-header">
            <div>
                <h2 id="recordDetailTitle">巡检记录详情</h2>
                <p>基础信息、任务信息、文字记录和现场照片预览。</p>
            </div>
            <button class="task-ghost-btn" type="button" data-modal-close>关闭</button>
        </header>
        <div class="record-modal-body">
            <div id="recordDetail" class="record-detail-content"></div>
        </div>
    </div>
</section>

<section id="aiResultModal" class="task-modal record-modal" hidden>
    <div class="task-modal-backdrop" data-modal-close></div>
    <div class="task-modal-panel record-modal-panel" role="dialog" aria-modal="true" aria-labelledby="aiResultTitle">
        <header class="task-modal-header">
            <div>
                <h2 id="aiResultTitle">AI 识别结果</h2>
                <p>AI 结果仅作辅助判断，最终结论以人工复核为准。</p>
            </div>
            <button class="task-ghost-btn" type="button" data-modal-close>关闭</button>
        </header>
        <div class="record-modal-body">
            <div id="aiDetail" class="record-detail-content"></div>
        </div>
    </div>
</section>

<section id="reviewModal" class="task-modal record-modal" hidden>
    <div class="task-modal-backdrop" data-modal-close></div>
    <div class="task-modal-panel record-modal-panel" role="dialog" aria-modal="true" aria-labelledby="reviewTitle">
        <header class="task-modal-header">
            <div>
                <h2 id="reviewTitle">人工复核</h2>
                <p>确认隐患、标记误报或确认无隐患，并可同步生成隐患工单。</p>
            </div>
            <button class="task-ghost-btn" type="button" data-modal-close>关闭</button>
        </header>
        <form id="reviewForm" class="record-action-form record-modal-form">
            <input id="reviewAiResultId" name="aiResultId" type="hidden">
            <label>
                <span>复核结论</span>
                <select id="reviewResult" name="reviewResult" required>
                    <option value="CONFIRMED">确认为隐患</option>
                    <option value="REJECTED">标记为误报</option>
                    <option value="NORMAL">确认无隐患</option>
                </select>
            </label>
            <label>
                <span>修正隐患类型</span>
                <select id="reviewRiskType" name="riskType">
                    <option value="">正在加载隐患类型...</option>
                </select>
            </label>
            <label>
                <span>隐患等级</span>
                <select id="reviewRiskLevel" name="riskLevel">
                    <option value="LOW">低</option>
                    <option value="MEDIUM">中</option>
                    <option value="HIGH">高</option>
                </select>
            </label>
            <label class="record-form-wide">
                <span>复核意见</span>
                <textarea id="reviewComment" name="reviewComment" rows="3"></textarea>
            </label>
            <label class="record-checkbox-row">
                <input id="createWorkOrder" name="createWorkOrder" type="checkbox" value="true">
                <span>同时生成隐患工单</span>
            </label>
            <div class="record-modal-footer">
                <p id="reviewMessage" class="task-form-message"></p>
                <button class="task-primary-btn" type="submit">提交复核</button>
            </div>
        </form>
    </div>
</section>

<section id="manualOrderModal" class="task-modal record-modal" hidden>
    <div class="task-modal-backdrop" data-modal-close></div>
    <div class="task-modal-panel record-modal-panel" role="dialog" aria-modal="true" aria-labelledby="manualOrderTitle">
        <header class="task-modal-header">
            <div>
                <h2 id="manualOrderTitle">手动新增隐患工单</h2>
                <p>AI 未识别、识别失败或现场人工发现问题时，可从当前记录直接建单。</p>
            </div>
            <button class="task-ghost-btn" type="button" data-modal-close>关闭</button>
        </header>
        <form id="manualOrderForm" class="record-action-form record-modal-form">
            <input id="manualRecordId" name="recordId" type="hidden">
            <label>
                <span>隐患类型</span>
                <select id="manualRiskType" name="riskType" required>
                    <option value="">正在加载隐患类型...</option>
                </select>
            </label>
            <label>
                <span>隐患等级</span>
                <select id="manualRiskLevel" name="riskLevel" required>
                    <option value="LOW">低</option>
                    <option value="MEDIUM">中</option>
                    <option value="HIGH">高</option>
                </select>
            </label>
            <label class="record-form-wide">
                <span>隐患描述</span>
                <textarea id="manualDescription" name="riskDescription" rows="3" required></textarea>
            </label>
            <label class="record-form-wide">
                <span>整改建议</span>
                <textarea id="manualSuggestion" name="rectificationSuggestion" rows="3"></textarea>
            </label>
            <div class="record-modal-footer">
                <p id="manualOrderMessage" class="task-form-message"></p>
                <button class="task-primary-btn" type="submit">创建工单</button>
            </div>
        </form>
    </div>
</section>

<script src="${pageContext.request.contextPath}/assets/js/app.js"></script>
<script>
    const contextPath = '${pageContext.request.contextPath}';
    WaterInspection.contextPath = contextPath;

    const roleLabels = {
        ADMIN: '系统管理员',
        INSPECTOR: '巡检人员',
        HANDLER: '处置人员'
    };

    const riskLabels = {
        CRACK: '裂缝',
        RUST: '锈蚀',
        SEEPAGE: '渗漏',
        DEFORMATION: '变形',
        BLOCKAGE: '堵塞',
        NORMAL: '无隐患',
        OTHER: '其他'
    };

    const aiStatusLabels = {
        AUTO_SUGGESTED: 'AI 已建议',
        PENDING_REVIEW: '待人工复核',
        CONFIRMED: '已确认为隐患',
        REJECTED: '已标记误报',
        NORMAL: '确认无隐患',
        FAILED: '识别失败',
        NO_RESULT: '暂无结果'
    };

    let recordCache = [];
    let aiStatusCache = {};
    let riskTypeCache = [];
    let currentRecordId = '';
    let currentUser = null;

    function byId(id) {
        return document.getElementById(id);
    }

    function setAlert(message, type) {
        const alert = byId('recordAlert');
        alert.hidden = false;
        alert.className = 'task-alert ' + (type || 'info');
        alert.textContent = message;
    }

    function clearAlert() {
        byId('recordAlert').hidden = true;
    }

    function openModal(id) {
        const modal = byId(id);
        if (!modal) {
            return;
        }
        modal.hidden = false;
        document.body.classList.add('record-modal-open');
    }

    function closeModal(modal) {
        if (!modal) {
            return;
        }
        modal.hidden = true;
        resetModalState(modal.id);
        if (!document.querySelector('.record-modal:not([hidden])')) {
            document.body.classList.remove('record-modal-open');
        }
    }

    function resetModalState(modalId) {
        if (modalId === 'reviewModal') {
            byId('reviewForm').reset();
            byId('reviewAiResultId').value = '';
            byId('reviewMessage').textContent = '';
            renderRiskTypeSelects();
        }
        if (modalId === 'manualOrderModal') {
            byId('manualOrderForm').reset();
            byId('manualRecordId').value = '';
            byId('manualOrderMessage').textContent = '';
            renderRiskTypeSelects();
        }
        if (modalId === 'recordDetailModal') {
            byId('recordDetail').innerHTML = '';
        }
        if (modalId === 'aiResultModal') {
            byId('aiDetail').innerHTML = '';
        }
    }

    function labelOf(map, value) {
        return map[value] || value || '-';
    }

    function formatDateTime(value) {
        if (!value) {
            return '-';
        }
        return String(value).replace('T', ' ');
    }

    function formatConfidence(value) {
        const number = Number(value);
        if (Number.isNaN(number)) {
            return '-';
        }
        return Math.round(number * 100) + '%';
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

    function riskTypeName(riskType) {
        return riskType.typeName || riskLabels[riskType.typeCode] || riskType.typeCode || '-';
    }

    function setRiskTypeSelectsDisabled(message) {
        ['reviewRiskType', 'manualRiskType'].forEach(function (id) {
            const select = byId(id);
            select.innerHTML = '';
            const option = document.createElement('option');
            option.value = '';
            option.textContent = message;
            select.appendChild(option);
            select.disabled = true;
        });
    }

    function renderRiskTypeSelects() {
        ['reviewRiskType', 'manualRiskType'].forEach(function (id) {
            const select = byId(id);
            select.innerHTML = '';
            riskTypeCache.forEach(function (riskType) {
                const option = document.createElement('option');
                option.value = riskType.typeCode;
                option.textContent = riskTypeName(riskType);
                select.appendChild(option);
            });
            select.disabled = riskTypeCache.length === 0;
        });
    }

    function loadRiskTypes() {
        setRiskTypeSelectsDisabled('正在加载隐患类型...');
        return requestJson('/api/risk-types?enabled=1').then(function (result) {
            if (result.code !== 200 || !result.data) {
                riskTypeCache = [];
                setRiskTypeSelectsDisabled('隐患类型加载失败');
                setAlert(result.message || '隐患类型加载失败，请刷新后重试', 'error');
                return;
            }
            riskTypeCache = Array.isArray(result.data.records) ? result.data.records : [];
            riskTypeCache.forEach(function (riskType) {
                riskLabels[riskType.typeCode] = riskTypeName(riskType);
            });
            if (riskTypeCache.length === 0) {
                setRiskTypeSelectsDisabled('暂无可用隐患类型');
                setAlert('暂无可用隐患类型，AI 复核建单和手动建单暂不可提交', 'info');
                return;
            }
            renderRiskTypeSelects();
        });
    }

    function validateImage(file, messageElement) {
        if (!file) {
            messageElement.textContent = '请上传现场照片';
            return false;
        }
        const error = WaterInspection.validateImageFile(file, 10);
        if (error) {
            messageElement.textContent = error;
            return false;
        }
        return true;
    }

    function submitWithLock(form, action) {
        const submitButton = form.querySelector('button[type="submit"]');
        if (submitButton && submitButton.disabled) {
            return Promise.resolve();
        }
        if (submitButton) {
            submitButton.disabled = true;
        }
        return action().catch(function () {
            setAlert('提交失败：网络或服务异常', 'error');
        }).finally(function () {
            if (submitButton) {
                submitButton.disabled = false;
            }
        });
    }

    function buildRecordQuery() {
        const params = new URLSearchParams();
        params.set('pageSize', '50');

        const keyword = byId('filterKeyword').value.trim();
        if (/^\d+$/.test(keyword)) {
            params.set('taskId', keyword);
        } else if (keyword) {
            params.set('facilityName', keyword);
        }
        return params.toString();
    }

    function getUnsupportedFilterNames() {
        const names = [];
        if (byId('filterFacilityType').value) {
            names.push('设施类型');
        }
        if (byId('filterAiStatus').value) {
            names.push('AI 识别状态');
        }
        if (byId('filterStartTime').value || byId('filterEndTime').value) {
            names.push('时间范围');
        }
        return names;
    }

    function statusClass(value) {
        return 'status-' + String(value || 'no-result').toLowerCase().replace(/_/g, '-');
    }

    function createBadge(text, value) {
        const badge = document.createElement('span');
        badge.className = 'task-status-badge ' + statusClass(value);
        badge.textContent = text;
        return badge;
    }

    function createCell(text) {
        const td = document.createElement('td');
        td.textContent = text;
        return td;
    }

    function createActionButton(text, handler, adminOnly) {
        const button = document.createElement('button');
        button.type = 'button';
        button.className = 'task-link-btn';
        button.textContent = text;
        if (adminOnly) {
            button.setAttribute('data-admin-only', '');
        }
        button.addEventListener('click', handler);
        return button;
    }

    function renderRecords(records) {
        const tbody = byId('recordTableBody');
        tbody.innerHTML = '';

        if (records.length === 0) {
            const row = document.createElement('tr');
            const empty = document.createElement('td');
            empty.colSpan = 7;
            empty.className = 'task-table-empty';
            empty.textContent = '暂无巡检记录';
            row.appendChild(empty);
            tbody.appendChild(row);
            return;
        }

        records.forEach(function (record) {
            const row = document.createElement('tr');

            const recordCell = document.createElement('td');
            const recordNo = document.createElement('strong');
            recordNo.textContent = 'REC-' + String(record.id || '').padStart(6, '0');
            const taskInfo = document.createElement('span');
            taskInfo.textContent = (record.taskNo || '任务未编号') + ' / 任务 ID ' + (record.taskId || '-');
            recordCell.appendChild(recordNo);
            recordCell.appendChild(taskInfo);
            row.appendChild(recordCell);

            const facilityCell = document.createElement('td');
            const facility = document.createElement('strong');
            facility.textContent = record.facilityName || '-';
            const facilityType = document.createElement('span');
            facilityType.textContent = '设施类型以后端任务数据为准';
            facilityCell.appendChild(facility);
            facilityCell.appendChild(facilityType);
            row.appendChild(facilityCell);

            row.appendChild(createCell(record.inspectorName || (record.inspectorId ? 'ID ' + record.inspectorId : '-')));
            row.appendChild(createCell(formatDateTime(record.createdAt)));

            const recordStatusCell = document.createElement('td');
            recordStatusCell.appendChild(createBadge('已提交', 'COMPLETED'));
            row.appendChild(recordStatusCell);

            const aiStatus = aiStatusCache[record.id] || 'NO_RESULT';
            const aiStatusCell = document.createElement('td');
            aiStatusCell.appendChild(createBadge(labelOf(aiStatusLabels, aiStatus), aiStatus));
            row.appendChild(aiStatusCell);

            const actionCell = document.createElement('td');
            const actions = document.createElement('div');
            actions.className = 'task-row-actions record-row-actions';
            actions.appendChild(createActionButton('查看详情', function () {
                openRecordDetailModal(record.id);
            }));
            actions.appendChild(createActionButton('AI 结果', function () {
                openAiResultModal(record.id);
            }));
            actions.appendChild(createActionButton('人工复核', function () {
                openReviewModal(record.id);
            }, true));
            actions.appendChild(createActionButton('新增工单', function () {
                openManualOrderModal(record.id);
            }, true));
            actionCell.appendChild(actions);
            row.appendChild(actionCell);

            tbody.appendChild(row);
        });
        if (currentUser) {
            WaterInspection.applyRoleVisibility(currentUser, tbody);
        }
    }

    function updateAiStatus(recordId, status) {
        aiStatusCache[recordId] = status || 'NO_RESULT';
        renderRecords(recordCache);
    }

    function loadAiStatusForList(records) {
        records.forEach(function (record) {
            requestJson('/api/ai-risk/result?recordId=' + encodeURIComponent(record.id)).then(function (result) {
                if (result.code === 200 && result.data) {
                    updateAiStatus(record.id, result.data.reviewStatus || 'PENDING_REVIEW');
                } else {
                    updateAiStatus(record.id, 'NO_RESULT');
                }
            });
        });
    }

    function renderRecordDetail(record) {
        currentRecordId = record.id || '';
        byId('manualRecordId').value = record.id || '';
        const photoPath = record.photoPath ? contextPath + record.photoPath : '';
        const detail = byId('recordDetail');
        detail.innerHTML = '';

        const grid = document.createElement('dl');
        grid.className = 'record-info-grid';
        [
            ['记录编号', 'REC-' + String(record.id || '').padStart(6, '0')],
            ['任务信息', (record.taskNo || '任务未编号') + ' / 任务 ID ' + (record.taskId || '-')],
            ['设施名称', record.facilityName || '-'],
            ['巡检人员', record.inspectorName || (record.inspectorId ? 'ID ' + record.inspectorId : '-')],
            ['巡检时间', formatDateTime(record.createdAt)],
            ['记录地点', record.checkInLocation || '-'],
            ['备注', record.remark || '-']
        ].forEach(function (item) {
            const wrap = document.createElement('div');
            const term = document.createElement('dt');
            const desc = document.createElement('dd');
            term.textContent = item[0];
            desc.textContent = item[1];
            wrap.appendChild(term);
            wrap.appendChild(desc);
            grid.appendChild(wrap);
        });
        detail.appendChild(grid);

        const contentBlock = document.createElement('article');
        contentBlock.className = 'record-text-block';
        const contentTitle = document.createElement('strong');
        contentTitle.textContent = '巡检文字记录';
        const content = document.createElement('p');
        content.textContent = record.content || '-';
        contentBlock.appendChild(contentTitle);
        contentBlock.appendChild(content);
        detail.appendChild(contentBlock);

        const photoBlock = document.createElement('article');
        photoBlock.className = 'record-photo-block';
        const photoTitle = document.createElement('strong');
        photoTitle.textContent = '现场照片';
        photoBlock.appendChild(photoTitle);
        if (photoPath) {
            const image = document.createElement('img');
            image.src = photoPath;
            image.alt = '现场照片';
            const link = document.createElement('a');
            link.href = photoPath;
            link.target = '_blank';
            link.rel = 'noopener';
            link.textContent = '打开原图';
            photoBlock.appendChild(image);
            photoBlock.appendChild(link);
        } else {
            const empty = document.createElement('p');
            empty.textContent = '暂无现场照片';
            photoBlock.appendChild(empty);
        }
        detail.appendChild(photoBlock);
    }

    function renderAiDetail(result, record) {
        byId('reviewAiResultId').value = result.id || '';
        byId('reviewRiskType').value = result.riskType && result.riskType !== 'NORMAL' ? result.riskType : '';
        byId('manualDescription').value = result.description || '';
        updateAiStatus(record.id, result.reviewStatus || 'PENDING_REVIEW');

        const detail = byId('aiDetail');
        detail.innerHTML = '';

        const grid = document.createElement('dl');
        grid.className = 'record-info-grid';
        [
            ['识别状态', labelOf(aiStatusLabels, result.reviewStatus)],
            ['设施类型', record.facilityName || '-'],
            ['主隐患类型', labelOf(riskLabels, result.riskType)],
            ['置信度', formatConfidence(result.confidence)],
            ['识别时间', formatDateTime(result.recognizedAt)],
            ['失败原因', result.reviewStatus === 'FAILED' ? (result.description || '-') : '-']
        ].forEach(function (item) {
            const wrap = document.createElement('div');
            const term = document.createElement('dt');
            const desc = document.createElement('dd');
            term.textContent = item[0];
            desc.textContent = item[1];
            wrap.appendChild(term);
            wrap.appendChild(desc);
            grid.appendChild(wrap);
        });
        detail.appendChild(grid);

        const analysis = document.createElement('article');
        analysis.className = 'record-text-block';
        const analysisTitle = document.createElement('strong');
        analysisTitle.textContent = 'AI 分析说明';
        const analysisText = document.createElement('p');
        analysisText.textContent = result.description || '暂无分析说明';
        analysis.appendChild(analysisTitle);
        analysis.appendChild(analysisText);
        detail.appendChild(analysis);

        const candidateList = document.createElement('div');
        candidateList.className = 'record-candidate-list';
        const title = document.createElement('strong');
        title.textContent = '候选隐患';
        candidateList.appendChild(title);

        const candidates = Array.isArray(result.candidates) ? result.candidates : [];
        if (candidates.length === 0) {
            const empty = document.createElement('p');
            empty.className = 'record-empty-text';
            empty.textContent = '暂无候选隐患';
            candidateList.appendChild(empty);
        } else {
            candidates.forEach(function (candidate, index) {
                const item = document.createElement('article');
                item.className = 'record-candidate-item';
                const name = document.createElement('strong');
                name.textContent = (candidate.sortOrder || index + 1) + '. ' + labelOf(riskLabels, candidate.riskType);
                const confidence = document.createElement('span');
                confidence.textContent = '置信度：' + formatConfidence(candidate.confidence);
                const desc = document.createElement('p');
                desc.textContent = candidate.description || '暂无说明';
                item.appendChild(name);
                item.appendChild(confidence);
                item.appendChild(desc);
                candidateList.appendChild(item);
            });
        }
        detail.appendChild(candidateList);
    }

    function renderNoAiResult(message) {
        byId('reviewAiResultId').value = '';
        updateAiStatus(currentRecordId, 'NO_RESULT');
        const detail = byId('aiDetail');
        detail.innerHTML = '<article class="record-empty-state"><strong>暂无 AI 识别结果</strong><p></p></article>';
        detail.querySelector('p').textContent = message || '记录提交后会自动触发 AI 识别；如果长时间无结果，请检查模型配置或后台任务日志。';
    }

    function fetchRecordDetail(recordId) {
        currentRecordId = recordId || '';
        return requestJson('/api/records/detail?recordId=' + encodeURIComponent(recordId)).then(function (detailResult) {
            if (detailResult.code !== 200 || !detailResult.data) {
                setAlert(detailResult.message || '记录详情加载失败', 'error');
                return null;
            }
            return detailResult.data;
        });
    }

    function loadAiResult(recordId, record) {
        return requestJson('/api/ai-risk/result?recordId=' + encodeURIComponent(recordId)).then(function (aiResult) {
            if (aiResult.code === 200 && aiResult.data) {
                renderAiDetail(aiResult.data, record);
                return aiResult.data;
            }
            renderNoAiResult(aiResult.message);
            return null;
        });
    }

    function openRecordDetailModal(recordId) {
        openModal('recordDetailModal');
        byId('recordDetail').innerHTML = '<p class="record-empty-text">正在加载巡检记录详情...</p>';
        fetchRecordDetail(recordId).then(function (record) {
            if (record) {
                renderRecordDetail(record);
            } else {
                byId('recordDetail').innerHTML = '<p class="record-empty-text">记录详情加载失败</p>';
            }
        });
    }

    function openAiResultModal(recordId) {
        openModal('aiResultModal');
        byId('aiDetail').innerHTML = '<p class="record-empty-text">正在加载 AI 识别结果...</p>';
        fetchRecordDetail(recordId).then(function (record) {
            if (!record) {
                byId('aiDetail').innerHTML = '<p class="record-empty-text">AI 结果加载失败</p>';
                return;
            }
            loadAiResult(recordId, record);
        });
    }

    function openReviewModal(recordId) {
        resetModalState('reviewModal');
        openModal('reviewModal');
        byId('reviewMessage').textContent = '';
        byId('reviewAiResultId').value = '';
        fetchRecordDetail(recordId).then(function (record) {
            if (!record) {
                byId('reviewMessage').textContent = '记录详情加载失败，暂不能复核';
                return;
            }
            loadAiResult(recordId, record).then(function (aiResult) {
                if (!aiResult) {
                    byId('reviewMessage').textContent = '暂无 AI 识别结果，不能提交 AI 复核；可使用手动新增隐患工单入口。';
                }
            });
        });
    }

    function openManualOrderModal(recordId) {
        resetModalState('manualOrderModal');
        currentRecordId = recordId || '';
        byId('manualRecordId').value = recordId || '';
        byId('manualOrderMessage').textContent = '';
        openModal('manualOrderModal');
        fetchRecordDetail(recordId).then(function (record) {
            if (!record) {
                byId('manualOrderMessage').textContent = '记录详情加载失败，请刷新列表后重试';
            }
        });
    }

    function loadRecords() {
        clearAlert();
        byId('recordTableBody').innerHTML = '<tr><td colspan="7" class="task-table-empty">正在加载巡检记录</td></tr>';
        const unsupported = getUnsupportedFilterNames();
        if (unsupported.length > 0) {
            setAlert(unsupported.join('、') + '筛选需要后端接口支持，当前不会在前端伪造筛选结果。', 'info');
        }

        requestJson('/api/records?' + buildRecordQuery()).then(function (result) {
            if (result.code !== 200 || !result.data) {
                recordCache = [];
                renderRecords([]);
                setAlert(result.message || '巡检记录加载失败', 'error');
                return;
            }
            recordCache = Array.isArray(result.data.records) ? result.data.records : [];
            aiStatusCache = {};
            renderRecords(recordCache);
            loadAiStatusForList(recordCache);
        });
    }

    function loadCurrentUser() {
        requestJson('/api/auth/current').then(function (result) {
            if (result.code === 200 && result.data) {
                byId('currentUser').textContent = result.data.realName || result.data.username || '当前用户';
                byId('currentRole').textContent = roleLabels[result.data.role] || result.data.role || '已登录';
                currentUser = result.data;
                WaterInspection.applyRoleVisibility(currentUser);
                return;
            }
            byId('currentRole').textContent = '未登录';
        });
    }

    const params = new URLSearchParams(window.location.search);
    if (params.get('taskId')) {
        byId('taskId').value = params.get('taskId');
        byId('filterKeyword').value = params.get('taskId');
    }

    byId('recordForm').addEventListener('submit', function (event) {
        event.preventDefault();
        const form = event.target;
        const message = byId('recordMessage');
        message.textContent = '';
        const photo = byId('photo').files[0];
        if (!validateImage(photo, message)) {
            return;
        }
        submitWithLock(form, function () {
            return requestJson('/api/records', {
            method: 'POST',
            body: new FormData(form)
        }).then(function (result) {
            message.textContent = result.message || (result.code === 200 ? '巡检记录提交成功' : '巡检记录提交失败');
            if (result.code === 200) {
                form.reset();
                setAlert('巡检记录已提交，AI 识别已由后端自动触发。', 'success');
                loadRecords();
                if (result.data && result.data.id) {
                    openRecordDetailModal(result.data.id);
                }
            }
            });
        });
    });

    byId('reviewForm').addEventListener('submit', function (event) {
        event.preventDefault();
        byId('reviewMessage').textContent = '';
        const aiResultId = byId('reviewAiResultId').value;
        if (!aiResultId) {
            byId('reviewMessage').textContent = '暂无 AI 识别结果，不能提交 AI 复核；可使用手动新增隐患工单入口。';
            return;
        }
        const data = new FormData(event.target);
        data.set('createWorkOrder', byId('createWorkOrder').checked ? 'true' : 'false');
        submitWithLock(event.target, function () {
            return postUrlEncoded('/api/ai-risk/review', data).then(function (result) {
            byId('reviewMessage').textContent = result.message || (result.code === 200 ? '复核已提交' : '复核提交失败');
            if (result.code === 200 && currentRecordId) {
                setAlert(result.message || 'AI 复核已提交', 'success');
                loadRecords();
                closeModal(byId('reviewModal'));
                openAiResultModal(currentRecordId);
            }
            });
        });
    });

    byId('manualOrderForm').addEventListener('submit', function (event) {
        event.preventDefault();
        byId('manualOrderMessage').textContent = '';
        submitWithLock(event.target, function () {
            return postUrlEncoded('/api/work-orders/manual-create', new FormData(event.target)).then(function (result) {
            byId('manualOrderMessage').textContent = result.message || (result.code === 200 ? '工单已创建' : '工单创建失败');
            if (result.code === 200) {
                byId('manualOrderForm').reset();
                byId('manualRecordId').value = '';
                setAlert(result.message || '手动工单已创建', 'success');
                closeModal(byId('manualOrderModal'));
                loadRecords();
            }
            });
        });
    });

    byId('filterForm').addEventListener('submit', function (event) {
        event.preventDefault();
        loadRecords();
    });
    byId('resetFilterBtn').addEventListener('click', function () {
        byId('filterForm').reset();
        loadRecords();
    });
    byId('refreshBtn').addEventListener('click', loadRecords);
    Array.prototype.forEach.call(document.querySelectorAll('[data-modal-close]'), function (element) {
        element.addEventListener('click', function (event) {
            closeModal(event.target.closest('.record-modal'));
        });
    });
    document.addEventListener('keydown', function (event) {
        if (event.key === 'Escape') {
            const modal = document.querySelector('.record-modal:not([hidden])');
            closeModal(modal);
        }
    });

    loadCurrentUser();
    loadRiskTypes();
    loadRecords();
</script>
</body>
</html>
