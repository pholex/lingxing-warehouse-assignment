-- 创建仓库表
CREATE TABLE warehouse (
    num INT NOT NULL COMMENT '编号',
    supplier_code CHAR(1) NOT NULL COMMENT '仓库服务商简称',
    warehouse_name VARCHAR(100) NOT NULL COMMENT '仓库名称',
    state_code VARCHAR(10) NOT NULL COMMENT '州代码',
    PRIMARY KEY (num)
);

-- 插入数据
INSERT INTO warehouse (num, supplier_code, warehouse_name, state_code) VALUES
(1, 'S', 'YQN Los Angeles Warehouse #7(BCF_CA_US)', 'CA'),
(2, 'S', 'YQN Los Angeles Warehouse #1(COPE_CA_US)', 'CA'),
(3, 'L', 'CAP', 'CA'),
(4, 'L', 'CAR', 'CA'),
(5, 'S', 'YQN New Jersey Warehouse #5(MPR_NJ_US)', 'NJ'),
(6, 'L', 'PAW', 'NJ'),
(7, 'L', 'NJF02', 'NJ'),
(8, 'S', 'YQN Atlanta Warehouse(COPE_GA_US)', 'GA'),
(9, 'L', 'SAV', 'GA'),
(10, 'S', 'YQN WAREHOUSE #10(HNB_TX_US)', 'TX'),
(11, 'L', 'HOU05', 'TX'),
(12, 'L', 'CHI', 'CHI');