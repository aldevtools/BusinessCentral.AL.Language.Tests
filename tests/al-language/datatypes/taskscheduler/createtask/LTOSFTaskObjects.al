// Fixtures of LTOSFTaskFields.Codeunit.al: the codeunit a created task runs, its failure codeunit, and a table whose
// RecordId is passed to TaskScheduler.CreateTask.

// local object: its id is the asserted "Run Codeunit"
codeunit 79700 "LT OSF Task Worker"
{
    trigger OnRun()
    begin
    end;
}

// local object: its id is the asserted "Failure Codeunit", distinct from the run codeunit
codeunit 79701 "LT OSF Task Failure"
{
    trigger OnRun()
    begin
    end;
}

// local object: its name is in the asserted error text
table 79702 "LT OSF Task Subject"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}
