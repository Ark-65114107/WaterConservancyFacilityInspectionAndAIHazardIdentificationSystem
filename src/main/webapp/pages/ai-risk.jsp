<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <title>AI 识别调试</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/app.css?v=20260711-hidden">
</head>
<body>
<main class="dashboard">
    <header class="page-header">
        <div>
            <h1>AI 识别调试</h1>
            <p>管理员调试入口。正式业务请在巡检记录详情页查看 AI 结果、人工复核并生成隐患工单。</p>
        </div>
        <a class="link-button" href="${pageContext.request.contextPath}/pages/dashboard.jsp">返回首页</a>
    </header>

    <section class="task-layout">
        <form id="recognizeForm" class="panel">
            <h2>调试触发识别</h2>
            <div class="form-row">
                <label for="recordId">巡检记录 ID</label>
                <input id="recordId" name="recordId" required>
            </div>
            <div class="form-row inline-row">
                <label>
                    <input id="force" name="force" value="true" type="checkbox">
                    强制重新识别
                </label>
            </div>
            <button type="submit">调试识别</button>
            <p id="aiMessage" class="message"></p>
        </form>

        <section class="panel">
            <h2>识别结果</h2>
            <div id="aiResult" class="table-list"></div>
        </section>
    </section>
</main>
<script src="${pageContext.request.contextPath}/assets/js/app.js?v=20260711-menu3"></script>
<script>
    const contextPath = '${pageContext.request.contextPath}';
    const message = document.getElementById('aiMessage');
    const resultPanel = document.getElementById('aiResult');

    function renderResult(result) {
        const candidates = (result.candidates || []).map(candidate => `
            <article class="list-row">
                <strong>${candidate.sortOrder}. ${candidate.riskType}</strong>
                <span>置信度：${candidate.confidence}</span>
                <span>${candidate.description || ''}</span>
            </article>
        `).join('');
        resultPanel.innerHTML = `
            <article class="list-row">
                <strong>主隐患：${result.riskType}</strong>
                <span>置信度：${result.confidence}</span>
                <span>复核状态：${result.reviewStatus}</span>
                <span>${result.description || ''}</span>
            </article>
            <h3>候选隐患</h3>
            ${candidates}
        `;
    }

    document.getElementById('recognizeForm').addEventListener('submit', async function (event) {
        event.preventDefault();
        message.textContent = '';
        resultPanel.innerHTML = '';
        const formData = new URLSearchParams();
        formData.set('recordId', document.getElementById('recordId').value);
        formData.set('force', document.getElementById('force').checked ? 'true' : 'false');
        const response = await fetch(contextPath + '/api/ai-risk/recognize', {
            method: 'POST',
            headers: {'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8'},
            body: formData
        });
        const result = await WaterInspection.parseJsonResponse(response);
        message.textContent = result.message;
        if (result.code === 200) {
            renderResult(result.data);
        }
    });
</script>
</body>
</html>
