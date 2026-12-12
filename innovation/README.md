# Night Watch encounter desk

The innovation is a small local browser interface written in Python. It reads the live Oracle project PDB through SQL*Plus and uses the `NW_EMPLOYEE_TEST` account for the interactive session. Python 3.9 or newer is required; the app uses the standard library and does not need `pip`, Flask, Streamlit, APEX or ORDS.

The interface searches encounters, shows object and approach details, records a new approach through `PR_RECORD_APPROACH`, acknowledges alerts through `PR_ACKNOWLEDGE_ALERT`, and displays the audit view. It also converts AU to kilometres and lunar distances. The countdown for future approaches is only an estimate because the source time is labelled TDB and is not converted to UTC.

## Run

1. Start Oracle XE and its listener. Complete setup with `RUN-NIGHT-WATCH.cmd` option **1** if this is the first run.
2. For later live sessions, run the launcher and choose option **2**. Enter the password for `NW_EMPLOYEE_TEST`, not the owner password.
3. Keep the terminal open and use the loopback address it prints. The database service is `//localhost:1521/d_20252sen454_kenny_nwatch_db`.
4. Option **3** opens a read-only CSV preview; it is not live Oracle evidence.

The app listens on `127.0.0.1`. It validates input and binds values through the SQL*Plus adapter. Browser requests cannot submit arbitrary SQL or directly edit base tables. Oracle procedures and triggers remain responsible for the business rules.

## Live evidence

[`screenshots/01-live-dashboard-oracle-connected.png`](screenshots/01-live-dashboard-oracle-connected.png) is a real capture of the connected interface. It shows the Night Watch project and Oracle connection status. The live demo should also show the PDB name in SQL Developer and use the employee connection. The audit screenshots in the top-level `screenshots/received/` folder currently show owner test events, not employee actions.
