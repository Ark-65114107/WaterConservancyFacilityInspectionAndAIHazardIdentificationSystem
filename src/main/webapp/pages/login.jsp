<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <title>系统登录</title>
</head>
<body>
<main>
    <h1>水利设施巡检与 AI 隐患识别系统</h1>
    <form method="post" action="${pageContext.request.contextPath}/api/auth/login">
        <div>
            <label for="username">账号</label>
            <input id="username" name="username" type="text" required>
        </div>
        <div>
            <label for="password">密码</label>
            <input id="password" name="password" type="password" required>
        </div>
        <button type="submit">登录</button>
    </form>
</main>
</body>
</html>
