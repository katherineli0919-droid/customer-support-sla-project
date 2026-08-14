# 客户支持运营与 SLA 分析项目

## 项目简介

本项目模拟一家企业的客户支持运营场景，使用 **MySQL + SQL + Tableau** 完成从数据库建模、数据导入与质量验证，到业务分析视图设计和交互式仪表板搭建的完整分析流程。

项目重点关注工单量、解决率、首次响应 SLA、解决 SLA、客服工作负载以及客户满意度（CSAT），帮助管理者快速识别服务瓶颈、资源压力和影响客户体验的关键因素。

## 项目目标

- 建立结构清晰、具有外键约束的客户支持数据库。
- 验证数据完整性和时间逻辑，确保分析结果可靠。
- 使用 SQL 构建单工单粒度的分析视图。
- 分析工单趋势、优先级、问题类别、客服绩效与满意度。
- 使用 Tableau 制作可交互的运营与 SLA 仪表板。

## 技术工具

- **MySQL**：数据库建模、数据存储与分析视图
- **SQL**：数据验证、指标计算与业务分析
- **Tableau Desktop / Tableau Public**：数据可视化与交互式仪表板
- **VS Code + SQLTools**：SQL 编写与数据库连接
- **Git / GitHub**：版本控制与项目展示

## 数据模型

数据库名称：`customer_support_sla`

项目包含 5 张基础表：

| 表名 | 作用 | 数据量 |
|---|---|---:|
| `customers` | 客户基本信息、客户群体与偏好渠道 | 260 |
| `agents` | 客服人员、团队、地点与经验等级 | 18 |
| `sla_targets` | 不同优先级对应的响应和解决时限 | 4 |
| `tickets` | 工单主体、时间节点、状态、类别与渠道 | 2,400 |
| `satisfaction` | 工单满意度评分与反馈类别 | 1,554 |

主要关联关系：

- `tickets.customer_id` → `customers.customer_id`
- `tickets.agent_id` → `agents.agent_id`
- `tickets.priority` → `sla_targets.priority`
- `satisfaction.ticket_id` → `tickets.ticket_id`

## 数据处理流程

### 1. 创建数据库与数据表

使用 `02_create_tables.sql` 创建客户、客服、SLA 目标、工单和满意度表，并配置主键、外键、唯一约束及 CSAT 分数检查约束。

### 2. 导入数据

使用 `03_import_data.sql` 导入项目数据。导入后共包含 2,400 条工单记录和 1,554 条满意度调查记录。

### 3. 数据质量验证

使用 `04_data_validation.sql` 检查：

- 主键重复与关键字段缺失
- 工单对客户、客服和 SLA 目标的外键完整性
- 满意度记录与工单的关联完整性
- 首次响应时间早于工单创建时间
- 解决时间早于工单创建时间
- CSAT 为空或超出 1–5 分范围

所有异常检查结果均为 **0**。

### 4. 创建分析视图

使用 `05_create_analysis_view.sql` 创建 `vw_ticket_sla_analysis`，将 5 张基础表整合为单工单粒度的分析视图。

视图中的主要派生指标包括：

| 字段 | 含义 |
|---|---|
| `response_hours` | 从创建工单到首次响应所用小时数 |
| `resolution_hours` | 从创建工单到解决工单所用小时数 |
| `response_sla_met` | 首次响应是否在 SLA 时限内，达标为 1，否则为 0 |
| `resolution_sla_met` | 工单解决是否在 SLA 时限内，达标为 1，否则为 0 |
| `is_resolved` | 工单是否已经解决 |
| `has_survey` | 工单是否收到满意度调查 |

使用 `LEFT JOIN` 连接满意度表，以保留没有调查记录的工单。

### 5. SQL 业务分析

`06_business_analysis.sql` 从以下维度回答业务问题：

- 整体客户支持表现
- 月度工单量变化趋势
- 不同优先级的响应与解决 SLA 表现
- 不同问题类别的工单量和服务表现
- 不同客服人员及团队的工作负载与 SLA 表现
- SLA 达标情况对客户满意度的影响

## 核心指标

| 指标 | 结果 |
|---|---:|
| 工单总数 | 2,400 |
| 已解决工单 | 2,159 |
| 工单解决率 | 89.96% |
| 已完成满意度调查 | 1,554 |
| 首次响应 SLA 达标率 | 69.8% |
| 解决 SLA 达标率 | 67.7% |
| 平均 CSAT | 4.03 / 5 |

## Tableau 仪表板

仪表板名称：**Customer Support Operations & SLA Dashboard**

工作簿文件：`Customer_Support_SLA_Dashboard.twb`

仪表板包含 6 个分析模块：

1. **Monthly Ticket Trend**：展示月度工单量变化。
2. **SLA Performance by Priority**：比较不同优先级的响应与解决 SLA 达标率。
3. **Category Performance**：比较不同问题类别的工单量和平均 CSAT。
4. **Agent Workload vs SLA**：分析客服工作负载与响应 SLA 的关系。
5. **SLA Impact on CSAT**：比较不同 SLA 结果下的客户满意度。
6. **KPI Summary**：汇总工单总数、解决率、平均 CSAT 和 SLA 达标率。

交互功能：

- 按年份、优先级和客服团队筛选全部图表。
- 点击问题类别可联动筛选其他视图。
- 点击客服散点可查看该客服对应的业务表现。
- 工具提示展示工单量、SLA 达标率、平均 CSAT 等详细指标。

### 在线仪表板

[在 Tableau Public 中查看交互式仪表板](https://public.tableau.com/views/Customer_Support_SLA_Dashboard/CustomerSupportSLADashboard?:language=zh-CN&publish=yes&:sid=&:redirect=auth&:display_count=n&:origin=viz_share_link)

## 主要业务发现

- 整体工单解决率接近 90%，但响应和解决 SLA 达标率均低于 70%，说明“最终解决”表现较好，处理时效仍有提升空间。
- SLA 表现需要结合优先级观察，以识别高紧急度工单是否得到足够资源支持。
- 不同问题类别的工单量差异明显，可用于安排客服培训和人员配置。
- 客服工作负载与 SLA 达标率应结合分析，避免只以工单数量评价个人绩效。
- 对比不同 SLA 结果下的 CSAT，可以判断服务时效对客户满意度的实际影响。

## 项目文件

```text
customer-support-sla-project/
├── 02_create_tables.sql
├── 03_import_data.sql
├── 04_data_validation.sql
├── 05_create_analysis_view.sql
├── 06_business_analysis.sql
├── Customer_Support_SLA_Dashboard.twb
└── README.md
```

## 如何运行

1. 启动本地 MySQL 服务。
2. 按顺序执行建表、数据导入、数据验证和分析视图脚本。
3. 运行 `06_business_analysis.sql` 查看业务分析结果。
4. 使用 Tableau Desktop 打开 `Customer_Support_SLA_Dashboard.twb`。
5. 将数据连接指向本机 MySQL：
   - 服务器：`localhost`
   - 端口：`3306`
   - 数据库：`customer_support_sla`
6. 刷新数据源后即可使用仪表板。

## 项目能力展示

本项目展示了以下 Business Analyst / Data Analyst 能力：

- 关系型数据库与数据模型设计
- SQL 多表连接、聚合、条件判断与日期计算
- 数据质量和业务规则验证
- SLA、运营效率与客户满意度指标设计
- Tableau 计算字段、参考线、筛选器和仪表板动作
- 从业务问题到可视化结论的完整分析流程

## 说明

本项目为作品集用途的模拟业务分析项目，数据不包含真实客户或企业信息。
