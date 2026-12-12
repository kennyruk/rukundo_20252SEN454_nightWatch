# Five-minute demonstration

Have the [physical ERD](design/erd.png), SQL Developer and the live app ready. Use option 2 to reconnect to an installed PDB as `NW_EMPLOYEE_TEST`. The final deck is [GroupD_20252SEN454_Kenny_NightWatch_presentation.pptx](presentation/GroupD_20252SEN454_Kenny_NightWatch_presentation.pptx).

| Time | Show | Point to explain |
|---|---|---|
| 0:00–0:45 | Search the close-approach CSV for `69230\|1942-04-26` and the catalogue for `a0069230`. | The designation identifies Hermes. The encounter ID identifies one pass. The raw values include magnitude 17.68 for the pass and 17.5 for the catalogue. |
| 0:45–1:45 | Run [lineage.sql](../queries/lineage.sql) as KENNY_ADMIN. Use the [field map](design/normalization.md). | Identity fields go to CATALOGUE_OBJECT. Physical values go to PHYSICAL_PROPERTIES. Orbital elements go to ORBIT_SOLUTION. The pass keeps its date, speed, distance and source measurements in CLOSE_APPROACH. ASTEROID ties them together. |
| 1:45–2:30 | Show the app footer, search **69230**, then open the April 1942 pass. | 0.00424152772523093 AU is over 0.002 and within 0.005. Oracle puts it in WATCH. Show how the timeline filters the results. |
| 2:30–3:20 | Follow the [employee demonstration](../innovation/README.md). Refresh after an action and inspect the audit. | A valid request can still be denied by the calendar. Use the real date in the browser. Show the controlled owner tests for other days. |
| 3:20–4:15 | After the live suite has created them, open `tests/results/owner.log` and `reader.log`. Show the duplicate rollback, allowed and denied rows and reader rejection. | The failed transaction removes the new parent. The autonomous decision remains. A missing privilege blocks the reader before a trigger runs. |
| 4:15–5:00 | After a live trace run, show both TKPROF outputs alongside `trace/comparison.md`. | Use the measured call counts, CPU and elapsed time from this PDB. Repeated statements trigger repeated audit work. |

For the Phase II record demonstration alone, spend the full five minutes on the first two rows. Follow the 14 encounter attributes and 45 catalogue attributes using the mapping table. Point out that missing catalogue metadata must not erase an encounter.
