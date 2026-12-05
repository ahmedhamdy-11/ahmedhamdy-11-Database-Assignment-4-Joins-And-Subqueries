# Task 20 — Developer A vs. Developer B

## 1. Same result?

- Rows returned by A: **419,597**
- Rows returned by B: **419,597**

Both queries returned the same number of rows.

## 2. Actual execution plans

![Developer A plan](screenshots/01-dev-a-actual-plan.png)

![Developer B plan](screenshots/02-dev-b-actual-plan.png)

Both execution plans are very similar. SQL Server chose almost the same physical execution strategy for both queries.

## 3. Operators

### Logical operations

| Logical operation | Purpose |
|---|---|
| INNER JOIN (Developer A) | Combines students with their enrollments using StudentId. |
| DISTINCT (Developer A) | Removes duplicate student rows from the result. |
| EXISTS (Developer B) | Checks whether a student has at least one enrollment. |
| ORDER BY | Sorts the final result by StudentNumber, then Id. |
| Duplicate elimination | Ensures each student appears only once. |

### Physical operators

| Physical operator | What it does | Why SQL Server chose it |
|---|---|---|
| Index Scan — Enrollments | Reads entries from the Enrollments nonclustered index. | A large portion of the index must be processed. |
| Index Scan — StudentProfiles | Reads entries from the StudentProfiles nonclustered index. | SQL Server needs the student records for the result. |
| Stream Aggregate | Groups rows by their key and removes duplicates. | The input is processed in an ordered stream. |
| Hash Match (Aggregate) | Groups rows and eliminates duplicate keys using hashing. | Efficient for processing a large number of rows. |
| Repartition Streams | Redistributes rows between parallel execution threads. | Supports parallel processing and distributes work. |
| Bitmap (Create) | Creates a bitmap filter to help eliminate rows that cannot match. | Reduces unnecessary rows entering the join. |
| Hash Match (Inner Join) | Joins the student and enrollment data using hashing. | Suitable for joining large inputs. |
| Sort | Sorts the output by StudentNumber and Id. | Required by the ORDER BY clause. |
| Gather Streams | Combines rows from parallel threads into one output stream. | Produces the final result from parallel workers. |

Both plans use parallel execution, aggregation, hashing, and sorting.

## 4. Duplicate enrollments

### Developer A — DISTINCT

Developer A uses an INNER JOIN, which can produce multiple rows for a student if that student has multiple enrollments.

The DISTINCT keyword ensures that each student appears only once.

In the execution plan, SQL Server uses aggregation operators:

- Stream Aggregate
- Hash Match (Aggregate)

These operations eliminate duplicate enrollment keys before the final join produces the student result.

### Developer B — EXISTS

Developer B uses EXISTS to check whether at least one enrollment exists for each student.

EXISTS does not require returning every matching enrollment. It expresses an existence check rather than requesting enrollment rows.

In the actual execution plan, SQL Server uses aggregation on the Enrollments input and then a Hash Match (Inner Join).

The optimizer has transformed the query into a physical strategy that avoids producing duplicate student results.

## 5. Seek / Scan / Sort / Aggregate

| Operation | Found? | Table |
|---|---|---|
| Index Seek | No | None |
| Index Scan | Yes | Enrollments |
| Index Scan | Yes | StudentProfiles |
| Table Scan | No | None |
| Sort | Yes | Final result |
| Stream Aggregate | Yes | Enrollments input |
| Hash Match (Aggregate) | Yes | Enrollments input |

Both queries use Index Scan rather than Index Seek.

Both execution plans also contain Sort and Aggregate operators.

## 6. STATISTICS IO and TIME

![Developer A statistics](screenshots/03-dev-a-statistics-io-time.png)

![Developer B statistics](screenshots/04-dev-b-statistics-io-time.png)

### STATISTICS IO

| Metric | Developer A | Developer B |
|---|---:|---:|
| Enrollments Logical Reads | 18,541 | 18,541 |
| StudentProfiles Logical Reads | 2,343 | 2,343 |
| Enrollments Physical Reads | 0 | 0 |
| StudentProfiles Physical Reads | 0 | 0 |
| Worktable Logical Reads | 0 | 0 |
| Worktable Physical Reads | 0 | 0 |
| Workfile Logical Reads | 384 | 384 |
| Workfile Physical Reads | 16 | 16 |

Both queries have the same logical and physical reads in the captured measurements.

### STATISTICS TIME

| Metric | Developer A | Developer B |
|---|---:|---:|
| CPU Time | 1,893 ms | 1,783 ms |
| Elapsed Time | 1,579 ms | 1,604 ms |

In this captured execution:

- Developer B used 110 ms less CPU time.
- Developer A finished 25 ms faster.

## 7. Five runs after warm-up

Both queries were warmed up before measurement. Each query was executed five times under the same conditions, alternating the execution order.

| Run | Order | A elapsed (ms) | B elapsed (ms) |
|---|---|---:|---:|
| 1 | A → B | 1,564 | 1,519 |
| 2 | B → A | 1,554 | 1,650 |
| 3 | A → B | 1,466 | 1,553 |
| 4 | B → A | 1,661 | 1,727 |
| 5 | A → B | 2,018 | 2,016 |
| **Avg** | | **1,652.6** | **1,693** |

### Average CPU time

| Developer | Average CPU Time |
|---|---:|
| Developer A | 1,937.4 ms |
| Developer B | 1,930.8 ms |

## 8. Comparison

| Metric | Developer A | Developer B |
|---|---|---|
| Returned rows | 419,597 | 419,597 |
| Logical reads (Enrollments + StudentProfiles) | 20,884 | 20,884 |
| Physical reads (Enrollments + StudentProfiles) | 0 | 0 |
| Average CPU time (ms) | 1,937.4 | 1,930.8 |
| Average elapsed time (ms) | 1,652.6 | 1,693 |
| Main logical operations | INNER JOIN, DISTINCT, ORDER BY | EXISTS, ORDER BY |
| Main physical operators | Index Scan, Stream Aggregate, Hash Match, Sort, Parallelism | Index Scan, Stream Aggregate, Hash Match, Sort, Parallelism |
| Estimated subtree cost | 100% of batch | 100% of batch |
| Final conclusion | Faster average elapsed time | Slightly lower average CPU time |

*Note: The execution plan displays relative batch cost, not actual elapsed time. The 100% cost shown for each query does not mean that both queries take the same execution time.*

## 9. Conclusion

Based on the five measured executions, Developer A was faster in average elapsed time.

- Developer A average elapsed time: **1,652.6 ms**
- Developer B average elapsed time: **1,693 ms**
- Difference: **40.4 ms**
- Developer A was approximately **2.38% faster**.

However, the difference is small, and Developer B had a slightly lower average CPU time.

Both queries generated similar execution plans and had identical logical reads in the captured measurements.

The result could change if the database grows or indexes change. For example, different indexes could make an Index Seek possible instead of scanning large portions of an index. Data distribution, statistics, parallelism, and the number of enrollments per student could also affect the execution plan and performance.

**Final decision:** Developer A was slightly faster in this experiment, but this does not mean it will always be faster. Actual performance must be measured under the relevant database conditions.