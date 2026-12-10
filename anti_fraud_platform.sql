-- =============================================================
-- 数析反诈科普平台  数据库建表脚本
-- Database : anti_fraud_platform
-- MySQL    : 8.0  /  utf8mb4
-- 说明     : 仅建表结构，不含业务数据。字段按功能模块设计。
-- =============================================================

CREATE DATABASE IF NOT EXISTS anti_fraud_platform
  DEFAULT CHARACTER SET utf8mb4
  DEFAULT COLLATE utf8mb4_0900_ai_ci;
USE anti_fraud_platform;

-- =============================================================
-- 一、用户 / 权限 / 消息
-- =============================================================

-- 1.1 平台用户（个人中心）
CREATE TABLE sys_user (
  id            BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '用户ID',
  username      VARCHAR(64)  NOT NULL COMMENT '登录账号',
  password_hash VARCHAR(128) NOT NULL COMMENT '密码(加密存储)',
  nickname      VARCHAR(64)  DEFAULT NULL COMMENT '昵称',
  real_name     VARCHAR(64)  DEFAULT NULL COMMENT '真实姓名',
  phone         VARCHAR(20)  DEFAULT NULL COMMENT '手机号',
  avatar        VARCHAR(255) DEFAULT NULL COMMENT '头像URL',
  gender        TINYINT      DEFAULT 0 COMMENT '性别 0未知 1男 2女',
  total_points  INT          NOT NULL DEFAULT 0 COMMENT '累计积分(用于头衔解锁)',
  level_points  INT          NOT NULL DEFAULT 0 COMMENT '当前可用积分(可消耗)',
  title_id      BIGINT UNSIGNED DEFAULT NULL COMMENT '当前展示头衔ID',
  title_color   VARCHAR(16)  DEFAULT NULL COMMENT '当前头衔展示色',
  status        TINYINT      NOT NULL DEFAULT 1 COMMENT '状态 0禁用 1正常',
  last_login_at DATETIME     DEFAULT NULL COMMENT '最后登录时间',
  created_at    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '注册时间',
  updated_at    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  is_deleted    TINYINT      NOT NULL DEFAULT 0 COMMENT '是否删除 0否 1是',
  PRIMARY KEY (id),
  UNIQUE KEY uk_user_username (username),
  KEY idx_user_phone (phone)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='平台用户表';

-- 1.2 管理员（后台）
CREATE TABLE sys_admin (
  id            BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '管理员ID',
  username      VARCHAR(64)  NOT NULL COMMENT '登录账号',
  password_hash VARCHAR(128) NOT NULL COMMENT '密码(加密存储)',
  real_name     VARCHAR(64)  DEFAULT NULL COMMENT '姓名',
  phone         VARCHAR(20)  DEFAULT NULL COMMENT '手机号',
  status        TINYINT      NOT NULL DEFAULT 1 COMMENT '状态 0禁用 1正常',
  last_login_at DATETIME     DEFAULT NULL COMMENT '最后登录时间',
  created_at    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  updated_at    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  is_deleted    TINYINT      NOT NULL DEFAULT 0 COMMENT '是否删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_admin_username (username)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='后台管理员表';

-- 1.3 消息通知（头像左侧通知）
CREATE TABLE notice (
  id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '通知ID',
  user_id     BIGINT UNSIGNED NOT NULL COMMENT '接收用户ID',
  title       VARCHAR(128) NOT NULL COMMENT '通知标题',
  content     VARCHAR(512) DEFAULT NULL COMMENT '通知内容',
  notice_type VARCHAR(32)  NOT NULL COMMENT '类型 verify_result核实结果 family_alert家庭预警 warn预警 audit审核 system系统',
  biz_type    VARCHAR(32)  DEFAULT NULL COMMENT '关联业务类型',
  biz_id      BIGINT UNSIGNED DEFAULT NULL COMMENT '关联业务ID',
  is_read     TINYINT      NOT NULL DEFAULT 0 COMMENT '是否已读 0否 1是',
  read_at     DATETIME     DEFAULT NULL COMMENT '阅读时间',
  created_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (id),
  KEY idx_notice_user (user_id, is_read),
  KEY idx_notice_biz (biz_type, biz_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='消息通知表';

-- =============================================================
-- 二、首页 · 数据总览
-- =============================================================

-- 2.1 诈骗类型字典（树形）
CREATE TABLE dict_fraud_type (
  id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '类型ID',
  parent_id   BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '父类型ID，0为一级',
  type_name   VARCHAR(64)  NOT NULL COMMENT '类型名称 如刷单返利/虚假投资/网恋杀猪盘',
  type_code   VARCHAR(64)  DEFAULT NULL COMMENT '类型编码',
  description VARCHAR(512) DEFAULT NULL COMMENT '类型说明',
  sort_no     INT          NOT NULL DEFAULT 0 COMMENT '排序',
  status      TINYINT      NOT NULL DEFAULT 1 COMMENT '状态 0禁用 1启用',
  created_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (id),
  KEY idx_type_parent (parent_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='诈骗类型字典表';

-- 2.2 地区字典（省份/城市，用于热力图）
CREATE TABLE dict_region (
  id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '地区ID',
  region_code VARCHAR(16) NOT NULL COMMENT '行政区划代码',
  region_name VARCHAR(64) NOT NULL COMMENT '地区名称',
  parent_code VARCHAR(16) DEFAULT NULL COMMENT '上级区划代码',
  level       TINYINT     NOT NULL DEFAULT 1 COMMENT '层级 1省 2市',
  longitude   DECIMAL(10,6) DEFAULT NULL COMMENT '经度(地图打点)',
  latitude    DECIMAL(10,6) DEFAULT NULL COMMENT '纬度(地图打点)',
  sort_no     INT         NOT NULL DEFAULT 0 COMMENT '排序',
  PRIMARY KEY (id),
  UNIQUE KEY uk_region_code (region_code),
  KEY idx_region_parent (parent_code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='地区字典表';

-- 2.3 裁判文书案件（从判决书提取的结构化信息）
CREATE TABLE court_case (
  id            BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '案件ID',
  case_no       VARCHAR(64)  NOT NULL COMMENT '案号',
  case_name     VARCHAR(255) DEFAULT NULL COMMENT '案件名称',
  court         VARCHAR(128) DEFAULT NULL COMMENT '审理法院',
  judge_date    DATE         DEFAULT NULL COMMENT '判决日期',
  fraud_type_id BIGINT UNSIGNED DEFAULT NULL COMMENT '诈骗类型ID',
  region_code   VARCHAR(16)  DEFAULT NULL COMMENT '案发地区代码',
  amount        DECIMAL(18,2) DEFAULT NULL COMMENT '涉案金额(元)',
  victim_count  INT          DEFAULT NULL COMMENT '受害人数',
  sentence      VARCHAR(255) DEFAULT NULL COMMENT '判决结果摘要',
  keywords      VARCHAR(512) DEFAULT NULL COMMENT '关键词',
  source_url    VARCHAR(512) DEFAULT NULL COMMENT '裁判文书原文链接',
  content_hash  VARCHAR(64)  DEFAULT NULL COMMENT '原文指纹(去重)',
  data_date     DATE         NOT NULL COMMENT '数据归属日期(用于按天统计)',
  seq_no           INT           DEFAULT NULL COMMENT '爬虫序号(Excel序号)',
  cause            VARCHAR(255)  DEFAULT NULL COMMENT '案由',
  case_category    VARCHAR(64)   DEFAULT NULL COMMENT '案件类型(如刑事)',
  doc_type         VARCHAR(64)   DEFAULT NULL COMMENT '文书类型(判决书/决定书等)',
  trial_procedure  VARCHAR(64)   DEFAULT NULL COMMENT '审理程序(如刑事一审)',
  court_level      VARCHAR(32)   DEFAULT NULL COMMENT '法院层级(基层/中级/高级)',
  province         VARCHAR(32)   DEFAULT NULL COMMENT '省份(原始文本)',
  publish_date     DATE          DEFAULT NULL COMMENT '发布日期',
  parties          TEXT          DEFAULT NULL COMMENT '当事人',
  presiding_judge  VARCHAR(255)  DEFAULT NULL COMMENT '审判长/审判员',
  clerk            VARCHAR(128)  DEFAULT NULL COMMENT '书记员',
  is_fraud         TINYINT       NOT NULL DEFAULT 0 COMMENT '是否电诈 0否 1是',
  fraud_method     VARCHAR(255)  DEFAULT NULL COMMENT '电诈手法',
  sentence_months  INT           DEFAULT NULL COMMENT '刑期(月)',
  crime_channel    VARCHAR(128)  DEFAULT NULL COMMENT '作案渠道',
  related_charges  VARCHAR(255)  DEFAULT NULL COMMENT '关联罪名',
  legal_basis      TEXT          DEFAULT NULL COMMENT '法律依据',
  court_opinion    TEXT          DEFAULT NULL COMMENT '本院认为(摘要)',
  collect_time     DATETIME      DEFAULT NULL COMMENT '采集时间',
  quality_flag     VARCHAR(64)   DEFAULT NULL COMMENT '质量标记',
  full_text        LONGTEXT      DEFAULT NULL COMMENT '判决书全文',
  trial_level      VARCHAR(32)   DEFAULT NULL COMMENT '审级',
  crime_process    TEXT          DEFAULT NULL COMMENT '作案过程',
  crime_process_sum TEXT         DEFAULT NULL COMMENT '作案过程概括',
  doc_id           VARCHAR(128)  DEFAULT NULL COMMENT '裁判文书网原始doc_id(去重键)',
  created_at    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '入库时间',
  PRIMARY KEY (id),
  UNIQUE KEY uk_case_no (case_no),
  KEY idx_case_type (fraud_type_id),
  KEY idx_case_region (region_code),
  KEY idx_case_date (data_date),
  KEY idx_case_doc (doc_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='裁判文书案件表';

-- 2.4 每日案件统计（每天新增 / 全国汇总）
CREATE TABLE stat_case_daily (
  id            BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '统计ID',
  stat_date     DATE         NOT NULL COMMENT '统计日期',
  new_count     INT          NOT NULL DEFAULT 0 COMMENT '当日新增案件数',
  total_count   INT          NOT NULL DEFAULT 0 COMMENT '累计案件总数',
  new_amount    DECIMAL(18,2) NOT NULL DEFAULT 0 COMMENT '当日新增涉案金额',
  total_amount  DECIMAL(18,2) NOT NULL DEFAULT 0 COMMENT '累计涉案金额',
  created_at    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (id),
  UNIQUE KEY uk_stat_date (stat_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='每日案件统计表';

-- 2.5 每日案件类型统计（高发类型）
CREATE TABLE stat_type_daily (
  id            BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '统计ID',
  stat_date     DATE         NOT NULL COMMENT '统计日期',
  fraud_type_id BIGINT UNSIGNED NOT NULL COMMENT '诈骗类型ID',
  case_count    INT          NOT NULL DEFAULT 0 COMMENT '当日案件数',
  amount        DECIMAL(18,2) NOT NULL DEFAULT 0 COMMENT '涉案金额',
  ratio         DECIMAL(5,2) DEFAULT NULL COMMENT '占比(%)',
  PRIMARY KEY (id),
  UNIQUE KEY uk_stat_type_date (stat_date, fraud_type_id),
  KEY idx_stat_type (fraud_type_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='每日案件类型统计表';

-- 2.6 省份热力统计
CREATE TABLE stat_region_heat (
  id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '统计ID',
  stat_date   DATE         NOT NULL COMMENT '统计日期',
  region_code VARCHAR(16) NOT NULL COMMENT '地区代码',
  case_count  INT          NOT NULL DEFAULT 0 COMMENT '案件数',
  amount      DECIMAL(18,2) NOT NULL DEFAULT 0 COMMENT '涉案金额',
  heat_value  INT          NOT NULL DEFAULT 0 COMMENT '热力值(归一化)',
  PRIMARY KEY (id),
  UNIQUE KEY uk_heat_date_region (stat_date, region_code),
  KEY idx_heat_region (region_code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='省份热力统计表';

-- 2.7 诈骗预警订阅
CREATE TABLE warn_subscribe (
  id            BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '订阅ID',
  user_id       BIGINT UNSIGNED NOT NULL COMMENT '用户ID',
  subscribe_name VARCHAR(128) NOT NULL COMMENT '订阅名称',
  fraud_type_id BIGINT UNSIGNED DEFAULT NULL COMMENT '关注诈骗类型(NULL=全部)',
  region_code   VARCHAR(16)  DEFAULT NULL COMMENT '关注地区(NULL=全国)',
  frequency     VARCHAR(16)  NOT NULL DEFAULT 'daily' COMMENT '频率 realtime实时 daily每日 weekly每周',
  status        TINYINT      NOT NULL DEFAULT 1 COMMENT '状态 0关闭 1开启',
  created_at    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (id),
  KEY idx_sub_user (user_id),
  KEY idx_sub_type (fraud_type_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='诈骗预警订阅表';

-- 2.8 预警推送记录
CREATE TABLE warn_push (
  id           BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '推送ID',
  subscribe_id BIGINT UNSIGNED DEFAULT NULL COMMENT '订阅ID(系统推送可为空)',
  user_id      BIGINT UNSIGNED NOT NULL COMMENT '接收用户ID',
  title        VARCHAR(128) NOT NULL COMMENT '预警标题',
  content      VARCHAR(1024) DEFAULT NULL COMMENT '预警内容',
  risk_level   TINYINT      NOT NULL DEFAULT 1 COMMENT '风险等级 1低 2中 3高',
  fraud_type_id BIGINT UNSIGNED DEFAULT NULL COMMENT '关联诈骗类型',
  region_code  VARCHAR(16)  DEFAULT NULL COMMENT '关联地区',
  is_read      TINYINT      NOT NULL DEFAULT 0 COMMENT '是否已读',
  pushed_at    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '推送时间',
  PRIMARY KEY (id),
  KEY idx_push_user (user_id, is_read)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='预警推送记录表';

-- =============================================================
-- 三、演化预测与仿真模拟
-- =============================================================

-- 3.1 新型诈骗趋势 / 高发类型汇总
CREATE TABLE trend_report (
  id            BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '趋势ID',
  title         VARCHAR(128) NOT NULL COMMENT '趋势标题',
  fraud_type_id BIGINT UNSIGNED DEFAULT NULL COMMENT '诈骗类型ID',
  trend_type    VARCHAR(32)  NOT NULL COMMENT '类型 new_scam新骗局 high_freq高发 evolve手法演化',
  risk_level    TINYINT      NOT NULL DEFAULT 1 COMMENT '风险等级 1低 2中 3高',
  summary       VARCHAR(1024) DEFAULT NULL COMMENT '趋势摘要',
  detail        TEXT         DEFAULT NULL COMMENT '详细分析',
  suggest       VARCHAR(1024) DEFAULT NULL COMMENT '防范建议',
  stat_period   VARCHAR(32)  DEFAULT NULL COMMENT '统计周期 如2026-12',
  source        VARCHAR(64)  DEFAULT NULL COMMENT '数据来源',
  status        TINYINT      NOT NULL DEFAULT 1 COMMENT '状态 0草稿 1发布',
  published_at  DATETIME     DEFAULT NULL COMMENT '发布时间',
  created_at    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (id),
  KEY idx_trend_type (fraud_type_id, trend_type)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='诈骗趋势报告表';

-- 3.2 诈骗手法演化路径
CREATE TABLE evo_path (
  id            BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '路径ID',
  fraud_type_id BIGINT UNSIGNED NOT NULL COMMENT '诈骗类型ID',
  path_name     VARCHAR(128) NOT NULL COMMENT '演化路径名称',
  description   VARCHAR(1024) DEFAULT NULL COMMENT '路径说明',
  sort_no       INT          NOT NULL DEFAULT 0 COMMENT '排序',
  status        TINYINT      NOT NULL DEFAULT 1 COMMENT '状态',
  created_at    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (id),
  KEY idx_evo_type (fraud_type_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='诈骗手法演化路径表';

-- 3.3 演化阶段节点
CREATE TABLE evo_stage (
  id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '阶段ID',
  path_id     BIGINT UNSIGNED NOT NULL COMMENT '演化路径ID',
  stage_name  VARCHAR(128) NOT NULL COMMENT '阶段名称',
  stage_order INT          NOT NULL DEFAULT 1 COMMENT '阶段序号',
  period      VARCHAR(64)  DEFAULT NULL COMMENT '大致时期',
  feature     VARCHAR(1024) DEFAULT NULL COMMENT '阶段特征/手法',
  case_ref    VARCHAR(512) DEFAULT NULL COMMENT '关联案例说明',
  PRIMARY KEY (id),
  KEY idx_stage_path (path_id, stage_order)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='演化阶段节点表';

-- 3.4 仿真情景剧本（聊天情景模拟）
CREATE TABLE sim_scene (
  id            BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '情景ID',
  title         VARCHAR(128) NOT NULL COMMENT '情景标题',
  fraud_type_id BIGINT UNSIGNED DEFAULT NULL COMMENT '诈骗类型ID',
  scene_type    VARCHAR(32)  NOT NULL DEFAULT 'chat' COMMENT '类型 chat微信聊天 call数字人通话',
  description   VARCHAR(512) DEFAULT NULL COMMENT '情景描述',
  cover_url     VARCHAR(255) DEFAULT NULL COMMENT '封面图',
  difficulty    TINYINT      NOT NULL DEFAULT 1 COMMENT '难度 1易 2中 3难',
  status        TINYINT      NOT NULL DEFAULT 1 COMMENT '状态 0停用 1启用',
  sort_no       INT          NOT NULL DEFAULT 0 COMMENT '排序',
  created_at    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (id),
  KEY idx_scene_type (scene_type, fraud_type_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='仿真情景剧本表';

-- 3.5 情景对话节点
CREATE TABLE sim_dialogue (
  id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '对话节点ID',
  scene_id    BIGINT UNSIGNED NOT NULL COMMENT '情景ID',
  role        VARCHAR(32)  NOT NULL COMMENT '角色 scammer骗子(系统扮演) user受骗者(用户从sim_option三选项中选回复)',
  content     VARCHAR(1024) NOT NULL COMMENT '对话内容',
  node_order  INT          NOT NULL DEFAULT 1 COMMENT '节点顺序',
  voice_text  VARCHAR(1024) DEFAULT NULL COMMENT 'TTS朗读文本(可与content不同)',
  PRIMARY KEY (id),
  KEY idx_dlg_scene (scene_id, node_order)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='情景对话节点表';

-- 3.6 用户选项（挂在对话节点下）
CREATE TABLE sim_option (
  id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '选项ID',
  dialogue_id BIGINT UNSIGNED NOT NULL COMMENT '对话节点ID',
  option_text VARCHAR(512) NOT NULL COMMENT '选项文本',
  is_safe     TINYINT      NOT NULL DEFAULT 0 COMMENT '是否安全选择 0否 1是',
  score       INT          NOT NULL DEFAULT 0 COMMENT '该题得分',
  feedback    VARCHAR(512) DEFAULT NULL COMMENT '选择后反馈',
  next_node   INT          DEFAULT NULL COMMENT '跳转的下一节点顺序(线性可空)',
  sort_no     INT          NOT NULL DEFAULT 0 COMMENT '排序',
  PRIMARY KEY (id),
  KEY idx_opt_dlg (dialogue_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='情景用户选项表';

-- 3.7 情景结局
CREATE TABLE sim_end (
  id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '结局ID',
  scene_id    BIGINT UNSIGNED NOT NULL COMMENT '情景ID',
  end_name    VARCHAR(128) NOT NULL COMMENT '结局名称',
  end_type    VARCHAR(32)  NOT NULL COMMENT '类型 not_scammed未被骗 scammed被骗 stopped及时止损',
  min_score   INT          NOT NULL DEFAULT 0 COMMENT '触发最低分',
  max_score   INT          NOT NULL DEFAULT 100 COMMENT '触发最高分',
  description VARCHAR(1024) DEFAULT NULL COMMENT '结局描述',
  lesson      VARCHAR(1024) DEFAULT NULL COMMENT '经验教训',
  PRIMARY KEY (id),
  KEY idx_end_scene (scene_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='情景结局表';

-- 3.8 数字人配置
CREATE TABLE digital_human (
  id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '数字人ID',
  name        VARCHAR(64)  NOT NULL COMMENT '数字人名称',
  avatar_url  VARCHAR(255) DEFAULT NULL COMMENT '人像图片URL',
  voice_name  VARCHAR(64)  DEFAULT NULL COMMENT '语音音色',
  persona     VARCHAR(512) DEFAULT NULL COMMENT '人设描述',
  scene_type  VARCHAR(32)  DEFAULT NULL COMMENT '适用场景',
  status      TINYINT      NOT NULL DEFAULT 1 COMMENT '状态',
  created_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='数字人配置表';

-- 3.9 用户模拟游玩记录
CREATE TABLE sim_play_record (
  id           BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '记录ID',
  user_id      BIGINT UNSIGNED NOT NULL COMMENT '用户ID',
  scene_id     BIGINT UNSIGNED NOT NULL COMMENT '情景ID',
  human_id     BIGINT UNSIGNED DEFAULT NULL COMMENT '使用数字人ID',
  choice_log   TEXT         DEFAULT NULL COMMENT '选择记录(JSON)',
  chat_log     TEXT         DEFAULT NULL COMMENT '对话记录(JSON)',
  total_score  INT          NOT NULL DEFAULT 0 COMMENT '总得分',
  end_id       BIGINT UNSIGNED DEFAULT NULL COMMENT '达成的结局ID',
  duration_sec INT          DEFAULT NULL COMMENT '用时(秒)',
  played_at    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '游玩时间',
  PRIMARY KEY (id),
  KEY idx_play_user (user_id),
  KEY idx_play_scene (scene_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='模拟游玩记录表';

-- =============================================================
-- 四、身份核实
-- =============================================================

-- 4.1 核实工单（社媒账号核验）
CREATE TABLE verify_order (
  id            BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '核实ID',
  verify_no     VARCHAR(64)  NOT NULL COMMENT '核实单号',
  user_id       BIGINT UNSIGNED NOT NULL COMMENT '发起用户ID',
  social_platform VARCHAR(32) NOT NULL COMMENT '社媒平台 wechat qq weibo douyin等',
  social_account  VARCHAR(128) NOT NULL COMMENT '对方社媒账号',
  account_nick   VARCHAR(64)  DEFAULT NULL COMMENT '对方昵称',
  description   VARCHAR(2048) DEFAULT NULL COMMENT '用户描述',
  ai_result     TEXT         DEFAULT NULL COMMENT 'AI分析结果',
  ai_risk_level TINYINT      DEFAULT NULL COMMENT 'AI判定风险等级 1低 2中 3高',
  ai_scam_type  VARCHAR(128) DEFAULT NULL COMMENT 'AI判断的可能骗局类型',
  stop_loss_plan TEXT        DEFAULT NULL COMMENT 'AI给出的止损建议',
  audit_status  TINYINT      NOT NULL DEFAULT 0 COMMENT '管理员审核 0待审 1通过 2驳回',
  judge_post_id BIGINT UNSIGNED DEFAULT NULL COMMENT '联动生成的论坛判官帖ID',
  status        TINYINT      NOT NULL DEFAULT 1 COMMENT '工单状态 1处理中 2已完成',
  created_at    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  updated_at    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (id),
  UNIQUE KEY uk_verify_no (verify_no),
  KEY idx_verify_user (user_id),
  KEY idx_verify_account (social_account),
  KEY idx_verify_audit (audit_status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='身份核实工单表';

-- 4.2 核验证据（聊天截图 + 描述）
CREATE TABLE verify_evidence (
  id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '证据ID',
  verify_id   BIGINT UNSIGNED NOT NULL COMMENT '核实工单ID',
  file_type   VARCHAR(16)  NOT NULL COMMENT '类型 image截图 text文本',
  file_url    VARCHAR(255) DEFAULT NULL COMMENT '图片URL',
  text_content VARCHAR(2048) DEFAULT NULL COMMENT '文本内容/描述',
  sort_no     INT          NOT NULL DEFAULT 0 COMMENT '排序',
  created_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '上传时间',
  PRIMARY KEY (id),
  KEY idx_evidence_verify (verify_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='核验证据表';

-- 4.3 黑名单账号
CREATE TABLE blacklist_account (
  id            BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'ID',
  social_platform VARCHAR(32) NOT NULL COMMENT '社媒平台',
  social_account  VARCHAR(128) NOT NULL COMMENT '社媒账号',
  account_nick   VARCHAR(64)  DEFAULT NULL COMMENT '昵称',
  fraud_type_id BIGINT UNSIGNED DEFAULT NULL COMMENT '关联诈骗类型',
  risk_level    TINYINT      NOT NULL DEFAULT 3 COMMENT '风险等级',
  evidence      VARCHAR(1024) DEFAULT NULL COMMENT '判定依据',
  source        VARCHAR(32)  DEFAULT NULL COMMENT '来源 system系统 user用户 admin管理员',
  verify_id     BIGINT UNSIGNED DEFAULT NULL COMMENT '关联核实工单',
  status        TINYINT      NOT NULL DEFAULT 1 COMMENT '状态 0移除 1生效',
  created_at    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (id),
  UNIQUE KEY uk_black_account (social_platform, social_account),
  KEY idx_black_type (fraud_type_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='黑名单账号表';

-- 4.4 风险报告（AI 结合判决书/科普/新闻案例生成）
CREATE TABLE risk_report (
  id           BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '报告ID',
  verify_id    BIGINT UNSIGNED NOT NULL COMMENT '核实工单ID',
  user_id      BIGINT UNSIGNED NOT NULL COMMENT '用户ID',
  conclusion   VARCHAR(2048) DEFAULT NULL COMMENT '综合结论',
  scam_type    VARCHAR(128) DEFAULT NULL COMMENT '疑似骗局类型',
  risk_score   INT          NOT NULL DEFAULT 0 COMMENT '风险分值 0-100',
  case_refs    TEXT         DEFAULT NULL COMMENT '引用的判决书案例ID(JSON)',
  knowledge_refs TEXT       DEFAULT NULL COMMENT '引用的科普内容ID(JSON)',
  news_refs    TEXT         DEFAULT NULL COMMENT '引用的新闻案例ID(JSON)',
  stop_loss    TEXT         DEFAULT NULL COMMENT '如何及时止损',
  suggestion   TEXT         DEFAULT NULL COMMENT '综合建议',
  created_at   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '生成时间',
  PRIMARY KEY (id),
  KEY idx_report_verify (verify_id),
  KEY idx_report_user (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='AI风险报告表';

-- 4.5 核实审核（管理员）
CREATE TABLE verify_audit (
  id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '审核ID',
  verify_id   BIGINT UNSIGNED NOT NULL COMMENT '核实工单ID',
  admin_id    BIGINT UNSIGNED NOT NULL COMMENT '审核管理员ID',
  audit_result TINYINT      NOT NULL COMMENT '结果 1通过 2驳回',
  opinion     VARCHAR(1024) DEFAULT NULL COMMENT '审核意见',
  add_blacklist TINYINT     NOT NULL DEFAULT 0 COMMENT '是否加入黑名单 0否 1是',
  audited_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '审核时间',
  PRIMARY KEY (id),
  KEY idx_va_verify (verify_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='身份核实审核表';

-- =============================================================
-- 五、科普动态
-- =============================================================

-- 5.1 反诈资讯/新闻
CREATE TABLE news (
  id            BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '新闻ID',
  title         VARCHAR(255) NOT NULL COMMENT '标题',
  summary       VARCHAR(512) DEFAULT NULL COMMENT '摘要',
  content       LONGTEXT     DEFAULT NULL COMMENT '正文(详细)',
  cover_url     VARCHAR(255) DEFAULT NULL COMMENT '封面图',
  source        VARCHAR(128) DEFAULT NULL COMMENT '来源',
  author        VARCHAR(64)  DEFAULT NULL COMMENT '作者',
  fraud_type_id BIGINT UNSIGNED DEFAULT NULL COMMENT '关联诈骗类型',
  view_count    INT          NOT NULL DEFAULT 0 COMMENT '浏览量',
  status        TINYINT      NOT NULL DEFAULT 1 COMMENT '状态 0草稿 1发布',
  published_at  DATETIME     DEFAULT NULL COMMENT '发布时间',
  created_at    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (id),
  KEY idx_news_type (fraud_type_id),
  KEY idx_news_publish (published_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='反诈资讯表';

-- 5.2 视频科普
CREATE TABLE science_video (
  id            BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '视频ID',
  title         VARCHAR(255) NOT NULL COMMENT '标题',
  description   VARCHAR(1024) DEFAULT NULL COMMENT '简介',
  video_url     VARCHAR(512) NOT NULL COMMENT '视频地址',
  cover_url     VARCHAR(255) DEFAULT NULL COMMENT '封面图',
  duration_sec  INT          DEFAULT NULL COMMENT '时长(秒)',
  fraud_type_id BIGINT UNSIGNED DEFAULT NULL COMMENT '关联诈骗类型',
  view_count    INT          NOT NULL DEFAULT 0 COMMENT '浏览量',
  has_quiz      TINYINT      NOT NULL DEFAULT 0 COMMENT '是否有配套题目 0否 1是',
  status        TINYINT      NOT NULL DEFAULT 1 COMMENT '状态',
  published_at  DATETIME     DEFAULT NULL COMMENT '发布时间',
  created_at    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (id),
  KEY idx_video_type (fraud_type_id),
  KEY idx_video_publish (published_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='视频科普表';

-- 5.3 案例分析
CREATE TABLE case_study (
  id            BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '案例ID',
  title         VARCHAR(255) NOT NULL COMMENT '案例标题',
  summary       VARCHAR(512) DEFAULT NULL COMMENT '摘要',
  content       LONGTEXT     DEFAULT NULL COMMENT '正文',
  cover_url     VARCHAR(255) DEFAULT NULL COMMENT '封面图',
  fraud_type_id BIGINT UNSIGNED DEFAULT NULL COMMENT '诈骗类型',
  region_code   VARCHAR(16)  DEFAULT NULL COMMENT '案发地区',
  amount        DECIMAL(18,2) DEFAULT NULL COMMENT '涉案金额',
  source        VARCHAR(128) DEFAULT NULL COMMENT '来源',
  view_count    INT          NOT NULL DEFAULT 0 COMMENT '浏览量',
  status        TINYINT      NOT NULL DEFAULT 1 COMMENT '状态',
  published_at  DATETIME     DEFAULT NULL COMMENT '发布时间',
  created_at    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (id),
  KEY idx_case_study_type (fraud_type_id),
  KEY idx_case_study_publish (published_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='诈骗案例分析表';

-- 5.4 反诈小知识
CREATE TABLE knowledge (
  id            BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '知识ID',
  title         VARCHAR(255) NOT NULL COMMENT '标题',
  content       TEXT         NOT NULL COMMENT '内容',
  fraud_type_id BIGINT UNSIGNED DEFAULT NULL COMMENT '关联诈骗类型',
  cover_url     VARCHAR(255) DEFAULT NULL COMMENT '配图',
  sort_no       INT          NOT NULL DEFAULT 0 COMMENT '排序',
  status        TINYINT      NOT NULL DEFAULT 1 COMMENT '状态',
  published_at  DATETIME     DEFAULT NULL COMMENT '发布时间(用于按时间筛选)',
  created_at    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (id),
  KEY idx_know_type (fraud_type_id),
  KEY idx_know_publish (published_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='反诈小知识表';

-- 5.5 知识图谱节点（诈骗类型 -> 阶段 -> 细节：行为/话术/心理/案例/避免）
CREATE TABLE kg_node (
  id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '节点ID',
  node_type   VARCHAR(32)  NOT NULL COMMENT '节点类型 type诈骗类型 stage阶段 behavior诈骗行为 script话术 psychology受害者心理 avoid如何避免',
  name        VARCHAR(128) NOT NULL COMMENT '节点名称',
  detail      TEXT         DEFAULT NULL COMMENT '节点详情',
  fraud_type_id BIGINT UNSIGNED DEFAULT NULL COMMENT '所属诈骗类型ID(type节点自身ID可关联)',
  case_study_id BIGINT UNSIGNED DEFAULT NULL COMMENT '关联案例ID(可跳转)',
  ref_url     VARCHAR(255) DEFAULT NULL COMMENT '跳转链接',
  sort_no     INT          NOT NULL DEFAULT 0 COMMENT '排序',
  status      TINYINT      NOT NULL DEFAULT 1 COMMENT '状态',
  created_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (id),
  KEY idx_kg_type (node_type, fraud_type_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='知识图谱节点表';

-- 5.6 知识图谱边（节点关系）
CREATE TABLE kg_edge (
  id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '边ID',
  from_node   BIGINT UNSIGNED NOT NULL COMMENT '起点节点ID',
  to_node     BIGINT UNSIGNED NOT NULL COMMENT '终点节点ID',
  relation    VARCHAR(32)  DEFAULT NULL COMMENT '关系 next下一步 contain包含',
  sort_no     INT          NOT NULL DEFAULT 0 COMMENT '排序',
  PRIMARY KEY (id),
  KEY idx_kg_from (from_node),
  KEY idx_kg_to (to_node)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='知识图谱边表';

-- 5.7 视频配套题目
CREATE TABLE video_quiz (
  id            BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '题目ID',
  video_id      BIGINT UNSIGNED NOT NULL COMMENT '视频ID',
  fraud_type_id BIGINT UNSIGNED DEFAULT NULL COMMENT '诈骗类型(冗余自视频,便于按类型筛选)',
  question      VARCHAR(1024) NOT NULL COMMENT '题目',
  options     TEXT         NOT NULL COMMENT '选项(JSON数组)',
  answer      VARCHAR(16)  NOT NULL COMMENT '正确答案',
  analysis    VARCHAR(1024) DEFAULT NULL COMMENT '解析',
  sort_no     INT          NOT NULL DEFAULT 0 COMMENT '排序',
  PRIMARY KEY (id),
  KEY idx_vq_video (video_id),
  KEY idx_vq_type (fraud_type_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='视频配套题目表';

-- 5.8 AI 问答题库
CREATE TABLE quiz_question (
  id            BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '题目ID',
  fraud_type_id BIGINT UNSIGNED DEFAULT NULL COMMENT '诈骗类型',
  question_type VARCHAR(16)  NOT NULL DEFAULT 'single' COMMENT '题型 single单选 multi多选 judge判断',
  question      VARCHAR(1024) NOT NULL COMMENT '题干(末尾不含正确/错误)',
  options       TEXT         NOT NULL COMMENT '选项(JSON数组)',
  answer        VARCHAR(32)  NOT NULL COMMENT '答案',
  analysis      VARCHAR(1024) DEFAULT NULL COMMENT '解析',
  difficulty    TINYINT      NOT NULL DEFAULT 1 COMMENT '难度 1易 2中 3难',
  score         INT          NOT NULL DEFAULT 1 COMMENT '分值',
  status        TINYINT      NOT NULL DEFAULT 1 COMMENT '状态',
  created_at    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (id),
  KEY idx_qq_type (fraud_type_id, question_type)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='AI问答题库表';

-- 5.9 答题记录
CREATE TABLE quiz_record (
  id            BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '记录ID',
  user_id       BIGINT UNSIGNED NOT NULL COMMENT '用户ID',
  question_id   BIGINT UNSIGNED NOT NULL COMMENT '题目ID',
  fraud_type_id BIGINT UNSIGNED DEFAULT NULL COMMENT '诈骗类型(冗余自题目,用于按类型统计用户画像)',
  source        VARCHAR(16)  NOT NULL DEFAULT 'quiz' COMMENT '来源 quiz答题 video视频 ability测评',
  user_answer  VARCHAR(64)  DEFAULT NULL COMMENT '用户答案',
  is_correct   TINYINT      NOT NULL DEFAULT 0 COMMENT '是否正确 0否 1是',
  score        INT          NOT NULL DEFAULT 0 COMMENT '得分',
  answered_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '作答时间',
  PRIMARY KEY (id),
  KEY idx_qr_user (user_id),
  KEY idx_qr_question (question_id),
  KEY idx_qr_user_type (user_id, fraud_type_id),
  KEY idx_qr_type_correct (fraud_type_id, is_correct)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='答题记录表';

-- 5.10 反诈能力测评试卷
CREATE TABLE ability_paper (
  id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '试卷ID',
  title       VARCHAR(128) NOT NULL COMMENT '测评名称',
  description VARCHAR(512) DEFAULT NULL COMMENT '说明',
  total_score INT          NOT NULL DEFAULT 100 COMMENT '总分',
  pass_score  INT          NOT NULL DEFAULT 60 COMMENT '及格分',
  duration_min INT         DEFAULT NULL COMMENT '限时(分钟)',
  question_count INT       NOT NULL DEFAULT 0 COMMENT '题目数',
  status      TINYINT      NOT NULL DEFAULT 1 COMMENT '状态',
  created_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='反诈能力测评试卷表';

-- 5.11 测评题目(关联题库)
CREATE TABLE ability_question (
  id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'ID',
  paper_id    BIGINT UNSIGNED NOT NULL COMMENT '试卷ID',
  question_id BIGINT UNSIGNED NOT NULL COMMENT '题库题目ID',
  score       INT          NOT NULL DEFAULT 1 COMMENT '该题分值',
  sort_no     INT          NOT NULL DEFAULT 0 COMMENT '排序',
  PRIMARY KEY (id),
  KEY idx_aq_paper (paper_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='测评题目表';

-- 5.12 测评记录
CREATE TABLE ability_record (
  id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '记录ID',
  user_id     BIGINT UNSIGNED NOT NULL COMMENT '用户ID',
  paper_id    BIGINT UNSIGNED NOT NULL COMMENT '试卷ID',
  total_score INT          NOT NULL DEFAULT 0 COMMENT '得分',
  is_pass     TINYINT      NOT NULL DEFAULT 0 COMMENT '是否及格 0否 1是',
  answer_log  TEXT         DEFAULT NULL COMMENT '作答明细(JSON)',
  duration_sec INT         DEFAULT NULL COMMENT '用时(秒)',
  submitted_at DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '提交时间',
  PRIMARY KEY (id),
  KEY idx_ar_user (user_id),
  KEY idx_ar_paper (paper_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='能力测评记录表';

-- 5.13 AI 交流会话
CREATE TABLE ai_session (
  id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '会话ID',
  user_id     BIGINT UNSIGNED NOT NULL COMMENT '用户ID',
  title       VARCHAR(128) DEFAULT NULL COMMENT '会话标题',
  created_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  updated_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (id),
  KEY idx_ai_session_user (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='AI交流会话表';

-- 5.14 AI 交流消息
CREATE TABLE ai_message (
  id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '消息ID',
  session_id  BIGINT UNSIGNED NOT NULL COMMENT '会话ID',
  role        VARCHAR(16)  NOT NULL COMMENT '角色 user用户 assistant助手',
  content     TEXT         NOT NULL COMMENT '消息内容',
  ref_type    VARCHAR(32)  DEFAULT NULL COMMENT '推荐内容类型 news/video/knowledge/quiz',
  ref_id      BIGINT UNSIGNED DEFAULT NULL COMMENT '推荐内容ID',
  created_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '发送时间',
  PRIMARY KEY (id),
  KEY idx_ai_msg_session (session_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='AI交流消息表';

-- =============================================================
-- 六、反诈论坛
-- =============================================================

-- 6.1 帖子（普通帖 + 判官帖）
CREATE TABLE forum_post (
  id            BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '帖子ID',
  user_id       BIGINT UNSIGNED NOT NULL COMMENT '发帖用户ID',
  post_type     VARCHAR(16)  NOT NULL DEFAULT 'normal' COMMENT '类型 normal普通帖 judge判官帖',
  title         VARCHAR(255) NOT NULL COMMENT '标题',
  content       TEXT         NOT NULL COMMENT '正文',
  images        TEXT         DEFAULT NULL COMMENT '图片URL(JSON数组)',
  fraud_type_id BIGINT UNSIGNED DEFAULT NULL COMMENT '关联诈骗类型',
  verify_id     BIGINT UNSIGNED DEFAULT NULL COMMENT '关联核实工单(判官帖)',
  ai_risk       DECIMAL(5,2) DEFAULT NULL COMMENT 'AI判官有诈概率(%)',
  view_count    INT          NOT NULL DEFAULT 0 COMMENT '浏览量',
  like_count    INT          NOT NULL DEFAULT 0 COMMENT '点赞数',
  comment_count INT          NOT NULL DEFAULT 0 COMMENT '评论数',
  is_top        TINYINT      NOT NULL DEFAULT 0 COMMENT '是否置顶',
  status        TINYINT      NOT NULL DEFAULT 1 COMMENT '状态 0待审 1正常 2关闭',
  created_at    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '发布时间',
  updated_at    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (id),
  KEY idx_post_type (post_type, created_at),
  KEY idx_post_user (user_id),
  KEY idx_post_verify (verify_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='论坛帖子表';

-- 6.2 评论
CREATE TABLE forum_comment (
  id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '评论ID',
  post_id     BIGINT UNSIGNED NOT NULL COMMENT '帖子ID',
  user_id     BIGINT UNSIGNED NOT NULL COMMENT '评论用户ID',
  parent_id   BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '父评论ID(0为顶级)',
  content     VARCHAR(2048) NOT NULL COMMENT '评论内容',
  like_count  INT          NOT NULL DEFAULT 0 COMMENT '点赞数',
  status      TINYINT      NOT NULL DEFAULT 1 COMMENT '状态',
  created_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '评论时间',
  PRIMARY KEY (id),
  KEY idx_comment_post (post_id),
  KEY idx_comment_user (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='论坛评论表';

-- 6.3 点赞
CREATE TABLE forum_like (
  id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'ID',
  user_id     BIGINT UNSIGNED NOT NULL COMMENT '用户ID',
  target_type VARCHAR(16)  NOT NULL COMMENT '目标类型 post帖子 comment评论',
  target_id   BIGINT UNSIGNED NOT NULL COMMENT '目标ID',
  created_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '点赞时间',
  PRIMARY KEY (id),
  UNIQUE KEY uk_like (user_id, target_type, target_id),
  KEY idx_like_target (target_type, target_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='论坛点赞表';

-- 6.4 判官投票（有诈 / 没问题）
CREATE TABLE judge_vote (
  id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '投票ID',
  post_id     BIGINT UNSIGNED NOT NULL COMMENT '判官帖ID',
  user_id     BIGINT UNSIGNED NOT NULL COMMENT '投票用户ID',
  verdict     VARCHAR(16)  NOT NULL COMMENT '判定 fraud有诈 safe没问题',
  reason      VARCHAR(512) DEFAULT NULL COMMENT '判断理由',
  created_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '投票时间',
  PRIMARY KEY (id),
  UNIQUE KEY uk_vote (post_id, user_id),
  KEY idx_vote_post (post_id, verdict)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='判官投票表';

-- 6.5 话术识别PK情景
CREATE TABLE pk_scene (
  id            BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '情景ID',
  title         VARCHAR(128) NOT NULL COMMENT '情景标题',
  fraud_type_id BIGINT UNSIGNED DEFAULT NULL COMMENT '诈骗类型',
  description   VARCHAR(512) DEFAULT NULL COMMENT '情景说明',
  status        TINYINT      NOT NULL DEFAULT 1 COMMENT '状态',
  sort_no       INT          NOT NULL DEFAULT 0 COMMENT '排序',
  created_at    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='话术识别PK情景表';

-- 6.6 话术逐句对谈（每句让用户识别意图）
CREATE TABLE pk_line (
  id           BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '句子ID',
  scene_id     BIGINT UNSIGNED NOT NULL COMMENT '情景ID',
  line_order   INT          NOT NULL DEFAULT 1 COMMENT '句子顺序',
  speaker      VARCHAR(32)  NOT NULL DEFAULT 'scammer' COMMENT '说话角色 scammer骗子 victim受骗者(系统逐段展示供用户判断)',
  content      VARCHAR(1024) NOT NULL COMMENT '话术内容',
  intents      TEXT         NOT NULL COMMENT '意图选项(JSON数组)',
  correct_intent VARCHAR(64) NOT NULL COMMENT '正确意图',
  analysis     VARCHAR(1024) DEFAULT NULL COMMENT '解析',
  PRIMARY KEY (id),
  KEY idx_pk_line_scene (scene_id, line_order)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='话术识别PK逐句表';

-- 6.7 话术识别PK记录
CREATE TABLE pk_record (
  id           BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '记录ID',
  user_id      BIGINT UNSIGNED NOT NULL COMMENT '用户ID',
  scene_id     BIGINT UNSIGNED NOT NULL COMMENT '情景ID',
  answer_log   TEXT         DEFAULT NULL COMMENT '作答明细(JSON)',
  correct_count  INT          NOT NULL DEFAULT 0 COMMENT '答对句数',
  total_count    INT          NOT NULL DEFAULT 0 COMMENT '总句数',
  score          INT          NOT NULL DEFAULT 0 COMMENT '得分(本次挑战积分)',
  points_granted TINYINT      NOT NULL DEFAULT 0 COMMENT '积分是否已发放 0否 1是(防重复结算)',
  played_at      DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '挑战时间',
  PRIMARY KEY (id),
  KEY idx_pk_rec_user (user_id),
  KEY idx_pk_rec_scene (scene_id),
  KEY idx_pk_rec_played (played_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='话术识别PK记录表';

-- =============================================================
-- 七、家庭守护
-- =============================================================

-- 7.1 家庭组 / 邀请码
CREATE TABLE family_group (
  id           BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '家庭组ID',
  owner_user_id BIGINT UNSIGNED NOT NULL COMMENT '创建人(户主)用户ID',
  group_name   VARCHAR(64)  DEFAULT NULL COMMENT '家庭名称',
  invite_code  VARCHAR(32)  NOT NULL COMMENT '邀请码',
  max_members  INT          NOT NULL DEFAULT 10 COMMENT '成员上限',
  status       TINYINT      NOT NULL DEFAULT 1 COMMENT '状态',
  created_at   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (id),
  UNIQUE KEY uk_invite_code (invite_code),
  KEY idx_family_owner (owner_user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='家庭组表';

-- 7.2 家庭成员
CREATE TABLE family_member (
  id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '成员ID',
  group_id    BIGINT UNSIGNED NOT NULL COMMENT '家庭组ID',
  user_id     BIGINT UNSIGNED NOT NULL COMMENT '用户ID',
  relation    VARCHAR(32)  DEFAULT NULL COMMENT '关系 本人/父母/配偶/子女等',
  role        VARCHAR(16)  NOT NULL DEFAULT 'member' COMMENT '角色 owner户主 member成员',
  joined_at   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '加入时间',
  status      TINYINT      NOT NULL DEFAULT 1 COMMENT '状态',
  PRIMARY KEY (id),
  UNIQUE KEY uk_family_user (group_id, user_id),
  KEY idx_fm_user (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='家庭成员表';

-- 7.3 家庭风险联动通知（核实到可疑账号自动弹消息给家人）
CREATE TABLE family_alert (
  id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '通知ID',
  group_id    BIGINT UNSIGNED NOT NULL COMMENT '家庭组ID',
  from_user_id BIGINT UNSIGNED NOT NULL COMMENT '触发用户ID',
  to_user_id  BIGINT UNSIGNED NOT NULL COMMENT '接收家人ID',
  verify_id   BIGINT UNSIGNED DEFAULT NULL COMMENT '关联核实工单',
  title       VARCHAR(128) NOT NULL COMMENT '提醒标题',
  content     VARCHAR(1024) DEFAULT NULL COMMENT '提醒内容',
  risk_level  TINYINT      NOT NULL DEFAULT 2 COMMENT '风险等级',
  is_read     TINYINT      NOT NULL DEFAULT 0 COMMENT '是否已读',
  created_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '通知时间',
  PRIMARY KEY (id),
  KEY idx_fa_group (group_id),
  KEY idx_fa_to (to_user_id, is_read)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='家庭风险联动通知表';

-- =============================================================
-- 八、个人中心（收藏 / 学习记录）
-- =============================================================

-- 8.1 收藏
CREATE TABLE user_favorite (
  id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'ID',
  user_id     BIGINT UNSIGNED NOT NULL COMMENT '用户ID',
  target_type VARCHAR(16)  NOT NULL COMMENT '类型 news/video/case/knowledge/post',
  target_id   BIGINT UNSIGNED NOT NULL COMMENT '目标ID',
  created_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '收藏时间',
  PRIMARY KEY (id),
  UNIQUE KEY uk_favorite (user_id, target_type, target_id),
  KEY idx_fav_user (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户收藏表';

-- 8.2 学习记录
CREATE TABLE user_learning (
  id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'ID',
  user_id     BIGINT UNSIGNED NOT NULL COMMENT '用户ID',
  target_type VARCHAR(16)  NOT NULL COMMENT '类型 news/video/case/knowledge',
  target_id   BIGINT UNSIGNED NOT NULL COMMENT '目标ID',
  duration_sec INT         NOT NULL DEFAULT 0 COMMENT '累计时长(秒)',
  last_at     DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '最近学习时间',
  PRIMARY KEY (id),
  UNIQUE KEY uk_learning (user_id, target_type, target_id),
  KEY idx_learn_user (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户学习记录表';

-- =============================================================
-- 九、管理端 · 通用审核日志
-- =============================================================

CREATE TABLE audit_log (
  id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '日志ID',
  admin_id    BIGINT UNSIGNED NOT NULL COMMENT '管理员ID',
  biz_type    VARCHAR(32)  NOT NULL COMMENT '业务类型 news/video/case/knowledge/post/verify',
  biz_id      BIGINT UNSIGNED NOT NULL COMMENT '业务ID',
  action      VARCHAR(32)  NOT NULL COMMENT '操作 create发布 update修改 audit审核 delete删除',
  result      TINYINT      NOT NULL DEFAULT 1 COMMENT '结果 0拒绝 1通过',
  remark      VARCHAR(1024) DEFAULT NULL COMMENT '备注/意见',
  created_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '操作时间',
  PRIMARY KEY (id),
  KEY idx_audit_admin (admin_id),
  KEY idx_audit_biz (biz_type, biz_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='管理端审核日志表';

-- =============================================================
-- 十、用户媒体资源（图片 / 视频统一管理）
-- =============================================================

CREATE TABLE user_media (
  id           BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '媒体ID',
  user_id      BIGINT UNSIGNED NOT NULL COMMENT '上传用户ID',
  file_name    VARCHAR(255) NOT NULL COMMENT '原始文件名',
  file_type    VARCHAR(16)  NOT NULL COMMENT '文件类型 image图片 video视频',
  file_url     VARCHAR(512) NOT NULL COMMENT '存储访问URL',
  file_blob    LONGBLOB     DEFAULT NULL COMMENT '文件二进制内容(可选,小文件直接入库,大文件走file_url)',
  file_size    BIGINT       DEFAULT NULL COMMENT '文件大小(字节)',
  mime_type    VARCHAR(64)  DEFAULT NULL COMMENT 'MIME类型',
  duration_sec INT          DEFAULT NULL COMMENT '视频时长(秒)',
  width        INT          DEFAULT NULL COMMENT '图片/视频宽度(px)',
  height       INT          DEFAULT NULL COMMENT '图片/视频高度(px)',
  usage_scene  VARCHAR(32)  NOT NULL COMMENT '用途 avatar头像 verify核验证据 post帖子 science科普 video数字人视频',
  biz_type     VARCHAR(32)  DEFAULT NULL COMMENT '关联业务类型',
  biz_id       BIGINT UNSIGNED DEFAULT NULL COMMENT '关联业务ID',
  audit_status TINYINT      NOT NULL DEFAULT 1 COMMENT '审核 0待审 1通过 2驳回',
  status       TINYINT      NOT NULL DEFAULT 1 COMMENT '状态 0删除 1正常',
  created_at   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '上传时间',
  PRIMARY KEY (id),
  KEY idx_media_user (user_id, file_type),
  KEY idx_media_usage (usage_scene),
  KEY idx_media_biz (biz_type, biz_id),
  KEY idx_media_audit (audit_status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户图片视频资源表';

-- =============================================================
-- 十一、积分与头衔体系
-- =============================================================

-- 11.1 积分规则（答题/判官帖等行为对应积分）
CREATE TABLE IF NOT EXISTS points_rule (
  id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '规则ID',
  rule_code   VARCHAR(32) NOT NULL COMMENT '规则编码 quiz_correct答题正确 judge_vote判官投票 pk识别 ability测评 sim模拟 verify核实',
  rule_name   VARCHAR(64) NOT NULL COMMENT '规则名称',
  biz_type    VARCHAR(32) NOT NULL COMMENT '业务类型',
  points      INT NOT NULL DEFAULT 0 COMMENT '单次奖励积分',
  daily_limit INT DEFAULT NULL COMMENT '每日次数上限(NULL不限)',
  status      TINYINT NOT NULL DEFAULT 1 COMMENT '状态 0停用 1启用',
  remark      VARCHAR(255) DEFAULT NULL COMMENT '说明',
  PRIMARY KEY (id),
  UNIQUE KEY uk_rule_code (rule_code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='积分规则表';

-- 11.2 积分流水（每笔积分变动）
CREATE TABLE IF NOT EXISTS points_record (
  id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '流水ID',
  user_id     BIGINT UNSIGNED NOT NULL COMMENT '用户ID',
  points      INT NOT NULL COMMENT '积分变动值(正增负减)',
  balance     INT NOT NULL DEFAULT 0 COMMENT '变动后可用积分',
  rule_code   VARCHAR(32) NOT NULL COMMENT '积分规则编码',
  reason      VARCHAR(128) NOT NULL COMMENT '变动原因',
  biz_type    VARCHAR(32) DEFAULT NULL COMMENT '关联业务类型',
  biz_id      BIGINT UNSIGNED DEFAULT NULL COMMENT '关联业务ID',
  created_at  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '变动时间',
  PRIMARY KEY (id),
  KEY idx_pr_user (user_id, created_at),
  KEY idx_pr_biz (biz_type, biz_id),
  KEY idx_pr_created (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='积分流水表';

-- 11.3 头衔配置（积分门槛）
-- 参考梯度(仅说明，数据由后台配置)：
-- 0反诈小白 50反诈新兵 150反诈学徒 300反诈达人 500反诈高手 650反诈能手
-- 800反诈先锋 1200反诈卫士 1800反诈精英 2500反诈专家 3500反诈导师 5000反诈宗师
CREATE TABLE IF NOT EXISTS title_config (
  id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '头衔ID',
  title_name  VARCHAR(32) NOT NULL COMMENT '头衔名称',
  min_points  INT NOT NULL COMMENT '解锁所需累计积分',
  title_icon  VARCHAR(255) DEFAULT NULL COMMENT '头衔图标URL',
  title_color VARCHAR(16) DEFAULT NULL COMMENT '展示色(十六进制)',
  description VARCHAR(128) DEFAULT NULL COMMENT '头衔说明',
  sort_no     INT NOT NULL DEFAULT 0 COMMENT '顺序',
  status      TINYINT NOT NULL DEFAULT 1 COMMENT '状态 0停用 1启用',
  PRIMARY KEY (id),
  UNIQUE KEY uk_title_name (title_name),
  KEY idx_title_points (min_points)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='头衔配置表';

-- 11.4 用户头衔解锁记录
CREATE TABLE IF NOT EXISTS user_title (
  id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '记录ID',
  user_id     BIGINT UNSIGNED NOT NULL COMMENT '用户ID',
  title_id    BIGINT UNSIGNED NOT NULL COMMENT '头衔ID',
  is_current  TINYINT NOT NULL DEFAULT 0 COMMENT '是否当前展示 0否 1是',
  unlocked_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '解锁时间',
  PRIMARY KEY (id),
  UNIQUE KEY uk_user_title (user_id, title_id),
  KEY idx_ut_user (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户头衔解锁记录表';

-- =============================================================
-- 十二、个人中心 · 资料展示与浏览记录
-- =============================================================

-- 12.1 个人中心资料展示表
CREATE TABLE IF NOT EXISTS user_profile (
  id             BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '资料ID',
  user_id        BIGINT UNSIGNED NOT NULL COMMENT '用户ID',
  signature      VARCHAR(255)  DEFAULT NULL COMMENT '个性签名',
  birthday       DATE          DEFAULT NULL COMMENT '生日',
  occupation     VARCHAR(64)   DEFAULT NULL COMMENT '职业/身份',
  region_code    VARCHAR(16)   DEFAULT NULL COMMENT '所在地区',
  background_url VARCHAR(255)  DEFAULT NULL COMMENT '个人主页背景图URL',
  interest_tags  VARCHAR(255)  DEFAULT NULL COMMENT '兴趣标签(JSON数组)',
  verify_badge   TINYINT       NOT NULL DEFAULT 0 COMMENT '认证标识 0无 1实名 2达人',
  privacy        TINYINT       NOT NULL DEFAULT 0 COMMENT '主页隐私 0公开 1仅自己',
  show_points    TINYINT       NOT NULL DEFAULT 1 COMMENT '是否公开展示积分头衔 0否 1是',
  main_fraud_type_id BIGINT UNSIGNED DEFAULT NULL COMMENT '最易受骗的诈骗类型ID(画像主类型)',
  profile_risk_level TINYINT       NOT NULL DEFAULT 1 COMMENT '整体受骗风险等级 1低 2中 3高',
  profile_score      INT           NOT NULL DEFAULT 0 COMMENT '反诈能力综合分 0-100(越高越安全)',
  profile_summary    VARCHAR(512)  DEFAULT NULL COMMENT '画像描述(如:对刷单返利类话术易感)',
  profile_updated_at DATETIME      DEFAULT NULL COMMENT '画像更新时间',
  show_profile       TINYINT       NOT NULL DEFAULT 1 COMMENT '是否公开展示画像 0否 1是',
  created_at     DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  updated_at     DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (id),
  UNIQUE KEY uk_profile_user (user_id),
  KEY idx_profile_risk (profile_risk_level)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='个人中心资料展示表';

-- 12.2 用户浏览记录表（个人中心）
CREATE TABLE IF NOT EXISTS user_browse_record (
  id             BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '浏览记录ID',
  user_id        BIGINT UNSIGNED NOT NULL COMMENT '用户ID',
  target_type    VARCHAR(16)   NOT NULL COMMENT '类型 news资讯 video视频 case案例 knowledge知识',
  target_id      BIGINT UNSIGNED NOT NULL COMMENT '目标ID',
  title_snapshot VARCHAR(255)  DEFAULT NULL COMMENT '标题快照(目标删除后仍可显示)',
  cover_snapshot VARCHAR(255)  DEFAULT NULL COMMENT '封面快照',
  duration_sec   INT           NOT NULL DEFAULT 0 COMMENT '本次停留时长(秒)',
  browse_at      DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '浏览时间',
  PRIMARY KEY (id),
  KEY idx_br_user (user_id, browse_at),
  KEY idx_br_target (target_type, target_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户浏览记录表(个人中心)';

-- 12.3 用户诈骗类型画像（按类型聚合答题结果，答题时增量更新）
CREATE TABLE user_fraud_profile (
  id                BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '画像ID',
  user_id           BIGINT UNSIGNED NOT NULL COMMENT '用户ID',
  fraud_type_id     BIGINT UNSIGNED NOT NULL COMMENT '诈骗类型ID',
  answer_count      INT             NOT NULL DEFAULT 0 COMMENT '该类型答题总数',
  correct_count     INT             NOT NULL DEFAULT 0 COMMENT '答对题数',
  wrong_count       INT             NOT NULL DEFAULT 0 COMMENT '答错题数',
  wrong_rate        DECIMAL(5,2)    NOT NULL DEFAULT 0.00 COMMENT '错误率(%)',
  risk_score        INT             NOT NULL DEFAULT 0 COMMENT '易受骗风险分 0-100(越高越易受骗)',
  risk_level        TINYINT         NOT NULL DEFAULT 1 COMMENT '风险等级 1低 2中 3高',
  first_answered_at DATETIME        DEFAULT NULL COMMENT '首次作答时间',
  last_answered_at  DATETIME        DEFAULT NULL COMMENT '最近作答时间',
  updated_at        DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (id),
  UNIQUE KEY uk_ufp_user_type (user_id, fraud_type_id),
  KEY idx_ufp_user_risk (user_id, risk_level),
  KEY idx_ufp_type (fraud_type_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户诈骗类型易感画像表';

-- =============================================================
-- 十三、管理端 · 内容上传 / 审核 / 统计 / 用户管理 / 回收站
-- =============================================================

-- 13.1 图文科普表（管理员上传）
CREATE TABLE IF NOT EXISTS graphic_post (
  id            BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '图文ID',
  title         VARCHAR(255)  NOT NULL COMMENT '标题',
  summary       VARCHAR(512)  DEFAULT NULL COMMENT '摘要',
  content       TEXT          NOT NULL COMMENT '图文内容(富文本HTML)',
  cover_url     VARCHAR(255)  DEFAULT NULL COMMENT '封面图URL',
  image_urls    TEXT          DEFAULT NULL COMMENT '配图URL列表(JSON数组)',
  fraud_type_id BIGINT UNSIGNED DEFAULT NULL COMMENT '关联诈骗类型',
  sort_no       INT           NOT NULL DEFAULT 0 COMMENT '排序',
  status        TINYINT       NOT NULL DEFAULT 0 COMMENT '状态 0草稿 1发布',
  view_count    INT           NOT NULL DEFAULT 0 COMMENT '浏览量',
  published_at  DATETIME      DEFAULT NULL COMMENT '发布时间',
  created_by    BIGINT UNSIGNED DEFAULT NULL COMMENT '上传管理员ID',
  created_at    DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  updated_at    DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (id),
  KEY idx_gp_type (fraud_type_id),
  KEY idx_gp_status (status),
  KEY idx_gp_publish (published_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='图文科普表(管理员上传)';

-- 13.2 论坛内容审核记录表
CREATE TABLE IF NOT EXISTS forum_audit (
  id           BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '审核记录ID',
  biz_type     VARCHAR(16)   NOT NULL COMMENT '类型 post帖子 comment评论',
  biz_id       BIGINT UNSIGNED NOT NULL COMMENT '目标ID',
  admin_id     BIGINT UNSIGNED NOT NULL COMMENT '审核管理员ID',
  audit_result TINYINT       NOT NULL COMMENT '结果 1通过 2驳回 3删除',
  opinion      VARCHAR(512)  DEFAULT NULL COMMENT '审核意见',
  audited_at   DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '审核时间',
  PRIMARY KEY (id),
  KEY idx_fa_biz (biz_type, biz_id),
  KEY idx_fa_admin (admin_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='论坛内容审核记录表';

-- 13.3 平台运营每日统计表
CREATE TABLE IF NOT EXISTS stat_platform_daily (
  id            BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '统计ID',
  stat_date     DATE          NOT NULL COMMENT '统计日期',
  user_total    INT           NOT NULL DEFAULT 0 COMMENT '累计用户数',
  user_new      INT           NOT NULL DEFAULT 0 COMMENT '当日新增用户',
  post_total    INT           NOT NULL DEFAULT 0 COMMENT '帖子总数',
  post_new      INT           NOT NULL DEFAULT 0 COMMENT '当日新增帖子',
  verify_total  INT           NOT NULL DEFAULT 0 COMMENT '累计核实工单',
  verify_new    INT           NOT NULL DEFAULT 0 COMMENT '当日新增核实',
  quiz_total    INT           NOT NULL DEFAULT 0 COMMENT '累计答题次数',
  pk_total      INT           NOT NULL DEFAULT 0 COMMENT '累计PK次数',
  browse_total  INT           NOT NULL DEFAULT 0 COMMENT '累计科普浏览',
  judge_total   INT           NOT NULL DEFAULT 0 COMMENT '累计判官投票',
  created_at    DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '生成时间',
  PRIMARY KEY (id),
  UNIQUE KEY uk_stat_date (stat_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='平台运营每日统计表';

-- 13.4 用户管理操作记录表
CREATE TABLE IF NOT EXISTS user_ban_record (
  id         BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '记录ID',
  user_id    BIGINT UNSIGNED NOT NULL COMMENT '用户ID',
  admin_id   BIGINT UNSIGNED NOT NULL COMMENT '操作管理员ID',
  action     TINYINT       NOT NULL COMMENT '操作 0禁用 1启用 2封禁 3解封 4资料重置',
  reason     VARCHAR(512)  DEFAULT NULL COMMENT '操作原因',
  ban_until  DATETIME      DEFAULT NULL COMMENT '封禁截止时间(永久为空)',
  created_at DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '操作时间',
  PRIMARY KEY (id),
  KEY idx_ubr_user (user_id),
  KEY idx_ubr_admin (admin_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户管理操作记录表';

-- 13.5 删除内容回收站表
CREATE TABLE IF NOT EXISTS deleted_content (
  id              BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '记录ID',
  biz_type        VARCHAR(16)   NOT NULL COMMENT '类型 post帖子 comment评论 news资讯 video视频 case案例',
  biz_id          BIGINT UNSIGNED NOT NULL COMMENT '原内容ID',
  title_snapshot  VARCHAR(255)  DEFAULT NULL COMMENT '标题快照',
  content_snapshot TEXT         DEFAULT NULL COMMENT '内容快照',
  owner_id        BIGINT UNSIGNED DEFAULT NULL COMMENT '原作者/提交用户ID',
  admin_id        BIGINT UNSIGNED DEFAULT NULL COMMENT '删除管理员ID',
  delete_reason   VARCHAR(512)  DEFAULT NULL COMMENT '删除原因',
  deleted_at      DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '删除时间',
  PRIMARY KEY (id),
  KEY idx_dc_biz (biz_type, biz_id),
  KEY idx_dc_admin (admin_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='删除内容回收站表';

-- =============================================================
-- 十四、用户画像 · 套次测评报告与个性化推荐
-- =============================================================

-- 14.1 套次画像主表（每做完一套测评生成一条）
CREATE TABLE IF NOT EXISTS ability_report (
  id                 BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '报告ID',
  user_id            BIGINT UNSIGNED NOT NULL COMMENT '用户ID',
  ability_record_id  BIGINT UNSIGNED NOT NULL COMMENT '关联的测评记录ID',
  paper_id           BIGINT UNSIGNED NOT NULL COMMENT '试卷ID',
  total_score        INT             NOT NULL DEFAULT 0 COMMENT '本次总分',
  correct_rate       DECIMAL(5,2)    NOT NULL DEFAULT 0.00 COMMENT '本次正确率(%)',
  weak_type_id       BIGINT UNSIGNED DEFAULT NULL COMMENT '本次防范最弱的类型ID',
  strong_type_id     BIGINT UNSIGNED DEFAULT NULL COMMENT '本次防范最强的类型ID',
  overall_risk_level TINYINT         NOT NULL DEFAULT 1 COMMENT '本次整体风险等级 1低 2中 3高',
  created_at         DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '生成时间',
  PRIMARY KEY (id),
  UNIQUE KEY uk_arp_record (ability_record_id),
  KEY idx_arp_user (user_id, created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='套次画像主表';

-- 14.2 套次画像类型明细表（本套里每个诈骗类型一条）
CREATE TABLE IF NOT EXISTS ability_report_type (
  id            BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '明细ID',
  report_id     BIGINT UNSIGNED NOT NULL COMMENT '报告ID',
  fraud_type_id BIGINT UNSIGNED NOT NULL COMMENT '诈骗类型ID',
  answer_count  INT             NOT NULL DEFAULT 0 COMMENT '本套该类题数',
  correct_count INT             NOT NULL DEFAULT 0 COMMENT '答对题数',
  wrong_count   INT             NOT NULL DEFAULT 0 COMMENT '答错题数',
  wrong_rate    DECIMAL(5,2)    NOT NULL DEFAULT 0.00 COMMENT '错误率(%)',
  risk_score    INT             NOT NULL DEFAULT 0 COMMENT '易受骗风险分 0-100(越高越易受骗)',
  risk_level    TINYINT         NOT NULL DEFAULT 1 COMMENT '风险等级 1低 2中 3高',
  PRIMARY KEY (id),
  UNIQUE KEY uk_art_report_type (report_id, fraud_type_id),
  KEY idx_art_risk (report_id, risk_level)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='套次画像类型明细表';
