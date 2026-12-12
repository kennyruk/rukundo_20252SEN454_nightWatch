# Run Night Watch on Windows

**Rukundo Kenny · 20252SEN454 · Group D**

Extract the ZIP into a writable folder such as `C:\AUCA\Night-Watch`. The package includes prepared staging files (the large catalogue is stored in checked pieces and is reassembled automatically) and omits the large Kaggle archive. To rebuild staging from your extracted source, copy it to `data\raw\dataset.csv`, then run `py -3 tools\prepare_data.py data\raw\dataset.csv` from the project folder. Double-click **RUN-NIGHT-WATCH.cmd** to run the project, or use `py -3 run.py`.

| Choice | What happens |
|---|---|
| **1** or Enter | Prepare the local Oracle XE database, load the two datasets, compile and test PL/SQL, run SQL Trace and TKPROF, build the report and open the live interface. |
| **2** | Open an installed database with the employee password. |
| **3** | Browse the CSV data immediately on this PC. This preview is read-only. |
| **4** | Rebuild `docs/phase6_report.pdf` with your screenshots, feedback and any completed trace comparison. Close the existing PDF first. |
| **5** | Check file integrity, counts, field mappings, scripts, preview server and adapter logic without Oracle. |
| **6** | Rerun the two traces and rebuild the report on an installed database. Previous trace files move into `trace/previous/`. |

## Before choosing 1

- Use Python 3.9 or newer. The app uses Python's standard library. No pip packages, APEX, ORDS, Flask or Node server are required.
- The full run targets a **personal Windows Oracle Database XE 21c** installation. Start the XE service and listener on localhost port 1521. Use an account that can connect locally with `sqlplus / as sysdba`, write to the XE data directory and read its diagnostic trace files. SQL Developer alone cannot host this database.
- Check `where sqlplus` and `where tkprof` in Command Prompt. If necessary set `NW_ORACLE_BIN` to your **installed XE bin directory** in that window and run `RUN-NIGHT-WATCH.cmd` from there. For example, `set "NW_ORACLE_BIN=C:\app\user\product\21c\dbhomeXE\bin"`. Use your machine's actual path.
- Back up existing work first. The launcher targets only XE and the project PDB `d_20252sen454_kenny_nwatch_db`. It creates missing objects, reuses existing data and roles, and replaces the project's views, programs and trigger definitions. It copies the two staged files into `nightwatch_import` beside the XE system data file. It checks existing source counts and stops if they disagree. It does not drop an existing PDB or truncate business tables.
- The project creates or reuses a daily job named `NW_NIGHTLY_MONITOR`. It checks the stored encounters at 00:15 Kigali time and can reconcile alerts on permitted dates. To pause it later, connect as KENNY_ADMIN and run `EXEC DBMS_SCHEDULER.DISABLE('NW_NIGHTLY_MONITOR')`. Re-enable it before running the job tests.

## First run

1. Enter the existing KENNY_ADMIN password when prompted. For a new lab PDB, Phase III specifies the student's first name as the lab password. The prompt is hidden. No existing password is reset.
2. If local XE reports NOARCHIVELOG, Phase III calls for ARCHIVELOG. Typing `ENABLE XE` restarts the **entire XE instance**, disconnects users and enables archive storage. Do this only on your private, backed-up installation. Monitor archive space afterwards. Press Enter to skip and leave this requirement pending. Never change archive mode on a shared server.
3. Choose and remember different passwords for NW_EMPLOYEE_TEST and NW_READER_TEST when creating them. On a repeat run use their existing passwords. The launcher accepts 1–30 letters, digits and `_ # $ ! @ . % -` subject to Oracle's own rules. Keep credentials out of screenshots.
4. Wait for a browser window with **Oracle connected**. The launcher prints a local address if the browser does not open. Keep the terminal running. Ctrl+C stops the web app. It does not stop Oracle or the scheduled job.
5. Review all **PENDING** messages, `tests/results/` and `trace/comparison.md`. The app can open even if trace processing or EM Express needs attention. A successful first load should show 26,503 designations and 7,747 encounters before operator entries.
6. Follow [the evidence checklist](screenshots/README.md). Write your own comments in [phase6_feedback.md](docs/phase6_feedback.md), below the heading. Choose **4** and inspect the resulting report. Use **2** for the live demonstration.

## If a step stops

Check the first reported Oracle error and the corresponding log. For ORA-12514 check the saved PDB state and listener registration. For an external table error, confirm the Oracle service can read both CSVs in the displayed NW_STAGE_DIR directory. If the table settings differ, inspect `database/setup/05_verify.sql` before changing any file. For trace access or TKPROF errors correct the local path or permissions and use **6**. Do not substitute sample timings.

No launcher option publishes files, sends email, captures screenshots or fills in personal feedback.
