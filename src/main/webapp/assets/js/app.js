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
    }
};
