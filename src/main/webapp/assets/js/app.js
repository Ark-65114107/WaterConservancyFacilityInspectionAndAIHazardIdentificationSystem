window.WaterInspection = {
    contextPath: "",
    async parseJsonResponse(response) {
        const text = await response.text();
        try {
            return JSON.parse(text);
        } catch (error) {
            return {
                code: response.status || 500,
                message: "服务器返回异常，请检查接口映射、部署版本或登录状态",
                data: null,
                raw: text
            };
        }
    },
    validateImageFile(file, maxSizeMb) {
        if (!file) {
            return "";
        }
        const allowedTypes = ["image/jpeg", "image/png", "image/webp"];
        if (allowedTypes.indexOf(file.type) === -1) {
            return "仅支持 JPG、PNG、WEBP 格式图片";
        }
        const maxBytes = (maxSizeMb || 10) * 1024 * 1024;
        if (file.size > maxBytes) {
            return "图片大小不能超过 " + (maxSizeMb || 10) + "MB";
        }
        return "";
    },
    async withSubmitLock(button, task) {
        if (!button || button.disabled) {
            return;
        }
        const originalText = button.textContent;
        button.disabled = true;
        button.textContent = "提交中...";
        try {
            await task();
        } finally {
            button.disabled = false;
            button.textContent = originalText;
        }
    }
};
