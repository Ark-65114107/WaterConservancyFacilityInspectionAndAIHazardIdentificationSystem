<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>巡检任务 - 水利设施巡检工单管理平台</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/app.css?v=20260711-hidden">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/flatpickr/dist/flatpickr.min.css">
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
            <a class="home-nav-item active" data-role-only="ADMIN,INSPECTOR" href="${pageContext.request.contextPath}/pages/tasks.jsp" hidden>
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

    <main class="task-admin-main">
        <header class="task-admin-header">
            <div>
                <p class="home-kicker">Inspection Task Management</p>
                <h1>巡检任务管理</h1>
                <p>统一管理水库、泵站、闸门、堤坝等设施的巡检任务派发与执行状态。</p>
            </div>
        </header>

        <section id="taskAlert" class="task-alert" hidden></section>

        <section class="task-stat-grid" aria-label="任务状态统计">
            <article><span>任务总数</span><strong id="statTotal">--</strong></article>
            <article><span>待派发</span><strong id="statPendingAssign">--</strong></article>
            <article><span>执行中</span><strong id="statInProgress">--</strong></article>
            <article><span>已完成</span><strong id="statCompleted">--</strong></article>
        </section>

        <section class="task-table-panel">
            <div class="task-panel-toolbar">
                <div>
                    <h2>任务列表</h2>
                    <p>操作按钮位于表格左上角，单行任务支持详情、派发、删除等操作。</p>
                </div>
                <div class="task-toolbar-actions">
                    <button id="createTaskBtn" class="task-primary-btn" data-role-only="ADMIN" type="button">创建任务</button>
                    <button id="refreshTaskBtn" class="task-secondary-btn" type="button">刷新</button>
                </div>
            </div>

            <form id="filterForm" class="task-filter-bar">
                <label>
                    <span>任务编号</span>
                    <input id="filterTaskNo" name="taskNo" placeholder="TASK202607080001">
                </label>
                <label>
                    <span>设施名称</span>
                    <input id="filterFacilityName" name="facilityName" placeholder="输入设施名称">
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
                    <span>任务状态</span>
                    <select id="filterStatus" name="status">
                        <option value="">全部状态</option>
                        <option value="PENDING_ASSIGN">待派发</option>
                        <option value="PENDING_ACCEPT">待领取</option>
                        <option value="IN_PROGRESS">执行中</option>
                        <option value="CHECKED_IN">已打卡</option>
                        <option value="COMPLETED">已完成</option>
                        <option value="CANCELLED">已取消</option>
                    </select>
                </label>
                <button class="task-secondary-btn" type="submit">查询</button>
                <button id="resetFilterBtn" class="task-ghost-btn" type="button">重置</button>
            </form>

            <div class="task-table-wrap">
                <table class="task-data-table">
                    <thead>
                    <tr>
                        <th>任务编号</th>
                        <th>设施信息</th>
                        <th>巡检地点</th>
                        <th>巡检人员</th>
                        <th>截止时间</th>
                        <th>状态</th>
                        <th>操作</th>
                    </tr>
                    </thead>
                    <tbody id="taskTableBody">
                    <tr>
                        <td colspan="7" class="task-table-empty">正在加载任务数据</td>
                    </tr>
                    </tbody>
                </table>
            </div>
            <div id="taskPagination" class="list-pagination"></div>
        </section>
    </main>
</div>

<div id="taskModal" class="task-modal" hidden>
    <div class="task-modal-backdrop" data-close-modal></div>
    <section class="task-modal-panel" role="dialog" aria-modal="true" aria-labelledby="taskModalTitle">
        <header class="task-modal-header">
            <div>
                <h2 id="taskModalTitle">创建任务</h2>
                <p id="taskModalHint">填写设施、地点、截止时间等信息后创建巡检任务。</p>
            </div>
            <button class="task-icon-btn" type="button" data-close-modal>关闭</button>
        </header>

        <form id="taskForm" class="task-modal-form">
            <input id="modalTaskId" name="taskId" type="hidden">
            <input id="locationId" name="locationId" type="hidden">
            <div class="task-form-grid">
                <label class="task-form-full">
                    <span>巡检地点</span>
                    <select id="locationSelector" required>
                        <option value="">请选择巡检地点</option>
                    </select>
                </label>
                <label>
                    <span>设施名称</span>
                    <input id="facilityName" name="facilityName" readonly required>
                </label>
                <label>
                    <span>设施类型</span>
                    <input id="facilityType" name="facilityType" type="hidden">
                    <select id="facilityTypeView" disabled>
                        <option value="">请选择</option>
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
                    <span>巡检地点</span>
                    <input id="location" name="location" readonly required>
                </label>
                <label>
                    <span>截止时间</span>
                    <input id="deadline" name="deadline" type="datetime-local" required>
                </label>
                <label>
                    <span>巡检人员</span>
                    <select id="inspectorId" name="inspectorId" required>
                        <option value="">请选择巡检人员</option>
                    </select>
                </label>
                <label>
                    <span>任务编号</span>
                    <input id="taskNoView" disabled placeholder="创建后生成">
                </label>
            </div>
            <label class="task-form-full">
                <span>任务说明</span>
                <textarea id="description" name="description" rows="4"></textarea>
            </label>
            <p id="taskMessage" class="task-form-message"></p>
            <footer class="task-modal-footer">
                <button class="task-ghost-btn" type="button" data-close-modal>取消</button>
                <button id="taskSubmitBtn" class="task-primary-btn" type="submit">保存</button>
            </footer>
        </form>
    </section>
</div>

<div id="assignModal" class="task-modal" hidden>
    <div class="task-modal-backdrop" data-close-assign></div>
    <section class="task-modal-panel task-modal-small" role="dialog" aria-modal="true" aria-labelledby="assignModalTitle">
        <header class="task-modal-header">
            <div>
                <h2 id="assignModalTitle">派发任务</h2>
                <p>将待派发任务指定给巡检人员。</p>
            </div>
            <button class="task-icon-btn" type="button" data-close-assign>关闭</button>
        </header>
        <form id="assignForm" class="task-modal-form">
            <input id="assignTaskId" name="taskId" type="hidden">
            <label class="task-form-full">
                <span>巡检人员</span>
                <select id="assignInspectorId" name="inspectorId" required>
                    <option value="">请选择巡检人员</option>
                </select>
            </label>
            <p id="assignMessage" class="task-form-message"></p>
            <footer class="task-modal-footer">
                <button class="task-ghost-btn" type="button" data-close-assign>取消</button>
                <button id="assignSubmitBtn" class="task-primary-btn" type="submit">确认派发</button>
            </footer>
        </form>
    </section>
</div>

<div id="checkInModal" class="task-modal" hidden>
    <div class="task-modal-backdrop" data-close-checkin></div>
    <section class="task-modal-panel task-modal-small" role="dialog" aria-modal="true" aria-labelledby="checkInModalTitle">
        <header class="task-modal-header">
            <div>
                <h2 id="checkInModalTitle">巡检打卡</h2>
                <p>记录现场打卡地点后进入巡检记录提交流程。</p>
            </div>
            <button class="task-icon-btn" type="button" data-close-checkin>关闭</button>
        </header>
        <form id="checkInForm" class="task-modal-form">
            <input id="checkInTaskId" name="taskId" type="hidden">
            <label class="task-form-full">
                <span>打卡地点</span>
                <input id="checkInLocation" name="checkInLocation" required>
            </label>
            <p id="checkInMessage" class="task-form-message"></p>
            <footer class="task-modal-footer">
                <button class="task-ghost-btn" type="button" data-close-checkin>取消</button>
                <button class="task-primary-btn" type="submit">提交打卡</button>
            </footer>
        </form>
    </section>
</div>

<div id="recordModal" class="task-modal" hidden>
    <div class="task-modal-backdrop" data-close-record></div>
    <section class="task-modal-panel" role="dialog" aria-modal="true" aria-labelledby="recordModalTitle">
        <header class="task-modal-header">
            <div>
                <h2 id="recordModalTitle">提交巡检记录</h2>
                <p>仅已打卡任务可提交记录，提交成功后将自动触发 AI 隐患识别。</p>
            </div>
            <button class="task-icon-btn" type="button" data-close-record>关闭</button>
        </header>
        <form id="recordForm" class="task-modal-form" enctype="multipart/form-data">
            <input id="recordTaskId" name="taskId" type="hidden">
            <div class="record-task-summary" aria-label="任务信息">
                <div>
                    <span>任务编号</span>
                    <strong id="recordTaskNo">-</strong>
                </div>
                <div>
                    <span>设施名称</span>
                    <strong id="recordFacilityName">-</strong>
                </div>
                <div>
                    <span>设施类型</span>
                    <strong id="recordFacilityType">-</strong>
                </div>
                <div>
                    <span>巡检地点</span>
                    <strong id="recordTaskLocation">-</strong>
                </div>
            </div>
            <div class="task-form-grid record-modal-grid">
                <label class="task-form-full">
                    <span>巡检文字记录</span>
                    <textarea id="recordContent" name="content" rows="4" required placeholder="填写现场巡检情况、发现的问题或正常状态"></textarea>
                </label>
                <label class="task-form-full">
                    <span>现场照片</span>
                    <input id="recordPhoto" name="photo" type="file" accept="image/jpeg,image/png,image/webp" required>
                    <small class="field-hint">仅支持 JPG、PNG、WEBP，大小不超过 10MB。</small>
                </label>
                <label>
                    <span>打卡地点/现场位置</span>
                    <input id="recordCheckInLocation" name="checkInLocation" required>
                </label>
                <label>
                    <span>经度</span>
                    <input id="recordLongitude" name="longitude" placeholder="可选">
                </label>
                <label>
                    <span>纬度</span>
                    <input id="recordLatitude" name="latitude" placeholder="可选">
                </label>
                <label>
                    <span>备注</span>
                    <input id="recordRemark" name="remark" placeholder="可选">
                </label>
            </div>
            <p id="recordMessage" class="task-form-message"></p>
            <footer class="task-modal-footer">
                <button class="task-ghost-btn" type="button" data-close-record>取消</button>
                <button id="recordSubmitBtn" class="task-primary-btn" type="submit">提交巡检记录</button>
            </footer>
        </form>
    </section>
</div>

<script src="https://cdn.jsdelivr.net/npm/flatpickr"></script>
<script src="https://cdn.jsdelivr.net/npm/flatpickr/dist/l10n/zh.js"></script>
<script src="${pageContext.request.contextPath}/assets/js/app.js?v=20260711-menu3"></script>
<script>
    const contextPath = '${pageContext.request.contextPath}';
    WaterInspection.contextPath = contextPath;

    const facilityTypeLabels = {
        DAM: '堤坝',
        GATE: '闸门',
        PUMP_STATION: '泵站',
        CHANNEL: '渠道',
        RESERVOIR: '水库',
        CULVERT: '涵洞',
        OTHER: '其他'
    };

    const statusLabels = {
        PENDING_ASSIGN: '待派发',
        PENDING_ACCEPT: '待领取',
        IN_PROGRESS: '执行中',
        CHECKED_IN: '已打卡',
        COMPLETED: '已完成',
        CANCELLED: '已取消'
    };

    const roleLabels = {
        ADMIN: '系统管理员',
        INSPECTOR: '巡检人员',
        HANDLER: '处置人员'
    };

    let taskCache = [];
    let locationCache = [];
    let inspectorCache = [];
    let currentUser = null;
    let currentTaskMode = 'create';
    let currentRecordTask = null;
    let pageState = {page: 1, pageSize: 10, total: 0, totalPages: 0};

    function byId(id) {
        return document.getElementById(id);
    }

    function setAlert(message, type) {
        const alert = byId('taskAlert');
        alert.hidden = false;
        alert.className = 'task-alert ' + (type || 'info');
        alert.textContent = message;
    }

    function clearAlert() {
        byId('taskAlert').hidden = true;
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

    function toDeadlineInputValue(value) {
        if (!value) {
            return '';
        }
        const normalized = String(value).replace(' ', 'T');
        return normalized.length >= 16 ? normalized.substring(0, 16) : normalized;
    }

    function normalizeDeadlineValue(value) {
        if (!value) {
            return '';
        }
        let normalized = String(value).trim().replace('T', ' ');
        if (/^\d{4}-\d{2}-\d{2} \d{2}:\d{2}$/.test(normalized)) {
            normalized += ':00';
        }
        return normalized;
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

    function locationText(location) {
        return (location.locationName || '-') + ' / ' + (location.facilityName || '-') + ' / ' + (location.address || '-');
    }

    function inspectorText(user) {
        return (user.realName || user.username || '-') + '（' + (user.username || '-') + '）';
    }

    function appendOption(select, value, text) {
        const option = document.createElement('option');
        option.value = value == null ? '' : String(value);
        option.textContent = text;
        select.appendChild(option);
        return option;
    }

    function renderInspectorOptions(select, selectedId, currentLabel) {
        select.innerHTML = '';
        appendOption(select, '', inspectorCache.length > 0 ? '请选择巡检人员' : '暂无可用巡检人员');
        inspectorCache.forEach(function (user) {
            appendOption(select, user.id, inspectorText(user));
        });
        if (selectedId && !inspectorCache.some(function (user) {
            return String(user.id) === String(selectedId);
        })) {
            appendOption(select, selectedId, currentLabel || ('当前巡检人员不可用（ID ' + selectedId + '）'));
        }
        select.value = selectedId ? String(selectedId) : '';
        select.disabled = inspectorCache.length === 0 && !selectedId;
    }

    function ensureCurrentLocationOption(task) {
        if (!task.locationId || locationCache.some(function (location) {
            return String(location.id) === String(task.locationId);
        })) {
            return;
        }
        const snapshot = {
            id: task.locationId,
            locationName: '当前任务地点不可用',
            facilityName: task.facilityName,
            facilityType: task.facilityType,
            address: task.location,
            disabledSnapshot: true
        };
        locationCache.push(snapshot);
        appendOption(byId('locationSelector'), snapshot.id, locationText(snapshot) + '（当前快照）');
    }

    function loadLocations() {
        const selector = byId('locationSelector');
        selector.disabled = true;
        selector.innerHTML = '<option value="">正在加载巡检地点...</option>';
        return requestJson('/api/locations?enabled=1&pageSize=100').then(function (result) {
            if (result.code !== 200 || !result.data) {
                locationCache = [];
                selector.innerHTML = '<option value="">巡检地点加载失败</option>';
                setAlert(result.message || '巡检地点加载失败，请刷新后重试', 'error');
                return;
            }
            locationCache = WaterInspection.normalizePageData(result.data).list;
            selector.innerHTML = '';
            const placeholder = document.createElement('option');
            placeholder.value = '';
            placeholder.textContent = locationCache.length > 0 ? '请选择巡检地点' : '暂无可用巡检地点';
            selector.appendChild(placeholder);
            locationCache.forEach(function (location) {
                const option = document.createElement('option');
                option.value = String(location.id);
                option.textContent = locationText(location);
                selector.appendChild(option);
            });
            selector.disabled = locationCache.length === 0;
            if (locationCache.length === 0) {
                setAlert('暂无可用巡检地点，请先维护并启用巡检地点后再创建任务', 'info');
            }
        });
    }

    function loadInspectors() {
        const selector = byId('inspectorId');
        const assignSelector = byId('assignInspectorId');
        selector.disabled = true;
        assignSelector.disabled = true;
        selector.innerHTML = '<option value="">正在加载巡检人员...</option>';
        assignSelector.innerHTML = '<option value="">正在加载巡检人员...</option>';
        return requestJson('/api/users?role=INSPECTOR&status=ENABLED&pageSize=100').then(function (result) {
            if (result.code !== 200 || !result.data) {
                inspectorCache = [];
                selector.innerHTML = '<option value="">巡检人员加载失败</option>';
                assignSelector.innerHTML = '<option value="">巡检人员加载失败</option>';
                setAlert(result.message || '巡检人员加载失败，请刷新后重试', 'error');
                return;
            }
            inspectorCache = WaterInspection.normalizePageData(result.data).list;
            renderInspectorOptions(selector, selector.value);
            renderInspectorOptions(assignSelector, assignSelector.value);
            if (inspectorCache.length === 0) {
                setAlert('暂无可用巡检人员，请先启用巡检人员账号后再创建任务', 'info');
            }
        });
    }

    function applySelectedLocation() {
        const selectedId = byId('locationSelector').value;
        const selected = locationCache.find(function (location) {
            return String(location.id) === selectedId;
        });
        byId('locationId').value = selected ? selected.id : '';
        if (!selected) {
            byId('facilityName').value = '';
            byId('facilityType').value = '';
            byId('facilityTypeView').value = '';
            byId('location').value = '';
            return;
        }
        byId('facilityName').value = selected.facilityName || '';
        byId('facilityType').value = selected.facilityType || '';
        byId('facilityTypeView').value = selected.facilityType || '';
        byId('location').value = selected.address || '';
    }

    function initDeadlinePicker() {
        const deadline = byId('deadline');
        if (!deadline || typeof window.flatpickr !== 'function') {
            return;
        }
        window.flatpickr(deadline, {
            enableTime: true,
            time_24hr: true,
            dateFormat: 'Y-m-d\\TH:i',
            locale: window.flatpickr.l10ns && window.flatpickr.l10ns.zh ? window.flatpickr.l10ns.zh : undefined
        });
    }

    function submitWithLock(form, messageElement, action) {
        const submitButton = form.querySelector('button[type="submit"]');
        if (submitButton && submitButton.disabled) {
            return Promise.resolve();
        }
        if (submitButton) {
            submitButton.disabled = true;
        }
        return action().catch(function () {
            messageElement.textContent = '提交失败：网络或服务异常';
        }).finally(function () {
            if (submitButton) {
                submitButton.disabled = false;
            }
        });
    }

    function validateRecordImage(file, messageElement) {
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

    function buildTaskQuery() {
        const params = new URLSearchParams();
        params.set('page', String(pageState.page));
        params.set('pageSize', String(pageState.pageSize));
        ['taskNo', 'facilityName', 'facilityType', 'status'].forEach(function (name) {
            const value = byId('filter' + name.charAt(0).toUpperCase() + name.slice(1)).value.trim();
            if (value) {
                params.set(name, value);
            }
        });
        return params.toString();
    }

    function updateStats(tasks, total) {
        byId('statTotal').textContent = String(total);
        byId('statPendingAssign').textContent = String(tasks.filter(function (task) {
            return task.status === 'PENDING_ASSIGN';
        }).length);
        byId('statInProgress').textContent = String(tasks.filter(function (task) {
            return task.status === 'IN_PROGRESS' || task.status === 'CHECKED_IN';
        }).length);
        byId('statCompleted').textContent = String(tasks.filter(function (task) {
            return task.status === 'COMPLETED';
        }).length);
    }

    function createCell(text) {
        const td = document.createElement('td');
        td.textContent = text;
        return td;
    }

    function createActionButton(text, className, handler) {
        const button = document.createElement('button');
        button.type = 'button';
        button.className = className;
        button.textContent = text;
        button.addEventListener('click', handler);
        return button;
    }

    function isEditableTask(task) {
        return task && (task.status === 'PENDING_ASSIGN' || task.status === 'PENDING_ACCEPT');
    }

    function renderTasks(tasks) {
        const tbody = byId('taskTableBody');
        tbody.innerHTML = '';

        if (tasks.length === 0) {
            const row = document.createElement('tr');
            const empty = document.createElement('td');
            empty.colSpan = 7;
            empty.className = 'task-table-empty';
            empty.textContent = '暂无巡检任务';
            row.appendChild(empty);
            tbody.appendChild(row);
            return;
        }

        tasks.forEach(function (task) {
            const row = document.createElement('tr');

            const taskNoCell = document.createElement('td');
            const taskNo = document.createElement('strong');
            taskNo.textContent = task.taskNo || '-';
            const taskId = document.createElement('span');
            taskId.textContent = 'ID ' + task.id;
            taskNoCell.appendChild(taskNo);
            taskNoCell.appendChild(taskId);
            row.appendChild(taskNoCell);

            const facilityCell = document.createElement('td');
            const facilityName = document.createElement('strong');
            facilityName.textContent = task.facilityName || '-';
            const facilityType = document.createElement('span');
            facilityType.textContent = labelOf(facilityTypeLabels, task.facilityType);
            facilityCell.appendChild(facilityName);
            facilityCell.appendChild(facilityType);
            row.appendChild(facilityCell);

            row.appendChild(createCell(task.location || '-'));
            row.appendChild(createCell(task.inspectorName || (task.inspectorId ? 'ID ' + task.inspectorId : '未派发')));
            row.appendChild(createCell(formatDateTime(task.deadline)));

            const statusCell = document.createElement('td');
            const badge = document.createElement('span');
            badge.className = 'task-status-badge status-' + String(task.status || '').toLowerCase().replace(/_/g, '-');
            badge.textContent = labelOf(statusLabels, task.status);
            statusCell.appendChild(badge);
            row.appendChild(statusCell);

            const actionCell = document.createElement('td');
            const actions = document.createElement('div');
            actions.className = 'task-row-actions';
            if (WaterInspection.isAdmin(currentUser)) {
                if (isEditableTask(task)) {
                    actions.appendChild(createActionButton('编辑', 'task-link-btn', function () {
                        openEditModal(task.id);
                    }));
                    actions.appendChild(createActionButton('派发', 'task-link-btn', function () {
                        openAssignModal(task);
                    }));
                }
                actions.appendChild(createActionButton('取消', 'task-danger-btn', function () {
                    cancelTask(task);
                }));
            }
            if (WaterInspection.isInspector(currentUser)) {
                if (task.status === 'PENDING_ACCEPT') {
                    actions.appendChild(createActionButton('领取', 'task-link-btn', function () {
                        acceptTask(task);
                    }));
                }
                if (task.status === 'IN_PROGRESS') {
                    actions.appendChild(createActionButton('打卡', 'task-link-btn', function () {
                        openCheckInModal(task);
                    }));
                }
                if (task.status === 'CHECKED_IN') {
                    actions.appendChild(createActionButton('记录', 'task-link-btn', function () {
                        openRecordModal(task);
                    }));
                }
            }
            if (!actions.childNodes.length) {
                const emptyAction = document.createElement('span');
                emptyAction.className = 'record-empty-text';
                emptyAction.textContent = '无可用操作';
                actions.appendChild(emptyAction);
            }
            actionCell.appendChild(actions);
            row.appendChild(actionCell);

            tbody.appendChild(row);
        });
    }

    function loadCurrentUser() {
        return requestJson('/api/auth/current').then(function (result) {
            if (result.code === 200 && result.data) {
                currentUser = result.data;
                WaterInspection.renderCurrentUser(result.data);
                WaterInspection.applyRoleVisibility(currentUser);
            } else {
                WaterInspection.renderCurrentUserFallback('登录状态未知');
            }
        });
    }

    function loadTasks() {
        clearAlert();
        const tbody = byId('taskTableBody');
        tbody.innerHTML = '<tr><td colspan="7" class="task-table-empty">正在加载任务数据</td></tr>';
        return requestJson('/api/tasks?' + buildTaskQuery()).then(function (result) {
            if (result.code !== 200) {
                taskCache = [];
                renderTasks([]);
                updateStats([], 0);
                WaterInspection.renderPagination(byId('taskPagination'), pageState, onPageChange);
                setAlert(result.message || '任务列表加载失败', 'error');
                return;
            }
            const pageData = WaterInspection.normalizePageData(result.data);
            if (pageData.page > 1 && pageData.total > 0 && pageData.list.length === 0) {
                pageState.page = pageData.page - 1;
                return loadTasks();
            }
            pageState = {
                page: pageData.page,
                pageSize: pageData.pageSize,
                total: pageData.total,
                totalPages: pageData.totalPages
            };
            taskCache = pageData.list;
            renderTasks(taskCache);
            updateStats(taskCache, pageData.total);
            WaterInspection.renderPagination(byId('taskPagination'), pageState, onPageChange);
        });
    }

    function onPageChange(page, pageSize) {
        pageState.page = page;
        pageState.pageSize = pageSize;
        loadTasks();
    }

    function resetTaskForm() {
        currentTaskMode = 'create';
        byId('taskForm').reset();
        byId('modalTaskId').value = '';
        byId('locationId').value = '';
        byId('locationSelector').value = '';
        byId('facilityName').value = '';
        byId('facilityType').value = '';
        byId('facilityTypeView').value = '';
        byId('location').value = '';
        byId('inspectorId').value = '';
        byId('taskNoView').value = '';
        byId('taskMessage').textContent = '';
        Array.prototype.forEach.call(byId('taskForm').elements, function (field) {
            if (field.id !== 'taskNoView' && field.id !== 'facilityTypeView') {
                field.disabled = false;
            }
        });
        byId('facilityTypeView').disabled = true;
        byId('taskSubmitBtn').disabled = false;
        byId('taskSubmitBtn').textContent = '保存';
        renderInspectorOptions(byId('inspectorId'), '');
    }

    function openCreateModal() {
        resetTaskForm();
        currentTaskMode = 'create';
        byId('taskModalTitle').textContent = '创建巡检任务';
        byId('taskModalHint').textContent = '填写设施、地点、截止时间等信息后创建巡检任务。';
        byId('taskSubmitBtn').textContent = '创建任务';
        byId('taskModal').hidden = false;
    }

    function fillTaskForm(task) {
        ensureCurrentLocationOption(task);
        byId('modalTaskId').value = task.id || '';
        byId('locationId').value = task.locationId || '';
        byId('locationSelector').value = task.locationId || '';
        byId('facilityName').value = task.facilityName || '';
        byId('facilityType').value = task.facilityType || '';
        byId('facilityTypeView').value = task.facilityType || '';
        byId('location').value = task.location || '';
        byId('deadline').value = toDeadlineInputValue(task.deadline);
        renderInspectorOptions(byId('inspectorId'), task.inspectorId, task.inspectorName ? task.inspectorName + '（当前巡检人员不可用）' : '');
        byId('taskNoView').value = task.taskNo || '';
        byId('description').value = task.description || '';
    }

    function openEditModal(taskId) {
        resetTaskForm();
        currentTaskMode = 'edit';
        byId('taskModalTitle').textContent = '编辑巡检任务';
        byId('taskModalHint').textContent = '可调整地点快照、任务说明、巡检人员与截止时间；已执行任务不可编辑。';
        byId('taskSubmitBtn').disabled = false;
        byId('taskSubmitBtn').textContent = '保存修改';
        byId('taskModal').hidden = false;

        requestJson('/api/tasks/detail?taskId=' + encodeURIComponent(taskId)).then(function (result) {
            if (result.code !== 200) {
                byId('taskMessage').textContent = result.message || '任务详情加载失败';
                return;
            }
            if (!isEditableTask(result.data)) {
                byId('taskMessage').textContent = '当前任务状态不允许编辑';
                byId('taskSubmitBtn').disabled = true;
            }
            fillTaskForm(result.data);
        });
    }

    function closeTaskModal() {
        byId('taskModal').hidden = true;
    }

    function openAssignModal(task) {
        byId('assignForm').reset();
        byId('assignTaskId').value = task.id;
        byId('assignMessage').textContent = '';
        const canPreselect = task.inspectorId && inspectorCache.some(function (user) {
            return String(user.id) === String(task.inspectorId);
        });
        renderInspectorOptions(byId('assignInspectorId'), canPreselect ? task.inspectorId : '');
        byId('assignSubmitBtn').disabled = inspectorCache.length === 0;
        if (inspectorCache.length === 0) {
            byId('assignMessage').textContent = '暂无可用巡检人员，无法派发任务';
        } else if (task.inspectorId && !canPreselect) {
            byId('assignMessage').textContent = '当前巡检人员不可用，请重新选择启用巡检人员';
        }
        byId('assignModal').hidden = false;
    }

    function closeAssignModal() {
        byId('assignModal').hidden = true;
    }

    function openCheckInModal(task) {
        byId('checkInForm').reset();
        byId('checkInTaskId').value = task.id;
        byId('checkInLocation').value = task.checkInLocation || task.location || '';
        byId('checkInMessage').textContent = '';
        byId('checkInModal').hidden = false;
    }

    function closeCheckInModal() {
        byId('checkInModal').hidden = true;
    }

    function openRecordModal(task) {
        currentRecordTask = task;
        byId('recordForm').reset();
        byId('recordTaskId').value = task.id || '';
        byId('recordTaskNo').textContent = task.taskNo || '-';
        byId('recordFacilityName').textContent = task.facilityName || '-';
        byId('recordFacilityType').textContent = labelOf(facilityTypeLabels, task.facilityType);
        byId('recordTaskLocation').textContent = task.location || '-';
        byId('recordCheckInLocation').value = task.checkInLocation || task.location || '';
        byId('recordMessage').textContent = '';
        byId('recordModal').hidden = false;
    }

    function closeRecordModal() {
        byId('recordModal').hidden = true;
        currentRecordTask = null;
    }

    function acceptTask(task) {
        postUrlEncoded('/api/tasks/accept', {taskId: task.id}).then(function (result) {
            if (result.code !== 200) {
                setAlert(result.message || '任务领取失败', 'error');
                return;
            }
            setAlert(result.message || '任务领取成功', 'success');
            loadTasks();
        });
    }

    function cancelTask(task) {
        if (!window.confirm('确认删除该任务吗？当前后端将执行取消任务操作。')) {
            return;
        }
        postUrlEncoded('/api/tasks/cancel', {taskId: task.id}).then(function (result) {
            if (result.code !== 200) {
                setAlert(result.message || '删除任务失败', 'error');
                return;
            }
            setAlert(result.message || '任务已取消', 'success');
            loadTasks();
        });
    }

    byId('createTaskBtn').addEventListener('click', openCreateModal);
    byId('locationSelector').addEventListener('change', applySelectedLocation);
    byId('refreshTaskBtn').addEventListener('click', loadTasks);
    byId('resetFilterBtn').addEventListener('click', function () {
        byId('filterForm').reset();
        pageState.page = 1;
        loadTasks();
    });
    byId('filterForm').addEventListener('submit', function (event) {
        event.preventDefault();
        pageState.page = 1;
        loadTasks();
    });

    Array.prototype.forEach.call(document.querySelectorAll('[data-close-modal]'), function (element) {
        element.addEventListener('click', closeTaskModal);
    });
    Array.prototype.forEach.call(document.querySelectorAll('[data-close-assign]'), function (element) {
        element.addEventListener('click', closeAssignModal);
    });
    Array.prototype.forEach.call(document.querySelectorAll('[data-close-checkin]'), function (element) {
        element.addEventListener('click', closeCheckInModal);
    });
    Array.prototype.forEach.call(document.querySelectorAll('[data-close-record]'), function (element) {
        element.addEventListener('click', closeRecordModal);
    });

    byId('taskForm').addEventListener('submit', function (event) {
        event.preventDefault();
        const form = event.target;
        const message = byId('taskMessage');
        message.textContent = '';
        applySelectedLocation();
        if (!byId('locationSelector').value) {
            message.textContent = '请选择巡检地点';
            return;
        }
        if (!byId('inspectorId').value) {
            message.textContent = '请选择巡检人员';
            return;
        }
        if (!byId('deadline').value) {
            message.textContent = '请选择截止时间';
            return;
        }
        submitWithLock(form, message, function () {
            const payload = new FormData(form);
            payload.set('deadline', normalizeDeadlineValue(byId('deadline').value));
            const endpoint = currentTaskMode === 'edit' ? '/api/tasks/update' : '/api/tasks';
            const successMessage = currentTaskMode === 'edit' ? '任务更新成功' : '任务创建成功';
            const failureMessage = currentTaskMode === 'edit' ? '任务更新失败' : '任务创建失败';
            return postUrlEncoded(endpoint, payload).then(function (result) {
            message.textContent = result.message || (result.code === 200 ? successMessage : failureMessage);
            if (result.code === 200) {
                resetTaskForm();
                closeTaskModal();
                setAlert(result.message || successMessage, 'success');
                loadTasks();
            }
            });
        });
    });

    byId('assignForm').addEventListener('submit', function (event) {
        event.preventDefault();
        const form = event.target;
        const message = byId('assignMessage');
        message.textContent = '';
        if (!byId('assignInspectorId').value) {
            message.textContent = '请选择巡检人员';
            return;
        }
        submitWithLock(form, message, function () {
            return postUrlEncoded('/api/tasks/assign', new FormData(form)).then(function (result) {
            message.textContent = result.message || (result.code === 200 ? '任务派发成功' : '任务派发失败');
            if (result.code === 200) {
                closeAssignModal();
                setAlert(result.message || '任务派发成功', 'success');
                loadTasks();
            }
            });
        });
    });

    byId('checkInForm').addEventListener('submit', function (event) {
        event.preventDefault();
        const form = event.target;
        const message = byId('checkInMessage');
        message.textContent = '';
        submitWithLock(form, message, function () {
            return postUrlEncoded('/api/tasks/check-in', new FormData(form)).then(function (result) {
            message.textContent = result.message || (result.code === 200 ? '巡检打卡成功' : '巡检打卡失败');
            if (result.code === 200) {
                closeCheckInModal();
                setAlert(result.message || '巡检打卡成功', 'success');
                loadTasks();
            }
            });
        });
    });

    byId('recordForm').addEventListener('submit', function (event) {
        event.preventDefault();
        const form = event.target;
        const message = byId('recordMessage');
        message.textContent = '';
        if (!currentRecordTask || currentRecordTask.status !== 'CHECKED_IN') {
            message.textContent = '仅已打卡任务可提交巡检记录';
            return;
        }
        if (!byId('recordContent').value.trim()) {
            message.textContent = '请填写巡检文字记录';
            return;
        }
        if (!byId('recordCheckInLocation').value.trim()) {
            message.textContent = '请填写打卡地点或现场位置';
            return;
        }
        if (!validateRecordImage(byId('recordPhoto').files[0], message)) {
            return;
        }
        submitWithLock(form, message, function () {
            return requestJson('/api/records', {
                method: 'POST',
                body: new FormData(form)
            }).then(function (result) {
                message.textContent = result.message || (result.code === 200 ? '巡检记录提交成功' : '巡检记录提交失败');
                if (result.code === 200) {
                    closeRecordModal();
                    setAlert('巡检记录已提交，AI 识别已自动触发', 'success');
                    loadTasks();
                }
            });
        });
    });

    WaterInspection.bindLogout();
    loadCurrentUser().then(function () {
        initDeadlinePicker();
        loadLocations();
        loadInspectors();
        loadTasks();
    });
</script>
</body>
</html>
