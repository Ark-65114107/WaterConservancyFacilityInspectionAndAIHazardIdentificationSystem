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
            <p>提交现场记录、上传照片并查看历史巡检记录</p>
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
</main>
<script src="${pageContext.request.contextPath}/assets/js/app.js"></script>
<script>
    const contextPath = '${pageContext.request.contextPath}';
    const message = document.getElementById('recordMessage');
    const recordList = document.getElementById('recordList');
    const params = new URLSearchParams(window.location.search);
    if (params.get('taskId')) {
        document.getElementById('taskId').value = params.get('taskId');
    }

    async function loadRecords() {
        const response = await fetch(contextPath + '/api/records?pageSize=20');
        const result = await WaterInspection.parseJsonResponse(response);
        if (result.code !== 200) {
            recordList.textContent = result.message || '加载失败';
            return;
        }
        recordList.innerHTML = result.data.records.map(record => `
            <article class="list-row">
                <strong>${record.taskNo} / ${record.facilityName}</strong>
                <span>${record.content}</span>
                <span>${record.inspectorName || ''} · ${record.createdAt || ''}</span>
                <a href="${contextPath}${record.photoPath}" target="_blank">查看照片</a>
            </article>
        `).join('');
    }

    document.getElementById('recordForm').addEventListener('submit', async function (event) {
        event.preventDefault();
        message.textContent = '';
        const photo = document.getElementById('photo').files[0];
        if (photo && photo.size > 10 * 1024 * 1024) {
            message.textContent = '现场照片不能超过 10MB';
            return;
        }
        const response = await fetch(contextPath + '/api/records', {
            method: 'POST',
            body: new FormData(event.target)
        });
        const result = await WaterInspection.parseJsonResponse(response);
        message.textContent = result.message;
        if (result.code === 200) {
            event.target.reset();
            await loadRecords();
        }
    });

    document.getElementById('refreshBtn').addEventListener('click', loadRecords);
    loadRecords();
</script>
</body>
</html>
