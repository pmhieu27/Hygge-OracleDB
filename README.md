# Hygge Supermarket Chain Management System (Oracle Database)

Relational database design and business logic development using SQL and PL/SQL on **Oracle Database 19c**. The system manages products, customers, branch inventory, purchasing, multichannel sales, and shipping, with business reports, concurrent transaction demonstrations, and backup/recovery scripts.

## 1. Technology and Environment

| Component           | Technology                       |
| ------------------- | -------------------------------- |
| Database            | Oracle Database 19c              |
| Languages           | SQL, PL/SQL                      |
| Development Tools   | Oracle SQL Developer, SQL\*Plus  |
| Backup and Recovery | RMAN, ARCHIVELOG, Flashback Drop |

## 2. Database Design

![Hygge database relationship diagram](docs/database_schema.png)

The database contains **17 tables across 4 schemas**, with 4 business tablespaces and a dedicated `TBS_INDEX` tablespace for indexes.

| Schema          | Tables | Scope                                                           |
| --------------- | :----: | --------------------------------------------------------------- |
| `USER_CORE`     |   9    | Customers, employees, branches, product catalogs, and inventory |
| `USER_BANHANG`  |   3    | Sales channels, sales invoices, and invoice line items          |
| `USER_NHAPHANG` |   3    | Suppliers, purchase invoices, and invoice line items            |
| `USER_GIAOHANG` |   2    | Shipping partners and shipment records                          |

### 2.1. Table Catalog

| Schema          | Table               | Primary Key            | Purpose                                                |
| --------------- | ------------------- | ---------------------- | ------------------------------------------------------ |
| `USER_CORE`     | `NHOMKHACH`         | `MANHOMKH`             | Customer groups and benefits                           |
| `USER_CORE`     | `KHACHHANG`         | `MAKH`                 | Customer details, group membership, and loyalty points |
| `USER_CORE`     | `CHUCVU`            | `MACHUCVU`             | Job positions                                          |
| `USER_CORE`     | `CHINHANH`          | `MACHINHANH`           | Branch directory                                       |
| `USER_CORE`     | `NHANVIEN`          | `MANV`                 | Employees, positions, and branch assignments           |
| `USER_CORE`     | `NHOMHANG`          | `MANHOMHANG`           | Product categories                                     |
| `USER_CORE`     | `THUONGHIEU`        | `MATHUONGHIEU`         | Brand directory                                        |
| `USER_CORE`     | `HANGHOA`           | `MAHANG`               | Product attributes and selling prices                  |
| `USER_CORE`     | `HANG_CHINHANH`     | `MAHANG`, `MACHINHANH` | Branch inventory, storage locations, and discounts     |
| `USER_BANHANG`  | `KENHBAN`           | `MAKENHBAN`            | Sales channel directory                                |
| `USER_BANHANG`  | `HOADONBAN`         | `MAHDB`                | Sales invoice headers                                  |
| `USER_BANHANG`  | `CHITIETHOADONBAN`  | `MAHDB`, `MAHANG`      | Quantities, unit prices, and line-item discounts       |
| `USER_NHAPHANG` | `NHACUNGCAP`        | `MANCC`                | Supplier details                                       |
| `USER_NHAPHANG` | `HOADONNHAP`        | `MAHDN`                | Purchase invoice headers                               |
| `USER_NHAPHANG` | `CHITIETHOADONNHAP` | `MAHDN`, `MAHANG`      | Purchase quantities and unit costs                     |
| `USER_GIAOHANG` | `DOITACGIAOHANG`    | `MADTGH`               | Shipping partner details                               |
| `USER_GIAOHANG` | `PHIEUVANDON`       | `MAVANDON`             | Delivery status, fees, and cash on delivery (COD)      |

## 3. Key Components

- **Schemas and Constraints:** 17 primary keys, 18 foreign keys, `CHECK` and `UNIQUE` constraints, and direct cross-schema privilege grants.
- **Indexes and Sample Data:** 10 additional indexes for lookups and joins, alongside primary-key and unique-constraint indexes; 285 sample records.
- **Automatic ID Generation:** 10 sequences and 10 `BEFORE INSERT` triggers.
- **SQL Reports:** Branch inventory, revenue, best-selling products, customers, suppliers, and shipping performance.

| PL/SQL Component                 | Business Function                                                                                                         |
| -------------------------------- | ------------------------------------------------------------------------------------------------------------------------- |
| `DOANHTHUNGAY`, `TONGCK`         | Calculate daily revenue and total invoice discounts by branch                                                             |
| `TIMKIEM`, `TTDH`                | Look up shipments by branch, status, or phone number                                                                      |
| `HANGCHAY`, `KIEMHANG`, `SOHANG` | Identify best-selling products, check inventory, and report quantities sold                                               |
| `CUOINGAY`, `GIAO`, `GIAM`       | View current inventory, upcoming delivery deadlines, and discounted products                                              |
| `CAPNHAT` trigger                | Adjust inventory when sales invoice line items are inserted, updated, or deleted; validate quantities and available stock |
| `UPCOD` trigger                  | Calculate COD when a shipment is inserted, using item totals, discounts, fees, and payments already received              |

The transaction scripts demonstrate **Lost Update** and row locking with `SELECT FOR UPDATE`. Administration scripts cover **ARCHIVELOG**, RMAN **level 0** and **differential level 1** backups, archived redo log backups, full database restore/recovery, and **Flashback Drop**.

## 4. 📂 Project Structure

```text
Hygge OracleDB/
├── README.md
├── .gitignore
├── docs/                         # ERD and database relationship diagram
├── sql/
│   ├── 01_create_tablespaces.sql  # Create 5 tablespaces
│   ├── 02_create_users.sql        # Create 4 users/schemas and assign quotas
│   ├── 03_create_tables.sql       # Create tables, primary keys, CHECK, and UNIQUE constraints
│   ├── 04_grant_privileges.sql    # Grant privileges and create foreign keys
│   ├── 05_create_indexes.sql      # Create additional indexes
│   ├── 06_create_sequences.sql    # Create ID generation sequences
│   └── 07_insert_sample_data.sql  # Insert sample data
├── plsql/
│   ├── auto_id_triggers.sql       # Automatic ID generation triggers
│   ├── functions.sql              # 2 functions
│   ├── procedures.sql             # 8 procedures
│   └── business_triggers.sql      # 2 business triggers and compilation checks
├── reports/                      # Inventory and business reports
├── transactions/                 # Two sessions demonstrating Lost Update and row locking
└── administration/
    ├── archive_log.sql            # Enable ARCHIVELOG
    ├── rman/                     # Configuration, backups, and restore/recovery
    └── flashback/                # Recover a dropped table from the recycle bin
```

## 5. Deployment Order

Initialize **new schemas** using a DBA account connected to the target PDB. Use SQL\*Plus or **Run Script** mode in SQL Developer.

1. Execute SQL files **01–06** in order to create the database structure, grant privileges, and create sequences.
2. Create the ID generation triggers using `plsql/auto_id_triggers.sql`.
3. Load sample data using SQL file **07**, before enabling the business triggers.
4. Compile `functions.sql`, `procedures.sql`, and `business_triggers.sql` in that order. The last file checks that all 12 business objects are `VALID` before enabling the 2 business triggers.

Enter the datafile directory in file **01** and the 4 user passwords through hidden prompts in file **02**. Scripts accept parameters directly.

Run transaction and administration scenarios separately. Enabling ARCHIVELOG requires `SYSDBA` access and a maintenance window; RMAN uses `SYSBACKUP` or `SYSDBA` at the CDB root or in a non-CDB database. [Backup/recovery parameters and prerequisites](administration/rman/README.md).
