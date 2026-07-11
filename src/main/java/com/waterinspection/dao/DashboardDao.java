package com.waterinspection.dao;

import com.waterinspection.dto.DashboardActivity;
import com.waterinspection.dto.DashboardSummary;
import com.waterinspection.dto.DashboardTodo;
import com.waterinspection.dto.UserSession;

import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.List;

public class DashboardDao extends BaseDao {
    private static final DateTimeFormatter TIME_FORMATTER = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm");

    public DashboardSummary summary(Connection connection, UserSession user) {
        DashboardSummary summary = new DashboardSummary();
        summary.setPendingAcceptTasks(countPendingAcceptTasks(connection, user));
        summary.setTodayInspectionTasks(countTodayInspectionTasks(connection, user));
        summary.setPendingAiReviews(countPendingAiReviews(connection, user));
        summary.setPendingWorkOrders(countPendingWorkOrders(connection, user));
        summary.setProcessingWorkOrders(countProcessingWorkOrders(connection, user));
        summary.setPendingAcceptanceWorkOrders(countPendingAcceptanceWorkOrders(connection, user));
        return summary;
    }

    public List<DashboardTodo> todos(Connection connection, UserSession user, int limit) {
        if ("ADMIN".equals(user.getRole())) {
            return adminTodos(connection, limit);
        }
        if ("INSPECTOR".equals(user.getRole())) {
            return inspectorTodos(connection, user.getUserId(), limit);
        }
        if ("HANDLER".equals(user.getRole())) {
            return handlerTodos(connection, user.getUserId(), limit);
        }
        return new ArrayList<>();
    }

    public List<DashboardActivity> recentRecords(Connection connection, UserSession user, int limit) {
        List<Object> params = new ArrayList<>();
        StringBuilder sql = new StringBuilder(
                "SELECT r.id, r.task_id, t.task_no, t.facility_name, u.real_name AS operator_name, r.created_at "
                        + "FROM inspection_record r "
                        + "JOIN inspection_task t ON r.task_id = t.id "
                        + "LEFT JOIN sys_user u ON r.inspector_id = u.id "
                        + "WHERE 1 = 1"
        );
        if ("INSPECTOR".equals(user.getRole())) {
            sql.append(" AND r.inspector_id = ?");
            params.add(user.getUserId());
        } else if ("HANDLER".equals(user.getRole())) {
            sql.append(" AND EXISTS (SELECT 1 FROM risk_work_order wo WHERE wo.record_id = r.id AND wo.handler_id = ?)");
            params.add(user.getUserId());
        }
        sql.append(" ORDER BY r.created_at DESC LIMIT ?");
        params.add(limit);
        return query(connection, sql.toString(), rs -> {
            DashboardActivity activity = new DashboardActivity();
            activity.setType("RECORD");
            activity.setTitle("巡检记录已提交");
            activity.setDescription((value(rs, "facility_name", "未命名设施")) + " / " + value(rs, "task_no", "任务未编号"));
            activity.setStatus("COMPLETED");
            activity.setStatusText("已提交");
            activity.setTimeText(format(rs.getTimestamp("created_at")));
            activity.setUrl("/pages/records.jsp?taskId=" + rs.getLong("task_id"));
            return activity;
        }, params.toArray());
    }

    public List<DashboardActivity> recentAiResults(Connection connection, UserSession user, int limit) {
        if ("HANDLER".equals(user.getRole())) {
            return new ArrayList<>();
        }
        List<Object> params = new ArrayList<>();
        StringBuilder sql = new StringBuilder(
                "SELECT ai.id, ai.record_id, ai.risk_type, ai.review_status, ai.recognized_at, "
                        + "t.id AS task_id, t.task_no, t.facility_name "
                        + "FROM ai_recognition_result ai "
                        + "JOIN inspection_record r ON ai.record_id = r.id "
                        + "JOIN inspection_task t ON r.task_id = t.id "
                        + "WHERE 1 = 1"
        );
        if ("INSPECTOR".equals(user.getRole())) {
            sql.append(" AND r.inspector_id = ?");
            params.add(user.getUserId());
        }
        sql.append(" ORDER BY ai.recognized_at DESC LIMIT ?");
        params.add(limit);
        return query(connection, sql.toString(), rs -> {
            DashboardActivity activity = new DashboardActivity();
            activity.setType("AI");
            activity.setTitle("AI 识别结果更新");
            activity.setDescription(value(rs, "facility_name", "未命名设施") + " / " + riskText(rs.getString("risk_type")));
            activity.setStatus(rs.getString("review_status"));
            activity.setStatusText(aiStatusText(rs.getString("review_status")));
            activity.setTimeText(format(rs.getTimestamp("recognized_at")));
            activity.setUrl("/pages/records.jsp?taskId=" + rs.getLong("task_id"));
            return activity;
        }, params.toArray());
    }

    public List<DashboardActivity> recentWorkOrderLogs(Connection connection, UserSession user, int limit) {
        if ("INSPECTOR".equals(user.getRole())) {
            return new ArrayList<>();
        }
        List<Object> params = new ArrayList<>();
        StringBuilder sql = new StringBuilder(
                "SELECT l.work_order_id, l.action, l.to_status, l.comment, l.created_at, "
                        + "wo.order_no, t.facility_name, u.real_name AS operator_name "
                        + "FROM work_order_log l "
                        + "JOIN risk_work_order wo ON l.work_order_id = wo.id "
                        + "JOIN inspection_task t ON wo.task_id = t.id "
                        + "LEFT JOIN sys_user u ON l.operator_id = u.id "
                        + "WHERE 1 = 1"
        );
        if ("HANDLER".equals(user.getRole())) {
            sql.append(" AND wo.handler_id = ?");
            params.add(user.getUserId());
        }
        sql.append(" ORDER BY l.created_at DESC LIMIT ?");
        params.add(limit);
        return query(connection, sql.toString(), rs -> {
            DashboardActivity activity = new DashboardActivity();
            activity.setType("WORK_ORDER");
            activity.setTitle("工单流转：" + actionText(rs.getString("action")));
            activity.setDescription(value(rs, "facility_name", "未命名设施") + " / " + value(rs, "order_no", "工单未编号"));
            activity.setStatus(rs.getString("to_status"));
            activity.setStatusText(workOrderStatusText(rs.getString("to_status")));
            activity.setTimeText(format(rs.getTimestamp("created_at")));
            activity.setUrl("/pages/work-orders.jsp");
            return activity;
        }, params.toArray());
    }

    private long countPendingAcceptTasks(Connection connection, UserSession user) {
        if ("HANDLER".equals(user.getRole())) {
            return 0L;
        }
        if ("INSPECTOR".equals(user.getRole())) {
            return count(connection, "SELECT COUNT(1) FROM inspection_task WHERE status = 'PENDING_ACCEPT' AND inspector_id = ?",
                    user.getUserId());
        }
        return count(connection, "SELECT COUNT(1) FROM inspection_task WHERE status = 'PENDING_ACCEPT'");
    }

    private long countTodayInspectionTasks(Connection connection, UserSession user) {
        if ("HANDLER".equals(user.getRole())) {
            return 0L;
        }
        if ("INSPECTOR".equals(user.getRole())) {
            return count(connection,
                    "SELECT COUNT(1) FROM inspection_task "
                            + "WHERE status IN ('PENDING_ACCEPT', 'IN_PROGRESS', 'CHECKED_IN') "
                            + "AND DATE(deadline) = CURRENT_DATE AND inspector_id = ?",
                    user.getUserId());
        }
        return count(connection,
                "SELECT COUNT(1) FROM inspection_task "
                        + "WHERE status IN ('PENDING_ACCEPT', 'IN_PROGRESS', 'CHECKED_IN') "
                        + "AND DATE(deadline) = CURRENT_DATE");
    }

    private long countPendingAiReviews(Connection connection, UserSession user) {
        if ("HANDLER".equals(user.getRole())) {
            return 0L;
        }
        if ("INSPECTOR".equals(user.getRole())) {
            return count(connection,
                    "SELECT COUNT(1) FROM ai_recognition_result ai "
                            + "JOIN inspection_record r ON ai.record_id = r.id "
                            + "WHERE ai.review_status IN ('AUTO_SUGGESTED', 'PENDING_REVIEW') AND r.inspector_id = ?",
                    user.getUserId());
        }
        return count(connection,
                "SELECT COUNT(1) FROM ai_recognition_result "
                        + "WHERE review_status IN ('AUTO_SUGGESTED', 'PENDING_REVIEW')");
    }

    private long countPendingWorkOrders(Connection connection, UserSession user) {
        if ("HANDLER".equals(user.getRole())) {
            return count(connection,
                    "SELECT COUNT(1) FROM risk_work_order WHERE status = 'PROCESSING' AND handler_id = ?",
                    user.getUserId());
        }
        if ("INSPECTOR".equals(user.getRole())) {
            return 0L;
        }
        return count(connection, "SELECT COUNT(1) FROM risk_work_order WHERE status = 'PENDING_ASSIGN'");
    }

    private long countProcessingWorkOrders(Connection connection, UserSession user) {
        if ("HANDLER".equals(user.getRole())) {
            return count(connection,
                    "SELECT COUNT(1) FROM risk_work_order WHERE status = 'PROCESSING' AND handler_id = ?",
                    user.getUserId());
        }
        if ("INSPECTOR".equals(user.getRole())) {
            return 0L;
        }
        return count(connection, "SELECT COUNT(1) FROM risk_work_order WHERE status = 'PROCESSING'");
    }

    private long countPendingAcceptanceWorkOrders(Connection connection, UserSession user) {
        if ("HANDLER".equals(user.getRole())) {
            return count(connection,
                    "SELECT COUNT(1) FROM risk_work_order WHERE status = 'PENDING_ACCEPTANCE' AND handler_id = ?",
                    user.getUserId());
        }
        if ("INSPECTOR".equals(user.getRole())) {
            return 0L;
        }
        return count(connection, "SELECT COUNT(1) FROM risk_work_order WHERE status = 'PENDING_ACCEPTANCE'");
    }

    private List<DashboardTodo> adminTodos(Connection connection, int limit) {
        List<DashboardTodo> todos = new ArrayList<>();
        todos.addAll(query(connection,
                "SELECT id, task_no, facility_name, status, deadline, created_at "
                        + "FROM inspection_task WHERE status = 'PENDING_ASSIGN' ORDER BY deadline ASC LIMIT ?",
                rs -> taskTodo(rs, "待派发任务", "任务管理", "派发", "/pages/tasks.jsp?status=PENDING_ASSIGN", 10),
                limit));
        todos.addAll(query(connection,
                "SELECT ai.id, ai.record_id, ai.risk_type, ai.review_status, ai.recognized_at, "
                        + "t.id AS task_id, t.task_no, t.facility_name "
                        + "FROM ai_recognition_result ai "
                        + "JOIN inspection_record r ON ai.record_id = r.id "
                        + "JOIN inspection_task t ON r.task_id = t.id "
                        + "WHERE ai.review_status IN ('AUTO_SUGGESTED', 'PENDING_REVIEW') "
                        + "ORDER BY ai.recognized_at ASC LIMIT ?",
                rs -> aiTodo(rs, 20),
                limit));
        todos.addAll(query(connection,
                "SELECT wo.id, wo.order_no, wo.status, wo.created_at, t.facility_name, hu.real_name AS handler_name "
                        + "FROM risk_work_order wo "
                        + "JOIN inspection_task t ON wo.task_id = t.id "
                        + "LEFT JOIN sys_user hu ON wo.handler_id = hu.id "
                        + "WHERE wo.status = 'PENDING_ACCEPTANCE' ORDER BY wo.updated_at ASC LIMIT ?",
                rs -> workOrderTodo(rs, "待验收工单", "隐患工单", "验收", "/pages/work-orders.jsp?status=PENDING_ACCEPTANCE", 30),
                limit));
        todos.sort((left, right) -> Integer.compare(left.getPriority(), right.getPriority()));
        return trim(todos, limit);
    }

    private List<DashboardTodo> inspectorTodos(Connection connection, Long userId, int limit) {
        return query(connection,
                "SELECT id, task_no, facility_name, status, deadline, created_at "
                        + "FROM inspection_task "
                        + "WHERE inspector_id = ? AND status IN ('PENDING_ACCEPT', 'IN_PROGRESS', 'CHECKED_IN') "
                        + "ORDER BY FIELD(status, 'CHECKED_IN', 'IN_PROGRESS', 'PENDING_ACCEPT'), deadline ASC LIMIT ?",
                rs -> {
                    String status = rs.getString("status");
                    String title = "PENDING_ACCEPT".equals(status) ? "待领取任务"
                            : ("IN_PROGRESS".equals(status) ? "待打卡任务" : "待提交记录任务");
                    String action = "PENDING_ACCEPT".equals(status) ? "领取"
                            : ("IN_PROGRESS".equals(status) ? "打卡" : "提交记录");
                    int priority = "CHECKED_IN".equals(status) ? 10 : ("IN_PROGRESS".equals(status) ? 20 : 30);
                    return taskTodo(rs, title, "巡检任务", action, "/pages/tasks.jsp?status=" + status, priority);
                },
                userId,
                limit);
    }

    private List<DashboardTodo> handlerTodos(Connection connection, Long userId, int limit) {
        return query(connection,
                "SELECT wo.id, wo.order_no, wo.status, wo.created_at, t.facility_name, hu.real_name AS handler_name "
                        + "FROM risk_work_order wo "
                        + "JOIN inspection_task t ON wo.task_id = t.id "
                        + "LEFT JOIN sys_user hu ON wo.handler_id = hu.id "
                        + "WHERE wo.handler_id = ? AND wo.status IN ('PROCESSING', 'PENDING_ACCEPTANCE') "
                        + "ORDER BY FIELD(wo.status, 'PROCESSING', 'PENDING_ACCEPTANCE'), wo.updated_at ASC LIMIT ?",
                rs -> {
                    String status = rs.getString("status");
                    if ("PENDING_ACCEPTANCE".equals(status)) {
                        return workOrderTodo(rs, "待验收工单", "隐患工单", "查看", "/pages/work-orders.jsp?status=PENDING_ACCEPTANCE", 30);
                    }
                    return workOrderTodo(rs, "待处理工单", "隐患工单", "提交整改", "/pages/work-orders.jsp?status=PROCESSING", 10);
                },
                userId,
                limit);
    }

    private DashboardTodo taskTodo(ResultSet rs, String title, String source, String actionText, String url, int priority)
            throws SQLException {
        DashboardTodo todo = new DashboardTodo();
        todo.setType("TASK");
        todo.setId(rs.getLong("id"));
        todo.setTitle(title + "：" + value(rs, "task_no", "任务未编号"));
        todo.setDescription(value(rs, "facility_name", "未命名设施"));
        todo.setStatus(rs.getString("status"));
        todo.setStatusText(taskStatusText(rs.getString("status")));
        todo.setSource(source);
        todo.setTimeText("截止 " + format(rs.getTimestamp("deadline")));
        todo.setActionText(actionText);
        todo.setUrl(url);
        todo.setPriority(priority);
        return todo;
    }

    private DashboardTodo aiTodo(ResultSet rs, int priority) throws SQLException {
        DashboardTodo todo = new DashboardTodo();
        todo.setType("AI");
        todo.setId(rs.getLong("id"));
        todo.setTitle("待复核 AI 识别：" + riskText(rs.getString("risk_type")));
        todo.setDescription(value(rs, "facility_name", "未命名设施") + " / " + value(rs, "task_no", "任务未编号"));
        todo.setStatus(rs.getString("review_status"));
        todo.setStatusText(aiStatusText(rs.getString("review_status")));
        todo.setSource("AI 识别结果");
        todo.setTimeText("识别 " + format(rs.getTimestamp("recognized_at")));
        todo.setActionText("复核");
        todo.setUrl("/pages/records.jsp?taskId=" + rs.getLong("task_id"));
        todo.setPriority(priority);
        return todo;
    }

    private DashboardTodo workOrderTodo(ResultSet rs, String title, String source, String actionText, String url, int priority)
            throws SQLException {
        DashboardTodo todo = new DashboardTodo();
        todo.setType("WORK_ORDER");
        todo.setId(rs.getLong("id"));
        todo.setTitle(title + "：" + value(rs, "order_no", "工单未编号"));
        todo.setDescription(value(rs, "facility_name", "未命名设施"));
        todo.setStatus(rs.getString("status"));
        todo.setStatusText(workOrderStatusText(rs.getString("status")));
        todo.setSource(source);
        todo.setTimeText("创建 " + format(rs.getTimestamp("created_at")));
        todo.setActionText(actionText);
        todo.setUrl(url);
        todo.setPriority(priority);
        return todo;
    }

    private List<DashboardTodo> trim(List<DashboardTodo> todos, int limit) {
        if (todos.size() <= limit) {
            return todos;
        }
        return new ArrayList<>(todos.subList(0, limit));
    }

    private String value(ResultSet rs, String column, String fallback) throws SQLException {
        String value = rs.getString(column);
        return value == null || value.trim().isEmpty() ? fallback : value;
    }

    private String format(Timestamp timestamp) {
        return timestamp == null ? "-" : TIME_FORMATTER.format(timestamp.toLocalDateTime());
    }

    private String taskStatusText(String status) {
        if ("PENDING_ASSIGN".equals(status)) {
            return "待派发";
        }
        if ("PENDING_ACCEPT".equals(status)) {
            return "待领取";
        }
        if ("IN_PROGRESS".equals(status)) {
            return "待打卡";
        }
        if ("CHECKED_IN".equals(status)) {
            return "待提交记录";
        }
        if ("COMPLETED".equals(status)) {
            return "已完成";
        }
        if ("CANCELLED".equals(status)) {
            return "已取消";
        }
        return status == null ? "未知" : status;
    }

    private String aiStatusText(String status) {
        if ("AUTO_SUGGESTED".equals(status)) {
            return "AI 已建议";
        }
        if ("PENDING_REVIEW".equals(status)) {
            return "待复核";
        }
        if ("CONFIRMED".equals(status)) {
            return "已确认";
        }
        if ("REJECTED".equals(status)) {
            return "已驳回";
        }
        if ("NORMAL".equals(status)) {
            return "正常";
        }
        if ("FAILED".equals(status)) {
            return "识别失败";
        }
        return status == null ? "未知" : status;
    }

    private String workOrderStatusText(String status) {
        if ("PENDING_ASSIGN".equals(status)) {
            return "待分派";
        }
        if ("PROCESSING".equals(status)) {
            return "整改中";
        }
        if ("PENDING_ACCEPTANCE".equals(status)) {
            return "待验收";
        }
        if ("REJECTED".equals(status)) {
            return "已驳回";
        }
        if ("CLOSED".equals(status)) {
            return "已关闭";
        }
        return status == null ? "未知" : status;
    }

    private String actionText(String action) {
        if ("CREATE".equals(action)) {
            return "创建";
        }
        if ("ASSIGN".equals(action)) {
            return "派发";
        }
        if ("HANDLE".equals(action)) {
            return "提交整改";
        }
        if ("ACCEPT_PASS".equals(action)) {
            return "验收通过";
        }
        if ("ACCEPT_REJECT".equals(action)) {
            return "验收驳回";
        }
        if ("CLOSE".equals(action)) {
            return "关闭";
        }
        return action == null ? "更新" : action;
    }

    private String riskText(String riskType) {
        if ("CRACK".equals(riskType)) {
            return "裂缝";
        }
        if ("RUST".equals(riskType)) {
            return "锈蚀";
        }
        if ("SEEPAGE".equals(riskType)) {
            return "渗漏";
        }
        if ("DEFORMATION".equals(riskType)) {
            return "变形";
        }
        if ("BLOCKAGE".equals(riskType)) {
            return "堵塞";
        }
        if ("NORMAL".equals(riskType)) {
            return "正常";
        }
        if ("OTHER".equals(riskType)) {
            return "其他";
        }
        return riskType == null ? "未知隐患" : riskType;
    }
}
