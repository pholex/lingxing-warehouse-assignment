# 仓库分配规则系统数据库

## 概述
本项目是 lingxing ERP 系统中的仓库分配规则数据库组件，根据订单收货地址的邮编前3位和各仓库的配送天数，自动为订单分配最优仓库的数据库解决方案。

**相关文档**: [lingxing ERP 订单规则-设定仓库](https://www.lingxing.com/help/article/orderRules)

## 数据库表结构

### 1. shipping_days (配送天数表)
存储从5个仓库到各邮编区域的配送天数规则。

**字段说明：**
- `zipcode` (VARCHAR(3), 主键): 邮政编码前3位
- `CA` (INT): 加利福尼亚仓库配送天数
- `GA` (INT): 乔治亚仓库配送天数  
- `NJ` (INT): 新泽西仓库配送天数
- `TX` (INT): 德克萨斯仓库配送天数
- `CHI` (INT): 芝加哥仓库配送天数

**数据特点：**
- NULL 值表示该仓库无法配送到对应邮编区域
- 横向存储格式（Wide Format）

### 2. warehouse (仓库表)
存储仓库基本信息。

**字段说明：**
- `num` (INT, 主键): 仓库ID
- `supplier_code` (CHAR(1)): 仓库服务商简称 (S/L等)
- `warehouse_name` (VARCHAR(100)): 仓库名称
- `state_code` (VARCHAR(10)): 州代码

## 视图体系

### 仓库分配视图（按依赖层次）

#### 第1层：基础数据
**warehouse_assignment_base_data** - 仓库分配基础数据
- 将横向的配送天数数据转换为纵向格式
- 字段：zipcode, state_code, days
- 过滤掉 NULL 和 999 值
- 纵向存储格式（Long Format）

#### 第2层：明细规则  
**warehouse_assignment_detail** - 仓库分配明细
- 为每个邮编生成仓库优先级排序
- 字段：zipcode, result (如：NJ-GA-TX-CA)
- 按配送天数和仓库优先级排序

#### 第3层：汇总视图
**warehouse_assignment_summary** - 仓库分配汇总
- 将相同分配规则的邮编合并显示
- 字段：zipcodes, priority_sequence, warehouses
- 包含州代码序列和具体仓库名称
- 便于查看整体分配策略和实际仓库信息

## 脚本文件

### 表创建脚本
- `create_table_shipping_days.sql`: 创建配送天数表
- `create_table_warehouse.sql`: 创建仓库表

### 视图创建脚本  
- `create_views_warehouse_assignment.sql`: 创建完整的仓库分配视图体系

## 应用示例

### 在 lingxing ERP 中的使用
本数据库组件在 lingxing ERP 系统中的实际应用效果：

![仓库分配规则配置界面](./lingxing-warehouse-assignment.png)

**应用场景**：
- **功能模块**: 订单规则 → 设定仓库
- **数据来源**: `warehouse_assignment_summary` 视图
- **业务价值**: 根据收货地址邮编自动为订单分配最优仓库

**数据映射**：
- 视图中的 `zipcodes` 字段对应界面中的收货编码列表
- 视图中的 `priority_sequence` 字段提供仓库优先级排序逻辑
- 视图中的 `warehouses` 字段支持具体仓库选择配置

## 使用示例

### 查询特定邮编的所有配送选项
```sql
SELECT * FROM warehouse_assignment_base_data WHERE zipcode = '004';
```

### 查询特定邮编的仓库分配规则
```sql
SELECT * FROM warehouse_assignment_detail WHERE zipcode = '004';
```

### 查看整体分配策略
```sql
SELECT * FROM warehouse_assignment_summary LIMIT 10;
```

### 查看带仓库名称的分配策略
```sql
SELECT * FROM warehouse_assignment_summary LIMIT 5;
```

### 查找最快配送选项
```sql
SELECT zipcode, state_code, days 
FROM warehouse_assignment_base_data 
WHERE zipcode = '004' 
ORDER BY days ASC 
LIMIT 1;
```

## 数据库连接信息
- 主机: your-database-host:3306
- 数据库: your-database-name
- 字符集: UTF-8

## 维护说明
- 配送天数为 999 的记录已转换为 NULL
- 视图自动过滤无效配送路线
- 支持5个仓库的配送天数管理
- 视图按依赖层次构建，需按顺序创建
