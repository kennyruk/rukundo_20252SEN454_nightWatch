# Rukundo Kenny | 20252SEN454 | Group D | Night Watch
"""Run Oracle TKPROF against the traces recorded by the Night Watch SQL runner."""
import re
import shutil
import subprocess
from pathlib import Path


def get_counts(output, marker):
    # TKPROF versions differ in the number of leading SQL ID and plan-hash lines.
    sql = re.compile(r"(?im)^\s*UPDATE\s*/\*\s*"+re.escape(marker)+r"\s*\*/")
    matches=list(sql.finditer(output))
    # A PL/SQL compiler can strip ordinary source comments. Match only the exact
    # acknowledgement statement shape for this file, and reject ambiguous reports.
    if not matches and marker in ('NW_TRACE_ROW','NW_TRACE_BULK'):
        suffix=(r'=\s*:\w+' if marker=='NW_TRACE_ROW' else r'IN\s*\(\s*SELECT\s+ALERT_ID\s+FROM\s+ALERT\b')
        core=(r"(?im)^\s*UPDATE\s+ALERT\s+SET\s+STATUS\s*=\s*'ACKNOWLEDGED'\s+"
              r"WHERE\s+ALERT_ID\s*")
        matches=list(re.finditer(core+suffix,output))
        if len(matches)>1:
            raise ValueError('Multiple unmarked updates found for '+marker)
    for match in matches:
        section = re.split(r"(?m)^\*{15,}",output[match.end():],1)[0]
        counts = {}
        for row in re.finditer(r"(?im)^[ \t]*(Parse|Execute|Fetch)\s+(\d+)\s+([\d.]+)\s+([\d.]+)",section):
            counts[row[1].title()] = (int(row[2]),float(row[3]),float(row[4]))
        if len(counts)==3:
            return counts
    raise ValueError(f"No complete call statistics found for {marker}")


def compare(directory, results):
    lines = [
        "# TKPROF comparison",
        "",
        "Both transactions acknowledge the first 100 open alerts and roll back.",
        "The table compares the marked UPDATE in each trace. Times are in seconds.",
        "",
        "| Transaction | Call | Count | CPU | Elapsed |",
        "|---|---|---:|---:|---:|",
    ]
    for name, calls in results.items():
        for call, (count, cpu, elapsed) in calls.items():
            lines.append(f"| {name} | {call} | {count} | {cpu:.2f} | {elapsed:.2f} |")
    row, bulk = results["Row-by-row"]["Execute"][0], results["Set-based"]["Execute"][0]
    elapsed = [x["Execute"][2] for x in results.values()]
    lines += [
        "",
        f"The UPDATE executed {row} time(s) in the row-by-row transaction and {bulk} time(s) in the set-based transaction.",
        f"Measured UPDATE elapsed times were {elapsed[0]:.2f} and {elapsed[1]:.2f} seconds respectively, a difference of {elapsed[0]-elapsed[1]:+.2f} seconds.",
        "The row-by-row trace also includes a cursor SELECT and its fetch calls. The set-based UPDATE uses a subquery in the same SQL statement.",
        "Each UPDATE statement also incurs an autonomous audit write. Use the recursive SQL in TKPROF to see that overhead.",
        "Prefer the set-based update for an equivalent batch. Repeat the measurement before drawing conclusions from rounded or single-run timings.",
    ]
    (directory / "comparison.md").write_text("\n".join(lines) + "\n", encoding="utf-8")


def main():
    directory = Path("trace")
    tkprof = shutil.which("tkprof")
    if not tkprof:
        raise SystemExit("TKPROF was not found. Add your Oracle Database bin directory to PATH.")
    results = {}
    for key, marker, label in (("row", "NW_TRACE_ROW", "Row-by-row"), ("bulk", "NW_TRACE_BULK", "Set-based")):
        trace_file = Path((directory / f"{key}_trace_path.txt").read_text(encoding="utf-8-sig").strip())
        if not trace_file.is_file():
            raise SystemExit(f"Trace file is unavailable to this account: {trace_file}")
        output = directory / f"{key}_tkprof.txt"
        subprocess.run([tkprof, str(trace_file), str(output), "sys=yes", "aggregate=yes"], check=True)
        results[label] = get_counts(output.read_text(encoding="utf-8", errors="replace"), marker)
    compare(directory, results)
    print("Wrote the two TKPROF reports and trace/comparison.md.")


if __name__ == "__main__":
    main()
