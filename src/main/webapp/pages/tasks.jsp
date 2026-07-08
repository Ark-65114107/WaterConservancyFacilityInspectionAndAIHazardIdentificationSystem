<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <title>巡检任务</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/app.css">
</head>
<body>
<main class="dashboard">
    <header class="page-header">
        <div>
            <h1>巡检任务</h1>
            <p>创建、派发、领取和打卡巡检任务</p>
        </div>
        <a class="link-button" href="${pageContext.request.contextPath}/pages/dashboard.jsp">返回首页</a>
    </header>

    <section class="task-layout">
        <form id="taskForm" class="panel">
            <h2>创建任务</h2>
            <div class="form-row">
                <label for="facilityName">设施名称</label>
                <input id="facilityName" name="facilityName" required>
            </div>
            <div class="form-row">
                <label for="facilityType">设施类型</label>
                <select id="facilityType" name="facilityType" required>
                    <option value="">请选择</option>
                    <option value="DAM">堤坝</option>
                    <option value="GATE">闸门</option>
                    <option value="PUMP_STATION">泵站</option>
                    <option value="CHANNEL">渠道</option>
                    <option value="RESERVOIR">水库</option>
                    <option value="CULVERT">涵洞</option>
                    <option value="OTHER">其他</option>
                </select>
            </div>
            <div class="form-row">
                <label for="location">巡检地点</label>
                <input id="location" name="location" required>
            </div>
            <div class="form-row">
                <label for="deadline">截止时间</label>
                <input id="deadline" name="deadline" placeholder="2026-07-15 18:00:00" required>
            </div>
            <div class="form-row">
                <label for="inspectorId">巡检人员 ID</label>
                <input id="inspectorId" name="inspectorId" placeholder="可选">
            </div>
            <div class="form-row">
                <label for="description">任务说明</label>
                <input id="description" name="description">
            </div>
            <button type="submit">创建任务</button>
            <p id="taskMessage" class="message"></p>
        </form>

        <section class="panel">
            <h2>任务列表</h2>
            <button id="refreshBtn" type="button">刷新</button>
            <div id="taskList" class="table-list"></div>
        </section>
    </section>
</main>
<script src="${pageContext.request.contextPath}/assets/js/app.js"></script>
<script>
    const contextPath = '${pageContext.request.contextPath}';
    const message = document.getElementById('taskMessage');
    const taskList = document.getElementById('taskList');

    async function loadTasks() {
        const response = await fetch(contextPath + '/api/tasks?pageSize=20');
        const result = await WaterInspection.parseJsonResponse(response);
        if (result.code !== 200) {
            taskList.textContent = result.message || '加载失败';
            return;
        }
        taskList.innerHTML = result.data.records.map(task => `
            <article class="list-row">
                <strong>${task.taskNo}</strong>
                <span>${task.facilityName} / ${task.facilityType}</span>
                <span>${task.location}</span>
                <span>${task.status}</span>
                <a href="${contextPath}/pages/records.jsp?taskId=${task.id}">提交记录</a>
            </article>
        `).join('');
    }

    document.getElementById('taskForm').addEventListener('submit', async function (event) {
        event.preventDefault();
        message.textContent = '';
        const formData = new URLSearchParams(new FormData(event.target));
        const response = await fetch(contextPath + '/api/tasks', {
            method: 'POST',
            headers: {'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8'},
            body: formData
        });
        const result = await WaterInspection.parseJsonResponse(response);
        message.textContent = result.message;
        if (result.code === 200) {
            event.target.reset();
            await loadTasks();
        }
    });

    document.getElementById('refreshBtn').addEventListener('click', loadTasks);
    loadTasks();
</script>
</body>
</html>
