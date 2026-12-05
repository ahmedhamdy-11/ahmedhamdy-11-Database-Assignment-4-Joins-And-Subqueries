-- Task 01

SELECT
    C.Code AS CourseCode,
    UPPER(C.Title) AS CourseTitle,
    D.Name AS DepartmentName,
    C.CreditHours AS CreditHours,
    C.Price AS Price
FROM academic.Courses AS C
INNER JOIN academic.Departments AS D
    ON C.DepartmentId = D.Id
WHERE C.IsActive = 1
ORDER BY
    C.Price DESC,
    C.Code ASC;



-- Task 02

SELECT
    D.Code AS DeptCode,
    D.Name AS DepartmentName,
    C.Code AS CourseCode,
    CASE
        WHEN C.Id IS NULL THEN 'No Courses Available'
        ELSE C.Title
    END AS Course
FROM academic.Departments AS D
LEFT JOIN academic.Courses AS C
    ON D.Id = C.DepartmentId
ORDER BY
    D.Name ASC,
    C.Title ASC;

-- Task 03

SELECT
    S.StudentNumber AS StudentNo,
    CONCAT(U.FirstName, ' ', U.LastName) AS FullName,
    U.Email AS Email,
    COALESCE(U.PhoneNumber, 'Not Provided') AS Phone,
    S.AdmissionDate AS Admitted,
    DATEDIFF(DAY, S.AdmissionDate, SYSUTCDATETIME()) AS DaysSinceAdmission,
    S.CurrentGpa AS GPA
FROM [identity].StudentProfiles AS S
INNER JOIN [identity].Users AS U
    ON S.UserId = U.Id
ORDER BY
    S.AdmissionDate DESC,
    S.StudentNumber ASC;

-- Task 04

SELECT
    C.Code AS Code,
    C.Title AS Course,
    C.CreditHours AS CreditHours,
    C.Price AS Price
FROM academic.Courses AS C
WHERE
    C.IsActive = 1
    AND NOT EXISTS
    (
        SELECT 1
        FROM content.CourseModules AS CM
        WHERE CM.CourseId = C.Id
    )
ORDER BY
    C.CreditHours DESC,
    C.Code ASC;

-- Task 05

SELECT
    S.StudentNumber AS StudentNo,
    I.InvoiceNumber AS Invoice,
    I.TotalAmount AS Total,
    I.PaidAmount AS Paid,
    I.TotalAmount - I.PaidAmount AS Remaining,
    I.DueAtUtc AS DueUTC,
    DATEDIFF(
        DAY,
        CAST(SYSUTCDATETIME() AS DATE),
        CAST(I.DueAtUtc AS DATE)
    ) AS DaysUntilDue
FROM finance.Invoices AS I
INNER JOIN [identity].StudentProfiles AS S
    ON I.StudentId = S.Id
WHERE I.PaidAmount < I.TotalAmount
ORDER BY
    Remaining DESC,
    I.InvoiceNumber ASC;



-- Task 06

SELECT
    I.InvoiceNumber AS Invoice,
    I.TotalAmount AS InvoiceTotal,
    COALESCE(P.Amount, 0) AS Payment,
    P.PaidAtUtc AS PaidAtUTC,
    CASE
        WHEN P.Id IS NULL THEN 'No Qualifying Payment'
        ELSE 'Payment Recorded'
    END AS Status
FROM finance.Invoices AS I
LEFT JOIN finance.Payments AS P
    ON I.Id = P.InvoiceId
    AND P.Amount >= 500
ORDER BY
    I.InvoiceNumber ASC,
    P.PaidAtUtc DESC;



-- Task 07

SELECT
    C.Title AS Course,
    CONCAT(C.Code, '-', S.SectionCode) AS Section,
    T.Name AS Term,
    S.Capacity AS Seats,
    DATEDIFF(DAY, T.StartDate, T.EndDate) AS TermLengthDays
FROM delivery.Sections AS S
INNER JOIN academic.Courses AS C
    ON S.CourseId = C.Id
INNER JOIN delivery.AcademicTerms AS T
    ON S.TermId = T.Id
WHERE C.IsActive = 1
ORDER BY
    T.StartDate DESC,
    S.SectionCode ASC;



-- Task 08

SELECT
    SP.StudentNumber AS StudentNo,
    CONCAT(U.FirstName, ' ', U.LastName) AS FullName,
    S.SectionCode AS Section,
    E.EnrolledAtUtc AS EnrolledAtUTC,
    E.FinalScore,
    COALESCE(E.FinalGrade, 'Pending') AS Grade

FROM delivery.Enrollments AS E

INNER JOIN [identity].StudentProfiles AS SP
    ON E.StudentId = SP.Id

INNER JOIN [identity].Users AS U
    ON SP.UserId = U.Id

INNER JOIN delivery.Sections AS S
    ON E.SectionId = S.Id

ORDER BY
    E.FinalScore DESC,
    SP.StudentNumber ASC;



-- Task 09

SELECT
    C.Title AS Course,
    CM.Title AS Module,
    L.Title AS Lesson,
    ISNULL(L.EstimatedMinutes, 0) AS Minutes,
    CASE
        WHEN CM.Id IS NULL THEN 'Module Missing'
        WHEN L.Id IS NULL THEN 'Lesson Missing'
        WHEN L.IsPublished = 0 THEN 'Draft'
        ELSE 'Ready'
    END AS Status
FROM academic.Courses AS C
LEFT JOIN content.CourseModules AS CM
    ON C.Id = CM.CourseId
LEFT JOIN content.Lessons AS L
    ON CM.Id = L.ModuleId
ORDER BY
    C.Title ASC,
    CM.SortOrder ASC,
    L.SortOrder ASC;



-- Task 10

SELECT
    IP.EmployeeNumber AS EmployeeNo,
    CONCAT(U.FirstName, ' ', U.LastName) AS Instructor,
    IP.AcademicTitle AS Title,
    C.Title AS Course,
    S.SectionCode AS Section,
    DATEDIFF(
        MONTH,
        IP.HireDate,
        CAST(SYSUTCDATETIME() AS DATE)
    ) AS MonthsOfService,
    CASE
        WHEN SI.IsPrimary = 1 THEN 'Lead Instructor'
        ELSE 'Supporting Instructor'
    END AS Responsibility

FROM [identity].InstructorProfiles AS IP
INNER JOIN [identity].Users AS U
    ON IP.UserId = U.Id

INNER JOIN delivery.SectionInstructors AS SI
    ON IP.Id = SI.InstructorId

INNER JOIN delivery.Sections AS S
    ON SI.SectionId = S.Id

INNER JOIN academic.Courses AS C
    ON S.CourseId = C.Id

ORDER BY
    IP.HireDate ASC,
    Instructor ASC;

 -- Task 11

SELECT
    SP.StudentNumber AS StudentNo,
    CONCAT(U.FirstName, ' ', U.LastName) AS FullName,
    C.Code AS CourseCode,
    C.Title AS Course,
    S.SectionCode AS Section,
    C.PassingScore AS PassMark,
    E.FinalScore AS Score,
    E.FinalScore - C.PassingScore AS Difference,
    CASE
        WHEN E.FinalScore IS NULL THEN 'Pending'
        WHEN E.FinalScore >= C.PassingScore THEN 'Passed'
        ELSE 'Failed'
    END AS Result

FROM delivery.Enrollments AS E

INNER JOIN [identity].StudentProfiles AS SP
    ON E.StudentId = SP.Id

INNER JOIN [identity].Users AS U
    ON SP.UserId = U.Id

INNER JOIN delivery.Sections AS S
    ON E.SectionId = S.Id

INNER JOIN academic.Courses AS C
    ON S.CourseId = C.Id

ORDER BY
    C.Code ASC,
    E.FinalScore DESC,
    SP.StudentNumber ASC;


-- Task 12

SELECT
    C.Title AS Course,
    S.SectionCode AS Section,
    S.Capacity AS Capacity,
    COUNT(E.Id) AS SeatsTaken,
    S.Capacity - COUNT(E.Id) AS SeatsLeft,
    CAST(
        COUNT(E.Id) * 100.0 / NULLIF(S.Capacity, 0)
        AS DECIMAL(10, 2)
    ) AS Occupancy
FROM delivery.Sections AS S
INNER JOIN academic.Courses AS C
    ON S.CourseId = C.Id

INNER JOIN delivery.Enrollments AS E
    ON S.Id = E.SectionId

INNER JOIN ref.EnrollmentStatuses AS ES
    ON E.EnrollmentStatusId = ES.Id

WHERE
    C.IsActive = 1
    AND ES.CountsTowardCapacity = 1
GROUP BY
    C.Title,
    S.SectionCode,
    S.Capacity
HAVING COUNT(E.Id) >= 20
ORDER BY
    Occupancy DESC,
    C.Title ASC;


    -- Task 13

SELECT
    C.Code AS Code,
    C.Title AS Course,
    COUNT(E.FinalScore) AS Graded,
    MAX(E.FinalScore) AS Highest,
    MIN(E.FinalScore) AS Lowest,
    CAST(AVG(E.FinalScore) AS DECIMAL(5, 2)) AS Average,
    SUM(
        CASE
            WHEN E.FinalScore >= C.PassingScore THEN 1
            ELSE 0
        END
    ) AS Passed,
    SUM(
        CASE
            WHEN E.FinalScore < C.PassingScore THEN 1
            ELSE 0
        END
    ) AS Failed
FROM academic.Courses AS C
INNER JOIN delivery.Sections AS S
    ON C.Id = S.CourseId

INNER JOIN delivery.Enrollments AS E
    ON S.Id = E.SectionId

WHERE
    C.IsActive = 1
    AND E.FinalScore IS NOT NULL
GROUP BY
    C.Id,
    C.Code,
    C.Title,
    C.PassingScore
HAVING
    COUNT(E.FinalScore) >= 10
    AND AVG(E.FinalScore) >= 85
ORDER BY
    Average DESC,
    C.Code ASC;


 -- Task 14

SELECT
    YEAR(E.EnrolledAtUtc) AS Year,
    MONTH(E.EnrolledAtUtc) AS MonthNumber,
    DATENAME(MONTH, E.EnrolledAtUtc) AS Month,
    COUNT(E.Id) AS Enrollments,
    COUNT(DISTINCT E.StudentId) AS Students,
    COUNT(DISTINCT S.CourseId) AS Courses
FROM delivery.Enrollments AS E
INNER JOIN delivery.Sections AS S
    ON E.SectionId = S.Id
WHERE
    YEAR(E.EnrolledAtUtc) = YEAR(SYSUTCDATETIME())
GROUP BY
    YEAR(E.EnrolledAtUtc),
    MONTH(E.EnrolledAtUtc),
    DATENAME(MONTH, E.EnrolledAtUtc)
HAVING COUNT(E.Id) >= 20
ORDER BY
    Year ASC,
    MonthNumber ASC;


-- Task 15

SELECT
    C.Code AS Code,
    'PREMIUM' AS Badge,
    C.Title AS Course,
    C.Price AS Price
FROM academic.Courses AS C
WHERE
    C.IsActive = 1
    AND C.Price >   
    (
        SELECT AVG(C2.Price)
        FROM academic.Courses AS C2
        WHERE C2.IsActive = 1
    )
ORDER BY
    C.Price DESC,
    C.Code ASC;


-- Task 16

SELECT
    C.Code AS Code,
    C.Title AS Course,
    C.CreditHours AS CreditHours,
    C.Price AS Price
FROM academic.Courses AS C
WHERE
    C.IsActive = 1
    AND C.CreditHours IN
    (
        SELECT DISTINCT TOP (2)
            C2.CreditHours
        FROM academic.Courses AS C2
        WHERE C2.IsActive = 1
        ORDER BY
            C2.CreditHours DESC
    )
ORDER BY
    C.CreditHours DESC,
    C.Price DESC,
    C.Code ASC;


 -- Task 17

SELECT
    C.Code AS Code,
    C.Title AS Course,
    C.CreditHours AS CreditHours,
    C.Price AS Price
FROM academic.Courses AS C
WHERE
    C.IsActive = 1
    AND C.Price =
    (
        SELECT MAX(C2.Price)
        FROM academic.Courses AS C2
        WHERE
            C2.IsActive = 1
            AND C2.Price <
            (
                SELECT MAX(C3.Price)
                FROM academic.Courses AS C3
                WHERE C3.IsActive = 1
            )
    )
ORDER BY
    C.Title ASC,
    C.CreditHours DESC,
    C.Code ASC;



-- Task 18

SELECT
    D.Name AS Department,
    C.Code AS Code,
    'FLAGSHIP' AS Badge,
    C.Title AS Course,
    C.Price AS Price
FROM academic.Departments AS D
INNER JOIN academic.Courses AS C
    ON D.Id = C.DepartmentId
WHERE
    C.IsActive = 1
    AND C.Price =
    (
        SELECT MAX(C2.Price)
        FROM academic.Courses AS C2
        WHERE
            C2.DepartmentId = D.Id
            AND C2.IsActive = 1
    )
ORDER BY
    D.Name ASC,
    C.Title ASC,
    C.Code ASC;


 -- Task 19

SELECT
    D.Name AS Department,
    COUNT(CourseAverages.CourseId) AS GradedCourses,
    CAST(
        AVG(CourseAverages.CourseAverage)
        AS DECIMAL(5, 2)
    ) AS DepartmentAverage
FROM academic.Departments AS D
INNER JOIN
(
    SELECT
        C.Id AS CourseId,
        C.DepartmentId AS DepartmentId,
        AVG(E.FinalScore) AS CourseAverage
    FROM academic.Courses AS C
    INNER JOIN delivery.Sections AS S
        ON C.Id = S.CourseId

    INNER JOIN delivery.Enrollments AS E
        ON S.Id = E.SectionId
    WHERE
        E.FinalScore IS NOT NULL
    GROUP BY
        C.Id,
        C.DepartmentId
) AS CourseAverages
    ON D.Id = CourseAverages.DepartmentId
GROUP BY
    D.Id,
    D.Name
ORDER BY
    DepartmentAverage DESC,
    D.Name ASC;




    SET STATISTICS IO ON;
    SET STATISTICS TIME ON;


 -- Task 20 - Developer A

SELECT DISTINCT
    SP.Id,
    SP.StudentNumber
FROM [identity].StudentProfiles AS SP
INNER JOIN delivery.Enrollments AS E
    ON E.StudentId = SP.Id
ORDER BY
    SP.StudentNumber ASC,
    SP.Id ASC;



 -- Task 20 - Developer B

SELECT
    SP.Id,
    SP.StudentNumber
FROM [identity].StudentProfiles AS SP
WHERE EXISTS
(
    SELECT 1
    FROM delivery.Enrollments AS E
    WHERE E.StudentId = SP.Id
)
ORDER BY
    SP.StudentNumber ASC,
    SP.Id ASC;