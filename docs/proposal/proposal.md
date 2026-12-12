# Night Watch · Near-Earth asteroid monitoring and alert review

Rukundo Kenny · 20252SEN454 · Database Development with PL/SQL

Instructor Eric Maniraguha · Semester I, 2026–2027

## Problem statement

An analyst looking up asteroid 69230 Hermes will find an object in the catalogue and a separate record of its pass on 26 April 1942. The two files even report different values for absolute magnitude. Keeping only one value loses the context of the other. A further 4,516 encounters have no exact match in the supplied catalogue. A report that requires a match would quietly discard over half the observations.

The goal is to preserve the complete encounter history, identify the closest passes for review and keep a reliable record of decisions. A nominal distance can help order the work. Estimating impact risk would also require a model of trajectories and uncertainty (Chesley et al., 2002).

## Proposed solution

An Oracle database will store each designation once and retain one row per encounter. A reviewer can look up an object, compare passes and acknowledge alerts. The initial rules assign HIGH through 0.002 astronomical units (AU) and WATCH above that limit through 0.005 AU. Each qualifying pass gets one alert. A new observation can create an asteroid parent even if no catalogue entry exists.

## Data source

The NASA/JPL-derived files comprise 958,524 catalogue rows with 45 fields (Hossain, n.d.) and 7,747 close approaches with 14 fields (AIDb, n.d.). The working subset keeps 22,895 catalogue rows marked as near-Earth objects or matching an encounter designation. All 7,747 encounters remain available for analysis. The original files are preserved for validation.

## Planned tables

ASTEROID holds the common designation. CATALOGUE_OBJECT, PHYSICAL_PROPERTIES and ORBIT_SOLUTION each describe one aspect of an object. CLOSE_APPROACH stores each event. RISK_RULE supplies limits and priorities. ALERT stores the review state. HOLIDAYS stores calendar exceptions and AUDIT_LOG records write attempts.

## Planned PL/SQL features

PR_RECORD_APPROACH will create an observation and any missing parent in a single transaction. A duplicate identifier should reverse both changes. PR_ACKNOWLEDGE_ALERT will record a review. PR_REFRESH_ALERTS will call a package that fetches IDs in batches using an explicit cursor and merges matches without repeating an alert.

Functions will convert AU into lunar distances, find the nearest pass and determine the highest-priority matching rule. Analytic queries will rank approaches, compare a pass with its neighbors and calculate running monthly totals.

The calendar policy will deny changes on weekdays and listed holidays. Simple triggers will check each statement. A compound trigger on CLOSE_APPROACH will collect identifiers and update alerts after all affected rows have changed. An autonomous transaction will preserve the decision when a write fails or rolls back.

## Innovation

A local Python application will connect to Oracle through SQL*Plus using an employee account. Reviewers will search by object, select a decade or year, inspect a measurement and submit an observation or acknowledgement. PL/SQL will enforce the rules for every write. The audit screen will show the user, effective date and reason for an allowed or denied request.

A scheduled scan will check for missing or misclassified alerts at 00:15 Kigali time. It can reconcile the queue when the calendar allows changes. The live demonstration will follow one source record from the raw files to its review state and compare two ways to update 100 alerts using SQL Trace and TKPROF.

## References

AIDb. (n.d.). *Asteroid close approaches to Earth* [Data set]. https://aidb.si/d/asteroid-close-approaches-to-earth

Chesley, S. R., Chodas, P. W., Milani, A., Valsecchi, G. B., & Yeomans, D. K. (2002). Quantifying the risk posed by potential Earth impacts. *Icarus, 159*, 423–432. https://cneos.jpl.nasa.gov/doc/chesley_impact_paper.html

Hossain, M. S. (n.d.). *Asteroid dataset* [Data set]. Kaggle. https://www.kaggle.com/datasets/sakhawat18/asteroid-dataset

NASA Jet Propulsion Laboratory. (n.d.). *SBDB query API*. Solar System Dynamics. https://ssd-api.jpl.nasa.gov/doc/sbdb_query.html
