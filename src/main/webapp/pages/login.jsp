<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <title>系统登录</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/app.css?v=20260711-hidden">
</head>
<body>
<main class="login-page">
    <section class="login-panel">
        <h1>水利设施巡检与 AI 隐患识别系统</h1>
        <form id="loginForm">
            <div class="form-row">
                <label for="username">账号</label>
                <input id="username" name="username" type="text" autocomplete="username" required>
            </div>
            <div class="form-row">
                <label for="password">密码</label>
                <input id="password" name="password" type="password" autocomplete="current-password" required>
            </div>
            <button type="submit">登录</button>
            <p id="loginMessage" class="message"></p>
        </form>
        <div class="demo-account">
            <span>测试账号：admin / admin123</span>
        </div>
    </section>
</main>
<script src="${pageContext.request.contextPath}/assets/js/app.js?v=20260711-menu2"></script>
<script>
    const contextPath = '${pageContext.request.contextPath}';
    const form = document.getElementById('loginForm');
    const message = document.getElementById('loginMessage');

    form.addEventListener('submit', async function (event) {
        event.preventDefault();
        message.textContent = '';
        const formData = new URLSearchParams(new FormData(form));
        const response = await fetch(contextPath + '/api/auth/login', {
            method: 'POST',
            headers: {'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8'},
            body: formData
        });
        const result = await WaterInspection.parseJsonResponse(response);
        if (result.code === 200) {
            window.location.href = contextPath + '/pages/dashboard.jsp';
        } else {
            message.textContent = result.message || '登录失败';
        }
    });
</script>
</body>
</html>
