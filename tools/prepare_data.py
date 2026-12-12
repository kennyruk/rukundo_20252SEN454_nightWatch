# Rukundo Kenny | 20252SEN454 | Group D | Night Watch
"""Prepare Oracle external-table CSVs from the two original Night Watch files."""
import argparse
import csv
import io
import json
import zipfile
from contextlib import ExitStack
from pathlib import Path

CATALOGUE = (
    "id spkid full_name pdes name prefix neo pha H diameter albedo diameter_sigma orbit_id "
    "epoch epoch_mjd epoch_cal equinox e a q i om w ma ad n tp tp_cal per per_y moid moid_ld "
    "sigma_e sigma_a sigma_q sigma_i sigma_om sigma_w sigma_ma sigma_ad sigma_n sigma_tp "
    "sigma_per class rms"
).split()
APPROACH = (
    "id designation full_name date distance_au distance_ld distance_km distance_min_au "
    "distance_max_au velocity_km_s abs_magnitude_h diameter_km time_uncertainty url"
).split()


def rows(stream, columns):
    reader = csv.reader(stream, strict=True)
    if next(reader, None) != columns:
        raise ValueError(f"Unexpected CSV header in {stream.name}")
    for line_number, row in enumerate(reader, start=2):
        if len(row) != len(columns) or any(len(field.encode("utf-8")) > 4000 for field in row):
            raise ValueError(f"Invalid field count or field width in {stream.name} near record {line_number}")
        yield row


def prepare(archive, approach, output):
    with approach.open(encoding="utf-8-sig", newline="") as source:
        encounters = list(rows(source, APPROACH))
    designations = {row[1].strip(" ") for row in encounters}
    if not designations:
        raise ValueError("The approach input is empty")

    output.mkdir(parents=True, exist_ok=True)
    catalogue_count = scanned = 0
    matched = set()
    with ExitStack() as stack:
        if zipfile.is_zipfile(archive):
            zip_file = stack.enter_context(zipfile.ZipFile(archive))
            entry = zip_file.open("dataset.csv")
        else:
            entry = archive.open("rb")
        with io.TextIOWrapper(entry, encoding="utf-8-sig", newline="") as source:
            with (output / "catalogue.csv.tmp").open("w", encoding="utf-8", newline="") as target:
                writer = csv.writer(target, lineterminator="\r\n")
                for row in rows(source, CATALOGUE):
                    scanned += 1
                    designation = row[3].strip(" ")
                    is_match = designation in designations
                    if is_match or row[6].strip(" ").upper() == "Y":
                        writer.writerow(row)
                        catalogue_count += 1
                    if is_match:
                        matched.add(designation)

    if not catalogue_count:
        raise ValueError("No catalogue entries were selected")
    with (output / "approach.csv.tmp").open("w", encoding="utf-8", newline="") as target:
        csv.writer(target, lineterminator="\r\n").writerows(encounters)
    for name in ("catalogue", "approach"):
        (output / f"{name}.csv.tmp").replace(output / f"{name}.csv")

    manifest = {
        "catalogue_scanned": scanned,
        "catalogue_selected": catalogue_count,
        "approaches_selected": len(encounters),
        "distinct_approach_designations": len(designations),
        "matched_approaches": sum(row[1].strip(" ") in matched for row in encounters),
    }
    summary = json.dumps(manifest, indent=2)
    (output / "source_counts.json").write_text(summary + "\n", encoding="utf-8")
    print(summary)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("catalogue", type=Path, help="Original archive.zip or its extracted dataset.csv")
    parser.add_argument("--approach", type=Path, default=Path("data/raw/aidb-asteroid-close-approaches-to-earth.csv"))
    parser.add_argument("--output", type=Path, default=Path("data/staging"))
    args = parser.parse_args()
    prepare(args.catalogue, args.approach, args.output)
