-- =====================================================================
-- 【新增】登录问题修复脚本
-- 适用场景：数据库 office_supply 已存在，登录时提示“该账号已被禁用，请联系管理员”
-- 作用：
--   1. 将全部预设账号 status 置为 1（启用），放开登录权限
--   2. 将全部预设账号密码重置为 123456 的 MD5 密文，避免密码被改动后无法登录
-- 使用方式：mysql -uroot -p office_supply < sql/fix_login_status.sql
-- =====================================================================

USE
office_supply;

-- 1. 放开所有预设账号的禁用状态
UPDATE t_user
SET status = 1
WHERE username IN ('admin', 'purch', 'stock', 'dept1', 'dept2', 'emp1', 'emp2');

-- 2. 重置预设账号密码为 123456（MD5：e10adc3949ba59abbe56e057f20f883e）
UPDATE t_user
SET password = 'e10adc3949ba59abbe56e057f20f883e'
WHERE username IN ('admin', 'purch', 'stock', 'dept1', 'dept2', 'emp1', 'emp2');

-- 3. 若预设账号缺失则补插（幂等：已存在则忽略）
INSERT
IGNORE INTO t_role (id, role_code, role_name, description) VALUES
(1, 'EMP',   '普通员工',   '提交领用/借用申请，查看自己的申请记录'),
(2, 'DEPT',  '部门主管',   '审批本部门员工提交的领用申请'),
(3, 'PURCH', '采购管理员', '管理供应商与采购单，贵重物品二次审批'),
(4, 'STOCK', '仓库管理员', '管理库存、执行出库、归还入库、报废登记'),
(5, 'ADMIN', '系统管理员', '管理用户、部门、角色、分类、物品、查看全部日志');

INSERT
IGNORE INTO t_dept (id, dept_no, dept_name, manager_id, phone, remark) VALUES
(1, 'D001', '行政部', 0, '010-88880001', '负责公司日常行政事务'),
(2, 'D002', '财务部', 0, '010-88880002', '负责公司财务核算'),
(3, 'D003', '技术部', 0, '010-88880003', '负责产品技术研发'),
(4, 'D004', '市场部', 0, '010-88880004', '负责市场推广');

INSERT
IGNORE INTO t_user (id, username, password, real_name, dept_id, role_id, phone, email, status) VALUES
(1, 'admin', 'e10adc3949ba59abbe56e057f20f883e', '系统管理员', 1, 5, '13800000001', 'admin@office.com', 1),
(2, 'purch', 'e10adc3949ba59abbe56e057f20f883e', '采购管理员', 1, 3, '13800000002', 'purch@office.com', 1),
(3, 'stock', 'e10adc3949ba59abbe56e057f20f883e', '仓库管理员', 1, 4, '13800000003', 'stock@office.com', 1),
(4, 'dept1', 'e10adc3949ba59abbe56e057f20f883e', '行政部主管', 1, 2, '13800000004', 'dept1@office.com', 1),
(5, 'dept2', 'e10adc3949ba59abbe56e057f20f883e', '技术部主管', 3, 2, '13800000005', 'dept2@office.com', 1),
(6, 'emp1',  'e10adc3949ba59abbe56e057f20f883e', '张三',       3, 1, '13800000006', 'emp1@office.com', 1),
(7, 'emp2',  'e10adc3949ba59abbe56e057f20f883e', '李四',       1, 1, '13800000007', 'emp2@office.com', 1);

-- 4. 校验结果（全部应为 status = 1）
SELECT id, username, real_name, status, role_id, dept_id
FROM t_user
ORDER BY id;
