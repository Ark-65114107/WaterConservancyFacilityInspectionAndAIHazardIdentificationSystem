-- Water Conservancy Facility Inspection and AI Hazard Identification System
-- Database initialization script
-- MySQL 8.x / utf8mb4

CREATE DATABASE IF NOT EXISTS water_inspection
  DEFAULT CHARACTER SET utf8mb4
  COLLATE utf8mb4_general_ci;

USE water_inspection;

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS work_order_log;
DROP TABLE IF EXISTS risk_work_order;
DROP TABLE IF EXISTS ai_recognition_candidate;
DROP TABLE IF EXISTS ai_recognition_result;
DROP TABLE IF EXISTS inspection_record;
DROP TABLE IF EXISTS inspection_task;
DROP TABLE IF EXISTS inspection_location;
DROP TABLE IF EXISTS risk_type_dict;
DROP TABLE IF EXISTS facility_type_dict;
DROP TABLE IF EXISTS sys_user;

SET FOREIGN_KEY_CHECKS = 1;

CREATE TABLE sys_user (
  id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '用户ID',
  username VARCHAR(50) NOT NULL UNIQUE COMMENT '登录账号',
  password_hash VARCHAR(255) NOT NULL COMMENT '密码哈希',
  real_name VARCHAR(50) NOT NULL COMMENT '真实姓名',
  role VARCHAR(20) NOT NULL COMMENT '用户角色: ADMIN/INSPECTOR/HANDLER',
  phone VARCHAR(20) DEFAULT NULL COMMENT '手机号',
  status VARCHAR(20) NOT NULL DEFAULT 'ENABLED' COMMENT '用户状态: ENABLED/DISABLED',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  INDEX idx_user_role (role),
  INDEX idx_user_status (status),
  CONSTRAINT chk_user_role CHECK (role IN ('ADMIN', 'INSPECTOR', 'HANDLER')),
  CONSTRAINT chk_user_status CHECK (status IN ('ENABLED', 'DISABLED'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='系统用户表';

CREATE TABLE facility_type_dict (
  type_code VARCHAR(50) PRIMARY KEY COMMENT '设施类型编码',
  type_name VARCHAR(50) NOT NULL COMMENT '设施类型名称',
  description VARCHAR(255) DEFAULT NULL COMMENT '说明',
  sort_order INT NOT NULL DEFAULT 0 COMMENT '排序',
  enabled TINYINT NOT NULL DEFAULT 1 COMMENT '是否启用',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  INDEX idx_facility_type_enabled (enabled),
  INDEX idx_facility_type_sort (sort_order)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='设施类型字典表';

CREATE TABLE risk_type_dict (
  type_code VARCHAR(50) PRIMARY KEY COMMENT '隐患类型编码',
  type_name VARCHAR(50) NOT NULL COMMENT '隐患类型名称',
  description VARCHAR(255) DEFAULT NULL COMMENT '说明',
  sort_order INT NOT NULL DEFAULT 0 COMMENT '排序',
  enabled TINYINT NOT NULL DEFAULT 1 COMMENT '是否启用',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  INDEX idx_risk_type_enabled (enabled),
  INDEX idx_risk_type_sort (sort_order)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='隐患类型字典表';

CREATE TABLE inspection_location (
  id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '巡检地点ID',
  location_code VARCHAR(50) NOT NULL UNIQUE COMMENT '地点编码',
  location_name VARCHAR(100) NOT NULL COMMENT '地点名称',
  facility_type VARCHAR(50) NOT NULL COMMENT '设施类型',
  facility_name VARCHAR(100) NOT NULL COMMENT '设施名称',
  administrative_area VARCHAR(100) DEFAULT NULL COMMENT '行政区划',
  address VARCHAR(255) NOT NULL COMMENT '详细地址',
  longitude DECIMAL(10,6) DEFAULT NULL COMMENT '经度',
  latitude DECIMAL(10,6) DEFAULT NULL COMMENT '纬度',
  description VARCHAR(500) DEFAULT NULL COMMENT '说明',
  enabled TINYINT NOT NULL DEFAULT 1 COMMENT '是否启用',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  CONSTRAINT fk_location_facility_type FOREIGN KEY (facility_type) REFERENCES facility_type_dict(type_code),
  INDEX idx_location_code (location_code),
  INDEX idx_location_facility_type (facility_type),
  INDEX idx_location_enabled (enabled),
  INDEX idx_location_area (administrative_area)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='巡检地点表';

CREATE TABLE inspection_task (
  id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '任务ID',
  task_no VARCHAR(40) NOT NULL UNIQUE COMMENT '任务编号',
  location_id BIGINT DEFAULT NULL COMMENT '巡检地点ID',
  facility_name VARCHAR(100) NOT NULL COMMENT '设施名称',
  facility_type VARCHAR(50) NOT NULL COMMENT '设施类型',
  location VARCHAR(255) NOT NULL COMMENT '巡检地点',
  description TEXT DEFAULT NULL COMMENT '任务说明',
  creator_id BIGINT NOT NULL COMMENT '创建人ID',
  inspector_id BIGINT DEFAULT NULL COMMENT '巡检人员ID',
  status VARCHAR(30) NOT NULL DEFAULT 'PENDING_ASSIGN' COMMENT '任务状态',
  deadline DATETIME NOT NULL COMMENT '截止时间',
  check_in_time DATETIME DEFAULT NULL COMMENT '打卡时间',
  check_in_location VARCHAR(255) DEFAULT NULL COMMENT '打卡地点',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  CONSTRAINT fk_task_location FOREIGN KEY (location_id) REFERENCES inspection_location(id),
  CONSTRAINT fk_task_facility_type FOREIGN KEY (facility_type) REFERENCES facility_type_dict(type_code),
  CONSTRAINT fk_task_creator FOREIGN KEY (creator_id) REFERENCES sys_user(id),
  CONSTRAINT fk_task_inspector FOREIGN KEY (inspector_id) REFERENCES sys_user(id),
  CONSTRAINT chk_task_status CHECK (
    status IN ('PENDING_ASSIGN', 'PENDING_ACCEPT', 'IN_PROGRESS', 'CHECKED_IN', 'COMPLETED', 'CANCELLED')
  ),
  INDEX idx_task_status (status),
  INDEX idx_task_inspector (inspector_id),
  INDEX idx_task_location (location_id),
  INDEX idx_task_facility (facility_name),
  INDEX idx_task_deadline (deadline)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='巡检任务表';

CREATE TABLE inspection_record (
  id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '巡检记录ID',
  task_id BIGINT NOT NULL COMMENT '巡检任务ID',
  inspector_id BIGINT NOT NULL COMMENT '巡检人员ID',
  content TEXT NOT NULL COMMENT '巡检文字记录',
  photo_path VARCHAR(500) NOT NULL COMMENT '巡检照片路径',
  check_in_location VARCHAR(255) DEFAULT NULL COMMENT '记录提交位置',
  longitude DECIMAL(10,6) DEFAULT NULL COMMENT '经度',
  latitude DECIMAL(10,6) DEFAULT NULL COMMENT '纬度',
  remark TEXT DEFAULT NULL COMMENT '备注',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  CONSTRAINT fk_record_task FOREIGN KEY (task_id) REFERENCES inspection_task(id),
  CONSTRAINT fk_record_inspector FOREIGN KEY (inspector_id) REFERENCES sys_user(id),
  INDEX idx_record_task (task_id),
  INDEX idx_record_inspector (inspector_id),
  INDEX idx_record_created_at (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='巡检记录表';

CREATE TABLE ai_recognition_result (
  id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT 'AI识别结果ID',
  record_id BIGINT NOT NULL COMMENT '巡检记录ID',
  risk_type VARCHAR(50) NOT NULL COMMENT '隐患类型',
  confidence DECIMAL(5,4) NOT NULL DEFAULT 0.0000 COMMENT '置信度',
  description TEXT DEFAULT NULL COMMENT 'AI识别说明',
  review_status VARCHAR(30) NOT NULL DEFAULT 'PENDING_REVIEW' COMMENT '人工复核状态',
  review_user_id BIGINT DEFAULT NULL COMMENT '复核人ID',
  review_comment TEXT DEFAULT NULL COMMENT '复核意见',
  recognized_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '识别时间',
  reviewed_at DATETIME DEFAULT NULL COMMENT '复核时间',
  CONSTRAINT fk_ai_record FOREIGN KEY (record_id) REFERENCES inspection_record(id),
  CONSTRAINT fk_ai_risk_type FOREIGN KEY (risk_type) REFERENCES risk_type_dict(type_code),
  CONSTRAINT fk_ai_review_user FOREIGN KEY (review_user_id) REFERENCES sys_user(id),
  CONSTRAINT chk_ai_review_status CHECK (
    review_status IN ('AUTO_SUGGESTED', 'PENDING_REVIEW', 'CONFIRMED', 'REJECTED', 'NORMAL', 'FAILED')
  ),
  CONSTRAINT chk_ai_confidence CHECK (confidence >= 0 AND confidence <= 1),
  INDEX idx_ai_record (record_id),
  INDEX idx_ai_risk_type (risk_type),
  INDEX idx_ai_review_status (review_status),
  INDEX idx_ai_recognized_at (recognized_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='AI识别结果表';

CREATE TABLE ai_recognition_candidate (
  id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT 'AI候选隐患ID',
  ai_result_id BIGINT NOT NULL COMMENT 'AI识别结果ID',
  risk_type VARCHAR(50) NOT NULL COMMENT '候选隐患类型',
  confidence DECIMAL(5,4) NOT NULL DEFAULT 0.0000 COMMENT '候选隐患置信度',
  description TEXT DEFAULT NULL COMMENT '候选隐患说明',
  sort_order INT NOT NULL DEFAULT 1 COMMENT '排序，1表示最主要候选',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  CONSTRAINT fk_ai_candidate_result FOREIGN KEY (ai_result_id) REFERENCES ai_recognition_result(id),
  CONSTRAINT fk_ai_candidate_risk_type FOREIGN KEY (risk_type) REFERENCES risk_type_dict(type_code),
  CONSTRAINT chk_ai_candidate_confidence CHECK (confidence >= 0 AND confidence <= 1),
  INDEX idx_ai_candidate_result (ai_result_id),
  INDEX idx_ai_candidate_risk_type (risk_type),
  INDEX idx_ai_candidate_sort (ai_result_id, sort_order)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='AI候选隐患表';

CREATE TABLE risk_work_order (
  id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '工单ID',
  order_no VARCHAR(40) NOT NULL UNIQUE COMMENT '工单编号',
  task_id BIGINT NOT NULL COMMENT '来源巡检任务ID',
  record_id BIGINT NOT NULL COMMENT '来源巡检记录ID',
  ai_result_id BIGINT DEFAULT NULL COMMENT '关联AI识别结果ID',
  source VARCHAR(30) NOT NULL COMMENT '工单来源',
  risk_type VARCHAR(50) NOT NULL COMMENT '隐患类型',
  risk_level VARCHAR(20) NOT NULL COMMENT '隐患等级',
  risk_description TEXT NOT NULL COMMENT '隐患描述',
  rectification_suggestion TEXT DEFAULT NULL COMMENT '整改建议',
  manual_creator_id BIGINT DEFAULT NULL COMMENT '手动建单人ID',
  confirm_status VARCHAR(30) NOT NULL DEFAULT 'CONFIRMED' COMMENT '确认状态',
  confirm_user_id BIGINT DEFAULT NULL COMMENT '确认人ID',
  confirm_comment TEXT DEFAULT NULL COMMENT '确认意见',
  handler_id BIGINT DEFAULT NULL COMMENT '处置人员ID',
  status VARCHAR(30) NOT NULL DEFAULT 'PENDING_ASSIGN' COMMENT '工单状态',
  handle_result TEXT DEFAULT NULL COMMENT '整改结果',
  handle_photo_path VARCHAR(500) DEFAULT NULL COMMENT '整改后照片路径',
  acceptance_result TEXT DEFAULT NULL COMMENT '验收结果或驳回原因',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  closed_at DATETIME DEFAULT NULL COMMENT '关闭时间',
  CONSTRAINT fk_work_order_task FOREIGN KEY (task_id) REFERENCES inspection_task(id),
  CONSTRAINT fk_work_order_record FOREIGN KEY (record_id) REFERENCES inspection_record(id),
  CONSTRAINT fk_work_order_ai FOREIGN KEY (ai_result_id) REFERENCES ai_recognition_result(id),
  CONSTRAINT fk_work_order_risk_type FOREIGN KEY (risk_type) REFERENCES risk_type_dict(type_code),
  CONSTRAINT fk_work_order_manual_creator FOREIGN KEY (manual_creator_id) REFERENCES sys_user(id),
  CONSTRAINT fk_work_order_confirm_user FOREIGN KEY (confirm_user_id) REFERENCES sys_user(id),
  CONSTRAINT fk_work_order_handler FOREIGN KEY (handler_id) REFERENCES sys_user(id),
  CONSTRAINT chk_work_order_source CHECK (source IN ('AI_REVIEW', 'MANUAL')),
  CONSTRAINT chk_work_order_risk_level CHECK (risk_level IN ('LOW', 'MEDIUM', 'HIGH')),
  CONSTRAINT chk_work_order_confirm_status CHECK (confirm_status IN ('PENDING_CONFIRM', 'CONFIRMED', 'REJECTED')),
  CONSTRAINT chk_work_order_status CHECK (
    status IN ('PENDING_ASSIGN', 'PROCESSING', 'PENDING_ACCEPTANCE', 'REJECTED', 'CLOSED')
  ),
  INDEX idx_work_order_no (order_no),
  INDEX idx_work_order_status (status),
  INDEX idx_work_order_source (source),
  INDEX idx_work_order_handler (handler_id),
  INDEX idx_work_order_record (record_id),
  INDEX idx_work_order_created_at (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='隐患整改工单表';

CREATE TABLE work_order_log (
  id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '日志ID',
  work_order_id BIGINT NOT NULL COMMENT '工单ID',
  operator_id BIGINT NOT NULL COMMENT '操作人ID',
  action VARCHAR(50) NOT NULL COMMENT '操作类型',
  from_status VARCHAR(30) DEFAULT NULL COMMENT '操作前状态',
  to_status VARCHAR(30) DEFAULT NULL COMMENT '操作后状态',
  comment TEXT DEFAULT NULL COMMENT '操作说明',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '操作时间',
  CONSTRAINT fk_log_work_order FOREIGN KEY (work_order_id) REFERENCES risk_work_order(id),
  CONSTRAINT fk_log_operator FOREIGN KEY (operator_id) REFERENCES sys_user(id),
  CONSTRAINT chk_work_order_log_action CHECK (
    action IN ('CREATE', 'CONFIRM', 'REJECT_SUGGESTION', 'ASSIGN', 'HANDLE', 'ACCEPT_PASS', 'ACCEPT_REJECT', 'CLOSE')
  ),
  INDEX idx_log_work_order (work_order_id),
  INDEX idx_log_operator (operator_id),
  INDEX idx_log_created_at (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='工单流转日志表';

INSERT INTO sys_user (username, password_hash, real_name, role, phone, status)
VALUES
  ('admin', '240be518fabd2724ddb6f04eeb1da5967448d7e831c08c8fa822809f74c720a9', '系统管理员', 'ADMIN', '13800000000', 'ENABLED'),
  ('inspector01', 'd899f47283d49dce931d95081a21c20051d0f70109fd9ae6d6774601274190da', '巡检员张三', 'INSPECTOR', '13800000001', 'ENABLED'),
  ('handler01', '6acf85df3bd82b666f523903d314256583f650d699cb2f6540f11ff4b49486bc', '处置员李四', 'HANDLER', '13800000002', 'ENABLED');

INSERT INTO facility_type_dict (type_code, type_name, description, sort_order, enabled)
VALUES
  ('DAM', '堤坝', '堤防、大坝等挡水建筑物', 10, 1),
  ('GATE', '闸门', '水闸、泄洪闸、节制闸等设施', 20, 1),
  ('PUMP_STATION', '泵站', '排涝、灌溉、供水泵站', 30, 1),
  ('CHANNEL', '渠道', '输水渠道、排水渠道', 40, 1),
  ('RESERVOIR', '水库', '水库主体及附属设施', 50, 1),
  ('CULVERT', '涵洞', '涵洞、穿堤建筑物', 60, 1),
  ('OTHER', '其他', '其他水利设施', 99, 1);

INSERT INTO risk_type_dict (type_code, type_name, description, sort_order, enabled)
VALUES
  ('CRACK', '裂缝', '堤坝、墙体、混凝土结构表面裂缝', 10, 1),
  ('RUST', '锈蚀', '闸门、金属构件锈蚀', 20, 1),
  ('SEEPAGE', '渗漏', '堤坝、渠道、水工结构渗水', 30, 1),
  ('DEFORMATION', '变形', '沉降、错位、结构变形', 40, 1),
  ('BLOCKAGE', '堵塞', '渠道、排水口、涵洞堵塞', 50, 1),
  ('NORMAL', '正常', '未发现明显隐患', 90, 1),
  ('OTHER', '其他', '不属于固定分类的异常问题', 99, 1);

INSERT INTO inspection_location (
  location_code,
  location_name,
  facility_type,
  facility_name,
  administrative_area,
  address,
  longitude,
  latitude,
  description,
  enabled
)
VALUES
  ('LOC-DAM-001', '一号堤坝巡检点', 'DAM', '一号堤坝', '东城区', '东城区水利管理站一号堤段', 116.407526, 39.904030, '重点检查堤坝表面和渗漏情况', 1),
  ('LOC-GATE-001', '东门闸门巡检点', 'GATE', '东门闸门', '东城区', '东城区河道东门闸门', 116.418120, 39.912300, '重点检查门槽和金属构件锈蚀', 1),
  ('LOC-PUMP-001', '南站泵站巡检点', 'PUMP_STATION', '南站泵站', '南城区', '南城区排涝泵站', 116.391700, 39.883500, '重点检查泵站运行状态和附属设施', 1);

-- Optional sample task for development and page testing.
INSERT INTO inspection_task (
  task_no,
  location_id,
  facility_name,
  facility_type,
  location,
  description,
  creator_id,
  inspector_id,
  status,
  deadline
)
VALUES (
  'TASK202607080001',
  1,
  '一号堤坝',
  'DAM',
  '东城区水利管理站一号堤段',
  '检查堤坝表面裂缝、渗漏、沉降等情况',
  1,
  2,
  'PENDING_ACCEPT',
  '2026-07-15 18:00:00'
);
