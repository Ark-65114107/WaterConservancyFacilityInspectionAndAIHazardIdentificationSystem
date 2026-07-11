window.WaterInspection = {
    contextPath: "",
    roleLabels: {
        ADMIN: "系统管理员",
        INSPECTOR: "巡检人员",
        HANDLER: "处置人员"
    },
    menuRoleMap: {
        "dashboard.jsp": ["ADMIN", "INSPECTOR", "HANDLER"],
        "tasks.jsp": ["ADMIN", "INSPECTOR"],
        "records.jsp": ["ADMIN", "INSPECTOR"],
        "work-orders.jsp": ["ADMIN", "HANDLER"],
        "users.jsp": ["ADMIN"],
        "facility-types.jsp": ["ADMIN"],
        "locations.jsp": ["ADMIN"],
        "risk-types.jsp": ["ADMIN"]
    },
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
    },
    isAdmin(user) {
        return user && user.role === "ADMIN";
    },
    isInspector(user) {
        return user && user.role === "INSPECTOR";
    },
    isHandler(user) {
        return user && user.role === "HANDLER";
    },
    canAccessRole(user, roleList) {
        if (!roleList) {
            return true;
        }
        const roles = String(roleList).split(",").map(function (role) {
            return role.trim();
        }).filter(Boolean);
        return !!user && roles.indexOf(user.role) !== -1;
    },
    canAccessMenuItem(user, href) {
        if (!href) {
            return true;
        }
        const path = href.split("?")[0].split("#")[0];
        const pageName = path.substring(path.lastIndexOf("/") + 1);
        const roles = WaterInspection.menuRoleMap[pageName];
        if (!roles) {
            return true;
        }
        return !!user && roles.indexOf(user.role) !== -1;
    },
    applySidebarMenuVisibility(user, root) {
        const scope = root || document;
        Array.prototype.forEach.call(scope.querySelectorAll(".home-nav .home-nav-item[href]"), function (element) {
            element.hidden = !WaterInspection.canAccessMenuItem(user, element.getAttribute("href"));
        });
    },
    applyRoleVisibility(user, root) {
        const scope = root || document;
        WaterInspection.applySidebarMenuVisibility(user, scope);
        Array.prototype.forEach.call(scope.querySelectorAll("[data-admin-only]"), function (element) {
            element.hidden = !WaterInspection.isAdmin(user);
        });
        Array.prototype.forEach.call(scope.querySelectorAll("[data-role-only]"), function (element) {
            element.hidden = !WaterInspection.canAccessRole(user, element.getAttribute("data-role-only"));
        });
        Array.prototype.forEach.call(scope.querySelectorAll("[data-role-disabled]"), function (element) {
            element.disabled = !WaterInspection.canAccessRole(user, element.getAttribute("data-role-disabled"));
        });
    },
    renderCurrentUser(user) {
        const name = user && (user.realName || user.username) ? (user.realName || user.username) : "当前用户";
        const role = user && user.role ? (WaterInspection.roleLabels[user.role] || user.role) : "已登录";
        Array.prototype.forEach.call(document.querySelectorAll("[data-current-user-name], #currentUser, #userName"), function (element) {
            element.textContent = name;
        });
        Array.prototype.forEach.call(document.querySelectorAll("[data-current-user-role], #currentRole, #userRole"), function (element) {
            element.textContent = role;
        });
    },
    renderCurrentUserFallback(roleText) {
        Array.prototype.forEach.call(document.querySelectorAll("[data-current-user-name], #currentUser, #userName"), function (element) {
            element.textContent = "当前用户";
        });
        Array.prototype.forEach.call(document.querySelectorAll("[data-current-user-role], #currentRole, #userRole"), function (element) {
            element.textContent = roleText || "登录状态未知";
        });
    },
    bindLogout() {
        Array.prototype.forEach.call(document.querySelectorAll("[data-logout-button], #logoutBtn"), function (button) {
            if (button.dataset.logoutBound === "true") {
                return;
            }
            button.dataset.logoutBound = "true";
            button.addEventListener("click", async function () {
                const contextPath = WaterInspection.contextPath || "";
                try {
                    const response = await fetch(contextPath + "/api/auth/logout", {method: "POST"});
                    await WaterInspection.parseJsonResponse(response);
                } finally {
                    window.location.href = contextPath + "/pages/login.jsp";
                }
            });
        });
    },
    normalizePageData(data) {
        const pageData = data || {};
        const list = pageData.list || pageData.records || (Array.isArray(pageData) ? pageData : []);
        const pageSize = Number(pageData.pageSize || 10);
        const page = Number(pageData.page || pageData.pageNo || 1);
        const total = Number(pageData.total || list.length || 0);
        const totalPages = Number(pageData.totalPages || (pageSize > 0 ? Math.ceil(total / pageSize) : 0));
        return {
            list: Array.isArray(list) ? list : [],
            page: page > 0 ? page : 1,
            pageSize: pageSize > 0 ? pageSize : 10,
            total: total > 0 ? total : 0,
            totalPages: totalPages > 0 ? totalPages : 0
        };
    },
    renderPagination(container, pageInfo, onPageChange) {
        if (!container) {
            return;
        }
        const info = WaterInspection.normalizePageData(pageInfo);
        const totalPages = Math.max(info.totalPages, 1);
        const currentPage = Math.min(Math.max(info.page, 1), totalPages);
        const pageSize = [10, 20, 50].indexOf(info.pageSize) === -1 ? 10 : info.pageSize;
        const start = Math.max(1, currentPage - 2);
        const end = Math.min(totalPages, start + 4);
        const from = Math.max(1, end - 4);
        container.innerHTML = "";
        container.className = "list-pagination";

        const summary = document.createElement("div");
        summary.className = "list-pagination-summary";
        summary.textContent = "共 " + info.total + " 条，" + currentPage + " / " + totalPages + " 页";
        container.appendChild(summary);

        const controls = document.createElement("div");
        controls.className = "list-pagination-controls";

        function addButton(text, targetPage, disabled, active) {
            const button = document.createElement("button");
            button.type = "button";
            button.className = "list-page-btn" + (active ? " is-active" : "");
            button.textContent = text;
            button.disabled = !!disabled;
            button.addEventListener("click", function () {
                if (!button.disabled && typeof onPageChange === "function") {
                    onPageChange(targetPage, pageSize);
                }
            });
            controls.appendChild(button);
        }

        addButton("上一页", currentPage - 1, currentPage <= 1 || info.totalPages === 0, false);
        for (let page = from; page <= end; page += 1) {
            addButton(String(page), page, false, page === currentPage);
        }
        addButton("下一页", currentPage + 1, currentPage >= totalPages || info.totalPages === 0, false);

        const sizeWrap = document.createElement("label");
        sizeWrap.className = "list-page-size";
        const sizeText = document.createElement("span");
        sizeText.textContent = "每页";
        const select = document.createElement("select");
        [10, 20, 50].forEach(function (size) {
            const option = document.createElement("option");
            option.value = String(size);
            option.textContent = String(size);
            option.selected = size === pageSize;
            select.appendChild(option);
        });
        select.addEventListener("change", function () {
            if (typeof onPageChange === "function") {
                onPageChange(1, Number(select.value));
            }
        });
        sizeWrap.appendChild(sizeText);
        sizeWrap.appendChild(select);
        controls.appendChild(sizeWrap);
        container.appendChild(controls);
    },
    showForbiddenPage(message) {
        const main = document.querySelector("main");
        if (!main) {
            return;
        }
        main.innerHTML = '<section class="task-table-panel access-denied-panel">'
            + '<h1>Access denied</h1>'
            + '<p>' + (message || "Current user does not have permission to access this page.") + '</p>'
            + '</section>';
    }
};
