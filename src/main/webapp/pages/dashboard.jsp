<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <title>系统首页</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/app.css">
</head>
<body>
<main class="dashboard">
    <header class="page-header">
        <div>
            <h1>巡检工作台</h1>
            <p>水利设施巡检、AI 辅助识别与隐患工单闭环管理</p>
        </div>
        <button id="logoutBtn" type="button">退出</button>
    </header>

    <section class="summary-grid">
        <article onclick="window.location.href='${pageContext.request.contextPath}/pages/tasks.jsp'">
            <strong>巡检任务</strong>
            <span>创建、派发、领取、打卡</span>
        </article>
        <article onclick="window.location.href='${pageContext.request.contextPath}/pages/records.jsp'">
            <strong>巡检记录</strong>
            <span>现场文字记录、照片上传</span>
        </article>
        <article onclick="window.location.href='${pageContext.request.contextPath}/pages/work-orders.jsp'">
            <strong>隐患工单</strong>
            <span>待开发</span>
        </article>
        <article onclick="window.location.href='${pageContext.request.contextPath}/pages/ai-risk.jsp'">
            <strong>AI 识别</strong>
            <span>真实模型识别、候选隐患</span>
        </article>
    </section>
</main>
<script>
    const contextPath = '${pageContext.request.contextPath}';
    document.getElementById('logoutBtn').addEventListener('click', async function () {
        await fetch(contextPath + '/api/auth/logout', {method: 'POST'});
        window.location.href = contextPath + '/pages/login.jsp';
    });
</script>
</body>
</html>
