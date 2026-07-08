<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <title>巡检记录</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/app.css">
</head>
<body>
<main class="dashboard">
    <header class="page-header">
        <div>
            <h1>巡检记录</h1>
            <p>提交现场记录和照片，在记录详情中查看 AI 识别结果、人工复核并生成隐患工单</p>
        </div>
        <a class="link-button" href="${pageContext.request.contextPath}/pages/dashboard.jsp">返回首页</a>
    </header>

    <section class="task-layout">
        <form id="recordForm" class="panel" enctype="multipart/form-data">
            <h2>提交记录</h2>
            <div class="form-row">
                <label for="taskId">任务 ID</label>
                <input id="taskId" name="taskId" required>
            </div>
            <div class="form-row">
                <label for="content">巡检内容</label>
                <textarea id="content" name="content" rows="5" required></textarea>
            </div>
            <div class="form-row">
                <label for="photo">现场照片</label>
                <input id="photo" name="photo" type="file" accept="image/jpeg,image/png,image/webp" required>
            </div>
            <div class="form-row">
                <label for="checkInLocation">记录地点</label>
                <input id="checkInLocation" name="checkInLocation">
            </div>
            <div class="form-row">
                <label for="remark">备注</label>
                <input id="remark" name="remark">
            </div>
            <button type="submit">提交记录</button>
            <p id="recordMessage" class="message"></p>
        </form>

        <section class="panel">
            <h2>记录列表</h2>
            <button id="refreshBtn" type="button">刷新</button>
            <div id="recordList" class="table-list"></div>
        </section>
    </section>

    <section id="recordDetailPanel" class="panel" hidden>
        <h2>巡检记录详情</h2>
        <div id="recordDetail" class="table-list"></div>

        <h2>AI 识别结果</h2>
        <div id="aiDetail" class="table-list"></div>

        <section class="task-layout">
            <form id="reviewForm" class="panel">
                <h2>人工复核</h2>
                <input id="reviewAiResultId" name="aiResultId" type="hidden">
                <div class="form-row">
                    <label for="reviewResult">复核结论</label>
                    <select id="reviewResult" name="reviewResult" required>
                        <option value="CONFIRMED">确认存在隐患</option>
                        <option value="NORMAL">确认无隐患</option>
                        <option value="REJECTED">驳回 AI 结果</option>
                    </select>
                </div>
                <div class="form-row">
                    <label for="reviewRiskType">隐患类型</label>
                    <select id="reviewRiskType" name="riskType">
                        <option value="CRACK">裂缝</option>
                        <option value="RUST">锈蚀</option>
                        <option value="SEEPAGE">渗漏</option>
                        <option value="DEFORMATION">变形</option>
                        <option value="BLOCKAGE">堵塞</option>
                        <option value="OTHER">其他</option>
                    </select>
                </div>
                <div class="form-row">
                    <label for="reviewRiskLevel">隐患等级</label>
                    <select id="reviewRiskLevel" name="riskLevel">
                        <option value="LOW">低</option>
                        <option value="MEDIUM">中</option>
                        <option value="HIGH">高</option>
                    </select>
                </div>
                <div class="form-row inline-row">
                    <label>
                        <input id="createWorkOrder" name="createWorkOrder" type="checkbox" value="true">
                        复核确认后生成隐患工单
                    </label>
                </div>
                <div class="form-row">
                    <label for="reviewComment">复核说明</label>
                    <textarea id="reviewComment" name="reviewComment" rows="3"></textarea>
                </div>
                <button type="submit">提交复核</button>
                <p id="reviewMessage" class="message"></p>
            </form>

            <form id="manualOrderForm" class="panel">
                <h2>手动新增隐患工单</h2>
                <input id="manualRecordId" name="recordId" type="hidden">
                <div class="form-row">
                    <label for="manualRiskType">隐患类型</label>
                    <select id="manualRiskType" name="riskType" required>
                        <option value="CRACK">裂缝</option>
                        <option value="RUST">锈蚀</option>
                        <option value="SEEPAGE">渗漏</option>
                        <option value="DEFORMATION">变形</option>
                        <option value="BLOCKAGE">堵塞</option>
                        <option value="OTHER">其他</option>
                    </select>
                </div>
                <div class="form-row">
                    <label for="manualRiskLevel">隐患等级</label>
                    <select id="manualRiskLevel" name="riskLevel" required>
                        <option value="LOW">低</option>
                        <option value="MEDIUM">中</option>
                        <option value="HIGH">高</option>
                    </select>
                </div>
                <div class="form-row">
                    <label for="manualDescription">隐患描述</label>
                    <textarea id="manualDescription" name="riskDescription" rows="3" required></textarea>
                </div>
                <div class="form-row">
                    <label for="manualSuggestion">整改建议</label>
                    <textarea id="manualSuggestion" name="rectificationSuggestion" rows="3"></textarea>
                </div>
                <button type="submit">手动创建工单</button>
                <p id="manualOrderMessage" class="message"></p>
            </form>
        </section>
    </section>
</main>
<script src="${pageContext.request.contextPath}/assets/js/app.js"></script>
<script>
    const contextPath = '${pageContext.request.contextPath}';
    const message = document.getElementById('recordMessage');
    const recordList = document.getElementById('recordList');
    const recordDetailPanel = document.getElementById('recordDetailPanel');
    const recordDetail = document.getElementById('recordDetail');
    const aiDetail = document.getElementById('aiDetail');
    const reviewMessage = document.getElementById('reviewMessage');
    const manualOrderMessage = document.getElementById('manualOrderMessage');
    const params = new URLSearchParams(window.location.search);
    if (params.get('taskId')) {
        document.getElementById('taskId').value = params.get('taskId');
    }

    const riskLabels = {
        CRACK: '裂缝',
        RUST: '锈蚀',
        SEEPAGE: '渗漏',
        DEFORMATION: '变形',
        BLOCKAGE: '堵塞',
        NORMAL: '无隐患',
        OTHER: '其他'
    };

    const reviewLabels = {
        AUTO_SUGGESTED: 'AI 自动建议',
        PENDING_REVIEW: '待人工复核',
        CONFIRMED: '已确认隐患',
        REJECTED: '已驳回',
        NORMAL: '确认无隐患',
        FAILED: '识别失败'
    };

    function escapeHtml(value) {
        return String(value == null ? '' : value)
            .replace(/&/g, '&amp;')
            .replace(/</g, '&lt;')
            .replace(/>/g, '&gt;')
            .replace(/"/g, '&quot;')
            .replace(/'/g, '&#39;');
    }

    function labelOf(map, value) {
        return map[value] || value || '暂无';
    }

    function formatConfidence(value) {
        const number = Number(value);
        if (Number.isNaN(number)) {
            return '暂无';
        }
        return Math.round(number * 100) + '%';
    }

    async function requestJson(url, options) {
        const response = await fetch(contextPath + url, options);
        return WaterInspection.parseJsonResponse(response);
    }

    async function loadRecords() {
        const result = await requestJson('/api/records?pageSize=20');
        if (result.code !== 200) {
            recordList.textContent = result.message || '加载失败';
            return;
        }
        recordList.innerHTML = result.data.records.map(record => `
            <article class="list-row">
                <strong>${escapeHtml(record.taskNo)} / ${escapeHtml(record.facilityName)}</strong>
                <span>${escapeHtml(record.content)}</span>
                <span>${escapeHtml(record.inspectorName || '')} · ${escapeHtml(record.createdAt || '')}</span>
                <span>
                    <button type="button" data-record-id="${record.id}">查看详情与 AI 结果</button>
                    <a href="${contextPath}${escapeHtml(record.photoPath)}" target="_blank">查看照片</a>
                </span>
            </article>
        `).join('');
    }

    function renderRecordDetail(record) {
        const photoLink = record.photoPath ? `${contextPath}${record.photoPath}` : '';
        recordDetail.innerHTML = `
            <article class="list-row">
                <strong>${escapeHtml(record.taskNo)} / ${escapeHtml(record.facilityName)}</strong>
                <span>记录 ID：${escapeHtml(record.id)}，任务 ID：${escapeHtml(record.taskId)}</span>
                <span>巡检人员：${escapeHtml(record.inspectorName || '')}，提交时间：${escapeHtml(record.createdAt || '')}</span>
                <span>记录地点：${escapeHtml(record.checkInLocation || '暂无')}</span>
                <span>巡检内容：${escapeHtml(record.content)}</span>
                <span>备注：${escapeHtml(record.remark || '暂无')}</span>
                ${photoLink ? `<a href="${photoLink}" target="_blank">打开现场照片</a><img src="${photoLink}" alt="现场照片" style="max-width: 320px; width: 100%; border-radius: 8px;">` : '<span>暂无现场照片</span>'}
            </article>
        `;
        document.getElementById('manualRecordId').value = record.id;
    }

    function renderAiDetail(result, record) {
        document.getElementById('reviewAiResultId').value = result.id;
        document.getElementById('reviewRiskType').value = result.riskType === 'NORMAL' ? 'OTHER' : (result.riskType || 'OTHER');
        document.getElementById('manualDescription').value = result.description || '';
        const candidates = (result.candidates || []).map(candidate => `
            <article class="list-row">
                <strong>${escapeHtml(candidate.sortOrder)}. ${escapeHtml(labelOf(riskLabels, candidate.riskType))}</strong>
                <span>置信度：${escapeHtml(formatConfidence(candidate.confidence))}</span>
                <span>${escapeHtml(candidate.description || '暂无说明')}</span>
            </article>
        `).join('') || '<article class="list-row"><span>暂无候选隐患</span></article>';
        aiDetail.innerHTML = `
            <article class="list-row">
                <strong>AI 识别状态：${escapeHtml(labelOf(reviewLabels, result.reviewStatus))}</strong>
                <span>识别出的设施类型：${escapeHtml(record.facilityName || '暂无')}</span>
                <span>主隐患类型：${escapeHtml(labelOf(riskLabels, result.riskType))}</span>
                <span>置信度：${escapeHtml(formatConfidence(result.confidence))}</span>
                <span>识别时间：${escapeHtml(result.recognizedAt || '暂无')}</span>
                <span>AI 分析说明：${escapeHtml(result.description || '暂无说明')}</span>
            </article>
            <h3>候选隐患列表</h3>
            ${candidates}
        `;
    }

    function renderNoAiResult(message) {
        document.getElementById('reviewAiResultId').value = '';
        aiDetail.innerHTML = `
            <article class="list-row">
                <strong>AI 识别状态：暂无结果</strong>
                <span>${escapeHtml(message || '记录保存后会自动触发 AI 识别；如果仍无结果，请联系管理员检查模型配置。')}</span>
            </article>
        `;
    }

    async function loadRecordDetail(recordId) {
        recordDetailPanel.hidden = false;
        recordDetail.textContent = '正在加载巡检记录详情...';
        aiDetail.textContent = '正在加载 AI 识别结果...';
        reviewMessage.textContent = '';
        manualOrderMessage.textContent = '';

        const detailResult = await requestJson('/api/records/detail?recordId=' + encodeURIComponent(recordId));
        if (detailResult.code !== 200) {
            recordDetail.textContent = detailResult.message || '记录详情加载失败';
            aiDetail.textContent = '';
            return;
        }
        const record = detailResult.data;
        renderRecordDetail(record);

        const aiResult = await requestJson('/api/ai-risk/result?recordId=' + encodeURIComponent(recordId));
        if (aiResult.code === 200 && aiResult.data) {
            renderAiDetail(aiResult.data, record);
        } else {
            renderNoAiResult(aiResult.message);
        }
    }

    document.getElementById('recordForm').addEventListener('submit', async function (event) {
        event.preventDefault();
        message.textContent = '';
        const photo = document.getElementById('photo').files[0];
        if (photo && photo.size > 10 * 1024 * 1024) {
            message.textContent = '现场照片不能超过 10MB';
            return;
        }
        const result = await requestJson('/api/records', {
            method: 'POST',
            body: new FormData(event.target)
        });
        message.textContent = result.message;
        if (result.code === 200) {
            event.target.reset();
            await loadRecords();
            if (result.data && result.data.id) {
                await loadRecordDetail(result.data.id);
            }
        }
    });

    recordList.addEventListener('click', async function (event) {
        const button = event.target.closest('button[data-record-id]');
        if (!button) {
            return;
        }
        await loadRecordDetail(button.dataset.recordId);
    });

    document.getElementById('reviewForm').addEventListener('submit', async function (event) {
        event.preventDefault();
        reviewMessage.textContent = '';
        const aiResultId = document.getElementById('reviewAiResultId').value;
        if (!aiResultId) {
            reviewMessage.textContent = '暂无 AI 识别结果，不能提交复核。';
            return;
        }
        const formData = new URLSearchParams(new FormData(event.target));
        formData.set('createWorkOrder', document.getElementById('createWorkOrder').checked ? 'true' : 'false');
        const result = await requestJson('/api/ai-risk/review', {
            method: 'POST',
            headers: {'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8'},
            body: formData
        });
        reviewMessage.textContent = result.message || (result.code === 200 ? '复核已提交' : '复核提交失败');
        if (result.code === 200) {
            const recordId = document.getElementById('manualRecordId').value;
            if (recordId) {
                await loadRecordDetail(recordId);
            }
        }
    });

    document.getElementById('manualOrderForm').addEventListener('submit', async function (event) {
        event.preventDefault();
        manualOrderMessage.textContent = '';
        const formData = new URLSearchParams(new FormData(event.target));
        const result = await requestJson('/api/work-orders/manual-create', {
            method: 'POST',
            headers: {'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8'},
            body: formData
        });
        manualOrderMessage.textContent = result.message || (result.code === 200 ? '工单已创建' : '工单创建失败');
    });

    document.getElementById('refreshBtn').addEventListener('click', loadRecords);
    loadRecords();
</script>
</body>
</html>
