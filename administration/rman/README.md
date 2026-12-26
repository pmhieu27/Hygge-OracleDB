# Backup and Recovery with RMAN

## Overview

This directory contains database-level **Oracle RMAN (Recovery Manager)** scripts for configuration, online backups to disk as *compressed backupsets*, and full database restore and recovery.

| File | Description | RMAN Parameters |
| --- | --- | --- |
| `configure.rman` | Set the default backup device to `DISK`, enable `CONTROLFILE AUTOBACKUP` and `BACKUP OPTIMIZATION`, and configure the retention policy using a `RECOVERY WINDOW` | `&1`: backup directory<br>`&2`: recovery window in days (for example, `7`) |
| `backup_level_0.rman` | Create a full baseline backup (`INCREMENTAL LEVEL 0`), including archived redo logs | `&1`: backup directory |
| `backup_level_1.rman` | Create a differential incremental backup (`INCREMENTAL LEVEL 1 DIFFERENTIAL`), including archived redo logs | `&1`: backup directory |
| `backup_archivelog.rman` | Archive the current redo log (`ALTER SYSTEM ARCHIVE LOG CURRENT`) and back up all archived redo logs | `&1`: backup directory |
| `restore_recovery.rman` | Restore the `CONTROLFILE`, mount the database, and perform `RESTORE DATABASE` and `RECOVER DATABASE` | `&1`: database `DBID`<br>`&2`: full path to the controlfile backup piece |

---

## Usage

### 1. Prerequisites

- Connect to RMAN with **`SYSBACKUP`** or **`SYSDBA`** privileges at the **CDB root** or in a **non-CDB** database.
- The database must be in **`ARCHIVELOG`** mode for online backups (see `../archive_log.sql`).
- The backup directory must **already exist on the Oracle server** and be writable by the Oracle service account.
- Use forward slashes (`/`) in all paths.
- Pass `&1` and `&2` directly when invoking RMAN; these scripts do not read `.env` files.

### 2. Initial Configuration (Run Once)

```bash
rman target / @configure.rman "/u01/backup/hygge" 7
```

### 3. Regular Backup Workflow

1. **Create a level 0 baseline backup** before running level 1 backups:

   ```bash
   rman target / @backup_level_0.rman "/u01/backup/hygge"
   ```

2. **Run differential level 1 incremental backups** between level 0 backups:

   ```bash
   rman target / @backup_level_1.rman "/u01/backup/hygge"
   ```

3. **Back up archived redo logs separately** as needed to support recovery:

   ```bash
   rman target / @backup_archivelog.rman "/u01/backup/hygge"
   ```

> **Note:** The backup scripts do not automatically delete old backups or archived redo logs. Review disk usage and manage cleanup according to the configured retention policy.

### 4. Full Database Restore and Recovery

**Prerequisites:**

- Use an isolated target environment with the **instance shut down**.
- Have a valid `SPFILE`/`PFILE`, ensure the original datafile paths are available, and provide access to all required backup pieces and redo logs.

**Steps:**

1. Run the restore and recovery script with the actual database `DBID` and the path to the controlfile backup piece:

   ```bash
   rman target / @restore_recovery.rman 1234567890 "/u01/backup/hygge/ctl_c-1234567890-20261226-00.bkp"
   ```

2. After `RECOVER DATABASE` completes successfully, open the database manually:

   ```sql
   ALTER DATABASE OPEN RESETLOGS;
   ```
